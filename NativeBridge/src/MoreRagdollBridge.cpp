#define WIN32_LEAN_AND_MEAN
#define NOMINMAX
#include <Windows.h>

#include "RIP/MoreRagdollAPI.h"
#include "RIP/MoreRagdollBridge.h"

#include <cmath>

namespace
{
    [[nodiscard]] RIP::MoreRagdoll::API::Interface* GetInterface() noexcept
    {
        const auto module = GetModuleHandleW(L"MoreRagdoll.dll");
        if (!module) {
            return nullptr;
        }

        const auto exportAddress = GetProcAddress(module, "GetMoreRagdollAPI");
        if (!exportAddress) {
            return nullptr;
        }

        const auto getInterface =
            reinterpret_cast<RIP::MoreRagdoll::API::GetInterface_t>(exportAddress);
        auto* api = getInterface();
        if (!api || api->GetVersion() != RIP::MoreRagdoll::API::kVersion) {
            return nullptr;
        }
        return api;
    }
}

namespace RIP::MoreRagdoll
{
    bool IsAvailable() noexcept
    {
        return GetInterface() != nullptr;
    }

    bool Start(RE::PlayerCharacter* player, float safetyTimeoutSeconds) noexcept
    {
        if (!player || player->GetFormID() == 0 ||
            !std::isfinite(safetyTimeoutSeconds) || safetyTimeoutSeconds <= 0.0F) {
            return false;
        }

        auto* api = GetInterface();
        if (!api) {
            return false;
        }

        // More Ragdoll owns the native ragdoll transition and schedules the
        // timeout on Skyrim's main thread. The 120-second timeout is a final
        // failsafe; normal RIP recovery releases the hold much earlier.
        // At the safety timeout, release the hold without forcing GetUp.
        // RIP's normal recovery path calls Disable explicitly. This avoids
        // sending a forced GetUp into a long-running external defeat scene.
        return api->StartRagdoll(player->GetFormID(), safetyTimeoutSeconds, false);
    }

    bool Disable(RE::PlayerCharacter* player) noexcept
    {
        if (!player || player->GetFormID() == 0) {
            return false;
        }

        auto* api = GetInterface();
        return api && api->Disable(player->GetFormID());
    }
}
