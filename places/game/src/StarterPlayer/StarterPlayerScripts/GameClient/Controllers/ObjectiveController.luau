--!nonstrict
local AuthoredGui=require(game.ReplicatedStorage.Game.Shared.Utilities.AuthoredGui)
local Scope=require(game.ReplicatedStorage.Game.Shared.Utilities.CleanupScope)
local Visibility=require(game.ReplicatedStorage.Game.Shared.Utilities.ObjectiveVisibility)
local HudScale=require(game.ReplicatedStorage.Game.Shared.Utilities.HudScale)
local Refs=require(game.ReplicatedStorage.Game.Shared.Utilities.FloorRefs)
local Reveal=require(game.ReplicatedStorage.Game.Shared.Utilities.HudReveal)
local Level5=require(game.ReplicatedStorage.Game.Shared.Config.Level5)
local Level4=require(game.ReplicatedStorage.Game.Shared.Config.Level4)
local Rooms=require(game.ReplicatedStorage.Game.Shared.Utilities.F4Rooms)
local Index=require(game.ReplicatedStorage.Game.Shared.Utilities.F4Index)
local Sources=require(game.ReplicatedStorage.Game.Shared.Utilities.ObjectiveSources)
-- The optional line under the main task while either spill is still on the floor
local MOP_LINE='Clean the Puddles (Optional)'
local Controller={};Controller.__index=Controller
function Controller.new(player,gui)return setmetatable({Name='ObjectiveController',Dependencies={'InputController'},_player=player,_gui=gui,_refresh=0},Controller)end
function Controller:Init(deps)
 self._scope=Scope.new();self._input=deps.InputController
 -- CoreUISafeInsets keeps this clear of BOTH device notches and Roblox's own top-bar
 -- icons automatically, on every platform. This replaces a previous hand-rolled
 -- positioning scheme that mixed DeviceSafeInsets (for the GUI) with GuiService's
 -- classic GetGuiInset() (for the math) -- two different inset systems -- which is why
 -- it was landing off-center, especially on mobile.
 -- authored in StarterGui.MaintenanceTasks (TaskBar > Heading, Objective, SideTask)
 local gui=AuthoredGui.Get(self._gui,'MaintenanceTasks');gui.Enabled=false;self._screen=gui
 local frame=gui:WaitForChild('TaskBar')
 self._label=frame:WaitForChild('Objective');self._label.Text=''
 self._side=frame:WaitForChild('SideTask');self._side.Text='';self._side.Visible=false
 -- (TaskBar is a vertical list: each line sits under the one before it and grows with its own
 -- text, so a long objective can never run over the optional line)
 -- every text and panel in the task bar, with its authored transparency, for the HUD fade-in
 self._fadeParts={}
 for _,d in {frame,table.unpack(frame:GetDescendants())}do
  if d:IsA('TextLabel')then table.insert(self._fadeParts,{d,'TextTransparency',d.TextTransparency})end
  if d:IsA('GuiObject')then table.insert(self._fadeParts,{d,'BackgroundTransparency',d.BackgroundTransparency})end
  if d:IsA('UIStroke')then table.insert(self._fadeParts,{d,'Transparency',d.Transparency})end
 end
 local scale,releaseScale=HudScale.Attach(frame,{referenceSize=Vector2.new(960,600),min=.6,max=1.15,consoleBoost=1.15});self._scope:Add(releaseScale)
 -- (R36) COLLAPSE: the chevron beside OBJECTIVE (authored TaskBar.Heading.Toggle) folds the objective lines
 -- away and brings them back; tap it on mobile, click it or press O on a computer. It starts open, and a
 -- player's choice holds for the rest of the session (player attribute EHObjectiveCollapsed).
 local toggle=frame:FindFirstChild('Heading') and frame.Heading:FindFirstChild('Toggle')
 self._toggle=toggle;self._chevron=toggle and toggle:FindFirstChild('Chevron')
 self._expand=self._player:GetAttribute('EHObjectiveCollapsed') and 0 or 1
 local function flip() self._player:SetAttribute('EHObjectiveCollapsed',not self._player:GetAttribute('EHObjectiveCollapsed') or nil) end
 if toggle then self._scope:Add(toggle.Activated:Connect(flip)) end
 self._scope:Add(game:GetService('UserInputService').InputBegan:Connect(function(io,gp)
  if gp or io.KeyCode~=Enum.KeyCode.O or not self._screen.Enabled then return end
  flip()
 end))
 -- (no on-screen pointer: the white outlines are the only task markers)
 self._marks={}
 self._scope:Add(game.GuiService.MenuOpened:Connect(function()self._menu=true end));self._scope:Add(game.GuiService.MenuClosed:Connect(function()self._menu=false end))
end
-- TASK OUTLINES: ONE thin white outline around ONE thing per target (the box, the wheel's case, the
-- fuse, the button panel) - never the pipes, signs, labels or stand around it - seen through walls.
-- The engine draws it (a Highlight, outline only), around a stand-in for the object: a local copy of
-- each of its solid, chunky parts, shrunk a hair so it sits hidden inside the real one. That way:
--  * the line follows the object's true silhouette exactly and moves naturally with the view;
--  * thin pipes, cables, wires and screws are left out, so there is one clean shape, not a tangle;
--  * the stand-in never streams in or out, changes or flickers, so the outline is rock steady.
-- Each object keeps its outline for as long as it is a target, fading in and out softly.
local RunService=game:GetService('RunService')
local OUTLINE_IN,OUTLINE_OUT=70,90 -- (Nov 13) studs: the outline comes on inside IN and stays until you are past OUT
local STANDIN_T=0 -- (Nov 13: a Highlight skips see-through parts, so the stand-in stays opaque; the z-fight at range is
                  -- handled by the larger INSET and the distance fade below)
local FAR_FULL,FAR_NONE,FAR_DEPTH=16,24,0 -- (Nov 13, later) the line only comes in once you are close enough to use the thing (full inside 16 studs, gone past 24), and never through walls -- (Nov 13, Ryan) full line inside 26 studs, fades out by 58; no through-wall line past 40
local OUTLINE_T=0 -- (Nov 15, Ryan: crisp, solid line) was .08
local FAR_SOFT={28,110,.6}
local NEAR_FADE={9,4.5} -- (Nov 17, Ryan) studs: walking up to a target (Marty, a machine) the line fades out - full beyond 9, gone inside 4.5 -- (Nov 16) studs where the line starts to soften, where it is softest, and how far it softens (0-1)
local function nearFade(d) local u=math.clamp((d-NEAR_FADE[2])/(NEAR_FADE[1]-NEAR_FADE[2]),0,1);return u*u*(3-2*u) end
local OUTLINE_ALWAYS=true -- (Nov 15, Ryan) no fade-in, no distance or close-up fade, visible through walls from anywhere
--      -- (R36) outline transparency when fully shown: a firm, clear line, through walls too
local INSET=.03           -- (Nov 13: was .012 - at range the stand-in z-fought the real face and the line crawled) studs: how far each stand-in face sits inside the real one (a fixed hair, not a
                          -- share of the size - scaling every piece about its own centre opened little gaps
                          -- between touching pieces, which showed as notches and steps in the line)
