#include "RIP/Runtime.h"
#include "RIP/MoreRagdollBridge.h"
#include "RIP/DamagePolicy.h"

#include <algorithm>
#include <atomic>
#include <chrono>
#include <cmath>
#include <mutex>
#include <string_view>

namespace
{
    using Clock = std::chrono::steady_clock;

    struct Config
    {
        bool enabled{ true };
        bool preventLethalDamage{ true };
        bool protectAgainstFallDeath{ true };
        bool skipWerewolfAndVampireLord{ true };
        bool restoreHealthAfterRecovery{ true };
        float recoveryHealthPercent{ 100.0F };
        std::int32_t ragdollMode{ 1 };
        float killmoveThresholdPercent{ 50.0F };
        bool enableRagdoll{ true };
        float ragdollThresholdPercent{ 50.0F };
        bool enableRecovery{ true };
        float recoveryDelaySeconds{ 5.0F };
        bool automaticGetUp{ true };
        bool preserveVanillaKillmoveEligibility{ true };
        bool allowSubsequentKillmoves{ true };
        bool enableNonLethalKillmoveFlow{ true };
        bool respectExternalScenes{ true };
        bool pauseRecoveryForExternalScenes{ true };
        bool resumeAfterExternalScenes{ true };
        bool enableCompatibilityEvents{ true };
        bool debugLogging{ false };
        bool legacyPostRecoveryGraceEnabled{ false };
        float legacyPostRecoveryGraceSeconds{ 10.0F };
        float legacyInitialWaitSeconds{ 10.0F };
    };

    std::mutex g_configMutex;
    std::mutex g_stateMutex;
    Config g_config;
    RIP::PlayerState g_state{ RIP::PlayerState::kNormal };
    Clock::time_point g_downedAt{};
    std::int32_t g_externalSceneDepth{ 0 };
    bool g_externalSceneSeen{ false };
    bool g_resumeSuppressed{ false };
    bool g_moreRagdollOwned{ false };
    std::atomic_bool g_playerValidated{ false };
    std::atomic_bool g_hooksReady{ false };

    [[nodiscard]] Config GetConfig()
    {
        std::scoped_lock lock(g_configMutex);
        return g_config;
    }

    [[nodiscard]] bool IsBridgeReady() noexcept
    {
        return g_hooksReady.load(std::memory_order_acquire) &&
               g_playerValidated.load(std::memory_order_acquire);
    }

    [[nodiscard]] bool IsExcludedRace(RE::PlayerCharacter* player)
    {
        if (!player) {
            return false;
        }
        const auto* race = player->GetRace();
        if (!race) {
            return false;
        }

        // These are the exact race properties linked by the original 1.5 ESP:
        // Werewolf = 0CDD84:Skyrim.esm, Vampire Lord = 00283A:Dawnguard.esm.
        const auto localFormID = race->GetFormID() & 0x00FFFFFF;
        return localFormID == 0x000CDD84 || localFormID == 0x0000283A;
    }

    [[nodiscard]] bool IsSceneOwned(RE::PlayerCharacter* player, const Config& config)
    {
        if (!player || !config.respectExternalScenes || !config.pauseRecoveryForExternalScenes) {
            return false;
        }
        const auto* scene = player->GetCurrentScene();
        // This helper only detects scene ownership. Vanilla killmove state
        // is checked separately before RIP requests recovery; no KillImpl
        // interception is currently installed.
        return scene != nullptr && !player->IsInKillMove();
    }

    [[nodiscard]] bool IsExternalOwnerPresent(RE::PlayerCharacter* player, const Config& config)
    {
        const bool sceneActive = IsSceneOwned(player, config);
        std::scoped_lock lock(g_stateMutex);
        return RIP::detail::ShouldPauseForExternalOwner(
            config.respectExternalScenes,
            config.pauseRecoveryForExternalScenes,
            sceneActive,
            g_externalSceneDepth > 0);
    }

