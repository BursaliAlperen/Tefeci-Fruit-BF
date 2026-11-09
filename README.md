# TefeciX Hub | BF PvP Hub

This repository is being rebuilt as a clean, single-file Roblox client-side utility.

## Scope

The planned LocalScript is limited to legitimate diagnostics and private-test-place tooling:
- Premium compact UI and performance controls
- FOV and target visualization for NPC/test dummies only
- NPC movement prediction and status telemetry
- Read-only player/race/awakening status display where available
- Safe training interactions restricted to explicitly configured test NPCs

It will not include player-targeting cheats, silent aim, hitbox manipulation, remote abuse, exploit teleportation, or automated attacks against live players.

## Project layout

- `Main.lua` — the single self-contained LocalScript (implementation in progress)

## Compatibility

Roblox APIs available to ordinary LocalScripts will be preferred. Features that require executor-only APIs or privileged server authority will not be represented as working features.

## Development

The previous fruit-finder and Discord-bridge implementation remains preserved on the `main` branch. This branch is the clean TefeciX Hub rebuild.
