# Catalog 12.92 — Gifts reset and incoming form isolation

The Give sender form keeps its verified account when it rerenders or changes quantity. Text-change events from destroyed inputs are ignored, and stale asynchronous lookups cannot overwrite a newly entered sender. Verification shows its pending state immediately.

Entering Give cancels unfinished local purchase dialogs, closes the outgoing Gift window using its Cancel action when available, and closes Shop/Gacha menus. Incoming actions repeat that preparation so an already-open purchase choice cannot take over the incoming flow. A paid spin confirmation must be completed before switching. Delayed outgoing notifications are discarded when switching into Give. Outgoing balance updates cannot rerender the incoming form or replace its status message.

The script button **Xóa Gifts / History** clears both local incoming lists and the outgoing script log. Native entries already displayed are hidden by UID on this client; native server records remain unchanged. These display exclusions survive session reloads, and newly arriving gifts remain visible. Reset is blocked during an award and reports a connection error instead of claiming success when the native adapter is unavailable. No reset control or label is inserted into the native game windows.

Successful local claims leave Gifts immediately and appear once in Claimed Gifts. Duplicate claims remain blocked. These features are local previews and perform no real purchase, gift delivery, or server claim for local UIDs.

Validation: nine Python build/package tests; seven Luau data, sender-form, session, gift-history, native lifecycle, outgoing-cancellation and native-shop regression suites; five live callback checks covering navigation/choice cleanup, verified avatar/quantity, status isolation, one-time claim/removal and reset of both displayed lists. Live UI was checked on version 12.92. Local test state does not issue native purchase or server claim requests.
