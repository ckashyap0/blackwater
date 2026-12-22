"""Offline manifest comparison. Optionally pass the JSON from R53_pipe_snapshot.luau."""
from pathlib import Path
import json
import re
import sys

config = Path(__file__).resolve().parents[1] / "places/game/src/ReplicatedStorage/Game/Shared/Config"
text = (config / "FloorTextureManifest.luau").read_text(encoding="utf-8")
floors = {}
for name in ("Level2", "Level3", "Level4", "Level5"):
    rows = re.findall(r"\b" + name + r"\s*=\s*\{([^}]*)\}", text)
    if len(rows) != 1:
        raise ValueError(f"Expected a single {name} table")
    floors[name] = set(re.findall(r"rbxassetid://(\d+)", rows[0]))
    if not floors[name]:
        raise ValueError(f"Empty manifest for {name}")

# First Edit observation. Metalness IDs were not recorded.
baseline = {
    "BW5_P_PaintGrey": ("75285151370630", "125483026191785", "95644970768065"),
    "BW3_PipeBlue": ("114753993522269", "118720299070582", "103662150891136"),
    "BW5_P_PaintRed": ("89231615643469", "121537167050000", "79990777582570"),
}
channels = ("ColorMap", "NormalMap", "RoughnessMap", "MetalnessMap")
snap = json.loads(Path(sys.argv[1]).read_text(encoding="utf-8-sig")) if len(sys.argv) > 1 else None
if snap is not None:
    from R53_pipe_validate import validate
    validate(snap)
    print("Capture UTC", snap["capturedUTC"], "opening version", snap["version"])
print("Snapshot" if snap is not None else "Historical IDs only")
if snap is not None and "variants" in snap:
    print("place/version", snap["place"], snap["version"], snap["lighting"])
    print("areas", snap["areas"], "duplicates", snap["duplicates"], "shared normal", snap["sharedNormal"])
    for group in snap["groups"]:
        key = group["variant"]
        result = ("no variant" if not key else "duplicate" if key in snap["duplicates"]
                  else "missing" if key not in snap["variants"]
                  else "match" if group["material"] == snap["variants"][key]["base"] else "mismatch")
        print("GROUP", result, group)
    for key, item in snap["variants"].items():
        print("VARIANT", key, item["base"], item["tile"])
        snap[key] = item["maps"]
print("variant channel asset Level2 Level3 Level4 Level5 fetch changed")
for name, ids in baseline.items():
    if snap is not None and name not in snap:
        print(name, "missing or ambiguous")
        continue
    for i, channel in enumerate(channels):
        previous = ids[i] if i < len(ids) else ""
        value = snap[name][channel] if snap is not None else previous
        asset = value.removeprefix("rbxassetid://")
        if asset and not re.fullmatch(r"[0-9]+", asset):
            raise ValueError(f"Unexpected ID for {name} {channel}")
        state = snap["status"].get(value, "unknown") if snap is not None else "unknown"
        changed = str(previous != asset) if previous and snap is not None else "-"
        print(name, channel, asset or "-", *[int(asset in x) if asset else "-" for x in floors.values()], state, changed)
