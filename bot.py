"""TEFECI FRUIT | BF V1 - Discord relay + Render health/feed service.

Configure DISCORD_TOKEN and FEED_API_TOKEN in Render Environment.
Optional SOURCE_CHANNEL_IDS is a comma-separated allowlist of Discord channel IDs.
Only structured JSON alerts from allowlisted channels are accepted.
"""
import asyncio
import json
import os
import re
import time
from typing import Optional

import discord
from aiohttp import web

DISCORD_TOKEN = os.getenv("DISCORD_TOKEN", "").strip()
FEED_API_TOKEN = os.getenv("FEED_API_TOKEN", "").strip()
SOURCE_CHANNEL_IDS = {
    int(value.strip())
    for value in os.getenv("SOURCE_CHANNEL_IDS", "").split(",")
    if value.strip().isdigit()
}
ALERT_TTL_SECONDS = 1200
JOB_ID_RE = re.compile(
    r"^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-"
    r"[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$"
)

latest_alert: Optional[dict] = None
intents = discord.Intents.default()
intents.message_content = True
bot = discord.Client(intents=intents)


def validate_alert(payload):
    if not isinstance(payload, dict):
        return False
    required = ("fruit", "rarity", "sea", "job_id", "spawned_at")
    if any(not payload.get(key) for key in required):
        return False
    if str(payload["rarity"]).lower() not in ("legendary", "mythical"):
        return False
    if str(payload["sea"]).lower() not in ("first sea", "first", "1"):
        return False
    if not JOB_ID_RE.fullmatch(str(payload["job_id"])):
        return False
    try:
        age = int(time.time()) - int(payload["spawned_at"])
    except (TypeError, ValueError):
        return False
    return 0 <= age <= ALERT_TTL_SECONDS


def extract_json(content):
    text = content.strip()
    if text.startswith("```"):
        text = re.sub(r"^\`\`\`(?:json)?\s*|\s*\`\`\`$", "", text, flags=re.I)
    try:
        return json.loads(text)
    except json.JSONDecodeError:
        return None


@bot.event
async def on_ready():
    print(f"Discord connected as {bot.user}")


@bot.event
async def on_message(message):
    global latest_alert
    # Source notifier bots are valid publishers; the channel allowlist is the trust boundary.
    if not SOURCE_CHANNEL_IDS or message.channel.id not in SOURCE_CHANNEL_IDS:
        return
    payload = extract_json(message.content)
    if not payload and message.embeds:
        for embed in message.embeds:
            payload = extract_json(embed.description or "")
            if payload:
                break
    if validate_alert(payload):
        latest_alert = {
            "fruit": str(payload["fruit"]),
            "rarity": str(payload["rarity"]).title(),
            "sea": "First Sea",
            "job_id": str(payload["job_id"]),
            "spawned_at": int(payload["spawned_at"]),
            "source_message_id": str(message.id),
        }
        print(f"Accepted alert: {latest_alert['fruit']} ({latest_alert['rarity']})")


def authorized(request):
    supplied = request.headers.get("Authorization", "")
    return bool(FEED_API_TOKEN) and supplied == f"Bearer {FEED_API_TOKEN}"


async def health(_request):
    return web.json_response({"status": "ok", "discord_connected": not bot.is_closed()})


async def feed(request):
    if not authorized(request):
        raise web.HTTPUnauthorized(text="Unauthorized")
    if latest_alert is None:
        return web.json_response({"alert": None})
    if int(time.time()) - latest_alert["spawned_at"] > ALERT_TTL_SECONDS:
        return web.json_response({"alert": None})
    return web.json_response({"alert": latest_alert})


async def start_web():
    app = web.Application()
    app.router.add_get("/health", health)
    app.router.add_get("/api/alerts", feed)
    runner = web.AppRunner(app)
    await runner.setup()
    port = int(os.getenv("PORT", "10000"))
    site = web.TCPSite(runner, "0.0.0.0", port)
    await site.start()
    print(f"HTTP health/feed server listening on {port}")
    return runner


async def main():
    if not DISCORD_TOKEN:
        raise RuntimeError("Missing DISCORD_TOKEN environment variable")
    if not FEED_API_TOKEN:
        raise RuntimeError("Missing FEED_API_TOKEN environment variable")
    runner = await start_web()
    try:
        await bot.start(DISCORD_TOKEN)
    finally:
        await runner.cleanup()


if __name__ == "__main__":
    asyncio.run(main())