    void EnterDownedPose(RE::PlayerCharacter* player, bool enableRagdoll)
    {
        if (!player || !enableRagdoll) {
            return;
        }

        // This uses the engine's actor life/knock state directly. It does not
        // issue console toggles, SetUnconscious, PlayerAIDriven or physics pushes.
        if (auto* state = player->AsActorState()) {
            state->actorState1.knockState = RE::KNOCK_STATE_ENUM::kDown;
            state->actorState1.sitSleepState = RE::SIT_SLEEP_STATE::kNormal;
        }
        player->PotentiallyFixRagdollState();
    }

    void EnterDowned(RE::PlayerCharacter* player, bool triggerPose)
    {
        if (!player) {
            return;
        }

        const auto config = GetConfig();
        {
            std::scoped_lock lock(g_stateMutex);
            if (g_state == RIP::PlayerState::kDowned ||
                g_state == RIP::PlayerState::kRecoveryPending ||
                g_state == RIP::PlayerState::kRecovering) {
                return;
            }
            g_state = RIP::PlayerState::kDowned;
            g_downedAt = Clock::now();
            g_resumeSuppressed = false;
            g_moreRagdollOwned = false;
        }

        const bool externalOwnerPresent = IsExternalOwnerPresent(player, config);
        const bool vanillaKillmoveActive = player->IsInKillMove();
        const bool startDownedPose = RIP::detail::ShouldStartDownedPose(
            triggerPose && config.enableRagdoll,
            externalOwnerPresent,
            vanillaKillmoveActive);
        bool frameworkRagdoll = false;
        if (startDownedPose) {
            frameworkRagdoll = RIP::MoreRagdoll::Start(player, 120.0F);
            if (frameworkRagdoll) {
                std::scoped_lock lock(g_stateMutex);
                g_moreRagdollOwned = true;
            }
        }
        if (startDownedPose && !frameworkRagdoll) {
            EnterDownedPose(player, true);
        }
        SKSE::log::info(
            "Player entered RIP downed state; More Ragdoll API={}, fallback pose={}, pose deferred for scene/killmove={}, delay={:.2f}s",
            frameworkRagdoll,
            startDownedPose && !frameworkRagdoll,
            externalOwnerPresent || vanillaKillmoveActive,
            config.recoveryDelaySeconds);
    }

    [[nodiscard]] bool RecoveryBlocked(RE::PlayerCharacter* player, const Config& config)
    {
        if (!player) {
            return true;
        }
        if (IsExternalOwnerPresent(player, config)) {
            std::scoped_lock lock(g_stateMutex);
            g_externalSceneSeen = true;
            return true;
        }
        if (player->IsInKillMove()) {
            return true;
        }
        return false;
    }

    void RecoverPlayer(RE::PlayerCharacter* player, const Config& config)
    {
        if (!player) {
            return;
        }

        auto* owner = player->AsActorValueOwner();
        if (owner) {
            const float current = owner->GetActorValue(RE::ActorValue::kHealth);
            const float maximum = owner->GetPermanentActorValue(RE::ActorValue::kHealth);
            if (std::isfinite(current) && std::isfinite(maximum) && maximum > 0.0F) {
                float target = config.restoreHealthAfterRecovery
                    ? maximum * (config.recoveryHealthPercent / 100.0F)
                    : std::max(1.0F, current);
                target = std::clamp(target, 1.0F, maximum);
                if (target > current) {
                    owner->RestoreActorValue(
                        RE::ACTOR_VALUE_MODIFIER::kDamage,
                        RE::ActorValue::kHealth,
                        target - current);
                }
            }
        }

        bool releaseMoreRagdoll = false;
        {
            std::scoped_lock lock(g_stateMutex);
            releaseMoreRagdoll = g_moreRagdollOwned;
            g_moreRagdollOwned = false;
        }
        const bool releasedByMoreRagdoll =
            releaseMoreRagdoll && RIP::MoreRagdoll::Disable(player);
        if (!releasedByMoreRagdoll) {
            player->SetLifeState(RE::ACTOR_LIFE_STATE::kAlive);
            if (auto* state = player->AsActorState()) {
                state->actorState1.knockState = RE::KNOCK_STATE_ENUM::kGetUp;
                state->actorState1.sitSleepState = RE::SIT_SLEEP_STATE::kNormal;
            }
            player->PotentiallyFixRagdollState();
        }

        {
            std::scoped_lock lock(g_stateMutex);
            g_state = RIP::PlayerState::kNormal;
            g_downedAt = {};
            g_externalSceneSeen = false;
            g_resumeSuppressed = false;
            g_moreRagdollOwned = false;
        }
        SKSE::log::info("Player recovery completed; vanilla killmove eligibility remains untouched.");
    }
}

