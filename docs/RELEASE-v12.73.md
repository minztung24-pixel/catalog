# Catalog 12.73 — 2026-12-12

Saved weapon previews retain their movement and worn race appearance after Apply. Tests hide the owned tools and force saved previews on the same account, so equipping an existing real tool cannot conceal a missing preview implementation.

- Dark Blade and CDK read the colored outer native aura layer rather than the black inner layer. Both follow the current hand color, including the changing rainbow phase. Dark Blade preview mastery remains 600 MAX.
- CDK stows against LowerTorso at the hip, using the captured native left/right poses. Z/X use the captured hold, pause and release timing; the locomotion mirror survives jump and Apply.
- Sanguine Art includes all four captured M1 clips and its native M1 effects, native hold stance, movement mirroring, and Z/X/C local phases. Holds, movers and paused tracks are released on cancellation or completion.
- Saved Cyborg wings play their bundled animation. Applied/combat bodies mirror live race joints and bones instead of adding a frozen duplicate. Race selection and combat mirrors share visibility ownership, so closing either first does not leave native anatomy or particles hidden.
- Lightning/Purple uses isolated palette and character contexts for every cast, retains M1 windup/loop and skill phases, and releases workers, input holds and aim locks. X's later strike can resolve its preview character without reading a Folder as a Player.
- Balance/Gift remains the restored 12.70 implementation. Auto Execute retains the 12.72 account-specific off/default-off behavior. Skull Guitar's accepted movement and effects are preserved.

Validation and remaining limits are recorded in [the revision checks](../data/revision73-check-2026-12-12.json). Real client FX execution and movement checks establish working local previews; they do not establish server damage, ownership, exact target-dependent outcomes, or frame-by-frame pose equivalence. Lightning X strike cadence is reconstructed locally; charged CDK target/server branches are not claimed. Equipped Cyborg appearance is separate from Awakening state. No real purchases are performed.
