from __future__ import annotations

import asyncio
import logging
import os
import re
import secrets
import time
from collections import deque
from typing import Any

import discord
from aiohttp import web
from dotenv import load_dotenv

load_dotenv()

PLACE_ID = 2753915549
FRUIT_TTL_SECONDS = 20 * 60
SERVER_ID_RE = re.compile(
    r"(?i)([0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12})"
)
AGE_RE = re.compile(
    r"(?i)(?:spawned\s+)?(?:(\d{1,3})\s*(seconds?|secs?|s|min(?:ute)?s?|m)\s+ago|just\s+now)"
)
FIRST_SEA_LOCATIONS = {
    "middle town", "pirate starter", "marine starter", "jungle",
    "pirate village", "desert", "frozen village", "marine fortress",
    "skylands", "upper skylands", "prison", "colosseum",
    "magma village", "underwater city", "fountain city",
}
FIELD_ALIASES = {
    "fruit": ("fruit", "devil fruit", "fruit name", "spawned fruit"),
    "rarity": ("rarity", "fruit rarity", "tier"),
    "sea": ("sea", "world", "ocean"),
    "location": ("location", "island", "spawn location", "spawned at"),
    "players": ("players", "player count", "server players"),
}
alerts: deque[dict[str, Any]] = deque(maxlen=100)
seen: set[str] = set()


def env_int_set(name: str) -> set[int]:
    values = os.getenv(name, "").replace(";", ",").split(",")
    result: set[int] = set()
    for value in values:
        value = value.strip()
        if value:
            try:
                result.add(int(value))
            except ValueError:
                raise RuntimeError(f"{name} must contain numeric Discord IDs only")
    return result


def clean_text(value: str) -> str:
    # Remove common Discord Markdown markers without changing ordinary words.
    value = re.sub(r"[*_~" + chr(96) + r"]", "", value or "")
    return value.replace("\r", "")


def message_text(message: discord.Message) -> str:
    parts = [message.content or ""]
    for embed in message.embeds:
        parts.extend([embed.title or "", embed.description or "", embed.url or ""])
        if embed.author:
            parts.append(embed.author.name or "")
        if embed.footer:
            parts.append(embed.footer.text or "")
        for field in embed.fields:
            parts.append(f"{field.name}: {field.value}")
    return clean_text("\n".join(parts))


def labeled_value(text: str, labels: tuple[str, ...]) -> str | None:
    alternatives = "|".join(re.escape(label) for label in sorted(labels, key=len, reverse=True))
    pattern = re.compile(rf"^\s*(?:{alternatives})\s*[:：=|—-]\s*(.+?)\s*$", re.I)
    for line in text.splitlines():
        match = pattern.match(line.strip())
        if match:
            value = match.group(1).strip().strip(" *_")
            if value:
                return value
    return None


def extract_job_id(text: str) -> str | None:
    # A short display hash (for example #AB12CD34) is not a Roblox JobId.
    candidates: list[str] = []
    for match in re.finditer(
        r"(?i)(?:gameInstanceId|job[_ ]?id|server(?:\s+instance)?\s*id|instance\s*id)\s*[:=]\s*([0-9a-f-]{8,})",
        text,
    ):
        candidates.append(match.group(1))
    for match in SERVER_ID_RE.finditer(text):
        candidates.append(match.group(1))
    for candidate in candidates:
        if SERVER_ID_RE.fullmatch(candidate):
            return candidate.lower()
    return None


def extract_age_seconds(text: str, message_created: float) -> int:
    match = AGE_RE.search(text)
    if not match:
        return max(0, int(time.time() - message_created))
    if "just now" in match.group(0).lower():
        return 0
    amount = int(match.group(1))
    unit = (match.group(2) or "").lower()
    multiplier = 1 if unit.startswith(("s", "sec")) else 60
    return amount * multiplier


def normalize_sea(raw_sea: str | None, location: str | None) -> str | None:
    if raw_sea:
        normalized = raw_sea.strip().lower().replace("_", " ")
        if normalized in {"first", "sea 1", "1", "first sea", "sea one"}:
            return "First Sea"
        if normalized in {"second", "sea 2", "2", "second sea", "sea two"}:
            return "Second Sea"
        if normalized in {"third", "sea 3", "3", "third sea", "sea three"}:
            return "Third Sea"
        return None
    if location and location.strip().lower() in FIRST_SEA_LOCATIONS:
        return "First Sea"
    return None


def make_alert(message: discord.Message) -> tuple[dict[str, Any] | None, str]:
    text = message_text(message)
    fruit = labeled_value(text, FIELD_ALIASES["fruit"])
    rarity = labeled_value(text, FIELD_ALIASES["rarity"])
    raw_sea = labeled_value(text, FIELD_ALIASES["sea"])
    location = labeled_value(text, FIELD_ALIASES["location"])
    players = labeled_value(text, FIELD_ALIASES["players"])
    job_id = extract_job_id(text)

    if not location:
        match = re.search(r"(?i)\bspawned\s+at\s+([^\n|,]+)", text)
        if match:
            location = match.group(1).strip()

    sea = normalize_sea(raw_sea, location)
    if not fruit:
        return None, "missing fruit name"
    if not rarity or rarity.strip().lower() not in {"legendary", "mythical"}:
        return None, "rarity is not explicitly Legendary or Mythical"
    rarity = rarity.strip().title()
    if sea != "First Sea":
        return None, "not confirmed as First Sea"
    if not job_id:
        return None, "full Roblox JobId missing (short IDs are rejected)"

    created = message.created_at.timestamp() if message.created_at else time.time()
    age_seconds = extract_age_seconds(text, created)
    if age_seconds > FRUIT_TTL_SECONDS:
        return None, f"stale alert ({age_seconds // 60} minutes old)"

    now = int(time.time())
    alert_id = f"{message.id}:{job_id}"
    join_url = (
        f"https://www.roblox.com/games/start?placeId={PLACE_ID}"
        f"&gameInstanceId={job_id}"
    )
    return {
        "id": alert_id,
        "fruit": fruit.strip(),
        "rarity": rarity,
        "sea": "First Sea",
        "location": location.strip() if location else "Not provided",
        "job_id": job_id,
        "players": players.strip() if players else None,
        "spawned_at": now - age_seconds,
        "age_seconds": age_seconds,
        "received_at": now,
        "join_url": join_url,
        "source": {
            "guild_id": str(message.guild.id) if message.guild else None,
            "channel_id": str(message.channel.id),
            "message_id": str(message.id),
            "author_id": str(message.author.id),
        },
    }, "accepted"


