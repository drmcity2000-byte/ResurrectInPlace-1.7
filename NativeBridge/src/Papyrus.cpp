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

    using SetSettingNative = RE::NativeFunction<void(RE::StaticFunctionTag*, std::string, float)>;
    using VoidNative = RE::NativeFunction<void(RE::StaticFunctionTag*)>;
    using IntNative = RE::NativeFunction<std::int32_t(RE::StaticFunctionTag*)>;
    using BoolNative = RE::NativeFunction<bool(RE::StaticFunctionTag*)>;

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

        // Instantiate the exact CommonLib native wrapper types explicitly.
        // This avoids deduction of an incomplete NativeFunction signature.
        if (!vm->BindNativeMethod(new SetSettingNative("SetSetting", kScriptName, &SetSetting))) {
            return false;
        }
        if (!vm->BindNativeMethod(new VoidNative("NotifyPlayerLoad", kScriptName, &NotifyPlayerLoad))) {
            return false;
        }
        if (!vm->BindNativeMethod(new IntNative("GetPlayerState", kScriptName, &GetPlayerState))) {
            return false;
        }
        if (!vm->BindNativeMethod(new BoolNative("IsSafeRecoveryReady", kScriptName, &IsSafeRecoveryReady))) {
            return false;
        }
        if (!vm->BindNativeMethod(new BoolNative("RequestSafeRecovery", kScriptName, &RequestSafeRecovery))) {
            return false;
        }
        if (!vm->BindNativeMethod(new VoidNative("BeginExternalScene", kScriptName, &BeginExternalScene))) {
            return false;
        }
        if (!vm->BindNativeMethod(new VoidNative("EndExternalScene", kScriptName, &EndExternalScene))) {
            return false;
        }

        SKSE::log::info("Registered RIP17_NativeBridge Papyrus functions.");
        return true;
    }
}
