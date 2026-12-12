# Catalog 12.72 — 2026-12-12

- Restore Balance/Gift presentation and gift result text to version 12.70, as requested. Inventory/Visual/Balance profile persistence from 12.71 remains.
- Auto Execute reads the same game/account settings file as its switch. New setups default to off, missing or malformed preferences cannot start the loader, and an account's off preference takes precedence over an old place-wide preference. Update the installed `potassium_autoexec.luau` on other computers too.
- Dark Blade and CDK follow the current native body aura phase, including Humanoid layers and owned world-origin layers. Native color selection remains authoritative. Dark Blade preview mastery is 600 MAX.
- CDK mirrors current movement/jump animations and releases obsolete tracks when its displayed body changes or the weapon is stowed.
- Synthetic Lightning/Purple keeps passive visuals separate from skill lifetime. Completion, cancellation, timeout and FX errors release aim, held inputs and looping tracks. Native FX receives an isolated display root.
- Include the complete captured equipped Cyborg appearance: two accessories plus its native wing proxy. Race switching suppresses old anatomy and effects on the source, applied avatar and combat body. Applied avatars and clones include their own native proxy wings/tails through external body joints.

Validation: 9 Python build tests and 11 Luau suites in a live client (DarkBladePreview, NativeAbilities, RobloxPrompt, NativeShop, SessionSettings, CharacterStates, RaceV4, AvatarWearables, LightningLifecycle, VisualizerSettings, Autoexec). Native Lightning FX smoke checks passed all six skills for Blue and Purple, observed jumps and following, and retained the original tools/palette. Repeated Draco/Shark/Cyborg switches showed no visible anatomy from the previous race; CDK and Dark Blade M1/Z/X ran after Apply with mastery 600.

Limits: equipped Cyborg appearance is not an assertion that Awakening is active. Other race appearances still depend on complete captured samples; this release does not invent V4 meshes or gear state. A continuous manual run/jump/Q sequence, a second physical computer, and an actual leave/rejoin on the final public build are not verified. Purchases remain local simulations; no real purchase was made. The separate THT visualizer and executor's own automatic attach setting are unchanged.
