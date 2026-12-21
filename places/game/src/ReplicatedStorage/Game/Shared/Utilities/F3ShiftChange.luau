--!nonstrict
-- (Dec 11) SHIFT CHANGE: the Floor 3 hook set-piece (vault "Dec11 - Horror Direction", hook table, F3).
-- Starts on the floor's Beat_LightsDie stamp (Level3Floor stamps it after the payoff cut, once the bypass is open and
-- the stage is Lift; SetPieceController then puts the hall lamps out from the back, StairLamp first). On top of that,
-- on THIS screen only:
--   * a lit path: a line of low glows from the back of the hall to the landing, lighting up from the lift outward
--   * black water: a black film comes in from the back wall toward the lift; every glow it reaches goes out, and the
--     ones left shrink, so the lit path narrows toward the lift
--   * when it reaches the foot of the stairs it stops; three knocks from the back of the hall (KnockSignal, in sync)
--   * standing in it: your heartbeat. Nothing else: no damage, no slowdown.
-- The tape talks in the present tense (server: MartyF3:_ShiftTape, texts Config.Level3.ShiftChange.Lines).
-- SAFETY: everything here is client-side, Anchored, CanCollide/CanQuery/CanTouch off, and never touches the floor's
-- own lamps, doors or the lift. It ends by itself (on the landing after the water has stopped, after 90 s, or when
-- the floor goes away) and destroys all it made. Studio: L3:Scare=shift (stamps Beat_LightsDie) or L3:Payoff.
local Players=game:GetService('Players')
local RunService=game:GetService('RunService')
local SoundService=game:GetService('SoundService')
local Shared=game.ReplicatedStorage.Game.Shared
local Config=require(Shared.Config.Level3)
local okK,Knock=pcall(require,Shared.Utilities.KnockSignal)
local player=Players.LocalPlayer
local M={}
local SC=Config.ShiftChange or {}
local DELAY,RUN=SC.Delay or 5,SC.Seconds or 40
local MAX_AGE=90
-- authored floor space (ElevatorDock at 0,-280,-8): the hall slab, the water stops short of the stairs (z -105..-80)
local HALL={x0=-146,x1=146,back=-276,front=-124,y=-292.5}
-- the walk back (a path query from the hall to the landing); heights are snapped to the floor at run time
local PATH={{3,-250},{3,-238},{3,-226},{2,-214},{4,-202},{1,-190},{1,-178},{2,-166},{3,-154},{6,-142},{4,-130},{4,-117},{3,-109},{3,-93},{2,-77},{1,-61},{0,-45},{0,-29}}
local GLOW=Color3.fromRGB(255,206,150)
local function now()return workspace:GetServerTimeNow() end
local function sfx(id,parent,vol,speed,life)
 if type(id)~='string' or id=='' then return nil end
 local s=Instance.new('Sound');s.SoundId=id;s.Volume=vol;s.PlaybackSpeed=speed or 1;s.RollOffMinDistance=10;s.RollOffMaxDistance=140
 s.Parent=parent;s:Play();if life then game:GetService('Debris'):AddItem(s,life) end
 return s
end
local function ghost(name,parent)
 local p=Instance.new('Part');p.Name=name;p.Anchored=true;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false;p.CastShadow=false
 p.Transparency=1;p.Size=Vector3.new(.2,.2,.2);p.Parent=parent;return p
