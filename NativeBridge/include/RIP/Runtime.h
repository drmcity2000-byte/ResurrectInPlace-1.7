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

    // Return true when the native bridge owns the player Health write and has
    // replaced the incoming delta. enterDowned is set only for the first hit
    // which crosses the configured rescue boundary.
    bool FilterPlayerHealthWrite(
        RE::ActorValueOwner* owner,
        RE::ACTOR_VALUE_MODIFIER modifier,
        RE::ActorValue actorValue,
        float& delta,
        bool& enterDowned);

    // Return true when the final KillImpl call must be suppressed.
    bool FilterPlayerKill(RE::Actor* target, RE::Actor* attacker, float damage);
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
