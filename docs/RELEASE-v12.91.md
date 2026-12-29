# Catalog 12.91 — Give, incoming gift history and independent companions

**Give** creates a local incoming Chromatic Gacha Box preview for x1, x3 or x10. Resolve the sender's username first: the canonical name and avatar thumbnail use the same verified UserId. The preview does not send a real gift or perform a purchase.

The native **Gifts** list contains pending incoming gifts. Claiming a local gift opens the existing native spinner and awards its local results/milestones. A successful claim removes that row immediately from Gifts and adds exactly one row to **Claimed Gifts**, retaining sender, product and timestamp. Repeated claims are rejected. Preparation failures keep the gift pending; errors after award cannot make it claimable again. Pending and claimed entries survive reloads.

Outgoing gift previews have a separate log in Give. They are not inserted into Claimed Gifts. There is no injected Reset History button in the native game window. Reset is in the script's Give menu and clears only script history, preserving pending gifts and all native gift data. Local UID handling never falls through to the real gift claim remote.

**Avatar → Bản sao → Apply bạn 1 / bạn 2** spawns each companion independently beside the player; placing the main decoy first is no longer required. Companions remain stationary. Each has editable Pirates/Marines faction, Bounty/Honor, crew/rank, display name and custom/native title. Profile/title selections are stored separately. Friend 1 uses Cyborg, Skull Guitar, Dark Blade V3 and Hunter Cape (Red). The cape copies the locally available native worn model; it must have streamed once on the client.

Trade Clone Spawn can also create a standing clone away from a trade table. The existing seated-table approach remains available. Context-button detection checks actual ancestor visibility, and missing controls can copy the current HUD button structure after the old MobileUIController template was removed.

Validation: nine Python build/package tests; twelve live Luau regression suites; native x1/x3/x10 gift/spinner/history integration; immediate pending-row removal, one history row per claim, duplicate rejection and reset isolation; independent companion spawning, profiles/titles, fixed equipment and stationary position; standing trade-clone lifecycle and current HUD template fallback. Full Guitar skill work remains deferred at the user's request.
