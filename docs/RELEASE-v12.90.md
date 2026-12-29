# Catalog 12.90 — Titles for clones

Avatar → Bản sao → **Titles trong game · 216** opens the searchable title picker.
Choose Bản sao, Bạn 1 or Bạn 2, then select a title. Each target saves its own selection.
**Bỏ title** clears only that target. Recreating a clone reapplies its selected title.

The snapshot contains exactly 216 unique, case-sensitive IDs from the live game's TitlesMenu,
including 22 STAR entries. Names, order, base colors and available atlas icons come from the game.
The picker separates source (player, Admin/staff, Creator) from availability (obtainable,
conditional, individually awarded, event, discontinued). Filters overlap deliberately: a reward
for defeating staff or a Creator can also be obtainable by players. It is not an Admin-only title.
YouTuber is individually awarded; names such as Realm Creator are ordinary player titles.

Three dynamic STAR names remain hidden by the client. They retain their native IDs and display
their verified account names: Kaidozyuh, Sai_JinWoo and WNiroBlox_Official. Public STAR display names
can change. Classification was cross-checked against the [Titles reference](https://blox-fruits.fandom.com/wiki/Titles);
its broader/custom lists are not substituted for the 216 entries observed in this game session.
Admin-only custom identity labels are separate from this native unlockable-title snapshot.

Rendering reuses the game's TitleBBG template, restores the title's base color, and normalizes its
inherited extent offset so clone titles stay above the head. Badge/name styling stays separate.
This feature changes local clones, not the actual player's server title or ownership.

Validation: nine Python build/package tests; live Luau checks for all IDs, literal search, classification,
independent selections, invalid saved IDs, clearing, clone replacement and cleanup; direct Madium UI
checks for Admin/Creator filters, searching Uzoth and selecting a title. A temporary avatar copy verified
the main lifecycle callback and visible red YouTuber title. Inventory, balance and spin milestones survived reloads.
