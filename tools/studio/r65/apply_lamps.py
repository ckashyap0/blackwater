"""Round 2 of the crew car into Studio (Edit mode, needs the Studio turn, after apply_drive.py script).

  python tools/studio/r65/apply_lamps.py KITDIR [--dry]

KITDIR holds what bake_car.sh and kit_upload.py left: manifest.json, upmap.json. Replaces six parts of ArrivalCar with the
new ones, gives the body its glow mask, the glass its new maps, moves the lamp and tail light points into the lamps and
redraws the light on the road. The old car of round 1 goes to ServerStorage.BackupR65.Replaced_ArrivalCar_v1998 first.
"""
import json
import os
import sys

sys.path.insert(0, "tools/studio")
import kit_upload as k

folder = sys.argv[1]
man = json.load(open(os.path.join(folder, "manifest.json"), encoding="utf-8"))
up = json.load(open(os.path.join(folder, "upmap.json")))
glass = json.load(open("tools/studio/r65/carglass_ids.json"))


def lua(v):
    if v is None:
        return "nil"
    if isinstance(v, (int, float)):
        return repr(float(v))
    if isinstance(v, str):
        return json.dumps(v)
    if isinstance(v, list):
        return "{" + ",".join(map(lua, v)) + "}"
    return "{" + ",".join("[%s]=%s" % (json.dumps(a), lua(b)) for a, b in v.items() if b is not None) + "}"


def aid(f):
    v = up.get(f)
    return None if v in (None, "BLACK") else "rbxassetid://" + str(v)


# strengths and tints tried in Play at the parking place (25 December); the kit holds the first guess
GLOW = {"Car_Lights": (12, [1, .66, .32]), "Car_Tail": (4, [1, .1, .06]), "Car_Chrome": (5, [1, .8, .5]), "Car_Trim": (7, [1, .8, .5])}
rows = []
for m in man["meshes"]:
    t, rb = man["texture_sets"][m["texture_set"]]["maps"], m.get("roblox") or {}
    rows.append({"name": m["name"], "size": m["size_studs"], "at": m["bbox_centre_from_origin_roblox_studs"], "color": aid(t["Color"]),
                 "normal": aid(t["Normal"]), "rough": aid(t["Rough"]), "metal": aid(t["Metal"]), "mask": aid(rb.get("EmissiveMaskContent")),
                 "strength": GLOW.get(m["name"], (None,))[0], "tint": GLOW.get(m["name"], (None, None))[1]})
assert len(rows) == 6 and all(r["color"] and r["normal"] and r["rough"] for r in rows), rows
MAPS = {"Color": glass["CarGlassWet_Color.png"], "Normal": glass["CarGlassWet_Normal.png"], "Rough": glass["CarGlassWet_Roughness.png"]}

