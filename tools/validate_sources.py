#!/usr/bin/env python3
"""Static guardrails for RIP 1.7 sources. This is not a Papyrus compiler."""
from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parents[1]
SRC = ROOT / "Data" / "Scripts" / "Source"
FILES = {
    "RIP16_Settings.psc": "Quest",
    "RIP16_MCM.psc": "SKI_ConfigBase",
    "RIP16_PlayerController.psc": "Quest",
    "RIP17_NativeBridge.psc": None,
}
errors = []
sources = {}

def code_only(text: str) -> str:
    """Remove Papyrus ';' comments so checks only inspect executable code."""
    return "\n".join(line.split(";", 1)[0] for line in text.splitlines())

for name, parent in FILES.items():
    path = SRC / name
    if not path.is_file():
        errors.append(f"missing source: {path}")
        continue

    full = path.read_text(encoding="utf-8-sig")
    code = code_only(full)
    sources[name] = code

    script_pattern = (
        r"(?im)^\s*Scriptname\s+" + re.escape(name[:-4]) +
        (r"\s+extends\s+" + re.escape(parent) + r"\b" if parent else r"(?:\s+Hidden)?\s*$")
    )
    if not re.search(script_pattern, code):
        errors.append(f"{name}: expected Scriptname declaration not found")

    if not code.rstrip().endswith(("EndEvent", "EndFunction", "Native")):
        errors.append(f"{name}: unexpected file ending")

# Guard against reintroducing dangerous 1.5 workarounds into active code.
all_code = "\n".join(sources.values())
for pattern in [
    r"\bSetUnconscious\s*\(",
    r"\bSetPlayerAIDriven\s*\(",
    r"\bPushActorAway\s*\(",
    r"\bToggleImmortalMode\b",
    r"\bToggleDetection\b",
    r"\bResurrect\s*\(",
    r"\bSetEssential\s*\(",
    r"\bSetProtected\s*\(",
]:
    if re.search(pattern, all_code, re.IGNORECASE):
        errors.append(f"unsafe legacy/global workaround present: {pattern}")

if "RIP16_PlayerController.psc" in sources:
    player = sources["RIP16_PlayerController.psc"]
    if re.search(r"(?i)\bGetSex\s*\(", player):
        errors.append("RIP receiver must not be restricted by player sex")

# The native receiver must be the exact PlayerCharacter singleton, never a
# female-only actor filter. This check is separate from Papyrus-source checks.
native_runtime_path = ROOT / "NativeBridge" / "src" / "Runtime.cpp"
if native_runtime_path.is_file():
    native_runtime = native_runtime_path.read_text(encoding="utf-8-sig")
    if any(token in native_runtime for token in ["IsFemalePlayer", "GetSex()", "SEX::kFemale"]):
        errors.append("native receiver contains a sex restriction")
    if "RE::PlayerCharacter::GetSingleton()" not in native_runtime:
        errors.append("native receiver must resolve PlayerCharacter singleton")
    if "RIP::detail::EvaluateHealthWrite(" not in native_runtime:
        errors.append("native runtime must use the separately unit-tested Health policy helper")
    policy_path = ROOT / "NativeBridge" / "include" / "RIP" / "DamagePolicy.h"
    if policy_path.is_file():
        policy = policy_path.read_text(encoding="utf-8-sig")
        if "ShouldPauseForExternalOwner(" not in policy:
            errors.append("external-scene MCM toggles must gate scene/adapter recovery pauses")
    else:
        errors.append(f"missing tested Health policy header: {policy_path}")
    if "player KillImpl guard" in native_runtime:
        errors.append("do not claim a KillImpl guard exists until its hook is implemented and verified")
    for token in [
        "#include <atomic>",
        "std::atomic_bool g_playerValidated{ false };",
        "std::atomic_bool g_hooksReady{ false };",
        "bool IsBridgeReady() noexcept",
        "g_hooksReady.load(std::memory_order_acquire)",
        "g_playerValidated.load(std::memory_order_acquire)",
    ]:
        if token not in native_runtime:
            errors.append(f"native bridge readiness/atomic guard missing: {token}")
    for signature in [
        "std::int32_t GetPlayerState()",
        "bool IsSafeRecoveryReady()",
        "bool RequestSafeRecovery()",
    ]:
        match = re.search(re.escape(signature) + r"\s*\{(.*?)\n\s*\}", native_runtime, re.DOTALL)
        if not match or "IsBridgeReady()" not in match.group(1):
            errors.append(f"{signature} must fail closed while the native bridge is not ready")

    if "if (!std::isfinite(value))" not in native_runtime:
        errors.append("native settings must reject non-finite Papyrus values")
    for signature in ["bool IsSafeRecoveryReady()", "bool RequestSafeRecovery()"]:
        start = native_runtime.find(signature)
        body = native_runtime[start:start + 1800] if start >= 0 else ""
        if "ShouldPauseForExternalOwner(" not in body or "g_externalSceneDepth > 0" not in body:
            errors.append(f"{signature} must recheck setting-gated external-scene ownership under the state lock")
    if "std::int32_t ragdollMode{ 1 };" not in native_runtime:
        errors.append("native runtime defaults must match Modern threshold mode")
    if "g_resumeSuppressed = !config.resumeAfterExternalScenes;" not in native_runtime:
        errors.append("external-scene resume setting must clear suppression when re-enabled")
    policy_path = ROOT / "NativeBridge" / "include" / "RIP" / "DamagePolicy.h"
    if policy_path.is_file():
        policy = policy_path.read_text(encoding="utf-8-sig")
        for token in [
            "if (ragdollMode == 1)",
            "health + delta > floor || !preventLethalDamage",
            "constexpr float nonLethalFloor = 1.0F;",
            "if (!ripOwnsDownedState)",
            "result.enterDowned = true;",
            "ShouldStartDownedPose(",
        ]:
            if token not in policy:
                errors.append(f"tested Health policy contract missing: {token}")
    else:
        errors.append(f"missing tested Health policy header: {policy_path}")
    if "g_externalSceneSeen = true;" not in native_runtime:
        errors.append("runtime must record external-scene ownership before resuming recovery")
    if (
        "const bool vanillaKillmoveActive = player->IsInKillMove();" not in native_runtime
        or "RIP::detail::ShouldStartDownedPose(" not in native_runtime
    ):
        errors.append("RIP must defer its downed pose during a vanilla killmove")
