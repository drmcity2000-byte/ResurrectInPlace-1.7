#include "RIP/Papyrus.h"
#include "RIP/Runtime.h"

#include <RE/Skyrim.h>
#include <RE/N/NativeFunction.h>
#include <SKSE/SKSE.h>

#include <string>
#include <utility>

namespace
{
    constexpr auto kScriptName = "RIP17_NativeBridge";

    // CommonLib's NativeFunction deduction guide uses the leading
    // StaticFunctionTag* as the Papyrus static-call base. Keep the callback
    // functions uncast so the library deduces that base from the real pointer.
    void SetSetting(RE::StaticFunctionTag* tag, std::string key, float value)
    {
        (void)tag;
        RIP::SetSetting(std::move(key), value);
    }

    void NotifyPlayerLoad(RE::StaticFunctionTag* tag)
    {
        (void)tag;
        RIP::NotifyPlayerLoad();
    }

    std::int32_t GetPlayerState(RE::StaticFunctionTag* tag)
    {
        (void)tag;
        return RIP::GetPlayerState();
    }

    bool IsSafeRecoveryReady(RE::StaticFunctionTag* tag)
    {
        (void)tag;
        return RIP::IsSafeRecoveryReady();
    }

    bool RequestSafeRecovery(RE::StaticFunctionTag* tag)
    {
        (void)tag;
        return RIP::RequestSafeRecovery();
    }

    void BeginExternalScene(RE::StaticFunctionTag* tag)
    {
        (void)tag;
        RIP::BeginExternalScene();
    }

    void EndExternalScene(RE::StaticFunctionTag* tag)
    {
        (void)tag;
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

        vm->RegisterFunction("SetSetting", kScriptName, &SetSetting);
        vm->RegisterFunction("NotifyPlayerLoad", kScriptName, &NotifyPlayerLoad);
        vm->RegisterFunction("GetPlayerState", kScriptName, &GetPlayerState);
        vm->RegisterFunction("IsSafeRecoveryReady", kScriptName, &IsSafeRecoveryReady);
        vm->RegisterFunction("RequestSafeRecovery", kScriptName, &RequestSafeRecovery);
        vm->RegisterFunction("BeginExternalScene", kScriptName, &BeginExternalScene);
        vm->RegisterFunction("EndExternalScene", kScriptName, &EndExternalScene);

        SKSE::log::info("Registered RIP17_NativeBridge Papyrus functions.");
        return true;
    }
}
