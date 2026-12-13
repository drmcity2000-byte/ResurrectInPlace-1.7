# RIP 1.7 build status

## Completed in repository
- Repository workspace initialized.
- Persistent settings/profile source added.
- Player-only Papyrus recovery state-coordinator source added.
- SkyUI MCM source added with profile, health, ragdoll/recovery, killmove, compatibility, legacy and debug pages.
- Static guardrail tests added.

## Still blocked / not yet built
- Papyrus PEX compilation against the Skyrim SE 1.5.97 + SKSE + SkyUI import sets.
- New ESP with settings quest, PlayerRef alias and all script properties linked.
- xEdit/CK record validation and an upgrade-save migration test.
- Native SKSE bridge. The 1.5.97 lethal damage call order has not yet been proven; do not ship a placeholder DLL.
- Vortex archive and Skyrim runtime testing.

**No 1.7 ESP, PEX, DLL or Vortex-ready ZIP is claimed at this stage.**

## Safety gate
Do not select `Actor::HandleHealthDamage` as the lethal-prevention hook simply because it exists in CommonLib. Trace the actual 1.5.97 call path first. Any failed/unknown hook state must disable RIP protection rather than leaving the player in a partially patched state.
