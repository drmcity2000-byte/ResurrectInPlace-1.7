# Native damage interception research — RIP 1.7 / Skyrim SE 1.5.97

## Decision

**No release-grade lethal-prevention hook is approved yet. Do not build or ship a DLL based only on `Actor::HandleHealthDamage` or `Actor::KillImpl`.**

The user's requirement is stricter than ordinary "cheat death": the player's Health must not be allowed to reach zero, even briefly, before the death path is prevented. A hook that restores Health after the engine has already applied a lethal hit does not satisfy this requirement.

## Verified API surface

The CommonLibSSE-NG `RE::Actor` header declares:

```cpp
SKYRIM_REL_VR_VIRTUAL void HandleHealthDamage(Actor* a_attacker, float a_damage); // vfunc 0x104
```

This confirms that the method exists and exposes its SE/AE vtable slot in that header. It does **not** establish that the call happens before Health is changed.

The CommonLibSSE-NG `ActorValueOwner` interface also exposes virtual `ModActorValue(ActorValue, float)`, `RestoreActorValue(...)` and `SetActorValue(...)`. They are candidates for further call-graph inspection only. Their presence does not prove that every hostile or environmental damage path passes through one shared pre-mutation entry point, or that a hook can safely rewrite the delta without breaking other engine systems.

## Source-level cross-checks

Two public projects were inspected as references, not copied:

- [smacked2k/LE_DamageEvents](https://github.com/smacked2k/LE_DamageEvents) hooks `HandleHealthDamage`. Its player thunk performs selected compensations before chaining, then calls the original handler. This demonstrates that the vfunc is hookable and that pre-chain compensation can work for specific mechanics; it does not prove complete coverage or a universal no-zero-Health guarantee.
- [IVseIce/death-deferred](https://github.com/IVseIce/death-deferred) states in its source comments that `HandleHealthDamage` is post-application and that refunding a one-shot hit cannot rescue the player once Health has already been depleted. It separately hooks `KillImpl` for a cheat-death path. That is not acceptable for RIP's stricter no-zero requirement either, because the Health mutation has already happened before the kill decision is refused.

These projects are research evidence, not a substitute for tracing the exact Skyrim SE 1.5.97 executable and testing every target path. Their implementation must not be copied wholesale into RIP.

## Required reverse-engineering gate

Before a damage hook is approved:

1. Pin the exact Skyrim SE 1.5.97 executable and matching Address Library data. Do not reuse AE/VR offsets without independent validation.
2. Trace the full call path for negative Health changes from melee, ranged, magic, poison/DOT, traps, fall/environmental damage, scripted damage and killmove paths.
3. Identify an interception point that runs **before** the Health value is mutated, with a trustworthy actor-value and damage-delta contract.
4. Prove the hook receives the PlayerCharacter only; do not alter NPC damage or killmove logic.
5. Demonstrate that a lethal hit is transformed into a strictly positive Health result without a zero/negative intermediate value, while non-lethal damage remains vanilla.
6. Test repeated hits, one-shot hits, damage modifiers/resistances, concurrent effects, save/load, hook conflicts and external scene ownership.
7. For any path that bypasses the proven hook, either implement and validate a separate pre-mutation path or explicitly declare that path unsupported. Do not claim universal protection.
8. If the runtime signature, call order, or hook ownership is unknown, fail safely by not enabling the protection. Never leave a partial patch installed.

## Explicitly rejected approaches

- Papyrus `OnDying`: arrives too late to guarantee the Health invariant.
- `HandleHealthDamage` as a post-application refund: cannot rescue every one-shot lethal hit.
- `KillImpl` interception alone: the Health value may already be depleted.
- `StartDeferredKill()`: does not establish that Health remains strictly above zero.
- Global Essential/Protected/Immortal flags or global console toggles: violate the project requirements and can interfere with other mods.

## Current state

- Header/API surface inspected.
- Public damage-event and cheat-death implementations inspected as references.
- **No pre-mutation hook proved.**
- **No native bridge code approved or built.**
- **No DLL, ESP, PEX or Vortex release produced.**

The next engineering task is a narrow 1.5.97 executable call-graph investigation, not writing a speculative hook.
