# Native damage interception research — RIP 1.7 / Skyrim SE 1.5.97

## Approved build candidate

The current native build contains one candidate hook: the PlayerCharacter's ActorValueOwner modifier-based Health write (CommonLib vtable group 5, slot 0x06). It is installed only after validating the exact Skyrim SE 1.5.97.0 runtime and a non-null original vtable entry.

The hook examines negative Health writes tagged with `ACTOR_VALUE_MODIFIER::kDamage`, clamps the player's Health delta to a positive boundary, then calls the original function with the adjusted delta. When the boundary is reached, the native state coordinator enters the downed flow.

This is a **pre-mutation candidate for calls that pass through that exact virtual method**. The build code does not claim that every fall, poison/DOT, trap, direct script setter, console command, killmove or third-party plugin path uses it. No universal no-zero-Health guarantee is made before call-path tracing and in-game tests.

## Deliberately not installed

A proposed `KillImpl` vtable hook has been removed from the current build. Although public projects use kill-path interception, the exact 1.5.97 ABI and call ordering for this proposed implementation were not independently proved. A guessed signature is not safe to install. Refusing this speculative hook is preferable to a crash or corrupt vtable.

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

## Current state

- CommonLib ActorValueOwner API and modifier-based write identified.
- Original ESP/1.5 records preserved and rebuilt for 1.7.
- Papyrus and ESP build pipelines exist.
- Native bridge source is in the Windows compile pipeline; no DLL has yet been confirmed.
- No Skyrim runtime test has been completed.
