-- Floor 5. SinkCurve is authoritative for the shallow open-drain film.
local Shared=game.ReplicatedStorage.Game.Shared
local Curve=require(Shared.Utilities.SinkCurve)
local Perf=require(Shared.Utilities.MobilePerf)
local Sink={}
local function bind(m)
 local tip=m:FindFirstChild("FlowStart",true)
 local target=m:FindFirstChild("FlowTarget")
 local water=m:FindFirstChild("BlackWater")
 if not (tip and target and water and target:FindFirstChild("FlowEnd") and target:FindFirstChild("BasinDrain")) then return end
 local top=target:FindFirstChild("FlowTop") or Instance.new("Attachment")
 top.Name="FlowTop";top.Parent=target
 local s={tip=tip,top=top,impact=target.FlowEnd,drain=target.BasinDrain,
  water=water,size=water.Size,bottom=target.BasinDrain.WorldPosition.Y-.028,depth=water:GetAttribute("MaxDepth"),
  stream=tip.Parent:FindFirstChild("Stream"),glint=tip.Parent:FindFirstChild("StreamGlint"),
  sound=m:FindFirstChild("RunningWater",true),splash=m:FindFirstChild("Splash",true),
  handles={},turn=0,flow=0,front=0,tail=1}
 for _,beam in {s.stream,s.glint} do
  beam.Attachment0=top;beam.Attachment1=s.impact;beam.FaceCamera=true
  beam.CurveSize0=0;beam.CurveSize1=0
 end
 s.stream.Color=ColorSequence.new(Color3.fromRGB(33,43,43),Color3.fromRGB(64,76,75))
 s.stream.Transparency=NumberSequence.new(.19)
 s.glint.Color=ColorSequence.new(Color3.fromRGB(164,182,181))
 s.glint.Transparency=NumberSequence.new(.48)
 s.glint.TextureSpeed=3.6
 water.Material=Enum.Material.SmoothPlastic;water.Color=Color3.fromRGB(27,39,39)
 water.Shape=Enum.PartType.Cylinder;water.CastShadow=false;water.Reflectance=.09
 local swirl=Instance.new("Texture")
 swirl.Name="SurfaceFlow";swirl.Texture="rbxasset://textures/particles/smoke_main.dds"
 swirl.Face=Enum.NormalId.Right;swirl.Color3=Color3.fromRGB(129,148,144)
 swirl.StudsPerTileU=.67;swirl.StudsPerTileV=.47;swirl.Transparency=1;swirl.Parent=water;s.swirl=swirl
 for _,h in m:GetDescendants() do
  if h:IsA("Model") and h:GetAttribute("PivotFrame") then
   table.insert(s.handles,{model=h,frame=h:GetPivot(),sign=h.Name=="HotHandle" and 1 or -1})
  end
 end
 if s.splash then
  s.splash.Acceleration=Vector3.new(0,-35,0)
  s.splash.Speed=NumberRange.new(1.4,3.1);s.splash.SpreadAngle=Vector2.new(58,58)
  s.splash.Lifetime=NumberRange.new(.07,.16);s.splash.Size=NumberSequence.new(.034,0)
  s.splash.Color=ColorSequence.new(Color3.fromRGB(163,184,183))
 end
 return s
end
local function pool(s,level,t)
 local w=s.water
 local spread=math.sqrt(level)
 local d=s.drain.WorldPosition
 local depth=s.depth*level
 local alpha=math.clamp(level*5,0,1)
 w.Transparency=1-.55*alpha
 s.swirl.Transparency=1-.18*alpha
 if level>0 then
  local thickness=math.max(.006,depth)
  local offset=s.tip.WorldPosition-d
  local shift=math.max(spread*.32,s.flow*(1-spread)*.84)
  local radius=.065+(s.size.X*.44-.065)*spread
  local centre=Vector3.new(d.X+offset.X*shift,s.bottom+thickness/2,d.Z+offset.Z*shift)
  w.Size=Vector3.new(thickness,2*radius,2*radius)
  w.CFrame=CFrame.new(centre)*CFrame.Angles(0,0,math.pi/2)
  s.swirl.OffsetStudsU=math.sin(t*2)*.045;s.swirl.OffsetStudsV=(t*.19)%.47
 end
 return s.bottom+depth
end
local function pour(s,on,t,dt,y)
 local origin=s.tip.WorldPosition
 local height=math.max(.01,origin.Y-y)
 local v,g=3.6,35
 local flight=(math.sqrt(v*v+2*g*height)-v)/g
 if on then
  if s.tail>=1 then s.front=0 end
  s.tail=0
 else s.tail=math.min(1,s.tail+dt/flight) end
 s.front=math.min(1,s.front+dt/flight)
 local live=s.tail<s.front
 local function point(u)
  local a=u*flight
  return origin-Vector3.yAxis*(v*a+.5*g*a*a)
 end
 s.top.WorldPosition=point(s.tail);s.impact.WorldPosition=point(s.front)
 s.flow+=((on and 1 or 0)-s.flow)*(1-math.exp(-dt*9))
 local width=(s.depth>.06 and .096 or .082)*(.34+.66*s.flow)*(1+.025*math.sin(t*14))
 for _,b in {s.stream,s.glint} do
  local base=b==s.stream and width or width*.27
  b.Enabled=live
  b.Width0=base*math.sqrt(v/(v+g*flight*s.tail))
  b.Width1=base*math.sqrt(v/(v+g*flight*s.front))
 end
 if s.splash then
  local hit=live and s.front>=1
  s.splash.Enabled=hit
  Perf.SetRate(s.splash,hit and 39*s.flow or 0)
 end
 if s.sound then
  s.sound.Volume+=((live and .48 or 0)-s.sound.Volume)*(1-math.exp(-dt*6))
  if s.sound.Volume>.01 then
   if not s.sound.IsPlaying then s.sound:Play() end
  elseif s.sound.IsPlaying then s.sound:Stop() end
 end
end
function Sink.Step(owner,m,t,dt)
 owner._sinks=owner._sinks or setmetatable({},{__mode="k"})
 local s=owner._sinks[m]
 if not s then s=bind(m);if not s then return end;owner._sinks[m]=s end
 local on=m:GetAttribute("WaterOn")==true
 local level=Curve.FromModel(m,t)
 if s.idle and not on and level==0 then return end
 local surface=pool(s,level,t)
 pour(s,on,t,dt,surface)
 s.turn+=((on and 1 or 0)-s.turn)*(1-math.exp(-dt*9))
 for _,h in s.handles do
  h.model:PivotTo(h.frame*CFrame.Angles(h.sign*s.turn*math.pi/2,0,0))
 end
 s.idle=not on and s.tail>=1 and level==0 and s.turn<.0001 and (not s.sound or not s.sound.IsPlaying)
end
return Sink