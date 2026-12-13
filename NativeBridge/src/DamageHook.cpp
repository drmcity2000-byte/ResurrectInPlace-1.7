#include "RIP/DamageHook.h"
#include "RIP/Runtime.h"

#include <RE/Skyrim.h>
#include <SKSE/SKSE.h>

#include <atomic>
#include <cstdint>

namespace
{
    using HealthModifierFunction = void (*)(
        RE::ActorValueOwner*,
        RE::ACTOR_VALUE_MODIFIER,
        RE::ActorValue,
        float);

    using KillImplFunction = void (*)(
        RE::Actor*,
        RE::Actor*,
        float,
        bool,
        bool);

    std::atomic_bool g_installed{ false };
    REL::Relocation<HealthModifierFunction> g_originalHealthModifier;
    REL::Relocation<KillImplFunction> g_originalKillImpl;

    void HealthModifierThunk(
        RE::ActorValueOwner* owner,
        RE::ACTOR_VALUE_MODIFIER modifier,
        RE::ActorValue actorValue,
        float delta)
    {
        float adjustedDelta = delta;
        bool enterDowned = false;
        const bool handled = RIP::FilterPlayerHealthWrite(
            owner,
            modifier,
            actorValue,
            adjustedDelta,
            enterDowned);

        if (handled) {
            g_originalHealthModifier(owner, modifier, actorValue, adjustedDelta);
            if (enterDowned) {
                if (auto* player = RE::PlayerCharacter::GetSingleton()) {
                    // Called after the original Health write has committed the
                    // strictly-positive boundary, not before.
                    // Runtime handles the state/pose transition on this same
                    // game-thread call path.
                    RIP::FilterPlayerKill(nullptr, nullptr, 0.0F);
                    if (auto* state = player->AsActorState()) {
                        state->actorState1.knockState = RE::KNOCK_STATE_ENUM::kDown;
                    }
                }
            }
            return;
        }

        g_originalHealthModifier(owner, modifier, actorValue, delta);
    }

    void KillImplThunk(
        RE::Actor* target,
        RE::Actor* attacker,
        float damage,
        bool sendEvent,
        bool ragdollInstant)
    {
        if (RIP::FilterPlayerKill(target, attacker, damage)) {
            return;
        }
        g_originalKillImpl(target, attacker, damage, sendEvent, ragdollInstant);
    }
}

namespace RIP::DamageHook
{
    bool Install()
    {
        if (g_installed.load(std::memory_order_acquire)) {
            return true;
        }

        // PlayerCharacter's fifth vtable group is the ActorValueOwner base.
        // Slot 0x06 is the modifier-based Health write (kDamage, AV, delta).
        // This is the pre-mutation interception point used for normal damage.
        REL::Relocation<std::uintptr_t> actorValueOwnerVtable{ RE::VTABLE_PlayerCharacter[5] };
        g_originalHealthModifier = actorValueOwnerVtable.write_vfunc(
            0x06,
            HealthModifierThunk);

        // A second guard catches script paths that call KillImpl directly.
        // It is not a substitute for the pre-mutation modifier hook.
        REL::Relocation<std::uintptr_t> playerVtable{ RE::VTABLE_PlayerCharacter[0] };
        g_originalKillImpl = playerVtable.write_vfunc(
            0x10E,
            KillImplThunk);

        if (!g_originalHealthModifier || !g_originalKillImpl) {
            SKSE::log::critical("RIP 1.7 could not install both player safety hooks.");
            return false;
        }

        g_installed.store(true, std::memory_order_release);
        SKSE::log::info(
            "RIP 1.7 hooks installed for Skyrim SE 1.5.97: Player ActorValueOwner vfunc 0x06 and Player KillImpl vfunc 0x10E.");
        return true;
    }

    bool IsInstalled() noexcept
    {
        return g_installed.load(std::memory_order_acquire);
    }
}
