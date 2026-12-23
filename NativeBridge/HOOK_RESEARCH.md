# Native damage interception research — RIP 1.7 / Skyrim SE 1.5.97

## Approved build candidate

The current native build contains one candidate hook: the PlayerCharacter's ActorValueOwner modifier-based Health write (CommonLib vtable group 5, slot 0x06). It is installed only after validating the exact Skyrim SE 1.5.97.0 runtime and a non-null original vtable entry.

The hook examines negative Health writes tagged with `ACTOR_VALUE_MODIFIER::kDamage`, clamps the player's Health delta to a positive boundary, then calls the original function with the adjusted delta. When the boundary is reached, the native state coordinator enters the downed flow.

This is a **pre-mutation candidate for calls that pass through that exact virtual method**. The build code does not claim that every fall, poison/DOT, trap, direct script setter, console command, killmove or third-party plugin path uses it. No universal no-zero-Health guarantee is made before call-path tracing and in-game tests.

## Verified baseline native build

GitHub Actions Vortex run `50013554895` successfully completed the native MSVC x64 build, staged the DLL and checked its PE header. The corresponding previously packaged DLL was 373,760 bytes and identified as PE32+ x86-64. This is a compile/package verification, not proof that Skyrim loads or executes the plugin correctly.

A hardened rebuild containing the 23 December changes is in progress in run `51298052823`. Papyrus and ESP jobs have passed; the native CommonLib/MSVC job is not yet confirmed complete.

## 2026-12-23 native hardening

- Hook-ready and player-validated flags use atomics.
- State and recovery APIs return unavailable / false until both the player receiver and hook are ready.
- The original Health function pointer is stored before the vtable thunk is installed, closing the null-original window.
- The displaced vfunc is used as the chain target if another hook changed the slot during our install.
- Recovery rechecks explicit external-scene depth while holding the state lock.
- Runtime configuration rejects non-finite numeric values.

Static source checks for these contracts passed in Actions run `51298058876`.

## Deliberately not installed

A proposed `KillImpl` vtable hook has been removed from the current build. The exact 1.5.97 ABI and call ordering for this proposed implementation have not been independently proved. A guessed signature is not safe to install.

Papyrus `OnDying` and post-application `HandleHealthDamage` refunds are not substitutes: they cannot guarantee that Health remained above zero for every lethal one-shot hit.

## Runtime and coverage gates

Before treating this candidate as release-safe:

1. Pin Skyrim SE executable 1.5.97.0 and matching Address Library.
2. Trace the full call path for melee, ranged, magic, poison/DOT, traps, fall/environmental, scripted damage and killmove paths.
3. Prove that every path advertised as protected reaches the modifier slot before Health mutation.
4. Verify the adjusted Health value remains strictly positive after the original function applies modifiers/clamps.
5. Test repeated hits, one-shot hits, resistances, concurrent effects, save/load, hook conflicts and external-scene ownership.
6. Treat any bypass path as unsupported until a separate pre-mutation interceptor has a proven ABI and test coverage.

Unknown or unverified runtime state must leave the feature disabled. No global Essential/Protected/Immortal flags or console toggles are used.

## State and recovery limits

- Receiver validation is based on the exact `PlayerCharacter` singleton and ActorValueOwner identity; there is no player-sex filter.
- Modern Default is configured for threshold mode at 50%, five-second automatic recovery and 100% Health restoration.
- The current downed state uses actor knock-state and `PotentiallyFixRagdollState`; it is not a demonstrated physical ragdoll physics transition.
- No non-lethal enemy killmove-like animation flow is implemented.
- External scene support currently consists of RIP's manual `BeginExternalScene` / `EndExternalScene` API plus scene-state checks. No third-party adapter is claimed.
- The MCM keeps controls without a verified native path disabled.

## Validation still required

No Skyrim SE 1.5.97 in-game run, Vortex installation, damage-path coverage, camera-state test, physics ragdoll test, save/load test, repeated NPC killmove test or third-party conflict test has been completed. The current package remains a **development/test build**, not a release-ready mod.
