#include "RIP/Papyrus.h"
#include "RIP/Runtime.h"

#include <RE/Skyrim.h>
#include <RE/N/NativeFunction.h>
#include <SKSE/SKSE.h>

#include <string>

namespace
{
    constexpr auto kScriptName = "RIP17_NativeBridge";

    // Keep callback signatures explicit for CommonLibSSE-NG's Papyrus
    // NativeFunction deduction, including the StaticFunctionTag base.
    using SetSettingCallback = void (*)(RE::StaticFunctionTag*, std::string, float);
    using VoidCallback = void (*)(RE::StaticFunctionTag*);
    using IntCallback = std::int32_t (*)(RE::StaticFunctionTag*);
    using BoolCallback = bool (*)(RE::StaticFunctionTag*);

    void SetSetting(
        RE::StaticFunctionTag*,
        std::string key,
        float value)
    {
        RIP::SetSetting(std::move(key), value);
    }

    void NotifyPlayerLoad(RE::StaticFunctionTag*)
    {
        RIP::NotifyPlayerLoad();
    }

    std::int32_t GetPlayerState(RE::StaticFunctionTag*)
    {
        return RIP::GetPlayerState();
    }

    bool IsSafeRecoveryReady(RE::StaticFunctionTag*)
    {
        return RIP::IsSafeRecoveryReady();
    }

    bool RequestSafeRecovery(RE::StaticFunctionTag*)
    {
        return RIP::RequestSafeRecovery();
    }

    void BeginExternalScene(RE::StaticFunctionTag*)
    {
        RIP::BeginExternalScene();
    }

    void EndExternalScene(RE::StaticFunctionTag*)
    {
        RIP::EndExternalScene();
    }
}

namespace RIP::Papyrus
{
    bool Register(RE::BSScript::IVirtualMachine* vm)
    {
        if (!vm) {
            return false;
        }

        vm->RegisterFunction("SetSetting", kScriptName, static_cast<SetSettingCallback>(&SetSetting));
        vm->RegisterFunction("NotifyPlayerLoad", kScriptName, static_cast<VoidCallback>(&NotifyPlayerLoad));
        vm->RegisterFunction("GetPlayerState", kScriptName, static_cast<IntCallback>(&GetPlayerState));
        vm->RegisterFunction("IsSafeRecoveryReady", kScriptName, static_cast<BoolCallback>(&IsSafeRecoveryReady));
        vm->RegisterFunction("RequestSafeRecovery", kScriptName, static_cast<BoolCallback>(&RequestSafeRecovery));
        vm->RegisterFunction("BeginExternalScene", kScriptName, static_cast<VoidCallback>(&BeginExternalScene));
        vm->RegisterFunction("EndExternalScene", kScriptName, static_cast<VoidCallback>(&EndExternalScene));

        SKSE::log::info("Registered RIP17_NativeBridge Papyrus functions.");
        return true;
    }
}