-- (Nov 13, later) OUTLINE STYLE. 'Shell' (default): no Highlight at all. Each stand-in becomes a thin glowing
-- shell (ForceField material) a hair larger than the real piece, so the glow follows the object's real shape,
-- is drawn as geometry (smooth at any distance, no jagged pixel line, no crawl) and never hits Roblox's limit on
-- how many Highlights can be on screen (going over it is what made outlines blink). It fades in from SHELL_FAR
-- studs and is full strength inside SHELL_NEAR. 'Highlight' brings back the old pixel line.
local LEAVE_FADE=.9 -- seconds a finished job's outline takes to fade away
local OUTLINE_STYLE='Highlight' -- (Nov 13, later: Ryan prefers the white line back)
local SHELL_NEAR,SHELL_FAR=260,320 -- studs
local SHELL_T=.25 -- shell transparency when fully shown (0 = brightest)
local SHELL_PAD=.035 -- studs the shell sits outside each real face
local SHELL_COLOR=Color3.fromRGB(236,234,222)
local function shellify(list,grow)
 for _,pr in list do
  local c=pr.copy
  c.Material=Enum.Material.ForceField;c.Color=SHELL_COLOR;c.Transparency=1;c.Reflectance=0
  if c:IsA('MeshPart') then pcall(function()c.TextureID=''end) end
  c.Size=c.Size+Vector3.one*(grow or (INSET+SHELL_PAD*2))
 end
end
local MAX_OBJECT=16  -- studs: a model bigger than this (a room, the lift) is too big to outline whole
local holder
local function folder()
 if holder and holder.Parent then return holder end
 holder=Instance.new('Folder');holder.Name='EHTaskOutlines';holder.Parent=workspace
 return holder
end
-- the parts drawn for one outlined thing: the part itself plus anything built onto it (a fuse's
-- end caps and blade tags), so the line goes round the whole object in 3D
local function bodyParts(obj)
 local list={}
 if obj:IsA('BasePart') then
  if obj.Transparency<.95 then table.insert(list,obj) end
  for _,d in obj:GetDescendants()do if d:IsA('BasePart') and d.Transparency<.95 then table.insert(list,d) end end
  -- an invisible hit box (most Floor 4 targets): outline the visible parts of its machine that sit
  -- inside the box - one breaker's lever, the card slot - or, failing that, the whole small machine
  if #list==0 and obj.Parent and obj.Parent:IsA('Model') then
   local cf,hs=obj.CFrame,obj.Size/2+Vector3.new(.3,.3,.3)
   local all={}
   for _,d in obj.Parent:GetDescendants()do
    if d:IsA('BasePart') and d~=obj and d.Transparency<.95 then
     local l=cf:PointToObjectSpace(d.Position)
     if math.abs(l.X)<=hs.X and math.abs(l.Y)<=hs.Y and math.abs(l.Z)<=hs.Z then table.insert(list,d) end
     local z=d.Size;local thin=math.min(z.X,z.Y,z.Z)<.12 and math.max(z.X,z.Y,z.Z)<3
     if not thin and z.X*z.Y*z.Z>.01 then table.insert(all,d) end
    end
   end
   -- (a busy panel - wires, screws, labels - would turn the line into a tangle: keep its solid body)
   if #list>12 then local solid={} for _,d in list do local z=d.Size;if not(math.min(z.X,z.Y,z.Z)<.12 and math.max(z.X,z.Y,z.Z)<3) and z.X*z.Y*z.Z>.01 then table.insert(solid,d) end end;if #solid>0 then list=solid end end
   if #list==0 and #all<=80 then list=all end
  end
 else
  -- a whole small machine (OutlineGroup): its solid body only - cables, screws, labels and thin
  -- trim would turn the line into a tangle
  for _,d in obj:GetDescendants()do
   if d:IsA('BasePart') and d.Transparency<.95 then
    local s=d.Size;local thin=math.min(s.X,s.Y,s.Z)<.12 and math.max(s.X,s.Y,s.Z)<3
    if not thin and s.X*s.Y*s.Z>.01 then table.insert(list,d) end
   end
  end
 end
 return list