else:
    errors.append(f"missing native runtime source: {native_runtime_path}")

if "RIP16_PlayerController.psc" in sources:
    player = sources["RIP16_PlayerController.psc"]
    if re.search(r"(?im)^\s*Event\s+OnDying\b", player):
        errors.append("OnDying must not be used as the lethal-prevention mechanism")
    if "RIP17_NativeBridge.NotifyPlayerLoad()" not in player:
        errors.append("player controller missing native player-load notification")
    if "RegisterForSingleUpdate(" not in player or "Event OnUpdate()" not in player:
        errors.append("controller must contain the native recovery polling loop")

# Native callbacks must use explicit CommonLib wrappers with the static tag.
native_papyrus_path = ROOT / "NativeBridge" / "src" / "Papyrus.cpp"
if native_papyrus_path.is_file():
    native_papyrus = native_papyrus_path.read_text(encoding="utf-8-sig")
    for token in [
        "RIP::SetSetting(std::move(key), value)",
        "RIP::NotifyPlayerLoad()",
        "RIP::GetPlayerState()",
        "RIP::IsSafeRecoveryReady()",
        "RIP::RequestSafeRecovery()",
        "RIP::BeginExternalScene()",
        "RIP::EndExternalScene()",
        "RE::NativeFunction<void(RE::StaticFunctionTag*, std::string, float)>",
        "RE::NativeFunction<void(RE::StaticFunctionTag*)>",
        "RE::NativeFunction<std::int32_t(RE::StaticFunctionTag*)>",
        "RE::NativeFunction<bool(RE::StaticFunctionTag*)>",
        "vm->BindNativeMethod(new SetSettingNative",
        "&Papyrus_SetSetting",
        "&Papyrus_NotifyPlayerLoad",
        "&Papyrus_GetPlayerState",
        "&Papyrus_IsSafeRecoveryReady",
        "&Papyrus_RequestSafeRecovery",
        "&Papyrus_BeginExternalScene",
        "&Papyrus_EndExternalScene",
    ]:
        if token not in native_papyrus:
            errors.append(f"explicit Papyrus native wrapper missing: {token}")
else:
    errors.append(f"missing native Papyrus bridge source: {native_papyrus_path}")

native_hook_path = ROOT / "NativeBridge" / "src" / "DamageHook.cpp"
if native_hook_path.is_file():
    native_hook = native_hook_path.read_text(encoding="utf-8-sig")
    for token in [
        "std::atomic<HealthModifierFunction> g_originalHealthModifier{ nullptr };",
        "g_originalHealthModifier.store(original, std::memory_order_release);",
        "g_originalHealthModifier.load(std::memory_order_acquire)",
        "g_originalHealthModifier.store(",
    ]:
        if token not in native_hook:
            errors.append(f"native hook publication/chaining guard missing: {token}")
    published_at = native_hook.find("g_originalHealthModifier.store(original, std::memory_order_release);")
    patched_at = native_hook.find("actorValueOwnerVtable.write_vfunc(0x06, HealthModifierThunk);")
    if published_at < 0 or patched_at < 0 or published_at > patched_at:
        errors.append("original Health function must be published before the vtable thunk is installed")
    if "reinterpret_cast<HealthModifierFunction>(replaced)" not in native_hook:
        errors.append("native hook must preserve a compatible function displaced during installation")
else:
    errors.append(f"missing native DamageHook source: {native_hook_path}")

