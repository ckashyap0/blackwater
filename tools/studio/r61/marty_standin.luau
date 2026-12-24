-- picture only (Client): a still copy of Marty in the hall, on this screen alone
local old=workspace:FindFirstChild("BWMartyPic") if old then old:Destroy() end
local src=game.ReplicatedStorage.MartyStages:FindFirstChild("GreyRig") if not src then return "no rig" end
src.Archivable=true local m=src:Clone() m.Name="BWMartyPic"
for _,p in m:GetDescendants() do if p:IsA("BasePart") then p.Anchored=true p.CanCollide=false elseif p:IsA("BaseScript") then p:Destroy() end end
m.Parent=workspace
local out={}
local rp=RaycastParams.new() rp.FilterDescendantsInstances={m}
local hit=workspace:Raycast(Vector3.new(-3,14,-150),Vector3.new(0,-30,0),rp)
local y=hit and hit.Position.Y or 7
m:PivotTo(CFrame.lookAt(Vector3.new(-3,y+20,-150),Vector3.new(-3,y+20,-88)))
local cf,sz=m:GetBoundingBox() m:PivotTo(m:GetPivot()+Vector3.new(0,y-(cf.Position.Y-sz.Y/2),0))
return "floor "..y.." size "..tostring(sz)
