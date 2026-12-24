# Roblox Map Teleporter

**Current version: V4**

A standalone client-side Luau utility for Roblox experiences that expose map spawn points.

- **Version:** V4
- **Target:** Android / Delta (compatibility is not guaranteed)
- **Language:** Luau
- **Author:** TheMK01

## Features

- Scans the current client's `Workspace` for `SpawnLocation` objects and parts with recognizable spawn/teleport names.
- Displays discovered destinations in a compact, touch-friendly GUI.
- Shows clearer area labels by preferring meaningful map/zone/arena containers over technical spawn folders.
- Switch between the **MAPS** tab and the **PLAYERS** tab.
- Drag the floating **MAP OPEN** button anywhere on screen; dragging does not trigger the open action.
- Refreshed compact mobile interface with clearer contrast, rounded panels, and improved touch targets.
- Tap a destination to request streaming around it (up to 10 seconds), then move the local character to the selected point; intended to work better for far-away destinations.
- Select another player to request a client-side move near their character; refresh the list when needed.
- Rescan after streamed map content appears.
- Hide/reopen the panel and drag it by its title bar.
- Cleans up its GUI and event connections when re-run.

## Run with Delta

Raw source:

```text
https://raw.githubusercontent.com/TheMK01/Roblox-Map-Teleporter/main/MapTeleporter.client.lua
```

Load command:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/TheMK01/Roblox-Map-Teleporter/main/MapTeleporter.client.lua"))()
```

## Limitations

Area names are inferred from instance hierarchy and naming; games with unusual or obfuscated map structures may still show a parent/container name rather than the in-game region label. This script only discovers recognizable spawn points in the current client's `Workspace`. Games may use custom map systems, hide spawn locations, or stream maps in later; use Rescan after the map loads. It cannot reliably infer every map from arbitrary geometry. V4 requests streaming around a selected destination before moving the character, but Roblox may not provide the destination to the client if it is not replicated or is outside the experience's streaming rules.

Both map and player movement are client-side character movement and may be rejected or corrected by the server. Requesting streaming does not grant server authority, guarantee that a far-away region will load, or bypass anti-cheat / game-specific movement checks. Player teleport only targets players currently in the same server; it does not move other players or transfer between servers. Moving between different Roblox PlaceIds or servers requires the experience's supported server-side `TeleportService` flow; this script does not bypass that restriction.

Use only in experiences where custom client scripts are permitted. Delta is an unofficial third-party executor; use it at your own risk and consider Roblox's rules and account-policy implications.