if "RIP17_NativeBridge.psc" in sources:
    bridge = sources["RIP17_NativeBridge.psc"]
    for token in [
        "SetSetting(String asKey, Float afValue) Global Native",
        "NotifyPlayerLoad() Global Native",
        "GetPlayerState() Global Native",
        "IsSafeRecoveryReady() Global Native",
        "RequestSafeRecovery() Global Native",
        "BeginExternalScene() Global Native",
        "EndExternalScene() Global Native",
    ]:
        if token not in bridge:
            errors.append(f"native bridge ABI declaration missing: {token}")

if "RIP16_Settings.psc" in sources:
    settings = sources["RIP16_Settings.psc"]
    for token in [
        "ApplyModernPreset",
        "ApplyLegacy15Preset",
        "SaveCurrentAsCustom",
        "LoadCustomProfile",
        "iProfileSchemaVersion",
        "bCustomProfileValid",
        "RIP17_NativeBridge.SetSetting(asKey, afValue)",
    ]:
        if token not in settings:
            errors.append(f"missing settings/profile contract: {token}")

    modern_start = settings.find("Function ApplyModernPreset")
    legacy_start = settings.find("Function ApplyLegacy15Preset")
    if modern_start < 0 or legacy_start < 0:
        errors.append("modern/legacy preset function boundaries missing")
    else:
        modern_preset = settings[modern_start:legacy_start]
        legacy_end = settings.find("Function SetLegacyOptionDefaults", legacy_start)
        legacy_preset = settings[legacy_start:legacy_end if legacy_end >= 0 else len(settings)]
        if "iRagdollMode = 1" not in modern_preset:
            errors.append("Modern Default must use selected Health threshold mode")
        if "iRagdollMode = 0" not in legacy_preset:
            errors.append("Legacy 1.5 preset must retain lethal-only activation mode")

    for token in [
        "Int Property iRagdollMode = 1 Auto",
        "fRecoveryDelaySeconds = 5.0",
        "fRecoveryHealthPercent = 100.0",
        "fLegacyInitialWaitSeconds = 10.0",
        "bLegacyOutEffectEnabled = False",
        "bLegacyInEffectEnabled = False",
        "bLegacyPostRecoveryGraceEnabled = False",
    ]:
        if token not in settings:
            errors.append(f"required default changed or missing: {token}")

native_mrc_path = ROOT / "NativeBridge" / "src" / "MoreRagdollBridge.cpp"
if native_mrc_path.is_file():
    native_mrc = native_mrc_path.read_text(encoding="utf-8-sig")
    for token in [
        'GetModuleHandleW(L"MoreRagdoll.dll")',
        'GetProcAddress(module, "GetMoreRagdollAPI")',
        "GetVersion() != RIP::MoreRagdoll::API::kVersion",
        "api->StartRagdoll(player->GetFormID(), safetyTimeoutSeconds, false)",
        "api->Disable(player->GetFormID())",
    ]:
        if token not in native_mrc:
            errors.append(f"optional More Ragdoll API guard missing: {token}")
    for token in [
        "bool g_moreRagdollOwned{ false };",
        "frameworkRagdoll = RIP::MoreRagdoll::Start(player, 120.0F);",
        "releaseMoreRagdoll && RIP::MoreRagdoll::Disable(player)",
        "const bool vanillaKillmoveActive = player->IsInKillMove();",
        "RIP::detail::ShouldStartDownedPose(",
        "if (startDownedPose && !frameworkRagdoll)",
    ]:
        if token not in native_runtime:
            errors.append(f"RIP-owned optional ragdoll safety guard missing: {token}")
else:
    errors.append(f"missing optional More Ragdoll bridge: {native_mrc_path}")

if "RIP16_MCM.psc" in sources:
    mcm = sources["RIP16_MCM.psc"]
    for page in [
        "Profiles",
        "General",
        "Health",
        "Ragdoll & Recovery",
        "Killmoves",
        "Compatibility",
        "Legacy Options",
        "Debug",
    ]:
        if f'"{page}"' not in mcm:
            errors.append(f"missing MCM page: {page}")

    for callback in [
        "OnOptionSelect",
        "OnOptionSliderOpen",
        "OnOptionSliderAccept",
        "OnOptionMenuOpen",
        "OnOptionMenuAccept",
        "OnOptionDefault",
    ]:
        if not re.search(r"(?im)^\s*Event\s+" + callback + r"\s*\(", mcm):
            errors.append(f"missing SkyUI MCM callback: {callback}")

    for text in ['"Legacy outgoing visual', '"Legacy incoming visual']:
        pos = mcm.find(text)
        if pos < 0:
            errors.append(f"missing locked legacy visual option: {text}")
            continue
        line = mcm[pos:mcm.find("\n", pos)]
        if "OPTION_FLAG_DISABLED" not in line:
            errors.append(f"legacy visual option must remain disabled: {text}")

if errors:
    print("\n".join("FAIL: " + error for error in errors))
    sys.exit(1)

print("PASS: RIP 1.7 source inventory and static safety guardrails")
print("NOTE: this is not Papyrus compilation, ESP validation, DLL build, or Skyrim runtime testing.")
