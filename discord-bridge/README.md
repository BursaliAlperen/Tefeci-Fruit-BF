# OP Fruit Finder — Discord Spawn Bridge

This is a custom Discord bot plus a read-only HTTP feed for physical fruit-spawn alerts. It is not a stock notifier.

## What it does

- Reads only Discord channel IDs explicitly listed in WATCH_CHANNEL_IDS.
- Can read messages sent by other bots, provided Discord grants the bot access to that channel.
- Accepts only explicit Legendary/Mythical + First Sea + full Roblox JobId alerts.
- Rejects short display IDs (for example #AB12CD34), missing JobIds, unsupported rarities, other seas, and alerts older than 20 minutes.
- Exposes the latest accepted alert at /api/latest?token=YOUR_SECRET.
- Exposes recent accepted alerts at /api/alerts?token=YOUR_SECRET.
- Keeps the latest 100 records in memory; a restart clears the feed.

## Important: no verified public spawn-bot source is included

Research found public pages claiming to list physical fruit spawns, but no verified public Discord bot/API that consistently provides full Roblox JobIds. This bridge does not manufacture spawn events. It can only relay messages from a source channel the bot can legitimately access.

The bot must be invited to the source Discord server by someone with permission to add bots, the channel must be included in WATCH_CHANNEL_IDS, and the source notifier's author ID must be included in ALLOWED_AUTHOR_IDS. It cannot read messages from a server where it has not been invited. Do not use a Discord user token or self-bot.

## Setup

1. Create an application and bot in the Discord Developer Portal.
2. Enable Message Content Intent under the bot's Privileged Gateway Intents.
3. Invite the bot to a Discord server/channel that you own or are authorized to monitor. Grant View Channel and Read Message History permissions.
4. Copy the numeric channel ID (enable Developer Mode in Discord, then Copy Channel ID).
5. Copy the trusted notifier bot/webhook author ID from that channel and add it to ALLOWED_AUTHOR_IDS. This allowlist is required; messages from other authors are ignored.
6. Copy .env.example to .env, then fill in the bot token, channel ID, trusted author ID, and a long random FEED_READ_TOKEN.
7. Install and run:

    python -m venv .venv
    # Windows: .venv\Scripts\activate
    # Android/Linux: source .venv/bin/activate
    pip install -r requirements.txt
    python bridge.py

Set environment variables using your host's secret/config panel in production. Do not commit .env or bot tokens to GitHub.

## Feed URL for the Lua companion

After deploying the bridge with HTTPS, paste this URL into the LIVE FEED tab in OP Fruit Finder:

    https://YOUR-HOST/api/latest?token=YOUR_FEED_READ_TOKEN

The companion polls the endpoint, validates the result again, and prepares a manual Roblox join link. The endpoint is read-only. The client does not perform an automatic server teleport, fruit collection, or inventory/storage action.

## Accepted message format

The bridge reads plain text and Discord embed fields. The source message must contain values equivalent to:

    Fruit: Kitsune
    Rarity: Mythical
    Sea: First Sea
    Location: Frozen Village
    JobId: 12345678-1234-1234-1234-123456789abc
    Spawned 3m ago

Labels may use Fruit Name, Devil Fruit, Tier, Island, Server ID, Instance ID, or a Roblox gameInstanceId join URL. The JobId must be a full UUID. A shortened card ID is intentionally rejected.

## Security and limitations

- Never put the Discord bot token in the Lua script or browser.
- Keep FEED_READ_TOKEN private. Anyone with it can read your feed.
- Use a private deployment and HTTPS.
- The bridge trusts only configured Discord channels and explicitly allowlisted notifier author IDs, but cannot independently see the fruit in-game. A notification can become stale if someone collects the fruit after the alert.
- This project does not bypass Discord permissions or read user accounts.
