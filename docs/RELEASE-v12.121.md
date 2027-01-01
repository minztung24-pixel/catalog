# Catalog 12.121 — initial Farm Mastery

- Avatar → AVATAR adds real combat tool selection, explicit verification, farm ON/OFF and per-skill M1/Z/X/C/V/F switches. Preview tools are excluded; native mastery thresholds lock unavailable skills. Farm defaults OFF, V/F default OFF.
- Target living NPCs under Enemies, preferring loaded IsBoss models, retaining the current target until it dies or disappears. No-damage targets are temporarily skipped. Search active spawn points when no NPC is visible.
- Use native VirtualInput and real owned equipment for attacks; native server validation controls damage and mastery. Schedule inputs with native cooldown/energy metadata.
- Move with reversible mover constraints, obstacle avoidance and indoor pathfinding recovery. Stop/close releases held input and restores character controls, camera mode and equipment. Death/lost equipment requires verification again.

Validation: 9 Python build tests; 26 Luau policy checks; live picker/mastery-lock/toggle checks; native mover cleanup and equipment restoration. Real M1 and Z reduced NPC health in bounded live tests, with farm OFF afterward.

Known limitations reported after the first draft: boss preference covers NPCs currently visible to the client; an unseen boss can be missed while a mob is retained. Current camera targeting and fixed fruit hover heights need improvement for short-range M1. Hovering does not prevent ranged/area damage. This release preserves the current baseline at the user's request before those follow-up fixes.
