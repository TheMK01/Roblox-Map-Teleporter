# Roblox Map Teleporter

A standalone client-side Luau utility for Roblox experiences that expose map spawn points.

- **Version:** V1
- **Target:** Android / Delta (compatibility is not guaranteed)
- **Language:** Luau
- **Author:** TheMK01

## Features

- Scans the current client's `Workspace` for `SpawnLocation` objects and parts with recognizable spawn/teleport names.
- Displays discovered destinations in a compact, touch-friendly GUI.
- Tap a destination to request local character movement.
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

This script only discovers recognizable spawn points in the current client's `Workspace`. Games may use custom map systems, hide spawn locations, or stream maps in later; use Rescan after the map loads. It cannot reliably infer every map from arbitrary geometry.

Character `CFrame` changes are client-side and may be rejected or corrected by the server. Moving between different Roblox PlaceIds or servers requires the experience's supported server-side `TeleportService` flow; this script does not bypass that restriction.

Use only in experiences where custom client scripts are permitted. Delta is an unofficial third-party executor; use it at your own risk and consider Roblox's rules and account-policy implications.
