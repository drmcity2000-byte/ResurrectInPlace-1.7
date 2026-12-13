# RIP 1.7 build status

## Completed in repository
- Repository workspace initialized.
- Persistent settings/profile source added.
- Player-only Papyrus recovery state-coordinator source added.
- SkyUI MCM source added with profile, health, ragdoll/recovery, killmove, compatibility, legacy and debug pages.
- Static guardrail tests added.
- GitHub Actions source-validation workflow added.
- Static source-validation CI run completed successfully after fixing comment parsing.

## Not yet built / not yet verified
- Papyrus PEX compilation against Skyrim SE 1.5.97 + SKSE + SkyUI import sets.
- New ESP with settings quest, PlayerRef alias and all script properties linked.
- xEdit/Creation Kit record validation and an upgrade-save migration test.
- Native SKSE bridge with a proven pre-Health-mutation hook. The current public research on HandleHealthDamage/KillImpl does not satisfy the strict no-zero-Health requirement.
- Vortex-ready archive and Skyrim runtime testing.

**No 1.7 ESP, PEX, DLL or Vortex-ready ZIP exists yet.**

## Safety gate
Do not select `Actor::HandleHealthDamage` as the lethal-prevention hook simply because it exists in CommonLib. Public implementation research indicates that post-application damage compensation cannot rescue all one-shot lethal hits. `KillImpl` is also too late for the user's no-zero-Health invariant. See [NativeBridge/HOOK_RESEARCH.md](NativeBridge/HOOK_RESEARCH.md).

A release hook must be traced in the exact Skyrim SE 1.5.97 executable and shown to run before Health mutation for each damage path it claims to protect. Unknown paths must not be advertised as protected. No placeholder DLL may be shipped.
