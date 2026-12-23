"""Which texture packs has Roblox really built? Reads only, needs no Studio turn (Studio open in Edit mode).

  python tools/studio/r55/pack_built.py                 the yard
  python tools/studio/r55/pack_built.py Level3 Level4   other floors (names under BlackwaterAuthoring)

Studio draws a pack from the source pictures, so a pack can look right there and still not be built on Roblox's side.
"""
import base64, json, re, sys, threading
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import studio_bridge as B

LIST = r'''
local SS = game:GetService("SerializationService")
local function pack(d)
	local s = buffer.tostring(SS:SerializeInstancesAsync({ d }))
	local p = s:find("TexturePackContent", 1, true)
	local id = p and s:sub(p, p + 140):match("rbxassetid://(%d+)")
	return id and #id > 9 and id or "0"
end
local seen, used, o = {}, {}, {}
for _, root in { ROOTS } do for _, d in workspace.BlackwaterAuthoring[root]:GetDescendants() do
	if d:IsA("SurfaceAppearance") then
		local k = d.ColorMap .. d.NormalMap .. d.RoughnessMap .. d.MetalnessMap
		if not seen[k] then seen[k] = true o[#o + 1] = d.Parent.Name:gsub(" ", "_") .. " " .. pack(d) end
	elseif d:IsA("BasePart") and d.MaterialVariant ~= "" then used[d.MaterialVariant] = true end
end end
for _, m in game:GetService("MaterialService"):GetDescendants() do
	if m:IsA("MaterialVariant") and used[m.Name] then o[#o + 1] = m.Name:gsub(" ", "_") .. " " .. pack(m) end
end
return table.concat(o, "\n")
'''
WANT = base64.b64encode(json.dumps([{"format": "ktx2", "majorVersion": "8", "fidelity": "AEA="}], separators=(",", ":")).encode()).decode().replace("=", "%3D")
END = f"?contentRepresentationPriorityList={WANT}&doNotFallbackToBaselineRepresentation=true"


def ask(rows, out):
    b = B.Bridge(timeout=40)
    sid = b.studio_id("Game")
    for name, pid in rows:
        if pid == "0":
            out[name, pid] = "NO SAVED PACK (or its id could not be read)"
            continue
        for _ in range(3):
            t = b.tool("open_cloud_invoke", {"studio_id": sid, "method": "GET", "endpoint": f"/asset-delivery-api/v1/assetId/{pid}{END}"})[1]
            m = re.search(r'"code":(\d+)', t)
            out[name, pid] = "built" if '"location"' in t else "not built yet" if m and m[1] == "406" else "no answer: " + t[-80:]
            if not out[name, pid].startswith("no answer"):
                break
    b.close()


b = B.Bridge(timeout=60)
ok, text, _ = b.tool("execute_luau", {"studio_id": b.studio_id("Game"), "datamodel_type": "Edit", "code": LIST.replace("ROOTS", ", ".join('"%s"' % x for x in sys.argv[1:] or ["SurfaceYard"]))})
b.close()
if not ok:
    raise SystemExit(text)
rows = [tuple(x.split()) for x in text.splitlines() if len(x.split()) == 2]
out = {}
jobs = [threading.Thread(target=ask, args=(rows[k::4], out)) for k in range(4)]
[j.start() for j in jobs]
[j.join() for j in jobs]
for (name, pid), state in sorted(out.items(), key=lambda e: e[1]):
    if state != "built":
        print(f"{state:16} {name} {pid}")
print(f"{sum(s == 'built' for s in out.values())} of {len(rows)} built")