namespace RIP
{
    void SetSetting(std::string key, float value)
    {
        if (!std::isfinite(value)) {
            SKSE::log::warn("Ignored non-finite RIP setting '{}'.", key);
            return;
        }
        std::scoped_lock lock(g_configMutex);
        const bool enabled = value >= 0.5F;
        if (key == "ModEnabled") g_config.enabled = enabled;
        else if (key == "PreventLethalDamage") g_config.preventLethalDamage = enabled;
        else if (key == "ProtectAgainstFallDeath") g_config.protectAgainstFallDeath = enabled;
        else if (key == "SkipWerewolfAndVampireLordForms") g_config.skipWerewolfAndVampireLord = enabled;
        else if (key == "RestoreHealthAfterRecovery") g_config.restoreHealthAfterRecovery = enabled;
        else if (key == "RecoveryHealthPercent") g_config.recoveryHealthPercent = std::clamp(value, 1.0F, 100.0F);
        else if (key == "RagdollMode") g_config.ragdollMode = std::clamp(static_cast<std::int32_t>(value), 0, 1);
        else if (key == "KillmoveThresholdPercent") g_config.killmoveThresholdPercent = std::clamp(value, 10.0F, 90.0F);
        else if (key == "EnableRagdoll") g_config.enableRagdoll = enabled;
        else if (key == "RagdollThresholdPercent") g_config.ragdollThresholdPercent = std::clamp(value, 10.0F, 90.0F);
        else if (key == "EnableRecovery") g_config.enableRecovery = enabled;
        else if (key == "RecoveryDelaySeconds") g_config.recoveryDelaySeconds = std::clamp(value, 1.0F, 30.0F);
        else if (key == "AutomaticGetUp") g_config.automaticGetUp = enabled;
        else if (key == "PreserveVanillaKillmoveEligibility") g_config.preserveVanillaKillmoveEligibility = enabled;
        else if (key == "AllowSubsequentKillmoves") g_config.allowSubsequentKillmoves = enabled;
        else if (key == "EnableNonLethalKillmoveFlow") g_config.enableNonLethalKillmoveFlow = enabled;
        else if (key == "RespectExternalScenes") g_config.respectExternalScenes = enabled;
        else if (key == "PauseRecoveryForExternalScenes") g_config.pauseRecoveryForExternalScenes = enabled;
        else if (key == "ResumeAfterExternalScenes") g_config.resumeAfterExternalScenes = enabled;
        else if (key == "EnableCompatibilityEvents") g_config.enableCompatibilityEvents = enabled;
        else if (key == "DebugLogging") g_config.debugLogging = enabled;
        else if (key == "LegacyPostRecoveryGraceEnabled") g_config.legacyPostRecoveryGraceEnabled = enabled;
        else if (key == "LegacyPostRecoveryGraceSeconds") g_config.legacyPostRecoveryGraceSeconds = std::clamp(value, 0.0F, 30.0F);
        else if (key == "LegacyInitialWaitSeconds") g_config.legacyInitialWaitSeconds = std::clamp(value, 1.0F, 30.0F);
    }

