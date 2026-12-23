"""Depth picture of a spot in the Edit place, seen along -Z, with no Studio view: rays against the real meshes, not collision boxes.
Round Cylinder parts are treated as boxes: right on their centre line only.
python tools/studio/r59/front_map.py <x0> <x1> <y0> <y1> <z_from> <depth> <step> <out.png>"""
import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(__file__), ".."))
from studio_bridge import Bridge
from PIL import Image, ImageDraw
x0, x1, y0, y1, zf, dep, st = map(float, sys.argv[1:8])
LUA = """local AS=game:GetService('AssetService') local x0,x1,y0,y1,zf,dep,st=%f,%f,%f,%f,%f,%f,%f
local L=workspace.BlackwaterAuthoring.Level3 local W=math.floor((x1-x0)/st) local H=math.floor((y1-y0)/st) local best,who,names={}, {}, {}
local c=Vector3.new((x0+x1)/2,(y0+y1)/2,zf-dep/2) local he=Vector3.new(x1-x0,y1-y0,dep)/2
for _,p in L:GetDescendants() do if p:IsA('BasePart') and p.Transparency<.9 then
 local r=p.ExtentsSize/2 local cf,s=p.CFrame,p.Size/2 local rx=math.abs(cf.RightVector.X)*s.X+math.abs(cf.UpVector.X)*s.Y+math.abs(cf.LookVector.X)*s.Z local ry=math.abs(cf.RightVector.Y)*s.X+math.abs(cf.UpVector.Y)*s.Y+math.abs(cf.LookVector.Y)*s.Z local rz=math.abs(cf.RightVector.Z)*s.X+math.abs(cf.UpVector.Z)*s.Y+math.abs(cf.LookVector.Z)*s.Z
 local d=p.Position-c if math.abs(d.X)<he.X+rx and math.abs(d.Y)<he.Y+ry and math.abs(d.Z)<he.Z+rz then
  local em,k if p:IsA('MeshPart') then local ok,e=pcall(function() return AS:CreateEditableMeshAsync(p.MeshContent) end) if ok then em=e k=p.Size/p.MeshSize end end
  table.insert(names,p.Name) local id=#names local rp=RaycastParams.new() 
  local m0,m1=math.max(0,math.floor((p.Position.X-rx-x0)/st)),math.min(W-1,math.ceil((p.Position.X+rx-x0)/st)) local n0,n1=math.max(0,math.floor((y1-p.Position.Y-ry)/st)),math.min(H-1,math.ceil((y1-p.Position.Y+ry)/st))
  for r=n0,n1 do for q=m0,m1 do local w=Vector3.new(x0+(q+.5)*st,y1-(r+.5)*st,zf) local a=p.CFrame:PointToObjectSpace(w) local b=p.CFrame:PointToObjectSpace(w-Vector3.new(0,0,dep)) local z
   if em then local f,pt=em:RaycastLocal(a/k,(b-a)/k) if f then z=(p.CFrame:PointToWorldSpace(pt*k)).Z end
   elseif not p:IsA('MeshPart') then local dir=b-a local t0,t1=0,1 for _,ax in {'X','Y','Z'} do if math.abs(dir[ax])<1e-6 then if math.abs(a[ax])>s[ax] then t0=2 end else local u,v=(-s[ax]-a[ax])/dir[ax],(s[ax]-a[ax])/dir[ax] if u>v then u,v=v,u end t0=math.max(t0,u) t1=math.min(t1,v) end end if t0<=t1 then z=zf-dep*t0 end end
   local i=r*W+q if z and z>(best[i] or -1e9) then best[i]=z who[i]=id end end if r%%8==0 then task.wait() end end
  if em then em:Destroy() end end end end
local o={} for i=0,W*H-1 do o[i+1]=best[i] and (who[i]..':'..math.floor((zf-best[i])*1000)) or '' end return 'OK'..W..'|'..H..'|'..table.concat(names,',')..'|'..table.concat(o,';')""" % (x0, x1, y0, y1, zf, dep, st)
b = Bridge(); sid = b.studio_id("Game"); ok, t, _ = b.tool("execute_luau", {"studio_id": sid, "datamodel_type": "Edit", "code": LUA}, 200); b.close(); t = t.strip()
if not t.startswith("OK"): print(t[:600]); sys.exit(1)
W, H, names, data = t[2:].split("|"); W, H = int(W), int(H); names = names.split(",")
S = max(1, 900 // W); im = Image.new("RGB", (W * S, H * S)); d = ImageDraw.Draw(im); seen = {}
PAL = [(230,80,80),(80,180,230),(90,210,110),(230,200,70),(200,110,220),(240,150,60),(150,150,240),(110,220,200),(200,200,200),(240,130,170)]
for i, s in enumerate(data.split(";")):
    if s:
        k, z = map(int, s.split(":")); seen.setdefault(k, []).append((i, z)); f = 1 - .75 * z / 1000 / dep; c = PAL[k % 10]
        d.rectangle([i % W * S, i // W * S, i % W * S + S, i // W * S + S], fill=tuple(int(v * f) for v in c))
for k, v in seen.items():
    xs = [x0 + (i % W + .5) * st for i, _ in v]; ys = [y1 - (i // W + .5) * st for i, _ in v]; zs = [zf - z / 1000 for _, z in v]
    print(PAL[k % 10], names[k - 1], "x %.2f..%.2f y %.2f..%.2f z %.3f..%.3f n%d" % (min(xs), max(xs), min(ys), max(ys), min(zs), max(zs), len(v)))
for g in range(int(x0), int(x1) + 1): d.text(((g - x0) / st * S, 0), str(g), fill=(255, 255, 255))
for g in range(int(y0), int(y1) + 1): d.text((0, (y1 - g) / st * S), str(g), fill=(255, 255, 255))
im.save(sys.argv[8])
