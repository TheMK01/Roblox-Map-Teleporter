# Roblox Map Teleporter

**Current version: V2 (draggable open button patch)**

A standalone client-side Luau utility for Roblox experiences that expose map spawn points.

- **Version:** V2
- **Target:** Android / Delta (compatibility is not guaranteed)
- **Language:** Luau
- **Author:** TheMK01

## Features

- V2 map scanning and area-name detection.
- MAPS and PLAYERS tabs.
- Original V2 client-side teleport method.
- Hide/reopen panel.
- Drag the floating **MAP OPEN** button with touch or mouse.
- Drag the main panel by its title bar.
- Cleans up its GUI and event connections when re-run.

## Run with Delta

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/TheMK01/Roblox-Map-Teleporter/main/MapTeleporter.client.lua"))()
```

## Limitations

The script only discovers recognizable spawn points replicated to the current client in `Workspace`. A map that has not streamed to the client cannot be listed by this script. Map and player movement are client-side and may be rejected or corrected by the server. Player teleport only targets players in the same server; this script does not transfer between PlaceIds or servers.

Use only in experiences where custom client scripts are permitted. Delta is an unofficial third-party executor; use it at your own risk.
