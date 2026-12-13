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

    std::atomic_bool g_installed{ false };
    HealthModifierFunction g_originalHealthModifier = nullptr;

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
        // No KillImpl hook is installed until its 1.5.97 ABI is independently
        // verified; restoring Health after an already-lethal write is too late.
        REL::Relocation<std::uintptr_t> actorValueOwnerVtable{ RE::VTABLE_PlayerCharacter[5] };
        const auto slotAddress = actorValueOwnerVtable.address() + sizeof(std::uintptr_t) * 0x06;
        const auto originalAddress = *reinterpret_cast<const std::uintptr_t*>(slotAddress);

        if (originalAddress == 0) {
            SKSE::log::critical("RIP 1.7 Health modifier hook refused: original PlayerCharacter vtable entry is null.");
            return false;
        }

        const auto original = reinterpret_cast<HealthModifierFunction>(originalAddress);
        const auto replaced = actorValueOwnerVtable.write_vfunc(0x06, HealthModifierThunk);
        if (replaced != originalAddress) {
            // If another plugin changed the entry concurrently, restore the
            // exact value observed before our write and fail closed.
            actorValueOwnerVtable.write_vfunc(0x06, original);
            SKSE::log::critical(
                "RIP 1.7 Health modifier hook refused: vtable changed during installation (before=0x{:X}, observed=0x{:X}).",
                originalAddress,
                replaced);
            return false;
        }

        g_originalHealthModifier = original;
        g_installed.store(true, std::memory_order_release);
        RIP::SetHooksReady(true);
        SKSE::log::info(
            "RIP 1.7 pre-mutation candidate installed: PlayerCharacter ActorValueOwner vfunc 0x06. Other damage paths remain unverified.");
        return true;
    }

    bool IsInstalled() noexcept
    {
        return g_installed.load(std::memory_order_acquire);
    }
}
