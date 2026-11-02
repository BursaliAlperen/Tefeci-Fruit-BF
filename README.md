# Tefeci-Fruit-BF

## OP Fruit Finder (Delta companion)

A mobile-friendly LuaU interface for manually validating Blox Fruits notifier alerts.

- Filters alerts to **Legendary** and **Mythical** rarity.
- Filters to **First Sea**.
- Accepts a manually pasted server instance ID.
- Builds a Roblox server join URL for the user to open manually.
- Does not inspect hidden game state, auto-teleport, execute remote code, or modify inventory.

### Alert format

`Fruit=Kitsune | Rarity=Mythical | Sea=First | ServerId=YOUR_SERVER_ID`

### Load

Raw script:
`https://raw.githubusercontent.com/BursaliAlperen/Tefeci-Fruit-BF/main/OPFruitFinder.lua`

Keep Discord bot tokens and other private credentials off the client. This script is a companion UI; it does not automatically join servers or interact with fruit storage.
