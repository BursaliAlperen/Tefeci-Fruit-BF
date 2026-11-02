# Tefeci-Fruit-BF

## OP Fruit Finder — AAA Delta Companion UI

A mobile-first LuaU companion interface for manually validating Blox Fruits notifier alerts.

### UI
- Animated fade-in / fade-out panel transitions and hover feedback.
- Dark premium interface with vector-style icon badges.
- Finder, Storage and Filters tabs.
- Responsive scrolling content for mobile screens.

### Alert filtering
- Independent **Legendary** and **Mythical** toggles.
- First Sea-only alert validation.
- Manual alert parsing for Fruit, Rarity, Sea and ServerId.
- Validates server instance IDs before preparing a manual Roblox join link.

### Storage tracker
- Session-only list of fruits the user manually confirms as stored.
- Manual clear/reset control.
- Does not access, store, or modify the Roblox inventory automatically.

### Alert format

`Fruit=Kitsune | Rarity=Mythical | Sea=First | ServerId=YOUR_SERVER_ID`

### Loadstring

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/BursaliAlperen/Tefeci-Fruit-BF/main/OPFruitFinder.lua"))()
```

### Safety / limitations

This is a client-side companion UI. It does not inspect hidden game state, auto-teleport, execute remote code, manipulate inventory, or connect to Discord. Server links are prepared for the user to open manually. Storage tracking is session-only and manually confirmed.
