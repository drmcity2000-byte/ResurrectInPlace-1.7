#!/usr/bin/env python3
"""Transform the serialized original ESP into the RIP 1.7 Quest layout."""
from pathlib import Path
import sys
import yaml

if len(sys.argv) != 2:
    raise SystemExit("usage: prepare_plugin_yaml.py <Spriggit plugin directory>")

root = Path(sys.argv[1])
quest_path = root / "Quests" / "Resurrect_Quest - 000803_Resurrect in Place.esp.yaml"
tracker_path = root / "MagicEffects" / "Resurrect_Tracker - 000804_Resurrect in Place.esp.yaml"
header_path = root / "RecordData.yaml"

def load(path):
    if not path.is_file():
        raise SystemExit(f"required serialized record missing: {path}")
    with path.open("r", encoding="utf-8-sig") as f:
        return yaml.safe_load(f)

def save(path, data):
    with path.open("w", encoding="utf-8", newline="\n") as f:
        yaml.safe_dump(data, f, sort_keys=False, allow_unicode=True, width=120)

header = load(header_path)
masters = [item["Master"] for item in header["ModHeader"]["MasterReferences"]]
if masters != ["Skyrim.esm", "Update.esm", "Dawnguard.esm"]:
    raise SystemExit(f"unexpected master list: {masters}")
if "Small" not in header["ModHeader"].get("Flags", []):
    raise SystemExit("original ESL Small flag missing")

quest = load(quest_path)
aliases = quest.get("Aliases", [])
player_aliases = [a for a in aliases if a.get("Name") == "PlayerRef"]
if len(player_aliases) != 1 or player_aliases[0].get("ForcedReference") != "000014:Skyrim.esm":
    raise SystemExit("original PlayerRef forced alias is missing or changed")
player_aliases[0].pop("Spells", None)

quest["VirtualMachineAdapter"] = {
    "Scripts": [
        {"Name": "RIP16_Settings", "Properties": []},
        {
            "Name": "RIP16_PlayerController",
            "Properties": [{
                "MutagenObjectType": "ScriptObjectProperty",
                "Name": "Settings",
                "Object": "000803:Resurrect in Place.esp",
            }],
        },
        {
            "Name": "RIP16_MCM",
            "Properties": [{
                "MutagenObjectType": "ScriptObjectProperty",
                "Name": "Settings",
                "Object": "000803:Resurrect in Place.esp",
            }],
        },
    ]
}
save(quest_path, quest)

tracker = load(tracker_path)
old_adapter = tracker.pop("VirtualMachineAdapter", None)
if old_adapter is None:
    raise SystemExit("old tracker MGEF script attachment was not found")
old_names = [s.get("Name") for s in old_adapter.get("Scripts", [])]
if "PlayerResurrectionTrackingScript" not in old_names:
    raise SystemExit(f"unexpected old tracker MGEF scripts: {old_names}")
save(tracker_path, tracker)

idle_dir = root / "IdleAnimations"
idle_count = len(list(idle_dir.glob("*.yaml"))) if idle_dir.exists() else 0
if idle_count != 20:
    raise SystemExit(f"expected all 20 original IDLE overrides; found {idle_count}")

check = load(quest_path)
scripts = check["VirtualMachineAdapter"]["Scripts"]
names = [s["Name"] for s in scripts]
if names != ["RIP16_Settings", "RIP16_PlayerController", "RIP16_MCM"]:
    raise SystemExit(f"unexpected Quest script order: {names}")
for name in ["RIP16_PlayerController", "RIP16_MCM"]:
    properties = scripts[names.index(name)].get("Properties", [])
    prop = next((p for p in properties if p.get("Name") == "Settings"), None)
    if prop is None or prop.get("Object") != "000803:Resurrect in Place.esp":
        raise SystemExit(f"{name}.Settings link is invalid")

print("PASS: plugin YAML prepared for RIP 1.7")
print(f"Quest scripts: {', '.join(names)}")
print("PlayerRef alias retained; obsolete tracker spell removed")
print("Old PlayerResurrectionTrackingScript detached from tracker MGEF")
print(f"Original vanilla IDLE overrides retained: {idle_count}")
print("Master list and ESL Small flag preserved.")
