# Catalog 12.74 — 2026-12-12

Lightning/Purple's four orbs belong to the applied fruit and start before M1. Switching to a sword, melee, or unarmed state keeps that passive; clearing or replacing the fruit closes it. The passive follows the active displayed body through Apply while observing the native humanoid's movement and death signals.

- Current Lightning C/Sky Judgement uses the live captured `XCharged` release contract and X hold/fire poses. The previous Dragon Grab dispatch was a different branch. Sky Judgement uses the mouse target from above rather than a horizontal projectile ray.
- Long-held Z now enters the captured R15 dragon hold and releases `C` stages 2/4: a 180-stud dash at 360 studs/s and a miss tail of up to 200 studs at 800 studs/s, clipped against local geometry. ZHeld's exact-state absorption workers receive a cancellation drain instead of being stranded.
- V uses the captured .85 scale and 340-stud elevated sphere, then aims down to the mouse target with travel time `Range / 1000`. Its captured release has Duration 5 and four absorbed orbs. Its counter is initialized before native FX starts.
- Rapid InputEnd events survive deferred rig and FX initialization. Each press releases its own hold, including when assets yield while loading. Native V receives the combat proxy's numeric absorbed count.
- CDK M1 enables all four original blade trails, including the trails on the blades. Added aura trails keep their own lifecycle. Basic sword M1 uses native Action priority. CDK Z/X preserve the native charge pause and release segments.
- Sanguine Z/X/C retain the native animation loop/priority and `{Root, Holding}` FX contracts. Early taps, held casts, cancellation and mover cleanup are handled explicitly; Skull Guitar is preserved.
- Dark Blade's idle/walk/run now follows the player Animate profile and source animation state at Core priority. This replaces preview velocity thresholds that could select a run pose while the player was walking. The current native selector uses the same profile across stages and keeps walk/run speed 1; jump, fall and dash tracks keep their own layers.
- V2 is selectable separately and survives configuration reload. V2/V3 share a rear/downward grip calibrated against the supplied reference and the original wrist animation; V1 retains its fallback. A streamed native joint takes precedence. The calibration is approximate because this client has no owned Dark Blade joint.

Balance/Gift remains the restored 12.70 implementation. Auto Execute and saved configuration behavior are unchanged.

Validation and remaining limits are recorded in [the revision checks](../data/revision74-check-2026-12-12.json). Native FX execution is checked separately from fixture tests. The available client has no Dark Blade WeaponDummy or cached player grip; its held-angle fallback remains approximate. Local previews do not grant ownership or server damage.

The Z absorption timings reproduce the recorded trace. V's local counter cadence and use of the captured Duration 5 are approximations, since the server's selection rules are unavailable. The passive stays visible; server orb consumption/recharge visuals and victim-dependent branches are not simulated. The intermediate Z upgrade release was not captured separately. These checks establish local execution and cleanup, not complete parity with every server branch.
