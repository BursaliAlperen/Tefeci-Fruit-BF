# Tefeci-Fruit-BF

## OP Fruit Finder — Delta Companion + Discord Spawn Bridge

A mobile-first LuaU companion with a separate, self-hosted Discord bot bridge for physical fruit-spawn alerts.

### What is included

- Animated mobile UI with Finder, Storage, Filters and Live Feed tabs.
- Manual alert parsing and independent Legendary / Mythical filters.
- First Sea-only matching.
- Optional polling of a private Discord bridge over HTTPS.
- Requires a full 36-character Roblox JobId; short display hashes are rejected.
- Rejects feed records older than 20 minutes.
- Prepares a Roblox server join link for manual opening.
- Session-only storage tracker that the user updates manually.

### Physical spawn Discord bridge

See [discord-bridge/README.md](discord-bridge/README.md).

The bridge reads only the Discord channels you configure and have permission to monitor. It accepts an alert only when the message contains a fruit, explicit Legendary/Mythical rarity, First Sea confirmation, and a full Roblox JobId. It rejects short IDs, missing server IDs, other seas, and stale alerts.

**Research status:** I could not verify a public Discord bot/API that reliably publishes physical fruit spawns with full Roblox JobIds. The public FruitNotifier pages claim to show physical spawns, but their current page returned zero live servers and their advertised Support Discord URL was a placeholder. They are not configured as a trusted feed source. A custom bridge is included, but it requires a source Discord channel that actually publishes complete spawn alerts and allows your bot to read it.

### Loadstring

    loadstring(game:HttpGet("https://raw.githubusercontent.com/BursaliAlperen/Tefeci-Fruit-BF/main/OPFruitFinder.lua"))()

### Limitations

The companion and bridge do not automatically teleport, tween to a fruit, collect it, or modify the Roblox inventory. The bridge only relays permitted Discord messages; it cannot independently verify that a fruit remains on the ground after a notification. Join links are prepared for manual opening, and Storage entries remain manually confirmed.
