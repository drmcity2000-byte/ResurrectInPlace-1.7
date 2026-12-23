#pragma once

#include <RE/Skyrim.h>

namespace RIP::MoreRagdoll
{
    [[nodiscard]] bool IsAvailable() noexcept;
    [[nodiscard]] bool Start(RE::PlayerCharacter* player, float safetyTimeoutSeconds) noexcept;
    [[nodiscard]] bool Disable(RE::PlayerCharacter* player) noexcept;
}
