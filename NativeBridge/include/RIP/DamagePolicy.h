#pragma once

#include <algorithm>
#include <cstdint>

namespace RIP::detail
{
    struct HealthWriteDecision
    {
        bool handled{ false };
        bool enterDowned{ false };
        float adjustedDelta{ 0.0F };
    };

    [[nodiscard]] inline bool ShouldPauseForExternalOwner(
        bool respectExternalScenes,
        bool pauseRecoveryForExternalScenes,
        bool sceneActive,
        bool registeredExternalScene) noexcept
    {
        return respectExternalScenes && pauseRecoveryForExternalScenes &&
               (sceneActive || registeredExternalScene);
    }

    [[nodiscard]] inline bool ShouldStartDownedPose(
        bool enableRagdoll,
        bool externalOwnerPresent,
        bool vanillaKillmoveActive) noexcept
    {
        return enableRagdoll && !externalOwnerPresent && !vanillaKillmoveActive;
    }

    // Pure policy decision. Callers must validate all floating-point inputs
    // before invoking this helper. The caller remains responsible for ensuring
    // the receiver is the exact PlayerCharacter ActorValueOwner.
    [[nodiscard]] inline HealthWriteDecision EvaluateHealthWrite(
        float health,
        float maximumHealth,
        float delta,
        std::int32_t ragdollMode,
        float thresholdPercent,
        bool preventLethalDamage,
        bool alreadyDowned,
        bool externalOwnerPresent,
        bool ripOwnsDownedState) noexcept
    {
        HealthWriteDecision result{ false, false, delta };

        if (delta >= 0.0F) {
            return result;
        }

        if (externalOwnerPresent) {
            if (!ripOwnsDownedState) {
                return result;
            }

            // Do not steal a third-party scene's recovery flow. When RIP
            // already owns a downed state, only preserve the non-lethal floor.
            result.handled = true;
            constexpr float nonLethalFloor = 1.0F;
            if (health + delta <= nonLethalFloor) {
                result.adjustedDelta = health > nonLethalFloor
                    ? nonLethalFloor - health
                    : 0.0F;
            }
            return result;
        }

        if (alreadyDowned) {
            result.handled = true;
            result.adjustedDelta = 0.0F;
            return result;
        }

        float floor = 1.0F;
        if (ragdollMode == 1) {
            const float safePercent = std::clamp(thresholdPercent, 10.0F, 90.0F);
            floor = std::max(1.0F, maximumHealth * (safePercent / 100.0F));
        }

        if (health + delta > floor || !preventLethalDamage) {
            return result;
        }

        result.handled = true;
        result.enterDowned = true;
        result.adjustedDelta = health > floor ? floor - health : 0.0F;
        return result;
    }
}
