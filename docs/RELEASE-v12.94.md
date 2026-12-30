# Catalog 12.94 — companion swords and native preview capture

- Each companion profile now saves a separate Dark Blade V3 / Triple Dark Blade choice. Friend 1 keeps its existing default loadout; friend 2 can receive the selected sword.
- Sheathed swords restore the native Hidden geometry and native Unequip animations. Anchored mesh parts now follow their Motor6D animation transforms. Equipment replacement retains one active equipment folder.
- Triple Dark Blade uses the bundled native three-group model. A streamed native weapon dummy is preferred; the fallback placement was adjusted against the supplied hip/back reference. That fallback is a reference placement, not a captured native dummy pose.
- Native fruit preview Models without ItemId are now identified by the exact ItemConfig Index.DebugLabel, and only under the native __ReplicatedSpinnerInstances PlayerGui folder. Explicit conflicting ItemId values and Catalog-owned copies are rejected. Captured copies retain the exact physical ID after the native preview closes.
- Roll preparation prefers the captured/archive model before temporary equipment sources.
- The 12.93 Shop gift history and Give verification handler fixes are retained.

## Remaining model availability

Only Daydream Portal is currently archived from the winter rewards. The current client/empty Studio place did not contain the physical models for Bluesteel Rocket, Requiem Eagle, Moonstone Ice, Sundown Dark, Snow Leopard Tiger, Ravenous Venom, or Frostbound Dragon (North). This update fixes capture when those genuine previews stream in; it does not manufacture the absent models or make all eight 3D reveals available immediately. Use an actual native preview or a provided model archive to supply them.

## Local use

Run catalog-12.94.lua directly, or copy it to the executor Workspace as blox-catalog-client-12.94.lua and run load-12.94.lua. This release was installed locally. No GitHub publication was performed.
