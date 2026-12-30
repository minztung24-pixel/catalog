# Catalog 12.96 — native Trade chair flow and close hip mount

- Native trade chairs now use tagged BaseParts (ServerSeat) and ServerSeatOccupant instead of Humanoid.SeatPart. The shared seat resolver supports both the new parts and classic Seats, matches the same table's P1/P2 pair, and checks occupancy/disabled state.
- Clone Spawn resumes the original distant walking route, sitting transition and seated callback for these native chairs. It cancels the approach when the player leaves or the opposite chair becomes occupied.
- The arrival pose blends into the player's captured seated pose even when native locomotion animations are active.
- Local Trade also closes on release of a ServerSeat, alongside the existing classic Seat, jump and death handling.
- Triple Dark Blade's reference attachment follows the hip rig and positions its visible crossguard at the hip, removing the gap created by anchoring to the hidden grip. The opposite hip selection and continuous six-track animation from 12.95 are retained.
- Existing gift/history fixes and reward preview capture are retained. Availability of the seven missing winter skin models remains unchanged.

## Local use

Run catalog-12.96.lua directly, or copy it into the executor Workspace as blox-catalog-client-12.96.lua and run load-12.96.lua. This release is local and has not been published to GitHub.
