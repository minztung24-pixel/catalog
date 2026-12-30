# Catalog 12.95 — Spawn companion sword controls and continuous idle

- Spawn now has a visible Sword row directly under each Apply bạn 1/2 row. Choose Dark Blade or Triple Dark Blade independently. The saved choice is used by Apply and updates a currently spawned companion.
- The selector was moved out of the collapsed profile editor. Applying profile text preserves the current sword selection.
- Both native DarkBlade and Hidden rigs now play their original looping idle clips through Animator. A single sword has two owned tracks; Triple Dark Blade has six. Replacement and cleanup stop/destroy the tracks.
- Anchored sword parts follow their native animated joints after the current companion body pose is calculated.
- Triple Dark Blade's reference mount is on the opposite hip (negative local X), as corrected in the user's live review.
- All gift/history and fruit preview capture changes from 12.93/12.94 are retained. The missing winter physical model availability described in 12.94 is unchanged.

## Local use

Run catalog-12.95.lua directly. Alternatively put it into the executor Workspace as blox-catalog-client-12.95.lua and run load-12.95.lua. The old GitHub loader currently returns 12.91, so it does not include this fix. This release is installed locally and has not been published.
