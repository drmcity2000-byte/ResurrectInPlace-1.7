#include "RIP/DamagePolicy.h"

#include <cmath>
#include <iostream>
#include <string_view>

namespace
{
    int failures = 0;

    void Check(std::string_view name, bool condition)
    {
        if (!condition) {
            ++failures;
            std::cerr << "FAIL: " << name << '\n';
        } else {
            std::cout << "PASS: " << name << '\n';
        }
    }

    bool Near(float left, float right)
    {
        return std::fabs(left - right) < 0.0001F;
    }
}

int main()
{
    using RIP::detail::EvaluateHealthWrite;

    {
        const auto result = EvaluateHealthWrite(80.0F, 100.0F, -20.0F, 1, 50.0F, true, false, false, false);
        Check("non-lethal hit above threshold passes unchanged",
              !result.handled && !result.enterDowned && Near(result.adjustedDelta, -20.0F));
    }
    {
        const auto result = EvaluateHealthWrite(60.0F, 100.0F, -30.0F, 1, 50.0F, true, false, false, false);
        Check("threshold crossing clamps to 50 percent and enters downed",
              result.handled && result.enterDowned && Near(result.adjustedDelta, -10.0F));
    }
    {
        const auto result = EvaluateHealthWrite(10.0F, 100.0F, -90.0F, 0, 50.0F, true, false, false, false);
        Check("lethal-only mode clamps lethal hit to one Health",
              result.handled && result.enterDowned && Near(result.adjustedDelta, -9.0F));
    }
    {
        const auto result = EvaluateHealthWrite(1.0F, 100.0F, -30.0F, 0, 50.0F, true, false, false, false);
        Check("already-at-floor lethal hit is zeroed",
              result.handled && result.enterDowned && Near(result.adjustedDelta, 0.0F));
    }
    {
        const auto result = EvaluateHealthWrite(50.0F, 100.0F, -25.0F, 1, 50.0F, true, true, false, true);
        Check("subsequent damage is suppressed while RIP owns downed state",
              result.handled && !result.enterDowned && Near(result.adjustedDelta, 0.0F));
    }
    {
        const auto result = EvaluateHealthWrite(10.0F, 100.0F, -20.0F, 0, 50.0F, true, false, true, false);
        Check("external scene before RIP downed state retains original damage path",
              !result.handled && !result.enterDowned && Near(result.adjustedDelta, -20.0F));
    }
    {
        const auto result = EvaluateHealthWrite(2.0F, 100.0F, -5.0F, 0, 50.0F, true, true, true, true);
        Check("RIP-owned external scene keeps one-Health floor",
              result.handled && !result.enterDowned && Near(result.adjustedDelta, -1.0F));
    }
    {
        const auto result = EvaluateHealthWrite(4.0F, 100.0F, -2.0F, 0, 50.0F, true, true, true, true);
        Check("safe damage during external scene is not rewritten",
              result.handled && !result.enterDowned && Near(result.adjustedDelta, -2.0F));
    }
    {
        const auto result = EvaluateHealthWrite(10.0F, 100.0F, -50.0F, 0, 50.0F, false, false, false, false);
        Check("disabled lethal prevention preserves vanilla damage",
              !result.handled && !result.enterDowned && Near(result.adjustedDelta, -50.0F));
    }
    {
        const auto result = EvaluateHealthWrite(10.0F, 100.0F, 5.0F, 0, 50.0F, true, false, false, false);
        Check("positive Health restoration is never intercepted",
              !result.handled && !result.enterDowned && Near(result.adjustedDelta, 5.0F));
    }

    {
        Check("scene pauses recovery when both compatibility options are enabled",
              RIP::detail::ShouldPauseForExternalOwner(true, true, true, false));
    }
    {
        Check("registered adapter ownership pauses recovery when enabled",
              RIP::detail::ShouldPauseForExternalOwner(true, true, false, true));
    }
    {
        Check("respect-external-scenes toggle disables scene pause",
              !RIP::detail::ShouldPauseForExternalOwner(false, true, true, true));
    }
    {
        Check("pause-recovery toggle disables scene pause",
              !RIP::detail::ShouldPauseForExternalOwner(true, false, true, true));
    }

    {
        Check("downed pose starts when enabled and no other owner is active",
              RIP::detail::ShouldStartDownedPose(true, false, false));
    }
    {
        Check("downed pose is deferred while an external scene owns the player",
              !RIP::detail::ShouldStartDownedPose(true, true, false));
    }
    {
        Check("downed pose is deferred during a vanilla killmove",
              !RIP::detail::ShouldStartDownedPose(true, false, true));
    }
    {
        Check("disabled ragdoll option never starts a pose",
              !RIP::detail::ShouldStartDownedPose(false, false, false));
    }

    if (failures != 0) {
        std::cerr << failures << " health policy test(s) failed.\n";
        return 1;
    }

    std::cout << "All 18 native policy tests passed.\n";
    return 0;
}
