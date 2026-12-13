# Catalog 12.75 — 2026-12-13

Lightning/Purple held Z and F now move the physical character alongside the isolated effect rig. The camera follows the character, and Apply's display-height offset is preserved. F's held miss uses the recorded Stage 2 contract with Position1; Stage 3 is reserved for the caught-target branch.

- Sanguine Z/X/C use full 3D aim and the captured hold movers and animation phases. Z follows the native dash/braking loop. X releases its projectile with EndPosition; C resumes its held animation and sends the later Chain phase. Cleanup restores rotation and removes charge movers on release, replacement, errors and timeout. M1 and Skull Guitar retain their accepted paths.
- CDK X lifts and holds the character, pauses its native clip, shows the full-charge spark and releases through the native release frame. Its geometry-clipped dash uses Sine Out and lifetime `max(.15, distance * .00075)`. Its effect tween uses a private root instead of competing with the displayed body's placement loop.
- Kitsune/Galaxy keep a full tail meter for immediate testing. Z preserves the held pose and sequences its release after charge FX; X dispatches charge, zigzag and impact phases. F uses its charge clip, dash and slash phases. Enhanced attacks use their separate transformed FX. Jump/fall and directional Q clips replace the previous idle/run-only fox selector. Charge effects attach to animated fox forelegs when humanoid hands are absent, including after Apply.
- Clone Spawn independently selects Shark, Draco or Cyborg and one of Dark Blade V1, Midnight Blade or Cursed Dual Katana. Each clone keeps Skull Guitar. Old race anatomy is removed before attaching the selected bundle, and CDK uses the captured hip poses.

Balance/Gift stays on the restored 12.70 implementation. Auto Execute, saved settings and the 12.74 Dark Blade V2/V3 rear-grip calibration are preserved.

The [revision checks](../data/revision75-check-2026-12-13.json) separate fixture assertions, recorded native contracts and execution of the saved previews against native FX. These are local visual/animation previews; they do not grant ownership or server damage.

Remaining limits: intermediate CDK charge range interpolation was not captured, so the local range uses tap/full-charge thresholds. The current account did not stream an owned Kitsune combat client: zigzag spacing, enhanced victim timings and hit selection remain approximations built against the native FX contracts. Native victim/damage and Lightning orb consumption rules are server-owned. Dark Blade's fallback rear grip remains reference-calibrated where a native joint is unavailable. Passing execution checks does not establish exact visual parity for every hit branch.
