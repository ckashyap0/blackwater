-- Viewport checks for the friendly Floor 4 encounter. 0 clear, 1 in view, 2 staring.
local Sight={}
local report=script:WaitForChild("Report")
local nextSample=setmetatable({},{__mode="k"})
local samples={Vector3.new(0,6.9,-.4),Vector3.new(0,5,0),Vector3.new(-1,5.6,0),Vector3.new(1,5.6,0),Vector3.new(0,3,0),Vector3.new(0,.55,0)}
local function reading(model,cam,player)
 local origin=cam.CFrame.Position
 local cf=model.PrimaryPart.CFrame
 local params=RaycastParams.new()
 params.FilterType=Enum.RaycastFilterType.Exclude
 params.FilterDescendantsInstances={model,cam,player.Character}
 params.RespectCanCollide=true
 local level=0
 for _,offset in samples do
  local p=cf*offset
  local point,on=cam:WorldToViewportPoint(p)
  if on and point.Z>0 then
   local hit=workspace:Raycast(origin,p-origin,params)
   if not hit or hit.Instance.Transparency>.55 or (hit.Position-p).Magnitude<.2 then
    level=1
    local delta=Vector2.new(point.X,point.Y)-cam.ViewportSize*.5
    if delta.Magnitude<=cam.ViewportSize.Y*.16 then return 2 end
   end
  end
 end
 return level
end
local function glow(model,s,cam,at)
 local elapsed=workspace:GetServerTimeNow()-at
 if elapsed<0 then return end
 local head=s.bones.Head
 if not head then return end
 if not s.exitEyes then
  s.exitEyes={}
  for _,side in {-1,1} do
   local dot=Instance.new("Part")
   dot.Name="ExitGlint";dot.Shape=Enum.PartType.Ball;dot.Anchored=true
   dot.CanCollide=false;dot.CanTouch=false;dot.CanQuery=false;dot.CastShadow=false
   dot.Material=Enum.Material.Neon;dot.Color=Color3.fromRGB(255,210,150)
   dot.Size=Vector3.new(.087,.08,.066)
   dot.Transparency=1;dot.Parent=model
   local light=Instance.new("PointLight");light.Color=dot.Color;light.Range=2.4;light.Brightness=0;light.Parent=dot
   s.exitEyes[side]=dot
  end
 end
 local strength=math.clamp(elapsed/.15,0,1)*math.clamp((.84-elapsed)/.17,0,1)
 for side,dot in s.exitEyes do
  dot.CFrame=head.TransformedWorldCFrame*CFrame.new(side*.139,.476,-.531)
  dot.Transparency=1-strength;dot.PointLight.Brightness=1.15*strength
 end
 if elapsed>.52 then
  for _,v in model:GetChildren() do
   if v:IsA("MeshPart") then v.LocalTransparencyModifier=math.clamp((elapsed-.52)/.11,0,1) end
  end
 end
end
function Sight.Step(model,s,player,cam)
 if not cam or not model.PrimaryPart then return end
 local at=model:GetAttribute("BWExitAt")
 if at then glow(model,s,cam,at);return end
 local now=os.clock()
 if now<(nextSample[model] or 0) then return end
 nextSample[model]=now+.12
 local level=reading(model,cam,player)
 report:FireServer(model,level)
end
return Sight
