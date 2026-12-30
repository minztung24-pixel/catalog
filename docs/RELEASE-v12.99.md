# Catalog 12.99 — restore Shop gift history and correct send direction

- Completed local Shop gift purchases appear in History again. Previously 12.97 removed their projection while displaying claimed Give records there instead.
- Outgoing rows say `You sent <item> to @recipient` and use the recipient's avatar. Native dates, item tiles, row layout and real native history entries are preserved. Incoming rows keep their original sender details.
- Local Give entries remain pending in Gifts until claimed. A successful claim removes that pending entry without creating a Shop-send history row. Saved claimed records remain available internally for duplicate-claim protection and progress.
- Generated rows deduplicate on refresh. Reset continues to clear the script's gift data and local visibility filters. Outgoing history UIDs cannot be claimed or forwarded to the native claim request.
- The loader uses a separate 12.99 cache; existing companion, sword and Trade movement fixes remain in this release.

## Validation

Nine Python build checks and five focused Luau suites passed. Live tests verify previously saved Shop transactions reappear with the correct recipient and item, incoming data stays separate, and the native History UI shows outgoing captions and recipient avatars. A temporary local claim tests the actual network adapter without awarding items or making a server purchase.
