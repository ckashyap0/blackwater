"""R65: rain no longer falls inside the lift hall when you stand in or near a doorway. Exact-text edits on the LIVE Rain module.
  python tools/studio/r65/rain_patch.py check|apply LIVE_DIR      (LIVE_DIR holds Rain.luau as pulled from Studio)"""
import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(__file__), ".."))
from studio_bridge import Bridge

R = "game.ReplicatedStorage.Game.Shared.Utilities.Rain"
E = [(""" local cover,ground,t,on=0,nil,0,nil
""", """ local cover,ground,t,on=0,nil,0,nil
 -- (Dec 25, R65) the drops fall straight through roofs and the sheet hangs 16 studs ahead of the camera, so from a doorway
 -- it rained inside the lift hall. The sheet and the splashes now stay clear of that building's roof edge.
 local box,boxFrom=nil,nil
 local function findBox()
  if boxFrom and boxFrom.Parent then return end
  box,boxFrom=nil,nil
  local rt=workspace:FindFirstChild('Runtime');local yard=rt and rt:FindFirstChild('SurfaceYard',true);if not yard then return end
  local x0,x1,z0,z1=math.huge,-math.huge,math.huge,-math.huge
  for _,name in {'15_ShaftHall','02_ShaftHeadHouse'} do local m=yard:FindFirstChild(name);if m then for _,d in m:GetDescendants() do
   if d:IsA('BasePart') and (d.Parent.Name=='Roof' or string.find(d.Name,'Cladding',1,true)) then
    local c,s=d.CFrame,d.Size/2;local hx=math.abs(c.RightVector.X)*s.X+math.abs(c.UpVector.X)*s.Y+math.abs(c.LookVector.X)*s.Z
    local hz=math.abs(c.RightVector.Z)*s.X+math.abs(c.UpVector.Z)*s.Y+math.abs(c.LookVector.Z)*s.Z
    x0=math.min(x0,c.X-hx);x1=math.max(x1,c.X+hx);z0=math.min(z0,c.Z-hz);z1=math.max(z1,c.Z+hz)
   end end end end
  if x0<x1 then box,boxFrom={x0,x1,z0,z1},yard end
 end
 local function dry(c,p,half) -- c: where a square of rain (half its width) wants to be; p: the camera
  if not box then return c end
  local x0,x1,z0,z1=box[1]-half,box[2]+half,box[3]-half,box[4]+half
  if c.X<=x0 or c.X>=x1 or c.Z<=z0 or c.Z>=z1 then return c end
  -- outside, it goes to the side of the building you stand on; under the roof, to the nearest edge
  local out={box[1]-p.X,p.X-box[2],box[3]-p.Z,p.Z-box[4]};local side,far=1,out[1]
  for i=2,4 do if out[i]>far then side,far=i,out[i] end end
  if far<0 then local need={c.X-x0,x1-c.X,c.Z-z0,z1-c.Z};side=1;for i=2,4 do if need[i]<need[side] then side=i end end end
  if side==1 then return Vector3.new(x0,c.Y,c.Z) elseif side==2 then return Vector3.new(x1,c.Y,c.Z) elseif side==3 then return Vector3.new(c.X,c.Y,z0) end
  return Vector3.new(c.X,c.Y,z1)
 end
"""),
     ("sheet.CFrame=CFrame.new(((cover==2 and outside) or (p+ahead))+Vector3.new(0,24,0))",
      "sheet.CFrame=CFrame.new(dry((cover==2 and outside) or (p+ahead),p,25)+Vector3.new(0,24,0))"),
     ("  if t>.12 then t=0\n", "  if t>.12 then t=0;findBox()\n"),
     ("  if ground then floor.CFrame=CFrame.new(p.X+ahead.X*.3,ground+.12,p.Z+ahead.Z*.3) end",
      "  if ground then floor.CFrame=CFrame.new(dry(Vector3.new(p.X+ahead.X*.3,ground+.12,p.Z+ahead.Z*.3),p,25.5)) end")]
mode, live = sys.argv[1:3]
src = open(live + "/Rain.luau", encoding="utf-8", newline="").read()
old = src
for o, n in E:
    assert src.count(o) == 1, (src.count(o), o[:60])
    src = src.replace(o, n)
os.makedirs(live + "/new", exist_ok=True)
open(live + "/new/Rain.luau", "w", encoding="utf-8", newline="").write(src)
print(len(E), "edits fit,", len(src), "chars")
if mode == "apply":
    q = lambda s: "[====[\n" + s + "]====]"
    code = f"""local s={R} local bk=game.ServerStorage:FindFirstChild("BackupR65") if s.Source~={q(old)} then return "live text changed, stop" end
if not bk:FindFirstChild("Rain") then local v=Instance.new("StringValue") v.Name="Rain" v.Value=s.Source v:SetAttribute("BackupOf",s:GetFullName()) v.Parent=bk end
s.Source={q(src)} return "Rain "..#s.Source.." backup "..#bk.Rain.Value"""
    b = Bridge(60)
    try:
        r = b.tool("execute_luau", {"studio_id": b.studio_id("Game"), "datamodel_type": "Edit", "code": code})
        print(r[1])
    finally:
        b.close()
