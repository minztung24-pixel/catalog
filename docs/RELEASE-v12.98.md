# Catalog 12.98 — Trade Dark Blade mount and post-trade motion

- Trade Clone Spawn's single Dark Blade now uses an upper-body back mount, independently of the Triple Dark Blade hip mount. Both standing and seated Trade spawns pass the same explicit mount option. Apply companion mounts and the accepted Triple alignment are unchanged.
- Trade actors request their own idle clip after walking, jumping or wandering. The clip comes from the current game character's Animate configuration, with rig-compatible defaults when needed. Sitting still takes precedence over the idle pose.
- Wandering retains its walking animation on the final frame that moves to a waypoint. The next stationary frame switches to idle, preventing the endpoint from sliding in a rigid standing pose.
- The idle option is enabled only for Trade actors; other clone/mirroring drivers keep their previous behavior. Existing collision checks remain active.

## Local use

Run catalog-12.98.lua directly, or save it in the executor Workspace as blox-catalog-client-12.98.lua and use load-12.98.lua. The GitHub loader also targets 12.98 and uses a versioned local cache.

## Validation

Eleven Luau regression suites cover the separated single/Triple mounts, final-step gait, optional idle playback, track cleanup and existing Trade/collision/gift behavior. Nine Python build checks also passed. See validation-12.98.json for the live animation measurements.

The live Clone Spawn button at Mansion was exercised with Dark Blade V1: 52.76-stud approach, 55 body-clearance samples, correct seated hips and delayed Trade opening. After ending the preview, visible body joints changed during departure, wandering and rest (38, 126 and 1,280 observed changes respectively). The former resting state had no playing clip; the updated state played the game's idle animation. The Triple mount function and its fan offsets are unchanged from 12.97.
