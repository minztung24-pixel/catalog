# Catalog 12.115

- Start the authored idle animation for AngelWingsV3, SkypieaV2, BunnyEars and SharkTail. The three captured rigs were exercised in the live client: 18, 12 and 6 bones changed respectively, with nonzero animation lengths.
- Recognize the observed SkypieaV2 proxy. Capture version 4 only when the source character has an active RaceTransformed BoolValue. Prefer that verified version over base samples, even when a base sample has more parts. Prefer complete sets within the same version.
- Report whether the selected visual uses a V4 capture or only a base sample. A same-race native body no longer bypasses a better V4 template.
- Full four-wing Angel V4 is pending a verified source: no active V4 character was available in this session. This release does not manufacture additional wings or claim the base rig is V4.
- Requiem Eagle and Snow Leopard Tiger reward previews remain suppressed. The supplied exports still lack the correct face appearance; rotating the model and rendering both mesh sides did not fix it. Correct 3D reward previews remain pending a verified source. Roll icons and local awards remain available.

Validation: RaceAnimation and SpinReveal regression suites passed; three live native idle rigs showed actual bone motion. Temporary reward reviews and test clones were cleaned up.
