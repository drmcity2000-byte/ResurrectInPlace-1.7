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

    if parent is not None:
        script_pattern = (
            r"(?im)^\\s*Scriptname\\s+" + re.escape(name[:-4]) +
            r"\\s+extends\\s+" + re.escape(parent) + r"\\b"
        )
    else:
        script_pattern = r"(?im)^\\s*Scriptname\\s+" + re.escape(name[:-4]) + r"(?:\\s+Hidden)?\\s*$"
    if not re.search(script_pattern, code):
        errors.append(f"{name}: expected Scriptname declaration not found")

    if not code.rstrip().endswith(("EndEvent", "EndFunction", "Native")):
        errors.append(f"{name}: unexpected file ending")

# Guard against accidentally reintroducing the unsafe 1.5 workarounds in any
# active RIP Papyrus script. Source comments are intentionally excluded.
all_code = "\n".join(sources.values())
forbidden_calls = [
    r"\bSetUnconscious\s*\(",
    r"\bSetPlayerAIDriven\s*\(",
    r"\bPushActorAway\s*\(",
    r"\bToggleImmortalMode\b",
    r"\bToggleDetection\b",
    r"\bResurrect\s*\(",
    r"\bSetEssential\s*\(",
    r"\bSetProtected\s*\(",
]
for pattern in forbidden_calls:
    if re.search(pattern, all_code, re.IGNORECASE):
        errors.append(f"unsafe legacy/global workaround present: {pattern}")

if "RIP16_PlayerController.psc" in sources:
    player = sources["RIP16_PlayerController.psc"]
    if re.search(r"(?im)^\s*Event\s+OnDying\b", player):
        errors.append("OnDying must not be used as the lethal-prevention mechanism")

    registered = re.findall(
        r'RegisterForModEvent\s*\(\s*"([^"]+)"\s*,\s*"([^"]+)"\s*\)',
        player,
        re.IGNORECASE,
    )
    for event_name, handler_name in registered:
        if not re.search(
            r"(?im)^\s*Event\s+" + re.escape(handler_name) + r"\s*\(",
            player,
        ):
            errors.append(f"registered event {event_name} has no handler {handler_name}")

    for required in [
        "RIP17_ExternalSceneStart",
        "RIP17_ExternalSceneEnd",
        "RIP17_DownedPoseSettled",
        "RIP17_RequestSafeRecovery",
    ]:
        if required not in player:
            errors.append(f"player controller missing required event contract: {required}")

if "RIP17_NativeBridge.psc" in sources:
    bridge = sources["RIP17_NativeBridge.psc"]
    for token in [
        "GetPlayerState() Global Native",
        "IsSafeRecoveryReady() Global Native",
        "RequestSafeRecovery() Global Native",
        "NotifyPlayerLoad() Global Native",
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
        "cCustomProfileValid",
    ]:
        if token not in settings:
            # The flag is named bCustomProfileValid in the actual Papyrus file.
            if token == "cCustomProfileValid" and "bCustomProfileValid" in settings:
                continue
            errors.append(f"missing profile contract: {token}")

    for token in [
        "fRecoveryDelaySeconds = 5.0",
        "fRecoveryHealthPercent = 100.0",
        "fLegacyInitialWaitSeconds = 10.0",
        "bLegacyOutEffectEnabled = False",
        "bLegacyInEffectEnabled = False",
        "bLegacyPostRecoveryGraceEnabled = False",
    ]:
        if token not in settings:
            errors.append(f"required default changed or missing: {token}")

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