    bool FilterPlayerHealthWrite(
        RE::ActorValueOwner* owner,
        RE::ACTOR_VALUE_MODIFIER modifier,
        RE::ActorValue actorValue,
        float& delta,
        bool& enterDowned)
    {
        enterDowned = false;
        if (!owner || modifier != RE::ACTOR_VALUE_MODIFIER::kDamage ||
            actorValue != RE::ActorValue::kHealth || delta >= 0.0F) {
            return false;
        }

        auto* player = RE::PlayerCharacter::GetSingleton();
        if (!IsBridgeReady() ||
            !player || owner != player->AsActorValueOwner()) {
            return false;
        }

        const auto config = GetConfig();
        if (!config.enabled ||
            (config.skipWerewolfAndVampireLord && IsExcludedRace(player))) {
            return false;
        }

        const float health = owner->GetActorValue(RE::ActorValue::kHealth);
        const float maximum = owner->GetPermanentActorValue(RE::ActorValue::kHealth);
        if (!std::isfinite(health) || !std::isfinite(maximum) || maximum <= 0.0F ||
            !std::isfinite(delta)) {
            return false;
        }

        const bool externalOwnerPresent = IsExternalOwnerPresent(player, config);
        bool ripOwnsDownedState = false;
        bool alreadyDowned = false;
        {
            std::scoped_lock lock(g_stateMutex);
            alreadyDowned =
                g_state == PlayerState::kDowned ||
                g_state == PlayerState::kExternalScene ||
                g_state == PlayerState::kRecoveryPending ||
                g_state == PlayerState::kRecovering;
            ripOwnsDownedState = alreadyDowned;
            if (externalOwnerPresent) {
                g_externalSceneSeen = true;
            }
        }

        const auto decision = RIP::detail::EvaluateHealthWrite(
            health,
            maximum,
            delta,
            config.ragdollMode,
            config.ragdollThresholdPercent,
            config.preventLethalDamage,
            alreadyDowned,
            externalOwnerPresent,
            ripOwnsDownedState);
        if (!decision.handled) {
            return false;
        }

        delta = decision.adjustedDelta;
        enterDowned = decision.enterDowned;
        return true;
    }

    void BeginDownedFromHealthBoundary()
    {
        if (!IsBridgeReady()) {
            return;
        }
        auto* player = RE::PlayerCharacter::GetSingleton();
        EnterDowned(player, true);
    }

    void NotifyPlayerLoad()
    {
        auto* player = RE::PlayerCharacter::GetSingleton();
        g_playerValidated.store(player != nullptr, std::memory_order_release);
        if (!player) {
            std::scoped_lock lock(g_stateMutex);
            g_state = PlayerState::kUnknown;
            SKSE::log::warn("Native bridge receiver rejected: PlayerCharacter singleton is unavailable.");
            return;
        }

        SKSE::log::info("Native bridge receiver verified: PlayerCharacter singleton only; no sex restriction.");
    }

    std::int32_t GetPlayerState()
    {
        if (!IsBridgeReady()) {
            return static_cast<std::int32_t>(PlayerState::kUnknown);
        }
        auto* player = RE::PlayerCharacter::GetSingleton();
        const auto config = GetConfig();
        {
            const bool sceneActive = IsSceneOwned(player, config);
            std::scoped_lock lock(g_stateMutex);
            const bool externalOwnerPresent = RIP::detail::ShouldPauseForExternalOwner(
                config.respectExternalScenes,
                config.pauseRecoveryForExternalScenes,
                sceneActive,
                g_externalSceneDepth > 0);
            if (g_state == PlayerState::kDowned && externalOwnerPresent) {
                g_externalSceneSeen = true;
                return static_cast<std::int32_t>(PlayerState::kExternalScene);
            }
            if (g_state == PlayerState::kExternalScene && !externalOwnerPresent) {
                g_state = PlayerState::kDowned;
            }
            return static_cast<std::int32_t>(g_state);
        }
    }

    bool IsSafeRecoveryReady()
    {
        auto* player = RE::PlayerCharacter::GetSingleton();
        const auto config = GetConfig();
        if (!IsBridgeReady() || !player || !config.enableRecovery || !config.automaticGetUp) {
            return false;
        }
        if (RecoveryBlocked(player, config)) {
            return false;
        }

        std::scoped_lock lock(g_stateMutex);
        if (RIP::detail::ShouldPauseForExternalOwner(
                config.respectExternalScenes,
                config.pauseRecoveryForExternalScenes,
                IsSceneOwned(player, config),
                g_externalSceneDepth > 0)) {
            return false;
        }
        if (g_state != PlayerState::kDowned && g_state != PlayerState::kExternalScene) {
            return false;
        }
        if (g_externalSceneSeen && g_externalSceneDepth == 0) {
            // Re-evaluate the user's setting after the external scene ends.
            // Re-enabling resume must clear a previously latched suppression.
            g_resumeSuppressed = !config.resumeAfterExternalScenes;
        }
        if (g_resumeSuppressed) {
            return false;
        }
        const auto elapsed = std::chrono::duration<float>(Clock::now() - g_downedAt).count();
        return elapsed >= config.recoveryDelaySeconds;
    }

