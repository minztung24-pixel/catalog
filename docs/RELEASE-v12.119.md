# Catalog 12.119

- Keep the native Gifts window open while revealing a claimed box. Claiming from Give also opens Gifts. Its layer stays in front of Spinner during the local gift session and restores its original display order when the reward session closes.
- Allow claiming the next local box while its previous reward presentation is still open. Append winners through the native Spinner session instead of closing it or discarding earlier results. Preserve preview models, the renderer and one close handler across the combined session; summarize all committed rewards once on close.
- Each gift moves once from pending gifts to claimed history after a successful local award. Duplicate clicks and concurrent preparation cannot grant a gift twice. A failure before awarding leaves the gift pending. Do not append to or close an unrelated native spin.
- Keep Gifts open when the reward view closes. Existing chat controls, local incoming gifts, history and inventory remain intact.
- All Catalog gifts and awards remain local simulations. No real gift claim, purchase, receipt or server reward request is made for Catalog-generated gift IDs.

Validation: all 9 Python build tests and 6 related Luau suites passed. Native UI testing used temporary fixture state: claimed x1, x3 and x10 into one still-open session; Gifts remained visible in front; pending gifts decreased 3→2→1→0 and history increased 0→1→2→3. All 14 rolls and 2 milestone rewards were retained once (16 total). Closing the reward session restored the gift layer while leaving Gifts open. Temporary fixture state was removed. The user approved the result and explicitly requested publication. Public validation contains test results and aggregate fixture counts only.