LUAU = """
local ROWS,MASK,MAPS=%s,%s,%s
local SS=game:GetService('ServerStorage')
local props=workspace.BlackwaterAuthoring.SurfaceYard['12_Props']
local car,root=props.ArrivalCar,props.ArrivalCar.CarRoot
local raw=assert(workspace:FindFirstChild('R65_CarFront'),'package missing')
local out={}
local bak=SS.BackupR65
if not bak:FindFirstChild('Replaced_ArrivalCar_v1998') then
 local b=car:Clone();b.Name='Replaced_ArrivalCar_v1998';b:SetAttribute('BackupOf',car:GetFullName());b.Parent=bak
end
for _,r in ROWS do
 local src=assert(raw:FindFirstChild(r.name,true),'mesh missing '..r.name)
 local old=assert(car:FindFirstChild(r.name,true),'old part missing '..r.name)
 local p=src:Clone();for _,c in p:GetChildren()do c:Destroy()end
 local k=p.Size.X/r.size[1]
 assert(math.abs(p.Size.Y/r.size[2]/k-1)<.03 and math.abs(p.Size.Z/r.size[3]/k-1)<.03,r.name..' scale is not uniform '..tostring(p.Size))
 p.Size=Vector3.new(r.size[1],r.size[2],r.size[3]);p.PivotOffset=CFrame.identity
 p.Anchored,p.CanCollide,p.CanTouch,p.CanQuery,p.CastShadow=old.Anchored,old.CanCollide,old.CanTouch,old.CanQuery,old.CastShadow
 p.CollisionFidelity=Enum.CollisionFidelity.Box;p.RenderFidelity=Enum.RenderFidelity.Precise
 p.TextureID,p.Material,p.Color='',old.Material,old.Color
 for n,v in old:GetAttributes()do p:SetAttribute(n,v)end
 for _,t in old:GetTags()do p:AddTag(t)end
 local at=CFrame.new(r.at[1],r.at[2],r.at[3]);p:SetAttribute('CarLocal',at);p.CFrame=root.CFrame*at
 local sa=Instance.new('SurfaceAppearance');sa.AlphaMode=Enum.AlphaMode.Overlay
 sa.ColorMap,sa.NormalMap,sa.RoughnessMap=r.color,r.normal,r.rough;if r.metal then sa.MetalnessMap=r.metal end
 if r.mask then sa.EmissiveMaskContent=Content.fromUri(r.mask);sa.EmissiveStrength=r.strength;sa.EmissiveTint=Color3.new(r.tint[1],r.tint[2],r.tint[3])end
 local was=old:FindFirstChildOfClass('SurfaceAppearance');if was then sa.Color=was.Color end
 sa.Parent=p;p.Name=r.name
 table.insert(out,r.name..' moved by '..string.format('%%.3f',(p.Position-old.Position).Magnitude)..' size '..tostring(p.Size))
 p.Parent=old.Parent;old:Destroy()
end
raw:Destroy()
local sa=car:FindFirstChild('Car_Body',true):FindFirstChildOfClass('SurfaceAppearance')
sa.EmissiveMaskContent=Content.fromUri(MASK);sa.EmissiveStrength=8;sa.EmissiveTint=Color3.new(1,.8,.5)
local v=game.MaterialService:FindFirstChild('BW_CarGlassWet',true)
v.ColorMap,v.NormalMap,v.RoughnessMap='rbxassetid://'..MAPS.Color,'rbxassetid://'..MAPS.Normal,'rbxassetid://'..MAPS.Rough
v.StudsPerTile=4
-- light points: the rear ones sit INSIDE the body, a hand behind the lid: outside it they mirror as a red patch on the lid,
-- from in there they only reach the bumper top under the lamp
local rig=car:FindFirstChild('LightRig',true);local inv=(rig:GetAttribute('CarLocal') or CFrame.identity):Inverse()
for _,a in rig:GetDescendants()do if a:IsA('Attachment') then
 local s=(inv:Inverse()*a.Position).X>=0 and 1 or -1
 if a.Name=='Head' then a.Position=inv*Vector3.new(s*2.42,2.13,-7.98)
 elseif a.Name=='Tail' then a.Position=inv*Vector3.new(s*2.72,1.9,7.62);local l=a:FindFirstChildOfClass('PointLight');if l then l.Range=3;l.Brightness=1.2 end end
end end
local mod=game.ReplicatedStorage.Game.Shared.Utilities.ArrivalDrive;local m=mod:Clone();m.Name='R65Tmp';m.Parent=mod.Parent
local ok,e=pcall(function()local n=0;for _ in require(m).RoadPools(car)do n+=1 end;return n end);m:Destroy()
table.insert(out,'road light beams '..tostring(e)..' ok '..tostring(ok))
local n=0;for _,d in car:GetDescendants()do if d:IsA('Beam')then n+=1 end end;table.insert(out,'beams on the car '..n)
return table.concat(out,'\\n')
""" % (lua(rows), lua(aid("Car_Body_Emissive2.png")), lua(MAPS))

if __name__ == "__main__":
    if "--dry" in sys.argv:
        print(len(LUAU), "characters,", len(rows), "parts, mask", aid("Car_Body_Emissive2.png"))
        sys.exit()
    c = k.Client(timeout=120)
    _, t = c.tool("list_roblox_studios", {})
    game = next(s["id"] for s in json.loads(t[t.find("{"):])["studios"] if s["name"].startswith("Game "))
    print(c.tool("insert_asset", {"assetId": str(up[man["kit"] + ".fbx"]), "assetName": "R65_CarFront", "assetType": "Model",
                                  "datamodel_type": "Edit", "parentPath": "game.Workspace", "studio_id": game})[1][:200])
    print(c.tool("execute_luau", {"code": LUAU, "datamodel_type": "Edit", "studio_id": game, "timeout": 100})[1])
    c.close()