end
local function run(floor,at)
 local dock=floor:FindFirstChild('ElevatorDock',true)
 local off=dock and (dock.Position-Vector3.new(0,-280,-8)) or Vector3.zero
 local folder=Instance.new('Folder');folder.Name='F3ShiftChange'
 local water=ghost('ShiftWater',folder)
 water.Material=Enum.Material.Glass;water.Color=Color3.fromRGB(7,8,8);water.Reflectance=.12
 local rp=RaycastParams.new();rp.FilterType=Enum.RaycastFilterType.Exclude;rp.RespectCanCollide=true
 local ex={folder};for _,p in Players:GetPlayers() do if p.Character then table.insert(ex,p.Character) end end;rp.FilterDescendantsInstances=ex
 local lamps={}
 for i,p in PATH do
  local guessY=p[2]>-124 and -280 or HALL.y;if p[2]>-124 and p[2]<-80 then guessY=-286 end
  local top=off+Vector3.new(p[1],guessY+7,p[2])
  local hit=workspace:Raycast(top,Vector3.new(0,-14,0),rp)
  local y=hit and hit.Position.Y or (off.Y+guessY)
  local part=ghost('ShiftGlow',folder);part.Position=Vector3.new(top.X,y+1.4,top.Z)
  local l=Instance.new('PointLight');l.Color=GLOW;l.Range=0;l.Brightness=1.4;l.Shadows=false;l.Parent=part
  table.insert(lamps,{part=part,light=l,z=p[2],on=false,dead=false,onAt=1+.22*(#PATH-i)}) -- from the lift outward
 end
 folder.Parent=workspace
 local heart=sfx(Config.Sounds.heart,SoundService,0,1,nil);if heart then heart.Looped=true end
 local self={floor=floor};local alive=true;local conn;local knocked=false
 local function kill(L) -- one dip, then dark (two changes over .4 s: no strobe)
  L.dead=true
  task.spawn(function()
   if not L.light.Parent then return end
   L.light.Brightness=.4;task.wait(.34);if L.light.Parent then L.light.Brightness=1.1 end;task.wait(.34) -- (Dec 16 flashfix) changes >=.34 s apart
   if L.light.Parent then L.light.Range=0 end
   sfx(Config.Sounds.click,L.part,.35,.6,2);sfx(Config.Sounds.lap or Config.Sounds.drip,L.part,.4,.7,3)
  end)
 end
 function self.stop(fade)
  if not alive then return end;alive=false
  if conn then conn:Disconnect() end
  if heart then heart:Destroy() end
  if not fade then folder:Destroy() return end
  task.spawn(function()
   local t0=os.clock();local w0=water.Transparency
   while os.clock()-t0<2 and folder.Parent do
    local u=(os.clock()-t0)/2;water.Transparency=w0+(1-w0)*u
    for _,L in lamps do if L.light.Parent and not L.dead then L.light.Brightness=1.4*(1-u) end end
    task.wait()
   end
   folder:Destroy()
  end)
 end
 conn=RunService.Heartbeat:Connect(function()
  local ok,err=pcall(function()
   if not floor.Parent then self.stop(false) return end
   local age=now()-at
   if age>MAX_AGE then self.stop(true) return end
   for _,L in lamps do if not L.on and not L.dead and age>=L.onAt then L.on=true;L.light.Range=14;sfx(Config.Sounds.click,L.part,.2,1.2,2) end end
   local u=math.clamp((age-DELAY)/RUN,0,1)^1.5 -- slow off the back wall, faster as it comes
   local front=HALL.back+(HALL.front-HALL.back)*u
   if age>=DELAY then
    local len=math.max(.2,front-HALL.back)
    water.Size=Vector3.new(HALL.x1-HALL.x0,.2,len)
    water.CFrame=CFrame.new(off+Vector3.new((HALL.x0+HALL.x1)/2,HALL.y+.12,HALL.back+len/2))
    water.Transparency=math.max(.06,1-(age-DELAY)/1.5)
   end
   for _,L in lamps do
    if L.on and not L.dead then
     if age>=DELAY and front>L.z+1 then kill(L) else L.light.Range=14-5*u end -- the lit path narrows
    end
   end
   local r=player.Character and player.Character:FindFirstChild('HumanoidRootPart')
   if r and heart then
    local l=r.Position-off
    local inWater=age>=DELAY and l.X>HALL.x0 and l.X<HALL.x1 and l.Z>HALL.back and l.Z<front and l.Y<HALL.y+7
    heart.Volume+=((inWater and .6 or 0)-heart.Volume)*.05
   end
   if u>=1 and not knocked then
    knocked=true
    if okK then local a=ghost('ShiftKnock',folder);a.Position=off+Vector3.new(0,HALL.y+18,HALL.back+6);pcall(Knock.At,a,at+DELAY+RUN) end
   end
   -- done: you are up on the landing and the water has stopped (the knocks have had their time)
   if r and u>=1 and age>DELAY+RUN+6 then local l=r.Position-off;if l.Z>-70 and l.Y>HALL.y+10 then self.stop(true) end end
  end)
  if not ok then warn('[ElevatorHorror] F3 shift change: '..tostring(err));self.stop(false) end
 end)
 return self
end
function M.Start(getFloor,scope)
 local seen=setmetatable({},{__mode='k'});local active=nil
 scope:Add(RunService.Heartbeat:Connect(function()
  local floor=getFloor();if not floor then return end
  if active and active.floor~=floor then active.stop(false);active=nil end
  local at=floor:GetAttribute('Beat_LightsDie')
  if type(at)=='number' and seen[floor]~=at then
   seen[floor]=at
   if now()-at<MAX_AGE-10 then if active then active.stop(false) end;active=run(floor,at) end
  end
 end))
 scope:Add(function()if active then active.stop(false);active=nil end end)
end
return M
