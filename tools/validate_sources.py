#!/usr/bin/env python3
"""Static guardrails for RIP 1.7 sources. This is not a Papyrus compiler."""
from pathlib import Path
import re, sys

ROOT = Path(__file__).resolve().parents[1]
SRC = ROOT / "Data" / "Scripts" / "Source"
FILES = ["RIP16_Settings.psc", "RIP16_MCM.psc", "RIP16_PlayerController.psc"]
errors = []
for name in FILES:
    p = SRC / name
    if not p.is_file():
        errors.append(f"missing source: {p}")
        continue
    text = p.read_text(encoding="utf-8-sig")
    if not re.search(r"(?im)^\s*Scriptname\s+" + re.escape(name[:-4]) + r"\b", text):
        errors.append(f"{name}: script name does not match file name")
    if not text.rstrip().endswith("EndEvent") and not text.rstrip().endswith("EndFunction"):
        errors.append(f"{name}: unexpected file ending")
player = (SRC / "RIP16_PlayerController.psc").read_text(encoding="utf-8-sig")
for bad in ["SetUnconscious(", "SetPlayerAIDriven(", "PushActorAway(", "ToggleImmortalMode", "ToggleDetection", "Resurrect("]:
    if bad.lower() in player.lower():
        errors.append(f"unsafe legacy call in player controller: {bad}")
if re.search(r"(?im)^\s*Event\s+OnDying\b", player):
    errors.append("OnDying must not be used as the lethal-prevention mechanism")
settings = (SRC / "RIP16_Settings.psc").read_text(encoding="utf-8-sig")
for token in ["ApplyModernPreset", "ApplyLegacy15Preset", "SaveCurrentAsCustom", "LoadCustomProfile", "iProfileSchemaVersion"]:
    if token not in settings:
        errors.append(f"missing profile contract: {token}")
mcm = (SRC / "RIP16_MCM.psc").read_text(encoding="utf-8-sig")
for page in ["Profiles", "General", "Health", "Ragdoll & Recovery", "Killmoves", "Compatibility", "Legacy Options", "Debug"]:
    if f'"{page}"' not in mcm:
        errors.append(f"missing MCM page: {page}")
if "OPTION_FLAG_DISABLED" not in mcm or "Legacy outgoing visual" not in mcm or "Legacy incoming visual" not in mcm:
    errors.append("blue-aura-related legacy visual options must remain locked pending audit")
if errors:
    print("\n".join("FAIL: " + e for e in errors))
    sys.exit(1)
print("PASS: source inventory and safety guardrails (static checks only)")
print("NOTE: this does not compile Papyrus, validate an ESP, build a DLL, or test Skyrim.")
