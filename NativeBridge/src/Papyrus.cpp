#include "RIP/Papyrus.h"
#include "RIP/Runtime.h"

#include <RE/Skyrim.h>
#include <RE/N/NativeFunction.h>
#include <SKSE/SKSE.h>

#include <string>

namespace
{
    constexpr auto kScriptName = "RIP17_NativeBridge";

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

        vm->RegisterFunction("SetSetting", kScriptName, SetSetting);
        vm->RegisterFunction("NotifyPlayerLoad", kScriptName, NotifyPlayerLoad);
        vm->RegisterFunction("GetPlayerState", kScriptName, GetPlayerState);
        vm->RegisterFunction("IsSafeRecoveryReady", kScriptName, IsSafeRecoveryReady);
        vm->RegisterFunction("RequestSafeRecovery", kScriptName, RequestSafeRecovery);
        vm->RegisterFunction("BeginExternalScene", kScriptName, BeginExternalScene);
        vm->RegisterFunction("EndExternalScene", kScriptName, EndExternalScene);

        SKSE::log::info("Registered RIP17_NativeBridge Papyrus functions.");
        return true;
    }
}