    bool RequestSafeRecovery()
    {
        auto* player = RE::PlayerCharacter::GetSingleton();
        const auto config = GetConfig();
        if (!IsBridgeReady() || !player || !config.enabled || !config.enableRecovery || !config.automaticGetUp) {
            return false;
        }
        if (RecoveryBlocked(player, config)) {
            return false;
        }

        {
            std::scoped_lock lock(g_stateMutex);
            if (RIP::detail::ShouldPauseForExternalOwner(
                    config.respectExternalScenes,
                    config.pauseRecoveryForExternalScenes,
                    IsSceneOwned(player, config),
                    g_externalSceneDepth > 0)) {
                return false;
            }
            if (g_state != PlayerState::kDowned && g_state != PlayerState::kExternalScene) {
                return false;
            }
            if (g_resumeSuppressed) {
                return false;
            }
            const auto elapsed = std::chrono::duration<float>(Clock::now() - g_downedAt).count();
            if (elapsed < config.recoveryDelaySeconds) {
                return false;
            }
            g_state = PlayerState::kRecovering;
        }

        RecoverPlayer(player, config);
        return true;
    }

    void BeginExternalScene()
    {
        std::scoped_lock lock(g_stateMutex);
        ++g_externalSceneDepth;
        g_externalSceneSeen = true;
        if (g_state == PlayerState::kDowned) {
            g_state = PlayerState::kExternalScene;
        }
    }

    void EndExternalScene()
    {
        std::scoped_lock lock(g_stateMutex);
        if (g_externalSceneDepth > 0) {
            --g_externalSceneDepth;
        }
        if (g_externalSceneDepth == 0 && g_state == PlayerState::kExternalScene) {
            g_state = PlayerState::kDowned;
        }
    }

    bool InstallRuntime()
    {
        const auto runtime = REL::Module::get().version();
        if (runtime != REL::Version{ 1, 5, 97, 0 }) {
            SKSE::log::critical("Unsupported runtime {}. Resurrect in Place 1.7 requires Skyrim SE 1.5.97.0.", runtime.string());
            return false;
        }
        g_hooksReady = false;
        SKSE::log::info("RIP 1.7 native runtime verified for Skyrim SE 1.5.97.0; waiting for hook installation.");
        return true;
    }

    void SetHooksReady(bool ready)
    {
        g_hooksReady.store(ready, std::memory_order_release);
        if (!ready) {
            g_playerValidated.store(false, std::memory_order_release);
            SKSE::log::critical("RIP 1.7 protection remains disabled because required hooks are unavailable.");
        } else {
            SKSE::log::info("RIP 1.7 player protection hooks are ready.");
        }
    }

    void OnDataLoaded()
    {
        NotifyPlayerLoad();
        if (RIP::MoreRagdoll::IsAvailable()) {
            SKSE::log::info("Optional More Ragdoll API v1 detected; physical ragdoll integration is available.");
        } else {
            SKSE::log::info("Optional More Ragdoll API not detected; RIP will use its experimental engine downed-state fallback.");
        }
    }

    void OnNewGame()
    {
        std::scoped_lock lock(g_stateMutex);
        g_state = PlayerState::kNormal;
        g_downedAt = {};
        g_externalSceneDepth = 0;
        g_externalSceneSeen = false;
        g_resumeSuppressed = false;
        g_moreRagdollOwned = false;
    }

    void OnPreLoadGame()
    {
        std::scoped_lock lock(g_stateMutex);
        g_state = PlayerState::kUnknown;
        g_downedAt = {};
        g_externalSceneDepth = 0;
        g_externalSceneSeen = false;
        g_resumeSuppressed = false;
        g_moreRagdollOwned = false;
    }

