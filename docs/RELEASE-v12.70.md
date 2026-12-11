# Catalog 12.70 — 2026-12-11

- Skull Guitar mirrors active native movement tracks, including non-looped jump/dash clips, their blend weights, playback speed and phase. Frozen initial movement copies are removed and mirrored tracks are cleaned up when stopped.
- The native guitar hold retains its animated weapon joint and follows the native track's weight and phase when available.
- Clone Spawn uses the same guitar effect constructor as the player preview. Reapplying clone equipment replaces the old folder; Draco keeps the native Green palette (gold with green trim).
- M1 starts the native rotating hotbar cooldown asynchronously, so its UI does not delay the projectile. M1 projectile and Z/X effects retain their existing implementation.
- Guitar particles and lightning remain enabled both held and holstered.

Validation: 9 Python build checks, four Luau module suites, six joint comparisons against native run/jump/gun-dash assets, both clone sword choices with equipment replacement, three held/holstered states with all nine guitar effects, and the real native hotbar cooldown progressing to completion. These animation comparisons use controlled playback of native assets, not a continuous manual movement sequence.

Not checked: another physical machine, continuous manual run/jump/Q input, or the full clone walk-to-chair route.