end
-- some controls are outlined by the box they sit in (one clean rectangle instead of a thin lever,
-- a slot or three separate buttons)
-- (the three air-brake buttons each keep their own round outline)
-- (Dec 25, Ryan: 'you don't need every single outline, just one main one around the whole task') several controls on one
-- machine name the same body, so they share ONE line round all of it
local TANK,LEVERS={'BW5_AirPanelBody'},{'BW5_BreakerCabinet'}
local BREAKER={'BW5_BreakerBody','Brk_Housing'}
local DESK,SET,BOX={'BW5_ControlDeskBody'},{'BW5_RadioSetBody'},{'BW5_WireBoxV2','BW5_WireBox'} -- (R64) Floor 4's machines: knobs, lever, leads and sockets too
local OUTLINE_AS={LinkSocket={'BW5_FuseBoxBody','DisconnectHousing'},GateRelease={'BW5_GateReleaseBody','GateReleaseHousing'},ValveWheel={'WheelMesh'},IsolationValve={'WheelMesh'},
 SwitchA=BREAKER,SwitchB=BREAKER,SwitchC=BREAKER,TankFill=TANK,TankBleed=TANK,TankLock=TANK,ControlBox={'Cab_PanelPlate'},WirePanel=BOX,
 BreakerHit1=LEVERS,BreakerHit2=LEVERS,BreakerHit3=LEVERS,BreakerHit4=LEVERS,BreakerHit5=LEVERS,
 DialDesk=DESK,DialKnob1=DESK,DialKnob2=DESK,DialKnob3=DESK,DialSet=DESK,RadioSet=SET,RadioKnob=SET,
 WireLead1=BOX,WireLead2=BOX,WireLead3=BOX,WireLead4=BOX,WirePost1=BOX,WirePost2=BOX,WirePost3=BOX,WirePost4=BOX,
 UploadTerminal={'BW5_UploadTerminalBody'},RebootButton={'BW28_RebootConsole__05'},
 FanStarter={'StarterBox__PaintGreen'},HeaderPump={'Pump__PaintBlue'}} -- (R75) the new box and pump: one line round the casting
local function objectOf(part)
 -- (Nov 21, Ryan: the lift panel's line didn't go round the panel) the lift's ControlBox sits behind the face plate,
 -- so the face plate (the whole visible panel) is outlined instead
 local swap=OUTLINE_AS[part:GetAttribute('Ref') or part.Name]
 if swap and part.Parent then
  for _,name in swap do
   local found=part.Parent:FindFirstChild(name,true)
   if found and found:IsA('BasePart') and found.Transparency<.95 then return found end
  end
 end
 return part
end
-- the part of an upright block that is sunk into the floor is left out of its stand-in, so the
-- outline (which shows through walls and floors) stops at the floor like the object you can see
local CLIP_PARAMS=RaycastParams.new();CLIP_PARAMS.FilterType=Enum.RaycastFilterType.Exclude;CLIP_PARAMS.RespectCanCollide=false
local function floorClip(p,obj)
 if not p:IsA('Part') or p.Shape~=Enum.PartType.Block or p.CFrame.UpVector.Y<.995 then return nil end
 local top=p.Position.Y+p.Size.Y/2;local bottom=p.Position.Y-p.Size.Y/2
 CLIP_PARAMS.FilterDescendantsInstances={obj,folder()}
 local hit=workspace:Raycast(Vector3.new(p.Position.X,top-.05,p.Position.Z),Vector3.new(0,-(p.Size.Y+.1),0),CLIP_PARAMS)
 if not hit or hit.Normal.Y<.9 or hit.Instance.Transparency>=.95 then return nil end
 -- (only a real floor or counter: something wider than the object itself, not a ledge or button on it)
 local hs=hit.Instance.Size
 if not hit.Instance:IsA('BasePart') or math.max(hs.X,hs.Z)<math.max(p.Size.X,p.Size.Z)*1.5 then return nil end
 local y=hit.Position.Y
 if y<=bottom+.05 or y>=top-.2 then return nil end
 return top-y,(y-bottom)/2
end
local function standIn(p,obj)
 local ok,c=pcall(function()return p:Clone() end)
 if not ok or not c then return nil end
 c:ClearAllChildren()
 -- (a plain copy: no tags or attributes, so nothing else in the game ever treats it as the real thing)
 for _,t in c:GetTags() do c:RemoveTag(t) end
 for k in c:GetAttributes() do c:SetAttribute(k,nil) end
 c.Anchored=true;c.CanCollide=false;c.CanQuery=false;c.CanTouch=false;c.CastShadow=false;c.Massless=true
 local off=CFrame.identity
 local h,lift=nil,nil
 if p.Anchored then h,lift=floorClip(p,obj) end
 local function inset(v)return Vector3.new(math.max(.004,v.X-INSET),math.max(.004,v.Y-INSET),math.max(.004,v.Z-INSET))end
 if h then c.Size=inset(Vector3.new(p.Size.X,h,p.Size.Z));off=CFrame.new(0,lift,0) else c.Size=inset(p.Size) end
 c.CFrame=p.CFrame*off;c.Transparency=STANDIN_T;c.LocalTransparencyModifier=0
 return c,off
end
-- (Nov 3) a hand wheel is outlined by its RIM only - a ring of thin segments laid along the rim, so the hub and
-- the spokes inside are never part of the line. The rim is a round tube: r = its centre radius, w = its
-- diameter (shares of the wheel's width), z = how far its plane sits off the part's centre (share of the depth).
-- Measured from the Floor 5 wheel's own mesh vertices: rim from radius 1.32 to 1.58 (of 1.58), its plane 0.05
-- in front of the part's centre; the tube is drawn a little thinner than the rim so it never shows.
-- (Nov 16, Ryan: the outline on the first Floor 5 task had gone - a Highlight draws nothing round a see-through part, so
-- the Nov 15 see-through disc showed no line) one very thin ring sitting INSIDE the rim's outer edge (hidden in the rim,
-- opaque, so the Highlight draws it): reads as a single circle round the outside of the wheel, no spokes or hub
-- a body made of two pieces that belong in the same line
local WITH={BW28_RebootConsole__05={'BW28_RebootConsole__04'}}
-- (R89, Ryan: the same for Floor 5's first red wheel) no wheel is drawn as a circle any more
local RING={}
-- (R78, Dec 27, Ryan: 'the outlines around the wheels, make it like the pixel one like the rest') Floor 3's wheels are drawn by the same
-- Highlight as everything else now
local OutlineBody=require(game.ReplicatedStorage.Game.Shared.Utilities.OutlineBody)
-- (Nov 21, Ryan: 'the wheel outline is good but make it like the other ones - it's a bit far out, not right on the
-- wheel') the circle now hugs the rim's outer edge in the wheel's own plane and keeps the same on-screen width as
-- the other outlines (a Highlight line is a fixed few pixels wide, whatever the distance)
local CIRCLE_SCREEN_PX=2.5
local CIRCLE_PX=4 -- (Nov 16) line width of the wheel's circle, in SurfaceGui pixels (100 per stud)
function Controller:_Mark(obj)
 local mk=self._marks[obj]
 if mk then mk.leaving=false;return end
 if RING[obj.Name] then
  -- the rim: full strength while you can see the wheel, softer while a wall is in the way (the full-strength
  -- line through walls read as a smeared shape)
  local model=Instance.new('Model');model.Name='Outline_'..obj.Name
  -- (Nov 16, Ryan: 'one outline round the wheel, seen through walls, like the other ones') a Highlight can't do a
  -- single circle round a spoked wheel (it also traces every gap between the spokes, and a hidden ring drew two
  -- lines and no line through walls). The wheel's outline is ONE white circle at the rim's outer edge, drawn by an
  -- always-on-top SurfaceGui on an invisible disc in the wheel's plane (both faces), so it shows through walls.
  local spec=RING[obj.Name]
  local rim=math.min(obj.Size.X,obj.Size.Y);local D=rim+.8
  local off=CFrame.new(0,0,obj.Size.Z*(spec.circleZ or spec.z))
  local disc=Instance.new('Part');disc.Name='RimCircle';disc.Anchored=true;disc.CanCollide=false;disc.CanQuery=false;disc.CanTouch=false;disc.CastShadow=false
  disc.Transparency=1;disc.Size=Vector3.new(D,D,.05);disc.CFrame=obj.CFrame*off;disc.Parent=model
  local strokes={}
  for _,face in {Enum.NormalId.Front,Enum.NormalId.Back} do
   local g=Instance.new('SurfaceGui');g.Face=face;g.AlwaysOnTop=true;g.LightInfluence=0;g.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud;g.PixelsPerStud=100;g.Adornee=disc;g.Parent=disc
   local f=Instance.new('Frame');f.BackgroundTransparency=1;f.AnchorPoint=Vector2.new(.5,.5);f.Position=UDim2.fromScale(.5,.5);f.Size=UDim2.fromOffset(rim*100,rim*100);f.Parent=g
   local c=Instance.new('UICorner');c.CornerRadius=UDim.new(.5,0);c.Parent=f
   local s=Instance.new('UIStroke');s.Color=Color3.fromRGB(236,234,222);s.Thickness=CIRCLE_PX;s.Transparency=1;s.ApplyStrokeMode=Enum.ApplyStrokeMode.Border;s.Parent=f
   table.insert(strokes,s)
  end
  model.Parent=folder()
  self._marks[obj]={obj=obj,model=model,h=nil,circle=strokes,parts={{src=obj,copy=disc,cf=obj.CFrame,off=off}},alpha=0,leaving=false,ring=true,seen=1}
  return
 end
 if obj:IsA('BasePart') and obj:GetAttribute('EHItemState')~=nil and OUTLINE_STYLE=='Shell' then
  -- a pick-up: one shell around the item itself, following it if it moves
  local model=Instance.new('Model');model.Name='PickupOutline_'..obj.Name
  local pairs_={}
  for _,p in bodyParts(obj) do local c,off=standIn(p,obj);if c then c.Parent=model;table.insert(pairs_,{src=p,copy=c,cf=p.CFrame,off=off}) end end
  if #pairs_==0 then model:Destroy();return end
  shellify(pairs_);model.Parent=folder()
  self._marks[obj]={obj=obj,model=model,parts=pairs_,alpha=0,leaving=false,direct=true};return
 end
 if obj:IsA('BasePart') and obj:GetAttribute('EHItemState')~=nil then
  local model=Instance.new('Folder');model.Name='PickupOutline_'..obj.Name;model.Parent=folder()
  local h=Instance.new('Highlight');h.Name='Outline';h.FillTransparency=1;h.OutlineColor=Color3.fromRGB(236,234,222);h.OutlineTransparency=1;h.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop;h.Adornee=obj;h.Parent=model
  self._marks[obj]={obj=obj,model=model,h=h,parts={},alpha=0,leaving=false,direct=true};return
 end
 local model=Instance.new('Model');model.Name='Outline_'..obj.Name
 local pairs_={}
 -- (R109, Ryan: 'the outline around the yellow gate should be on the border, fully around') a gate or a grille is all holes, and a Highlight traces
 -- every bar of it. OutlineFrame = its stand-in is only the outside edge: four thin bars, so there is one line all the way round
 local framed=obj:IsA('BasePart') and obj:GetAttribute('OutlineFrame')==true
 if framed then
  local z,t=obj.Size,.012
  for _,q in {{0,z.Y/2,z.X+t,t},{0,-z.Y/2,z.X+t,t},{z.X/2,0,t,z.Y+t},{-z.X/2,0,t,z.Y+t}} do
   local c=Instance.new('Part');c.Name='Edge';c.Anchored=true;c.CanCollide=false;c.CanQuery=false;c.CanTouch=false;c.CastShadow=false
   c.Material=Enum.Material.SmoothPlastic;c.Color=Color3.fromRGB(236,234,222);c.Size=Vector3.new(q[3],q[4],t)
   local off=CFrame.new(q[1],q[2],0);c.CFrame=obj.CFrame*off;c.Parent=model;table.insert(pairs_,{src=obj,copy=c,cf=obj.CFrame,off=off})
  end
 end
 -- (R110, Ryan: 'the white outline is only around the outer circle, no need to outline the beams') OutlineRing = a hand wheel: its stand-in is a hair-thin hoop
 -- along the outside edge of the rim, so there is one circle and nothing in it. The two long sides of the part are the wheel's own width
 if obj:IsA('BasePart') and obj:GetAttribute('OutlineRing')==true then
  framed=true
  local z=obj.Size;local a,b=Vector3.xAxis,Vector3.yAxis
  if z.X<=z.Y and z.X<=z.Z then a,b=Vector3.yAxis,Vector3.zAxis elseif z.Y<=z.X and z.Y<=z.Z then a,b=Vector3.zAxis,Vector3.xAxis end
  local r,n,t=math.max(z.X,z.Y,z.Z)/2-.012,44,.012
  for i=0,n-1 do
   local w=i/n*math.pi*2
   local out,along=a*math.cos(w)+b*math.sin(w),b*math.cos(w)-a*math.sin(w)
   local c=Instance.new('Part');c.Name='Edge';c.Anchored=true;c.CanCollide=false;c.CanQuery=false;c.CanTouch=false;c.CastShadow=false
   c.Material=Enum.Material.SmoothPlastic;c.Color=Color3.fromRGB(236,234,222);c.Size=Vector3.new(2*math.pi*r/n*1.04,t,t)
   local off=CFrame.fromMatrix(out*r,along,out);c.CFrame=obj.CFrame*off;c.Parent=model;table.insert(pairs_,{src=obj,copy=c,cf=obj.CFrame,off=off})
  end
 end
 for _,p in framed and {} or obj:GetAttribute('OutlineWhole') and bodyParts(obj) or require(game.ReplicatedStorage.Game.Shared.Utilities.OutlineBody).Outer(bodyParts(obj)) do -- (Dec 25: the outer part only)
  local c,off=standIn(p,obj)
  if c then c.Parent=model;table.insert(pairs_,{src=p,copy=c,cf=p.CFrame,off=off}) end
 end
 for _,name in WITH[obj.Name] or {} do
  local p=obj.Parent and obj.Parent:FindFirstChild(name)
  local c,off;if p and p:IsA('BasePart') then c,off=standIn(p,obj) end
  if c then c.Parent=model;table.insert(pairs_,{src=p,copy=c,cf=p.CFrame,off=off}) end
 end
 if #pairs_==0 then model:Destroy();return end
 local h=nil
 if OUTLINE_STYLE=='Shell' then shellify(pairs_)
 else
  h=Instance.new('Highlight');h.Name='Outline'
  h.FillTransparency=1;h.OutlineColor=Color3.fromRGB(236,234,222);h.OutlineTransparency=1
  h.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop;h.Adornee=model;h.Parent=model
 end
 model.Parent=folder()
 self._marks[obj]={obj=obj,model=model,h=h,parts=pairs_,alpha=0,leaving=false,hoop=obj:IsA('BasePart') and obj:GetAttribute('OutlineRing')==true and .012 or nil}
end
function Controller:_Unmark(obj)
 local mk=self._marks[obj];if mk then mk.leaving=true end
end
-- every frame: fades, and the stand-in follows the object if it moves (a carried or dropped fuse)
-- (Nov 21, Ryan: the three PSI buttons) targets that sit together (within GROUP_STUDS of each other) fade out
-- together as you walk up: each uses the distance to the NEAREST one of its group, so the whole set goes at once
local GROUP_STUDS=6
function Controller:_GroupDistances()
 local cam=workspace.CurrentCamera;local out={}
 if not cam then return out end
 local o=cam.CFrame.Position;local refs={}
 for obj,mk in self._marks do
  local ref=(mk.parts[1] and mk.parts[1].copy) or (obj:IsA('BasePart') and obj)
  if ref and ref.Parent then refs[obj]=ref.Position end
 end
 for a,pa in refs do
  local best=(o-pa).Magnitude
  for b,pb in refs do if b~=a and (pa-pb).Magnitude<=GROUP_STUDS then best=math.min(best,(o-pb).Magnitude) end end
  out[a]=best
 end
 return out
end
function Controller:_DrawOutlines(dt)
 local groupD=self:_GroupDistances()
 for obj,mk in self._marks do
  -- (Nov 21, Ryan: 'everything immersive') outlines ease in and out (about half a second) and come in together with the
  -- task bar after a cutscene (cutK), instead of popping on
  local barK=self._cutK or 1;barK=barK*barK*(3-2*barK)
  -- (Dec 27, Ryan: 'if you completed a task have the white outline fade out cleanly') a finished job's line goes in one even
  -- fade from however bright it was, also when you stand right at it (it used to drop out at once up close)
  if mk.leaving then
   if not mk.leaveFrom then mk.leaveFrom=mk.alpha;mk.leaveT=0 end
   mk.leaveT+=math.clamp(dt,0,.1);local u=math.min(1,mk.leaveT/LEAVE_FADE);mk.alpha=mk.leaveFrom*(1-u*u*(3-2*u))
  else mk.leaveFrom=nil end
  if mk.leaving then
  elseif OUTLINE_ALWAYS then mk.alpha+=(((mk.leaving and 0 or 1)*barK)-mk.alpha)*(1-math.exp(-math.clamp(dt,0,.1)*7)) else mk.alpha+=((mk.leaving and 0 or 1)-mk.alpha)*(1-math.exp(-math.clamp(dt,0,.1)*9)) end
  -- the object itself has gone (picked up - even just predicted on this screen): its outline goes
  -- with it at once instead of fading out where the object used to be
  -- (Nov 13) a dropped item gets its outline only once it has landed and settled (it used to sit where the
  -- card would end up while the card was still falling)
  if mk.direct then local st=obj:GetAttribute('EHItemState');if st~=mk.lastState then mk.lastState=st;mk.stateAt=os.clock() end
   if st=='Dropped' and os.clock()-(mk.stateAt or 0)<1.4 then mk.alpha=0 end end
  local gone=mk.direct and (obj.Transparency>=.99 or obj.LocalTransparencyModifier>=.99 or obj:GetAttribute('EHItemState')=='Carried' or obj:GetAttribute('EHItemState')=='Installed') or false
  for _,pr in mk.parts do local s=pr.src;if s and s.Parent and (s.Transparency>=.99 or s.LocalTransparencyModifier>=.99) then gone=true;break end end
  if gone or (mk.leaving and mk.alpha<.01) or not obj.Parent then
   mk.model:Destroy()
   self._marks[obj]=nil
  else
   for _,pr in mk.parts do
    local src=pr.src
    if src.Parent then
     local cf=src.CFrame
     if cf~=pr.cf then pr.cf=cf;pr.copy.CFrame=cf*pr.off end
    elseif pr.copy.Parent then pr.copy:Destroy() end
   end
   -- up close the outline's pixel edge reads as hard and jagged, so it fades as you approach
   -- (full strength from ~10 studs, fading to nothing within ~4)
   local cam=workspace.CurrentCamera;local near=1
   local ref=(mk.parts[1] and mk.parts[1].copy) or (obj:IsA('BasePart') and obj)
   -- (R36) only fades when you are right on it (full strength from 5 studs): the owner wants it clear
   if cam and ref then local u=math.clamp(((cam.CFrame.Position-ref.Position).Magnitude-2)/3,0,1);near=u*u*(3-2*u) end
   -- (R36) the wheel rim stays full strength through walls too (it used to dim to 45% behind a wall)
   -- (Nov 13) far away the line is only a few jagged pixels, so it is off until you are within OUTLINE_IN
   -- studs and then stays on until you are past OUTLINE_OUT (two distances, so it never flickers at the edge);
   -- it eases in and out, and the Highlight is switched off entirely while it is invisible
   local dist=(cam and ref) and (cam.CFrame.Position-ref.Position).Magnitude or 0
   -- (R110) a hoop thinner than a pixel breaks up into dots: it gets thicker with distance, never more than the rim it lies in
   if mk.hoop then
    local w=math.clamp(dist*.0022,.012,.09)
    if w>mk.hoop*1.2 or w<mk.hoop/1.2 then mk.hoop=w;for _,pr in mk.parts do pr.copy.Size=Vector3.new(pr.copy.Size.X,w,w) end end
   end
   -- (Nov 13, Ryan: 'the outlines glitch and look pixelated far away') a Highlight's line is a fixed
   -- pixel width, so on a small far-off shape it turns into a jagged, crawling smear. It now thins out
   -- smoothly with distance (full strength inside FAR_FULL, gone by FAR_NONE) instead of a hard switch
   -- at 70 studs, and past FAR_DEPTH it stops drawing through walls (the through-wall line is what
   -- shimmered most at range).
   local nearD,farD=FAR_FULL,FAR_NONE
   if not mk.h then nearD,farD=SHELL_NEAR,SHELL_FAR end
   local far=math.clamp((dist-nearD)/(farD-nearD),0,1);local farK=1-far*far*(3-2*far)
   if mk.rangeK==nil then mk.rangeK=farK end
   mk.rangeK+=(farK-mk.rangeK)*(1-math.exp(-math.clamp(dt,0,.1)*6))
   if mk.circle then
    -- the wheel's single circle (always on top): same strength rules as the other outlines
    local strength=mk.alpha
    if OUTLINE_ALWAYS then local u=math.clamp((dist-FAR_SOFT[1])/(FAR_SOFT[2]-FAR_SOFT[1]),0,1);u=u*u*(3-2*u);strength=mk.alpha*(1-FAR_SOFT[3]*u) end -- (Dec 25: the circle stays up close, the look-at line would trace every spoke)
    local t=1-(1-OUTLINE_T)*strength
    for _,s in mk.circle do if math.abs(s.Transparency-t)>.002 then s.Transparency=t end end
    -- same on-screen width as a Highlight line: studs per screen pixel at this distance, in SurfaceGui pixels
    if cam then
     local perPx=2*math.max(dist,.5)*math.tan(math.rad(cam.FieldOfView)/2)/math.max(cam.ViewportSize.Y,1)
     local th=math.clamp(CIRCLE_SCREEN_PX*perPx*100,.6,38)
     for _,s in mk.circle do if math.abs(s.Thickness-th)>.05 then s.Thickness=th end end
    end
   elseif mk.h then
    -- never through walls: the stand-in sits a hair inside the real object, so the Highlight stays AlwaysOnTop,
    -- and a ray from the camera decides whether the thing is actually in view (checked a few times a second,
    -- eased so it never blinks)
    if mk.h.DepthMode~=Enum.HighlightDepthMode.AlwaysOnTop then mk.h.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop end
    if os.clock()>=(mk.losAt or 0) and cam and ref then
     mk.losAt=os.clock()+.12
     local o=cam.CFrame.Position;local d=ref.Position-o
     local rp=RaycastParams.new();rp.FilterType=Enum.RaycastFilterType.Exclude
     local ex={mk.model,self._player.Character,cam};if obj:IsA('Model') then table.insert(ex,obj) elseif obj.Parent and obj.Parent:IsA('Model') and obj.Parent~=workspace then table.insert(ex,obj.Parent) else table.insert(ex,obj) end
     for _,pr in mk.parts do if pr.src then table.insert(ex,pr.src) end end
     rp.FilterDescendantsInstances=ex
     -- (Nov 24, Ryan: 'outlines glitch, especially keycards') a flat card on a desk: a ray to its centre grazes
     -- the desk top and the line blinked as you walked. It is in view if ANY of three points on it is clear, and a
     -- hit right next to it (the thing it lies on) does not count
     local function clearTo(p)
      local dd=p-o;local r=workspace:Raycast(o,dd,rp)
      return (r==nil) or (r.Position-p).Magnitude<.9 or (r.Instance.Transparency>=.95) or (not r.Instance.CanCollide and r.Instance.Size.Magnitude<3)
     end
     local up=Vector3.new(0,math.min(.5,(ref.Size and ref.Size.Y or 1)*.5+.15),0)
     mk.inView=clearTo(ref.Position) or clearTo(ref.Position+up) or clearTo(ref.Position+up*2)
    end
    mk.viewK=(mk.viewK or 0)+(((mk.inView~=false) and 1 or 0)-(mk.viewK or 0))*(1-math.exp(-math.clamp(dt,0,.1)*10))
    local strength=mk.alpha*near*mk.rangeK*mk.viewK
    if OUTLINE_ALWAYS then
     -- (Nov 16, Ryan: 'the outlines look weird from far away') still on everywhere and through walls, but a
     -- Highlight's line is a fixed pixel width, so on a small far-off shape it turned into a hard, jagged block.
     -- Past FAR_SOFT studs it eases to a softer, see-through line (never gone), and stays crisp up close.
     local u=math.clamp((dist-FAR_SOFT[1])/(FAR_SOFT[2]-FAR_SOFT[1]),0,1);u=u*u*(3-2*u)
     local look=OutlineBody.Look
     local lit=(look.obj==obj and os.clock()-look.at<.12) and look.k or 0
     local shownK=math.max(nearFade(groupD[obj] or dist),lit)
     if mk.leaving then shownK=mk.shownK or shownK else mk.shownK=shownK end
     strength=mk.alpha*(1-(self._firmFar or FAR_SOFT[3])*u)*shownK -- (R79, Ryan: 'the first task's white outline isn't showing') from the lift the Floor 3 pump is 110 studs away: it was nearly nothing
    end
    local t=1-(1-OUTLINE_T)*strength
    if math.abs(mk.h.OutlineTransparency-t)>.002 then mk.h.OutlineTransparency=t end
    local on=strength>.01
    if mk.h.Enabled~=on then mk.h.Enabled=on end
   else
    -- the shell: no close-up fade (it is geometry, it stays clean up close)
    local strength=mk.alpha*mk.rangeK
    local t=strength>.01 and 1-(1-SHELL_T)*strength or 1
    if math.abs((mk.shownT or -1)-t)>.002 then mk.shownT=t;for _,pr in mk.parts do if pr.copy.Parent then pr.copy.Transparency=t end end end
   end
  end
 end
end
function Controller:_HideOutlines()
 table.clear(OutlineBody.Task)
 for obj in self._marks do self:_Unmark(obj) end
end
-- (R64, A5) Floor 4, the jobs: outline what is in this room; with nothing here, only the nearest job. Five levers are
-- one job, so they come and go together.
function Controller:_JobsHere(floor,targets)
 local root=self._player.Character and self._player.Character:FindFirstChild('HumanoidRootPart')
 if not root or #targets<2 then return targets end
 local room=Rooms.RoomAt(floor,root.Position);local here,best,bestD={},nil,math.huge
 for _,t in targets do
  if room and Rooms.RoomAt(floor,t.Position)==room then table.insert(here,t) end
  local d=(t.Position-root.Position).Magnitude;if d<bestD then best,bestD=t,d end
 end
 if #here>0 then return here end
 local function lever(t)return string.match(t:GetAttribute('Ref') or t.Name,'^BreakerHit%d$')~=nil end
 if not lever(best) then return {best} end
 local bank={};for _,t in targets do if lever(t) then table.insert(bank,t) end end
 return bank
end
-- (R64, A6) Floor 4: you are reading a screen or a gauge (within 7 studs, faced within 35 degrees)
local READ_STUDS,READ_COS=7,math.cos(math.rad(35))
function Controller:_Reading()
 local runtime=workspace:FindFirstChild('Runtime');local env=runtime and runtime:FindFirstChild('DescentEnvironment');local floor
 for _,m in env and env:GetChildren() or {} do if m:GetAttribute('EncounterId')=='Level4' then floor=m;break end end
 local cam=workspace.CurrentCamera;if not floor or not cam then return false end
 local eye,look=cam.CFrame.Position,cam.CFrame.LookVector
 for p in Index.Of(floor).Screens do
  local to=p.Position-eye;local d=to.Magnitude
  if d<READ_STUDS and d>.1 and to.Unit:Dot(look)>READ_COS then return true end
 end
 return false
end
-- the nearest places to hide while he is about on Floor 3; nil = the ordinary task outlines. Kept as they are for as long as they are near, so
-- they do not hop from one to the next while you run
local HUNTS={Telegraph=true,Drop=true,Hunt=true,Search=true,Closet=true,Kill=true}
local SHELTERS,SHELTER_FAR=4,85
function Controller:_Shelters(floor)
 local p=self._player
 if floor:GetAttribute('EncounterId')~='Level3' or floor:GetAttribute('Stage')=='Lift' or not HUNTS[floor:GetAttribute('MF3State') or ''] or p:GetAttribute('EHL3InChamber') and not floor:GetAttribute('MF3Below') then self._shelter=nil;return nil end
 local root=p.Character and p.Character:FindFirstChild('HumanoidRootPart')
 if not root or p:GetAttribute('EHHiding') or p:GetAttribute('EHInVent') then return {} end
 local list={}
 for _,m in game:GetService('CollectionService'):GetTagged('BWHideSpot') do
  if m:IsDescendantOf(floor) then
   local at=m:GetPivot().Position;local d=(at-root.Position).Magnitude
   if d<SHELTER_FAR and math.abs(at.Y-root.Position.Y)<9 then table.insert(list,{m=m,d=d-(self._shelter and self._shelter[m] and 14 or 0)}) end
  end
 end
 table.sort(list,function(a,b)return a.d<b.d end)
 local out,keep={},{}
 for i=1,math.min(SHELTERS,#list) do out[i]=list[i].m;keep[list[i].m]=true end
 self._shelter=keep
 return out
end
function Controller:_Update()
 self._reading=self:_Reading()
 local runtime=workspace:FindFirstChild('Runtime');local env=runtime and runtime:FindFirstChild('DescentEnvironment');local floor
 if env then for _,m in env:GetChildren()do local e=m:GetAttribute('EncounterId');if (e=='Level5' or e=='Level4' or e=='Level3' or e=='Level2' or e=='Level1') and m:GetAttribute('TaskActive')then floor=m;break end end end
 local src=(not floor) and Sources.Current(self._player) or nil -- (no floor task: a registered source, e.g. the surface keycard)
 if src then floor=src.key end
 local active=(src and not self._player:GetAttribute('EHCinematic') or self._input:GetContext()=='ActiveFloor') and not self._player:GetAttribute('EHLoreOpen') and floor~=nil
 -- (a single short gap while the floor republishes its attributes never blinks the bar off)
 local now=os.clock()
 if active then self._activeSince=self._activeSince or now;self._inactiveSince=nil else self._inactiveSince=self._inactiveSince or now;self._activeSince=nil end
 local shown=active or (self._screen.Enabled and now-(self._inactiveSince or now)<.45)
 if self._screen.Enabled~=shown then self._screen.Enabled=shown;if shown then self._shownAt=now end end
 -- after the lift the task bar fades in with the rest of the HUD
  -- (the fade-in with the HUD runs every frame in _FadeStep, not on this slower tick)



 -- (Nov 13) the same short grace as the bar: a brief gap never blinks the outlines off and on again
 if not active then if not shown then self:_HideOutlines() end;return end
 local message=src and src.text or floor:GetAttribute('TaskText')or ''
 self._firmFar=not src and (floor:GetAttribute('EncounterId')=='Level3' and .22 or floor:GetAttribute('EncounterId')=='Level2' and 0) or nil -- (R106, Ryan: 'you should be able to see it from far away') Floor 2 is 300 studs wide: full strength to its far end
 -- (R41) Level 3 split-up: the crew member sent down the hatch reads their own line
 if not src and self._player:GetAttribute('EHL3Sent') then message=floor:GetAttribute('TaskTextSent') or message end
 -- (Nov 22 f) Level 4: the keycard line is about whoever is carrying it - everyone else reads the teammate line
 if not src and floor:GetAttribute('EncounterId')=='Level4' and message==Level4.Text.KeycardCarried then
  local card=Refs.Find(floor,'Keycard')
  if card and card:GetAttribute('EHItemOwner')~=self._player.UserId then message=Level4.Text.KeycardTeammate or message end
 end
 local names={}
 -- (R110) what only you have to do next (you are holding the bottle): your own line and your own target
 local own=not src and self._player:GetAttribute('EHOwnTargets') or nil
 if own then message=self._player:GetAttribute('EHOwnText') or message end
 for name in string.gmatch(own or floor:GetAttribute('TaskTargets')or floor:GetAttribute('TaskTarget')or '','[^,]+')do table.insert(names,name)end
 local targets={}
 -- (R110, Ryan: 'sometimes the white outlines around the filters show up when they shouldn't') they came through the walls from the lab, the stairs and the
 -- ducts, and over his scares. Only in the hall with them, near enough to walk up to, and never while he is in front of you
 local me=self._player.Character and self._player.Character:FindFirstChild('HumanoidRootPart')
 local function off(part)
  if not string.find(part:GetAttribute('Ref') or '','^BedStand') then return false end
  if not me or self._player:GetAttribute('EHF3Scene') or self._player:GetAttribute('EHHiding') or self._player:GetAttribute('EHInVent') then return true end
  local d=part.Position-me.Position
  return math.abs(d.Y)>7 or d.Magnitude>95
 end
 for _,name in names do local part=Refs.Find(floor,name) or (env.Elevator and Refs.Find(env.Elevator,name));if part and not off(part) then table.insert(targets,part)end end
 if src then targets=src.targets or {} end
 if not src and floor:GetAttribute('EncounterId')=='Level4' and floor:GetAttribute('Stage')=='Jobs' then targets=self:_JobsHere(floor,targets) end
 local stage=floor:GetAttribute('TaskIndex')
 if floor:GetAttribute('EncounterId')~='Level5' then stage=nil end -- (the stage tweaks below are Level 5's)
 if stage==2 then
  local link=Refs.Find(floor,'ReplacementLink')
  -- (a pick-up predicted on this screen counts straight away: no waiting for the server)
  local predicted=link and self._player:GetAttribute('EHPredictCarry')~=nil and self._player:GetAttribute('EHPredictCarry')==link:GetAttribute('EHInteractionId')
  if link and (predicted or link:GetAttribute('EHItemState')=='Carried') then
   message=(predicted or link:GetAttribute('EHItemOwner')==self._player.UserId) and 'Put the fuse in the fuse box' or 'Help your teammate reach the fuse box'
   targets={Refs.Find(floor,'LinkSocket')}
  end
 elseif stage==3 then message..='  ('..tostring(floor:GetAttribute('BreakerProgress')or 0)..'/3)'
 elseif stage==6 and env.Elevator then targets={Refs.Find(env.Elevator,'ControlBox')} end
 -- ONE source of truth: the lines are composed here and written once, only when the composed
 -- state really changes, and only after it has held for a moment - so a burst of attribute
 -- updates (stage, target, fuse state) never flickers or stacks two objectives on screen.
 if src then self._spillFloor=floor;self._spillZones={} elseif not self._spillZones or self._spillFloor~=floor then
  self._spillFloor=floor;self._spillZones={}
  for _,d in floor:GetDescendants()do if d:IsA('BasePart') and d:GetAttribute('SlipHazard') then table.insert(self._spillZones,d) end end
 end
 local wet=false
 for _,z in self._spillZones do if z.Parent and z:GetAttribute('SlipActive')==true then wet=true;break end end
 -- (the mop task is retired while MopSideTask is off, so the line follows that switch; floor pay borrows it for a moment)
 local side=(wet and Level5.MopSideTask) and MOP_LINE or ''
  -- (Nov 21, Ryan) the optional line counts the puddles and stays up once they are all done (it used to vanish)
  local spillTotal,spillLeft=floor:GetAttribute('SpillsTotal'),floor:GetAttribute('SpillsRemaining')
  if Level5.MopSideTask and type(spillTotal)=='number' and spillTotal>0 and type(spillLeft)=='number' then
   side=spillLeft>0 and string.format('%s  (%d/%d)',MOP_LINE,spillTotal-spillLeft,spillTotal) or 'Puddles cleaned up (Optional)'
  end
 -- a new floor starts with a clean line: the last floor's objective is never shown on it, even for a frame
 if floor~=self._lastFloor then self._lastFloor=floor;self._shownState=nil;self._pending=nil;self._label.Text='';self._side.Text='';self._side.Visible=false end
 local composed=message..'\n'..side
 if composed~=self._pending then
  -- only a number changed (restart %, jobs done): no hold, no fade - the line just updates in place
  local sameShape=self._pending~=nil and (string.gsub(composed,'%d',''))==(string.gsub(self._pending,'%d',''))
  self._pending=composed;if not sameShape then self._pendingSince=now end
 end
 -- (Nov 16, Ryan: 'the objective fades out to a different one - this should NEVER occur') while the bar is
 -- hidden or still easing back in after a cutscene / black fade, a new objective is swapped in at once and with
 -- no fade of its own, so the bar only ever comes back already showing the right line
 local hidden=(self._cutK or 1)<.995 or (self._shownAt and now-self._shownAt<.3)
 if composed~=self._shownState and (self._shownState==nil or hidden or now-(self._pendingSince or now)>=.2) then
  self._shownState=composed
   if self._label.Text~=message then
    -- a number ticking over (restart %, jobs 2/5) updates the line in place; only a new objective fades in
    local same=(string.gsub(self._label.Text,'%d',''))==(string.gsub(message,'%d',''))
    self._label.Text=message;if not same and not hidden then self._textIn=os.clock() elseif hidden then self._textIn=nil end -- (fades in smoothly: _FadeStep)
   end
   -- (Nov 22 f, Ryan: 'the objective keeps fading for no reason') each line fades on its own: a change to the
   -- optional line never re-fades the main objective
   if self._side.Text~=side then
    local same=(string.gsub(self._side.Text,'%d',''))==(string.gsub(side,'%d',''))
    self._side.Text=side;if not same and not hidden then self._sideIn=os.clock() end
   end
  local showSide=side~='' and (self._expand or 1)>.02 -- (folded away: _FadeStep shows it again on opening)
  if self._side.Visible~=showSide then self._side.Visible=showSide end
 end
 -- Dropped items ALWAYS keep their white outline (through walls), whatever the current task is.
 if src then self._itemsFloor=floor;self._items={} elseif not self._items or self._itemsFloor~=floor or os.clock()>(self._itemsScan or 0) then
  -- (per floor, slow re-sweep. Dec 21 f5opt: every item is a registered, tagged interaction, so only the tagged parts are
  -- looked at instead of the whole floor)
  self._itemsFloor=floor;self._itemsScan=os.clock()+5;self._items={}
  for _,d in game:GetService('CollectionService'):GetTagged('EHInteractable')do if d:IsA('BasePart') and d:GetAttribute('EHItemState')~=nil and d:IsDescendantOf(floor) then table.insert(self._items,d)end end
 end
 for _,item in self._items do
  if item.Parent and item:GetAttribute('EHItemState')=='Dropped' and not table.find(targets,item) then table.insert(targets,item)end
 end
 -- an invisible hit box stands in for the visible control inside it: outline what you can see
 local expanded={}
 for _,target in targets do
  -- (Dec 5, Ryan: 'the tasks are unclear - white outlines') a hit box can name the thing to outline with an
  -- ObjectValue child 'OutlineTarget' (Floor 3's hit boxes sit in a folder, away from their machines)
  local ov=target and target:FindFirstChild('OutlineTarget')
  if ov and ov:IsA('ObjectValue') and ov.Value and ov.Value.Parent then
   table.insert(expanded,ov.Value)
  elseif target and target:IsA('BasePart') and OUTLINE_AS[target:GetAttribute('Ref') or ''] then
   -- (an authored swap: e.g. the valve's invisible hit box -> the wheel mesh, resolved in objectOf)
   table.insert(expanded,target)
  elseif target and target:IsA('BasePart') and target:GetAttribute('OutlineGroup') and target.Parent and target.Parent:IsA('Model') then
   -- the hit box marks a whole small machine: outline the machine as one shape
   table.insert(expanded,target.Parent)
  elseif target and target:IsA('BasePart') and target.Transparency>=.95 and target.Parent then
   local box=target.CFrame;local half=target.Size/2+Vector3.new(.15,.15,.15)
   local reach=math.max(target.Size.X,target.Size.Y,target.Size.Z)+.4
   local best,bestV
   for _,p in target.Parent:GetChildren()do
    if p:IsA('BasePart') and p~=target and p.Transparency<.95 then
     local l=box:PointToObjectSpace(p.Position)
     local v=p.Size.X*p.Size.Y*p.Size.Z
     -- (it has to actually fit in the hit box: a big shared backing panel behind several
     -- controls is never mistaken for the one control being asked for)
     local fits=math.max(p.Size.X,p.Size.Y,p.Size.Z)<=reach
     if fits and math.abs(l.X)<=half.X and math.abs(l.Y)<=half.Y and math.abs(l.Z)<=half.Z and (not best or v>bestV) then best,bestV=p,v end
    end
   end
   -- (no single visible part beside it - Floor 4's machines nest theirs one level down: keep the hit
   -- box, and bodyParts outlines the visible parts inside it / its machine instead of dropping it)
   table.insert(expanded,best or target)
  else table.insert(expanded,target) end
 end
 local asked=targets -- (the same order: one entry each)
 targets=expanded
 -- (Nov 21, Ryan) Level 4: the signs that Marty has been here (his timecard on the Records Office desk, his mug still
 -- steaming in the Break Room) are outlined like everything else until you have walked up to them; his gate badge
 -- on the locker is never outlined
 -- (Nov 24, Ryan: 'sometimes there are multiple outlines - only the one you're looking for') the clue outlines are
 -- gone: Marty's timecard read as a second keycard. Only the current objective is ever outlined now.
 if false and floor and floor:GetAttribute('EncounterId')=='Level4' and not floor:GetAttribute('BlackoutAt') then
  self._clueFound=self._clueFound or setmetatable({},{__mode='k'})
  local root=self._player.Character and self._player.Character:FindFirstChild('HumanoidRootPart')
  for _,ref in {'MartyTimecard','MartyMug'} do
   local o=Refs.Find(floor,ref)
   if o and not self._clueFound[o] then
    local p=o:IsA('Model') and o:GetPivot().Position or o.Position
    if root and (root.Position-p).Magnitude<6 then self._clueFound[o]=true else table.insert(targets,o) end
   end
  end
 end
 -- (R84, Ryan: 'when it says HIDE fade out the tasks and fade in the outlines for the places to hide ... then after he's gone fade them back in')
 local shelters=not src and self:_Shelters(floor) or nil
 if shelters then targets=shelters;asked={} end
 -- one outline per whole object (several parts of the same object share it)
 local want={}
 table.clear(OutlineBody.Task)
 for i,target in targets do
  local obj
  if target and target:IsA('BasePart') and target.Parent then obj=objectOf(target)
  elseif target and target:IsA('Model') and target.Parent then obj=OutlineBody.Adornee(target) end -- (its outer part, when one part is most of it)
  if obj then want[obj]=true;if asked[i] then OutlineBody.Task[asked[i]]=obj end end
 end
 for obj in want do if obj.Parent then self:_Mark(obj) end end
 for obj,mk in self._marks do if not want[obj] or not obj.Parent then self:_Unmark(obj) end end
end
-- every frame: the task bar's fade-in with the rest of the HUD, and a new objective's own fade
function Controller:_FadeStep()
 if not self._fadeParts then return end
 -- (R36) folding the lines away and back: a short eased fade, then the lines leave the list so the bar shrinks
 local want=self._player:GetAttribute('EHObjectiveCollapsed') and 0 or 1
 local dt=math.min(1/20,os.clock()-(self._lastFold or os.clock()));self._lastFold=os.clock()
 self._expand=self._expand or want
 if self._expand~=want then
  local step=dt/.22;self._expand=want>self._expand and math.min(want,self._expand+step) or math.max(want,self._expand-step)
 end
 local open=self._expand>.02
 if self._label.Visible~=open then self._label.Visible=open end
 local sideOn=open and self._side.Text~=''
 if self._side.Visible~=sideOn then self._side.Visible=sideOn end
 local e=self._expand;e=e*e*(3-2*e) -- (eased both ways, no bounce)
 if self._chevron then local r=180*(1-e);if self._chevron.Rotation~=r then self._chevron.Rotation=r end end -- (points up when open, down when folded)
 local a=1
 if Reveal.Active() or self._revealing then a=Reveal.Alpha();self._revealing=Reveal.Active() end
 -- (Nov 13) the task bar eases out for every cutscene and transition (camera shots, the lift ride, the
 -- intro, a black fade) and back in after, instead of sitting over them
 local ctx=self._input and self._input:GetContext()
 local away=self._player:GetAttribute('EHCinematic')~=nil or (ctx~=nil and ctx~='ActiveFloor')
 -- (Nov 16) a line that is about to change is never shown fading back in: the bar waits until it is current
 if self._pending~=nil and self._pending~=self._shownState and (self._cutK or 1)<.995 then away=true end
 -- (R78, Ryan: 'at the start don't have the objective wait, just fade the objectives in after that') no line yet: no bar at all
 if self._pending=='\n' or self._shownState=='\n' then away=true end
 local pg=self._player:FindFirstChild('PlayerGui')
 if not away and pg then for _,n in {'ArrivalCover','DescentFade','WakeLids','ArrivalText','IntroHud'} do local g=pg:FindFirstChild(n);if g and g.Enabled then away=true;break end end end
 self._cutK=self._cutK or (away and 0 or 1)
 self._cutK+=((away and 0 or 1)-self._cutK)*math.min(1,dt*(away and 9 or 4))
 if self._player:GetAttribute('EHFaceClose') then self._cutK=0 end -- (R74) a face against yours: gone at once
 local ck=self._cutK*self._cutK*(3-2*self._cutK)
 a*=ck
 -- (R64, A6) nothing lies over a screen while you read it
 self._readK=self._readK or 1;local readTo=self._reading and 0 or 1
 if self._readK~=readTo then local s=dt/.2;self._readK=readTo>self._readK and math.min(1,self._readK+s) or math.max(0,self._readK-s) end
 a*=self._readK*self._readK*(3-2*self._readK)
 local function inK(key) local t=self[key];if not t then return 1 end;local u=math.clamp((os.clock()-t)/.45,0,1);if u>=1 then self[key]=nil end;return u*u*(3-2*u) end
 local k,ks=inK('_textIn'),inK('_sideIn')
 for _,f in self._fadeParts do
  local obj,prop,base=f[1],f[2],f[3]
  local w=a
  if prop=='TextTransparency' and obj==self._label then w=a*k*e elseif prop=='TextTransparency' and obj==self._side then w=a*ks*e end
  -- (Nov 13) folding it away (the arrow, on every device) takes the OBJECTIVE heading with it; only the arrow stays
  if prop=='TextTransparency' and obj.Name=='Heading' and obj.Parent==self._label.Parent then w=a*e end
  local v=1-(1-base)*w
  if obj[prop]~=v then obj[prop]=v end
 end
end
function Controller:Start()
 -- (coins earned no longer borrow the optional line: Controllers.CoinPopController shows them)
 self._scope:Add(RunService.RenderStepped:Connect(function()local ok,err=pcall(self._FadeStep,self);if not ok then warn(err) end end))
 self._scope:Add(game.RunService.Heartbeat:Connect(function(dt)self._refresh+=dt;if self._refresh>=.15 then self._refresh=0;self:_Update()end end))
 -- (before the frame is drawn, so a moving object's outline is always exactly on it)
 RunService:BindToRenderStep('EHTaskOutlines',Enum.RenderPriority.Last.Value,function(dt)local ok,err=pcall(self._DrawOutlines,self,dt);if not ok then warn(err) end end)
 self._scope:Add(function()RunService:UnbindFromRenderStep('EHTaskOutlines')end)
end
function Controller:Destroy()
 for _,mk in self._marks or {} do mk.model:Destroy() end
 if self._fade then self._fade:Cancel()end;if self._scope then self._scope:Destroy()end
end
return table.freeze(Controller)