    void OnPostLoadGame()
    {
        NotifyPlayerLoad();
    }

    void OnRevert()
    {
        OnNewGame();
    }

    namespace
    {
        void SkipRecordData(SKSE::SerializationInterface* serialization, std::uint32_t length)
        {
            std::array<std::byte, 256> discard{};
            while (length > 0) {
                const auto amount = std::min<std::uint32_t>(length, static_cast<std::uint32_t>(discard.size()));
                const auto read = serialization->ReadRecordData(discard.data(), amount);
                if (read == 0) {
                    break;
                }
                length -= read;
            }
        }
    }

    bool SaveState(SKSE::SerializationInterface* serialization)
    {
        if (!serialization) {
            return false;
        }
        struct SaveRecord
        {
            std::uint32_t version{ 1 };
            std::int32_t state{ 0 };
            float remainingSeconds{ 0.0F };
            float healthFloor{ 1.0F };
        } record;

        {
            std::scoped_lock lock(g_stateMutex);
            record.state = static_cast<std::int32_t>(g_state);
            if (g_state == PlayerState::kDowned || g_state == PlayerState::kExternalScene) {
                const auto config = GetConfig();
                const auto elapsed = std::chrono::duration<float>(Clock::now() - g_downedAt).count();
                record.remainingSeconds = std::clamp(config.recoveryDelaySeconds - elapsed, 0.0F, 30.0F);
            }
        }
        constexpr auto kStateRecord = (static_cast<std::uint32_t>('R') |
            (static_cast<std::uint32_t>('I') << 8U) |
            (static_cast<std::uint32_t>('P') << 16U) |
            (static_cast<std::uint32_t>('S') << 24U));
        return serialization->WriteRecord(kStateRecord, 1, record);
    }

    void LoadState(SKSE::SerializationInterface* serialization)
    {
        OnNewGame();
        if (!serialization) {
            return;
        }
        std::uint32_t type = 0;
        std::uint32_t version = 0;
        std::uint32_t length = 0;
        while (serialization->GetNextRecordInfo(type, version, length)) {
            constexpr auto kStateRecord = (static_cast<std::uint32_t>('R') |
                (static_cast<std::uint32_t>('I') << 8U) |
                (static_cast<std::uint32_t>('P') << 16U) |
                (static_cast<std::uint32_t>('S') << 24U));
            if (type != kStateRecord || version != 1) {
                SkipRecordData(serialization, length);
                continue;
            }
            struct SaveRecord
            {
                std::uint32_t version{ 1 };
                std::int32_t state{ 0 };
                float remainingSeconds{ 0.0F };
                float healthFloor{ 1.0F };
            } record;
            if (length != sizeof(record)) {
                SkipRecordData(serialization, length);
                SKSE::log::warn("Discarded RIP co-save record with unexpected length.");
                continue;
            }
            const auto bytesRead = serialization->ReadRecordData(record);
            if (bytesRead != sizeof(record) || record.version != 1 ||
                !std::isfinite(record.remainingSeconds) ||
                record.remainingSeconds < 0.0F || record.remainingSeconds > 30.0F) {
                SKSE::log::warn("Discarded invalid RIP co-save state.");
                continue;
            }
            if (record.state == static_cast<std::int32_t>(PlayerState::kDowned) ||
                record.state == static_cast<std::int32_t>(PlayerState::kExternalScene)) {
                const auto config = GetConfig();
                std::scoped_lock lock(g_stateMutex);
                g_state = PlayerState::kDowned;
                g_downedAt = Clock::now() - std::chrono::duration_cast<Clock::duration>(
                    std::chrono::duration<float>(std::max(0.0F, config.recoveryDelaySeconds - record.remainingSeconds)));
                g_externalSceneDepth = 0;
                g_externalSceneSeen = false;
                g_resumeSuppressed = false;
                g_moreRagdollOwned = false;
                SKSE::log::info("Restored RIP downed state from co-save; remaining recovery delay={:.2f}s", record.remainingSeconds);
            }
        }
    }
}
