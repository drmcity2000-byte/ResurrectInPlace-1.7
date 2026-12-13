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
    HealthModifierFunction g_originalHealthModifier = nullptr;
    KillImplFunction g_originalKillImpl = nullptr;

    void HealthModifierThunk(
        RE::ActorValueOwner* owner,
        RE::ACTOR_VALUE_MODIFIER modifier,
        RE::ActorValue actorValue,
        float delta)
    {
        if (!g_originalHealthModifier) {
            return;
        }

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
                RIP::BeginDownedFromHealthBoundary();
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
        if (!g_originalKillImpl) {
            return;
        }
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

        // CommonLib's PlayerCharacter vtable group 5 is the ActorValueOwner
        // subobject. Slot 0x06 is the modifier-based Health write.
        REL::Relocation<std::uintptr_t> actorValueOwnerVtable{ RE::VTABLE_PlayerCharacter[5] };
        REL::Relocation<std::uintptr_t> playerVtable{ RE::VTABLE_PlayerCharacter[0] };

        const auto avSlotAddress = actorValueOwnerVtable.address() + sizeof(std::uintptr_t) * 0x06;
        const auto killSlotAddress = playerVtable.address() + sizeof(std::uintptr_t) * 0x10E;
        const auto originalAV = *reinterpret_cast<const std::uintptr_t*>(avSlotAddress);
        const auto originalKill = *reinterpret_cast<const std::uintptr_t*>(killSlotAddress);

        if (originalAV == 0 || originalKill == 0) {
            SKSE::log::critical(
                "RIP 1.7 hooks refused: invalid original vtable entry (ActorValueOwner=0x{:X}, KillImpl=0x{:X}).",
                originalAV,
                originalKill);
            return false;
        }

        g_originalHealthModifier = reinterpret_cast<HealthModifierFunction>(originalAV);
        g_originalKillImpl = reinterpret_cast<KillImplFunction>(originalKill);

        const auto replacedAV = actorValueOwnerVtable.write_vfunc(0x06, HealthModifierThunk);
        if (replacedAV != originalAV) {
            SKSE::log::critical("RIP 1.7 Health modifier vtable entry changed during installation; hook refused.");
            g_originalHealthModifier = nullptr;
            g_originalKillImpl = nullptr;
            return false;
        }

        const auto replacedKill = playerVtable.write_vfunc(0x10E, KillImplThunk);
        if (replacedKill != originalKill) {
            // Roll back the first hook rather than leave a partially installed bridge.
            actorValueOwnerVtable.write_vfunc(0x06, originalAV);
            g_originalHealthModifier = nullptr;
            g_originalKillImpl = nullptr;
            SKSE::log::critical("RIP 1.7 KillImpl vtable entry changed during installation; Health hook rolled back.");
            return false;
        }

        g_installed.store(true, std::memory_order_release);
        RIP::SetHooksReady(true);
        SKSE::log::info(
            "RIP 1.7 hooks installed for Skyrim SE 1.5.97: Player ActorValueOwner vfunc 0x06 and Player KillImpl vfunc 0x10E.");
        return true;
    }

    bool IsInstalled() noexcept
    {
        return g_installed.load(std::memory_order_acquire);
    }
}