def current_alerts() -> list[dict[str, Any]]:
    now = int(time.time())
    fresh = [
        item for item in alerts
        if 0 <= now - item["spawned_at"] <= FRUIT_TTL_SECONDS
    ]
    fresh.sort(key=lambda item: item["received_at"], reverse=True)
    return fresh


def request_token(request: web.Request) -> str:
    auth = request.headers.get("Authorization", "")
    if auth.lower().startswith("bearer "):
        return auth[7:].strip()
    return request.query.get("token", "")


@web.middleware
async def auth_middleware(request: web.Request, handler):
    if request.path.startswith("/api/"):
        expected = os.getenv("FEED_READ_TOKEN", "")
        supplied = request_token(request)
        if len(expected) < 24 or not secrets.compare_digest(supplied, expected):
            return web.json_response({"ok": False, "error": "unauthorized"}, status=401)
    return await handler(request)


async def health(_: web.Request) -> web.Response:
    return web.json_response({
        "ok": True,
        "service": "OP Fruit Finder Discord bridge",
        "fresh_alerts": len(current_alerts()),
    })


async def latest(_: web.Request) -> web.Response:
    feed = current_alerts()
    return web.json_response({
        "ok": True,
        "alert": feed[0] if feed else None,
        "updated_at": int(time.time()),
    })


async def all_alerts(request: web.Request) -> web.Response:
    feed = current_alerts()
    since = request.query.get("since")
    if since:
        try:
            cutoff = int(since)
            feed = [item for item in feed if item["received_at"] > cutoff]
        except ValueError:
            return web.json_response({"ok": False, "error": "since must be Unix seconds"}, status=400)
    return web.json_response({
        "ok": True,
        "alerts": feed,
        "updated_at": int(time.time()),
    })


class FruitBridge(discord.Client):
    def __init__(self, watched_channels: set[int], allowed_authors: set[int]):
        intents = discord.Intents.default()
        intents.guilds = True
        intents.messages = True
        intents.message_content = True
        super().__init__(intents=intents)
        self.watched_channels = watched_channels
        self.allowed_authors = allowed_authors

    async def on_ready(self) -> None:
        logging.info("Discord bridge connected as %s", self.user)
        logging.info("Watching %d configured channel(s)", len(self.watched_channels))

    async def on_message(self, message: discord.Message) -> None:
        if message.author.id == (self.user.id if self.user else None):
            return
        if message.guild is None or message.channel.id not in self.watched_channels:
            return
        if message.author.id not in self.allowed_authors:
            return

        item, reason = make_alert(message)
        if not item:
            logging.info("Ignored message %s: %s", message.id, reason)
            return
        if item["id"] in seen:
            return
        seen.add(item["id"])
        alerts.appendleft(item)
        logging.info(
            "Accepted %s (%s) at %s; JobId validated; age=%ss",
            item["fruit"], item["rarity"], item["location"], item["age_seconds"],
        )


async def main() -> None:
    token = os.getenv("DISCORD_BOT_TOKEN", "").strip()
    channels = env_int_set("WATCH_CHANNEL_IDS")
    authors = env_int_set("ALLOWED_AUTHOR_IDS")
    read_token = os.getenv("FEED_READ_TOKEN", "")
    if not token:
        raise RuntimeError("Set DISCORD_BOT_TOKEN in your environment")
    if not channels:
        raise RuntimeError("Set WATCH_CHANNEL_IDS to at least one permitted channel ID")
    if not authors:
        raise RuntimeError("Set ALLOWED_AUTHOR_IDS to at least one trusted notifier bot or webhook ID")
    if len(read_token) < 24:
        raise RuntimeError("FEED_READ_TOKEN must be at least 24 characters")

    app = web.Application(middlewares=[auth_middleware])
    app.router.add_get("/health", health)
    app.router.add_get("/api/latest", latest)
    app.router.add_get("/api/alerts", all_alerts)
    runner = web.AppRunner(app)
    await runner.setup()
    host = os.getenv("HOST", "0.0.0.0")
    port = int(os.getenv("PORT", "8080"))
    site = web.TCPSite(runner, host, port)
    await site.start()
    logging.info("Feed API listening on %s:%s", host, port)

    client = FruitBridge(channels, authors)
    try:
        await client.start(token)
    finally:
        await client.close()
        await runner.cleanup()


if __name__ == "__main__":
    logging.basicConfig(
        level=os.getenv("LOG_LEVEL", "INFO"),
        format="%(asctime)s %(levelname)s %(message)s",
    )
    asyncio.run(main())
