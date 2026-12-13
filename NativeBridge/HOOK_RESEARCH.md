# Native damage interception research — RIP 1.7 / Skyrim SE 1.5.97

## Decision

**No release-grade lethal-prevention hook is approved yet. Do not build or ship a DLL based only on `Actor::HandleHealthDamage` or `Actor::KillImpl`.**

The user's requirement is stricter than ordinary "cheat death": the player's Health must not be allowed to reach zero, even briefly, before the death path is prevented. A hook that restores Health after the engine has already applied a lethal hit does not satisfy this requirement.

## Current best candidate: modifier-based ActorValue write

The CommonLibSSE-NG `RE::ActorValueOwner` header exposes a virtual modifier-based write method at slot 0x06 with parameters equivalent to:

```cpp
RestoreActorValue(ACTOR_VALUE_MODIFIER modifier, ActorValue value, float amount)
```

The exact method naming differs between CommonLib versions: older header/source revisions call the same modifier-based operation `ModActorValue`; newer headers expose it as `RestoreActorValue`. The important contract is the three arguments: modifier, ActorValue and signed amount.

A source implementation of the Papyrus/native helper `DamageActorValue` in a CommonLib-based project converts the requested amount to a negative delta and routes it through the modifier path with `ACTOR_VALUE_MODIFIER::kDamage`. The enum assigns `kDamage = 2`. This makes the player ActorValueOwner modifier-write path a **strong candidate** for pre-mutation interception: on the exact player subobject, Health + kDamage could potentially be clamped before the original write.

However, this is not yet a proven complete damage hook:
- The source-level helper does not prove that every engine combat, magic, poison/DOT, trap, fall or scripted damage path uses that helper.
- A virtual interface declaration does not prove when a given call happens in the 1.5.97 executable.
- Some scripts and plugins can set or force ActorValues through other entry points; direct kill/killmove paths can bypass ordinary Health damage.
- Modifier signs, clamp semantics, callback/observer order, and concurrent hit behavior must be confirmed from the exact 1.5.97 code path.

**Next preferred investigation:** trace all Health writes in Skyrim SE 1.5.97 and determine whether the slot-0x06 modifier write is reached before every supported Health subtraction. If it is only a subset, only that subset may be described as protected unless separate paths are validated.

## Other verified API surface

The CommonLibSSE-NG `RE::Actor` header declares:

```cpp
SKYRIM_REL_VR_VIRTUAL void HandleHealthDamage(Actor* attacker, float damage); // vfunc 0x104
```

This confirms that the method exists and exposes its SE/AE vtable slot in that header. It does **not** establish that the call happens before Health is changed.

The CommonLibSSE-NG `ActorValueOwner` interface also exposes `ModActorValue(ActorValue, float)`, `RestoreActorValue(ACTOR_VALUE_MODIFIER, ActorValue, float)` and `SetActorValue(ActorValue, float)`. These must not be conflated: the modifier-based 3-argument write is distinct from the 2-argument current-value modification and base-value setters.

## Source-level cross-checks

Public projects were inspected as references, not copied:

- [CommonLibSSE-NG](https://github.com/CharmedBaryon/CommonLibSSE-NG) exposes the ActorValueOwner and Actor APIs used to identify the candidate entry points.
- [alandtse/actor-value-generator](https://github.com/alandtse/actor-value-generator) includes hooks around actor-value setter/modifier functions and distinguishes the modifier-based path from base-value changes. Its hook notes are research clues, not a proof of complete incoming-damage coverage.
- [smacked2k/LE_DamageEvents](https://github.com/smacked2k/LE_DamageEvents) hooks `HandleHealthDamage`. Its player thunk performs selected compensations before chaining, then calls the original handler. This demonstrates that the vfunc is hookable and that pre-chain compensation can work for specific mechanics; it does not prove complete coverage or a universal no-zero-Health guarantee.
- [IVseIce/death-deferred](https://github.com/IVseIce/death-deferred) states in its source comments that `HandleHealthDamage` is post-application and that refunding a one-shot hit cannot rescue the player once Health has already been depleted. It separately hooks `KillImpl` for a cheat-death path. That is not acceptable for RIP's stricter no-zero requirement either, because the Health mutation has already happened before the kill decision is refused.

These projects are research evidence, not a substitute for tracing the exact Skyrim SE 1.5.97 executable and testing every target path. Their implementation must not be copied wholesale into RIP.

## Required reverse-engineering gate

Before a damage hook is approved:

1. Pin the exact Skyrim SE 1.5.97 executable and matching Address Library data. Do not reuse AE/VR offsets without independent validation.
2. Trace the full call path for negative Health changes from melee, ranged, magic, poison/DOT, traps, fall/environmental damage, scripted damage and killmove paths.
3. Identify an interception point that runs **before** the Health value is mutated, with a trustworthy actor-value, modifier and signed-delta contract.
4. Prove the hook receives the PlayerCharacter's ActorValueOwner subobject only; do not alter NPC damage or killmove logic.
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

- CommonLib API surface and public source-level implementations inspected.
- Modifier-based ActorValue write identified as the strongest next hook candidate.
- Its complete coverage and pre-mutation timing are **not yet proved for Skyrim SE 1.5.97**.
- **No native bridge code approved or built.**
- **No DLL, ESP, PEX or Vortex release produced.**

The next engineering task is a narrow 1.5.97 executable call-graph investigation, with special focus on the modifier-based ActorValue write, not writing a speculative hook.
