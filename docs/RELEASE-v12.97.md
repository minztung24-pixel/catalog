# Catalog 12.97 — gift semantics, exterior hip mount and collision-aware clones

- Gifts shows pending received gifts; a successful claim moves the same gift to Claimed Gifts. Outgoing Shop purchases remain in the local spending log and are no longer misrepresented as received claims.
- The native gift Message is the sender's note, blank when absent. Generated product descriptions, costs and Local simulation text are removed from that field. Old generated rows are deduplicated during projection; genuine native entries are retained.
- Dark Blade and Triple Dark Blade use a reference mount outside the pelvis surface. R15 hip rig joints are inside the body, so the visible crossguard is placed relative to the exterior body width instead. Both keep their native looping animation tracks.
- Trade supports the game's new tagged ServerSeat parts as well as legacy Seats. Clone Spawn approaches the same table's opposite free chair and opens the local Trade only after sitting. The seated body pose takes precedence over locomotion.
- Navigation agent dimensions come from posed body parts, excluding decorative equipment. Candidate routes are checked against actual collision geometry. Swept body checks also run during approach, sitting, departure and wandering; blocked walking paths replan, while unsafe movement stops.
- The approach clearance includes the chair width and clone body radius. During sitting/departure, only the target chair's small surrounding meshes allow contact; the tabletop, walls and other chair remain obstacles.
- Trade reuses already-playing native audio only; the preview does not fetch or start a separate music asset.

## Local use

Run catalog-12.97.lua directly, or put it in the executor Workspace as blox-catalog-client-12.97.lua and run load-12.97.lua. This release is installed locally; GitHub publication is not included.

The seven winter physical skin models that were not present in the accessible client remain unavailable until a genuine model/preview is captured. This update does not fabricate those models.

## Validation

- Nine Python build checks and ten Luau regression suites passed.
- The actual Clone Spawn button at Mansion produced Walking → Sitting → Seated, starting 52.76 studs from the opposite chair. All 54 sampled body-volume checks passed; local Trade opened only after sitting, and both hip poses matched the captured sitting pose.
- Departure and wandering passed 206 sampled body checks across Jumping → Leaving → Idle/Wandering. Swept checks rejected obstructed candidates without moving through them.
- Both swords were checked on the saved THT Apply companion: visible crossguard outside the pelvis, two/six playing native tracks, and 44/132 animated joints changing pose.
- Live received-gift projection had two pending rows and one claimed row, with no generated Local simulation message. Regression checks cover absent notes, Unicode notes, failed/duplicate claims, history projection and reset behavior.
