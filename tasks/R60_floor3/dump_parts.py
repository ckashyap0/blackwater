"""R60, Edit, reads only: every part, light, label and decal of Floor 3 -> parts.jsonl, lights.csv, texts.csv in the scratch folder given.
python tasks/R60_floor3/dump_parts.py <outdir>"""
import os, sys, time
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "tools", "studio"))
from studio_bridge import Bridge
OUT = sys.argv[1]; os.makedirs(OUT, exist_ok=True)
LUA = r"""
local A,B=%d,%d local H=game:GetService('HttpService')
local L=workspace.BlackwaterAuthoring.Level3 local all=L:GetDescendants() local out={''} local size,stopAt=0,nil local ins=table.insert local table={insert=function(t,v) size+=#v+1 ins(t,v) end,concat=table.concat}
local function r(x) return math.floor(x*1000+.5)/1000 end
local function id(s) return s and tostring(s):match('%%d%%d%%d%%d+') or nil end
local function path(d) return (d:GetFullName():gsub('^.-Level3%%.','')) end
for i=A,#all do local d=all[i] if size>88000 then stopAt=i break end
 if d:IsA('BasePart') then local c={d.CFrame:GetComponents()} for k,v in c do c[k]=math.floor(v*10000+.5)/10000 end
  local o={t='P',i=i,p=path(d),c=d.ClassName,s={r(d.Size.X),r(d.Size.Y),r(d.Size.Z)},cf=c,col=d.Color:ToHex(),mat=d.Material.Name,tr=r(d.Transparency),cc=d.CanCollide or nil,sh=d.CastShadow or nil,rf=d.Reflectance>0 and r(d.Reflectance) or nil}
  if d.MaterialVariant~='' then o.mv=d.MaterialVariant end
  if d:IsA('Part') then o.shape=d.Shape.Name end
  if d:IsA('MeshPart') then o.m=id(d.MeshId) o.tx=id(d.TextureID) o.ds=d.DoubleSided or nil end
  local sm=d:FindFirstChildOfClass('SpecialMesh') if sm then o.sm=sm.MeshType.Name..':'..(id(sm.MeshId) or '') end
  local sa=d:FindFirstChildOfClass('SurfaceAppearance') if sa then o.sa={id(sa.ColorMap),id(sa.NormalMap),id(sa.RoughnessMap),id(sa.MetalnessMap)} o.sac=id(sa.ColorMap) or '' o.san=id(sa.NormalMap) or '' o.sar=id(sa.RoughnessMap) or '' o.sam=id(sa.MetalnessMap) or '' o.sa=nil o.alpha=sa.AlphaMode.Name o.tint=sa.Color:ToHex() end
  local ref=d:GetAttribute('Ref') if ref then o.ref=ref end
  local lab=d:GetAttribute('EHInteractionLabel') if lab then o.lab=lab end
  table.insert(out,H:JSONEncode(o))
 elseif d:IsA('Light') then local q=d.Parent local pos=q:IsA('Attachment') and q.WorldPosition or q:IsA('BasePart') and q.Position or Vector3.zero
  local dir=nil if (d:IsA('SpotLight') or d:IsA('SurfaceLight')) and q:IsA('BasePart') then dir=q.CFrame:VectorToWorldSpace(Vector3.FromNormalId(d.Face)) dir={r(dir.X),r(dir.Y),r(dir.Z)} end
  table.insert(out,H:JSONEncode({t='L',p=path(d),c=d.ClassName,pos={r(pos.X),r(pos.Y),r(pos.Z)},b=r(d.Brightness),rng=r(d.Range),ang=not d:IsA('PointLight') and d.Angle or nil,dir=dir,col=d.Color:ToHex(),sh=d.Shadows,en=d.Enabled}))
 elseif (d:IsA('TextLabel') or d:IsA('TextButton')) then local g=d:FindFirstAncestorWhichIsA('LayerCollector') local q=g and (g:IsA('SurfaceGui') or g:IsA('BillboardGui')) and (g.Adornee or g.Parent) local pos=q and q:IsA('BasePart') and q.Position or Vector3.zero
  table.insert(out,H:JSONEncode({t='T',p=path(d),x=d.Text,f=d.FontFace.Family:match('([%%w]+)%%.json') or '?',h=d.TextSize,sc=d.TextScaled,vis=d.Visible and g and g.Enabled,pos={r(pos.X),r(pos.Y),r(pos.Z)},s=q and q:IsA('BasePart') and {r(q.Size.X),r(q.Size.Y),r(q.Size.Z)} or nil,face=g and g:IsA('SurfaceGui') and g.Face.Name or nil}))
 elseif d:IsA('Decal') then table.insert(out,H:JSONEncode({t='D',p=path(d),c=d.ClassName,tx=id(d.Texture),face=d.Face.Name,tr=r(d.Transparency),col=d.Color3:ToHex()}))
 elseif d:IsA('Sound') then table.insert(out,H:JSONEncode({t='S',p=path(d),id=id(d.SoundId),v=r(d.Volume),rng=d.RollOffMaxDistance,loop=d.Looped,play=d.Playing}))
 elseif d:IsA('ParticleEmitter') then table.insert(out,H:JSONEncode({t='E',p=path(d),tx=id(d.Texture),rate=d.Rate,en=d.Enabled})) end
 if i%%200==0 then task.wait() end end
out[1]=#all..'|'..(stopAt or #all+1) return table.concat(out,'\n')"""
b = Bridge(timeout=110); sid = b.studio_id("Game"); n = 1; i = 1; STEP = 700; t0 = time.time(); k = 0
with open(os.path.join(OUT, "parts.jsonl"), "w", encoding="utf-8") as f:
    while i <= n:
        ok, t, _ = b.tool("execute_luau", {"code": LUA % (i, 0), "datamodel_type": "Edit", "studio_id": sid})
        if not ok: print("ERR", i, t[:300]); break
        lines = t.split("\n"); n, nxt = map(int, lines[0].strip().strip('"').split('|'))
        for l in lines[1:]:
            if l.startswith("{"): f.write(l + "\n"); k += 1
        if i == 1: print("first call chars", len(t), flush=True)
        i = nxt
print("descendants", n, "rows", k, "sec", round(time.time() - t0)); b.close()
