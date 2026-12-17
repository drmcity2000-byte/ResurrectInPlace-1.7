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

    void Papyrus_SetSetting(RE::StaticFunctionTag* tag, std::string key, float value)
    {
        (void)tag;
        RIP::Papyrus_SetSetting(std::move(key), value);
    }

    void Papyrus_NotifyPlayerLoad(RE::StaticFunctionTag* tag)
    {
        (void)tag;
        RIP::Papyrus_NotifyPlayerLoad();
    }

    std::int32_t Papyrus_GetPlayerState(RE::StaticFunctionTag* tag)
    {
        (void)tag;
        return RIP::Papyrus_GetPlayerState();
    }

    bool Papyrus_IsSafeRecoveryReady(RE::StaticFunctionTag* tag)
    {
        (void)tag;
        return RIP::Papyrus_IsSafeRecoveryReady();
    }

    bool Papyrus_RequestSafeRecovery(RE::StaticFunctionTag* tag)
    {
        (void)tag;
        return RIP::Papyrus_RequestSafeRecovery();
    }

    void Papyrus_BeginExternalScene(RE::StaticFunctionTag* tag)
    {
        (void)tag;
        RIP::Papyrus_BeginExternalScene();
    }

    void Papyrus_EndExternalScene(RE::StaticFunctionTag* tag)
    {
        (void)tag;
        RIP::Papyrus_EndExternalScene();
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
        if (!vm->BindNativeMethod(new SetSettingNative("SetSetting", kScriptName, &Papyrus_SetSetting))) {
            return false;
        }
        if (!vm->BindNativeMethod(new VoidNative("NotifyPlayerLoad", kScriptName, &Papyrus_NotifyPlayerLoad))) {
            return false;
        }
        if (!vm->BindNativeMethod(new IntNative("GetPlayerState", kScriptName, &Papyrus_GetPlayerState))) {
            return false;
        }
        if (!vm->BindNativeMethod(new BoolNative("IsSafeRecoveryReady", kScriptName, &Papyrus_IsSafeRecoveryReady))) {
            return false;
        }
        if (!vm->BindNativeMethod(new BoolNative("RequestSafeRecovery", kScriptName, &Papyrus_RequestSafeRecovery))) {
            return false;
        }
        if (!vm->BindNativeMethod(new VoidNative("BeginExternalScene", kScriptName, &Papyrus_BeginExternalScene))) {
            return false;
        }
        if (!vm->BindNativeMethod(new VoidNative("EndExternalScene", kScriptName, &Papyrus_EndExternalScene))) {
            return false;
        }

        SKSE::log::info("Registered RIP17_NativeBridge Papyrus functions.");
        return true;
    }
}
