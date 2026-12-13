#pragma once

#include <RE/Skyrim.h>

#include <cstdint>
#include <string>

namespace RIP
{
    enum class PlayerState : std::int32_t
    {
        kNormal = 0,
        kDowned = 1,
        kExternalScene = 2,
        kRecoveryPending = 3,
        kRecovering = 4,
        kUnknown = 5
    };

    // Intercepts only the PlayerCharacter ActorValueOwner modifier-based
    // Health damage write. Coverage of every Skyrim damage/kill path is not
    // assumed until verified against the 1.5.97 executable in-game.
    bool FilterPlayerHealthWrite(
        RE::ActorValueOwner* owner,
        RE::ACTOR_VALUE_MODIFIER modifier,
        RE::ActorValue actorValue,
        float& delta,
        bool& enterDowned);

    void BeginDownedFromHealthBoundary();

    void SetSetting(std::string key, float value);
    void NotifyPlayerLoad();
    std::int32_t GetPlayerState();
    bool IsSafeRecoveryReady();
    bool RequestSafeRecovery();
    void BeginExternalScene();
    void EndExternalScene();

    bool InstallRuntime();
    void SetHooksReady(bool ready);
    void OnDataLoaded();
    void OnNewGame();
    void OnPreLoadGame();
    void OnPostLoadGame();
    void OnRevert();

    bool SaveState(SKSE::SerializationInterface* serialization);
    void LoadState(SKSE::SerializationInterface* serialization);
}
