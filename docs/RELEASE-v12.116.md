# Catalog 12.116

- Restore Snow Leopard Tiger (physical skin item 1743, skin 1744) in the native reward renderer and in held-tool previews. Tiger (1430) and Werewolf (814) remain separate, unchanged items.
- The supplied Snow mesh asset used Size/MeshSize=1 while the verified Tiger rig uses 0.7. Correct all six Snow mesh sizes to that bind scale. This restores the actual blue, dark-outlined eye mesh and the intended body size without replacing its mesh IDs, painting a face, or adding a separate eye follower.
- Preserve the original native idle animation 70394923210713 and the shared head/eye skeleton. The native head transform changes during playback; the eyes remain in the authored Fruit model. Lower the star's Hat1 bind position by 0.08 studs to reduce the stem gap, retaining the native hat animation.
- Bundle the corrected model and verified visual metadata as revision 116. Old Snow revision-113 captures are bypassed; corrected caches survive restart without fetching again.
- Save captures with ShowStatus=false. Cache a visual-content key across reloads so world movement and animation do not repeatedly export an unchanged model. Changed geometry, color, rest bones and joint attachment frames still trigger a new save. The key is a non-security cache checksum.
- Requiem Eagle reward suppression remains in place; this release specifically restores Snow Leopard.

Validation: 9 Python build checks and 14 Luau suites passed. The live client loaded the corrected asset from disk, equipped a local Snow clone, verified the same bind scale as Tiger, restored the previous tool, and displayed a native Snow reward with its original animation. The exporter round trip preserved the corrected geometry and rig. No purchase, server roll or server inventory change was performed.
