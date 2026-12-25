"""The crew car's black wet glass on the eight ParkedCars of the approach road (Edit mode, needs the Studio turn; can run twice).

  python tools/studio/r65/apply_parked.py [--dry | --undo | --undo --dry]
--undo puts the eight old cars back, each at the place of its twin (then rebuild WarmHolders and save).
Same steps as apply_drive.py car: solid black glass, seats out (nobody sees them any more), a plain black lining.
The eight old cars go to ServerStorage.BackupR65.Replaced_ParkedCars first.
"""
import sys

sys.path.insert(0, "tools/studio")
import studio_bridge as sb

CODE = """
local DRY=%s
local SS=game:GetService('ServerStorage')
local cars={}
for _,d in workspace.BlackwaterAuthoring.SurfaceYard['16_Approach'].CarPark:GetDescendants()do if d.Name=='ParkedCar' and d:IsA('Model')then table.insert(cars,d)end end
assert(#cars==8,'expected 8 cars, found '..#cars)
assert(game.MaterialService:FindFirstChild('BW_CarGlassWet',true),'glass material missing')
local bak=assert(SS:FindFirstChild('BackupR65'),'no backup folder')
if not DRY and not bak:FindFirstChild('Replaced_ParkedCars')then
 local f=Instance.new('Folder');f.Name='Replaced_ParkedCars';f:SetAttribute('BackupOf','SurfaceYard.16_Approach.CarPark, 8 ParkedCar')
 for _,c in cars do c:Clone().Parent=f end;f.Parent=bak
end
local g,s,i=0,0,0
for _,c in cars do
 local glass,seats,inside=c:FindFirstChild('Car_Glass',true),c:FindFirstChild('Car_Seats',true),c:FindFirstChild('Car_Interior',true)
 if glass then g+=1;if not DRY then
  glass.Material=Enum.Material.SmoothPlastic;glass.MaterialVariant='BW_CarGlassWet';glass.Color=Color3.new(1,1,1);glass.Transparency=0;glass.Reflectance=0;glass:SetAttribute('R65Black',true)end end
 if seats then s+=1;if not DRY then seats:Destroy()end end
 if inside then i+=1;if not DRY then
  for _,d in inside:GetChildren()do if d:IsA('SurfaceAppearance')or d:IsA('Decal')then d:Destroy()end end
  inside.Material=Enum.Material.SmoothPlastic;inside.MaterialVariant='';inside.Color=Color3.new(0,0,0);inside.Reflectance=0;inside:SetAttribute('R65Black',true)end end
end
return ('%%s: %%d cars, glass %%d, seats out %%d, lining %%d'):format(DRY and 'dry' or 'done',#cars,g,s,i)
""" % ("true" if "--dry" in sys.argv else "false")

UNDO = """
local DRY=%s
local f=assert(game.ServerStorage.BackupR65:FindFirstChild('Replaced_ParkedCars'),'no backup');local old=f:GetChildren();assert(#old==8,'backup holds '..#old)
local now={}
for _,d in workspace.BlackwaterAuthoring.SurfaceYard['16_Approach'].CarPark:GetDescendants()do if d.Name=='ParkedCar' and d:IsA('Model')then table.insert(now,d)end end
assert(#now==8,'expected 8 cars, found '..#now)
local pair={}
for _,o in old do
 for _,c in now do if not pair[c] and (c:GetPivot().Position-o:GetPivot().Position).Magnitude<.05 then pair[c]=o;break end end
end
local n=0;for _ in pair do n+=1 end;assert(n==8,'only '..n..' cars match their backup, nothing changed')
if not DRY then for c,o in pair do local k=o:Clone();k.Parent=c.Parent;c:Destroy()end end
return (DRY and 'dry: ' or 'done: ')..n..' old cars '..(DRY and 'match' or 'back')
""" % ("true" if "--dry" in sys.argv else "false")
if "--undo" in sys.argv:
    CODE = UNDO

b = sb.Bridge(120)
print(b.tool("execute_luau", dict(studio_id=b.studio_id("Game"), code=CODE, datamodel_type="Edit", timeout=50))[1])
b.close()
