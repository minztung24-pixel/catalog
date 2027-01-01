# Catalog 12.120

- Fix Skull Guitar local M1 and Z/X previews using the owned-reference animation and native effect library. Prefer streamed WeaponData, with captured hold/shoot clips when it is missing, without mutating the native table.
- M1 initializes the native effect before firing, charges for 0.1s, spawns 5 studs ahead, travels at 300 studs/s for up to 3s, and raycasts each segment. Preserve vertical aiming and the 0.15s impact cleanup; a miss expires without a fabricated impact. Switching tools cancels pending shots.
- Z handles input-end before a deferred cast worker is ready. Its native beam follows 3D aiming with range 1000, diameter 24, extension 1s and dissipation 2s.
- X uses a fixed 0.7s windup, the native 1s animation transition and a 5s effect centered on the caster ground. Releasing early or holding the key cannot shorten or extend the windup. Initialization failures cannot leave an infinite charge lock.
- Restore the M1 radial around the Skull Guitar hotbar slot through modern ToolBackpack.Cooldowns, retaining the legacy path. Remove dependence on obsolete ItemName attributes and MobileUIController. Match the observed native 1.55s sweep while retaining the 1.5s shot lock; rejected repeated input does not restart the radial.
- Keep combat on an independent local display rig. Catalog-generated preview tools have no attack remotes and do not invoke real attacks. Native visual effects use the existing connected game assets.

Validation: all 9 Python build tests and 3 Luau suites passed (SkullGuitarCombat, FightingGunPreview, GuitarMotion). Live preview checks confirmed M1 projectile/impact, fast Z release and fixed X windup/duration, then restored the original held tool. A separate native-hotbar check confirmed that the radial appears, rotates down, blocks repeated M1 and expires. The user requested publication after reviewing the draft. Public validation contains booleans, aggregate counts and effect timings only.
