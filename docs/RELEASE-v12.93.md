# Catalog 12.93 — restore Shop gift history and isolate verification input

Restores the original Shop gift history projection from completed outgoing Shop gifts. Give's sender verification and local received-box claims no longer insert rows into that History. Existing claimed Give records remain stored solely for duplicate protection and do not appear there after reload.

Shop confirmation Buy/Gift handlers, Shop interaction handlers and local purchase covers ignore input owned by the Catalog panel or its focused sender textbox. A verification click cannot also select the outgoing Shop gift action beneath the panel. Native controls outside Catalog keep their normal behavior.

The prior sender identity, quantity, one-time claim and script reset fixes remain in place. This update changes local previews only.

Validation: nine Python build/package tests, eight Luau regression suites, and three checks in the running client. The checks confirm original Shop history projection/persistence, exclusion of claimed Give records, blocking of duplicate Shop handlers, ownership of the verification button area, and unchanged Shop history/outgoing gift count after sender verification. Tests use isolated local gift data and issue no real purchase or server claim requests.
