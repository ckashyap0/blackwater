--!nonstrict
-- (Dec 14 f3windows) FLOOR 3's pop-up jobs, in the same window as Floor 4's (Utilities.JobWindow; gui StarterGui.F3Tasks,
-- authored there in the Floor 4 window / HUD style). The server (Floors.Level3Windows) opens a job by setting EHL3Task and
-- checks the answer; this file only fills the panels in.
--   Dose   the shift log on the left (4 March is faded), the pump's dose on the right: set it, press SET
--   Jar1-3 (R69) the sample bottle held to the light: turn it until the specks in the water line up into something
--   Scope  match your sample's trace to the 1974 reference with FREQ and GAIN
-- Abstract touches, never in the way: the shift log writes one more line in the same hand, echoing your dose, then it is
-- gone; once, the scope trace answers your input backwards; on a match the SAMPLE stamp rewrites itself to the date.
local RunService=game:GetService('RunService')
local TweenService=game:GetService('TweenService')
local CAS=game:GetService('ContextActionService')
local AuthoredGui=require(game.ReplicatedStorage.Game.Shared.Utilities.AuthoredGui)
local JobWindow=require(game.ReplicatedStorage.Game.Shared.Utilities.JobWindow)
local Scope=require(game.ReplicatedStorage.Game.Shared.Utilities.CleanupScope)
local Controller={};Controller.__index=Controller
local SND={water='rbxassetid://9125741935',glass='rbxassetid://9120918417',beep='rbxassetid://9113880475',good='rbxassetid://9113867249',bad='rbxassetid://9119592127',click='rbxassetid://9118026602',flip='rbxassetid://9120098454'}
-- the HUD style (Dec 16 UI pass): text ebe8e1, muted 96928a, gold accent d6ac3e; the scope's phosphor is Floor 4's terminal green
local INK=Color3.fromHex('ebe8e1');local MUTED=Color3.fromHex('96928a');local GOLD=Color3.fromHex('d6ac3e');local RED=Color3.fromRGB(232,84,80)
local PHOS=Color3.fromHex('9cf0b0')
-- (R81, Ryan: 'for the first task make the UI a bit better') the shift log is a sheet of paper now, so its writing is dark
local PENCIL,FADED=Color3.fromHex('2c2721'),Color3.fromHex('6d6353')
local repeater=JobWindow.Repeater
function Controller.new(player,gui)return setmetatable({Name='F3WindowController',Dependencies={'InputController'},_player=player,_gui=gui},Controller)end
function Controller:Init(deps)
 self._input=deps.InputController;self._scope=Scope.new()
 self._tasks=AuthoredGui.Get(self._gui,'F3Tasks');self._tasks.Enabled=false
 self._jw=JobWindow.new({gui=self._tasks,player=self._player,input=self._input,blockKey='L3Task',serialAttr='EHL3TaskSerial',
  remote=function()local net=game.ReplicatedStorage.Game:FindFirstChild('Network');return net and net:FindFirstChild('Level3Task') end,
  controls=function()return self._controls end,
  sound=function(key,volume,speed)self:_Sound(key,volume,speed) end,
  onChange=function(w)self._window=w end})
end
function Controller:_Sound(key,volume,speed)
 local s=Instance.new('Sound');s.SoundId=SND[key];s.Volume=volume or .5;s.PlaybackSpeed=speed or 1;s.Parent=workspace.CurrentCamera
 s:Play();game:GetService('Debris'):AddItem(s,10);return s
end
function Controller:_Floor()
 local runtime=workspace:FindFirstChild('Runtime');local env=runtime and runtime:FindFirstChild('DescentEnvironment')
 if not env then return nil end
 for _,m in env:GetChildren()do if m:GetAttribute('EncounterId')=='Level3' then return m end end
end
local function nums(s)local t={};for n in string.gmatch(tostring(s or ''),'%d+')do table.insert(t,tonumber(n)) end;return t end
------------------------------------------------ DOSE (shift log + pump)
function Controller:_JobDose(w,body)
 local p=body.Dose;p.Visible=true
 local floor=self:_Floor()
 local log=nums(floor and floor:GetAttribute('DoseLog'));if #log<4 then log={40,45,40,50} end
 local target=log[4]
 local book,pump=p.Log,p.Pump
 for i=1,4 do
  local row=book['Row'..i]
  row.Text=string.format('%d MAR',i);row.Value.Text=string.format('%.1f',log[i]/10)
  -- the older lines are plain; today's (4 March, the one in the box) has nearly faded out
  row.TextColor3=i<4 and FADED or PENCIL;row.Value.TextColor3=row.TextColor3;row.Value.TextTransparency=i<4 and 0 or .55
 end
 local echo=book.Row5;echo.Visible=false;echo.TextTransparency=1;echo.Value.TextTransparency=1
 local v=target;while math.abs(v-target)<15 do v=math.random(4,16)*5 end
 local disp,track=pump.Screen.Display,pump.Track;local echoed=false
 disp.TextColor3=INK
 local function draw()disp.Text=string.format('%.1f',v/10);track.Fill.Size=UDim2.fromScale((v-20)/60,1);track.Knob.Position=UDim2.fromScale((v-20)/60,.5);if echo.Visible then echo.Value.Text=string.format('%.1f',v/10) end end
 draw()
 local function nudge(d)
  if w.done then return end
  v=math.clamp(v+d,20,80);self:_Sound('click',.12,1.5);disp.TextColor3=INK;draw()
  -- (abstract) once, a fifth line is written under today's in the same hand and copies the dose you dial, then fades
  if not echoed then echoed=true
   task.delay(1.2+math.random()*1.5,function()
    if self._window~=w or w.done then return end
    echo.Visible=true;draw()
    for _,x in {echo,echo.Value} do TweenService:Create(x,TweenInfo.new(.8),{TextTransparency=.35}):Play() end
    task.delay(2.8,function()for _,x in {echo,echo.Value} do if x.Parent then TweenService:Create(x,TweenInfo.new(1.2),{TextTransparency=1}):Play() end end end)
   end)
  end
 end
 repeater(w,pump.Minus,function()nudge(-5) end);repeater(w,pump.Plus,function()nudge(5) end)
 local function set()
  if w.done then return end
  if v==target then disp.TextColor3=GOLD;self:_Sound('flip',.5,.9);self._jw:Success(w,v)
  else disp.TextColor3=RED;self:_Sound('bad',.35,1.2) end
 end
 w.scope:Add(pump.Set.Activated:Connect(set))
end
------------------------------------------------ SCOPE (match the 1974 trace)
local DOTS=48
local function wave(fr,ga,x,t)return math.sin((x*(.8+.35*fr)+t*.25)*math.pi*2)*(.1+.035*ga) end
function Controller:_JobScope(w,body)
 local p=body.Scope;p.Visible=true
 local floor=self:_Floor()
 local ref=nums(floor and floor:GetAttribute('ScopeRef'));if #ref<2 then ref={5,5} end
 local scr=p.Screen
 local refDots,liveDots={},{}
 for i=1,DOTS do refDots[i]=scr.Ref['D'..i];liveDots[i]=scr.Live['D'..i] end
 local val={ref[1],ref[2]}
 while val[1]==ref[1] do val[1]=math.random(1,9) end
 while val[2]==ref[2] do val[2]=math.random(1,9) end
 -- (R110, Ryan: 'much less text') two traces on a screen: the dim one is the old one, the bright one is yours. No labels on it
 local matched,mirrorUntil,mirrorUsed=false,0,false
 local function pips(group,n)for k=1,9 do group.Pips['P'..k].BackgroundTransparency=k<=n and 0 or .8 end end
 local function refresh()pips(p.Freq,val[1]);pips(p.Gain,val[2]) end
 refresh()
 local function nudge(k,d)
  if w.done or matched then return end
  val[k]=math.clamp(val[k]+d,1,9);self:_Sound('click',.1,1.5);refresh()
  -- (abstract) once, a few seconds after you start, the trace answers your input backwards for a moment
  if not mirrorUsed then mirrorUsed=true
   task.delay(2+math.random()*3,function()if self._window==w and not matched then mirrorUntil=os.clock()+1.4 end end)
  end
  if val[1]==ref[1] and val[2]==ref[2] then
   matched=true
   self:_Sound('flip',.5,.8)
   task.spawn(function()
    task.wait(.9);if self._window==w then self._jw:Success(w,{val[1],val[2]}) end
   end)
  end
 end
 repeater(w,p.Freq.Minus,function()nudge(1,-1) end);repeater(w,p.Freq.Plus,function()nudge(1,1) end)
 repeater(w,p.Gain.Minus,function()nudge(2,-1) end);repeater(w,p.Gain.Plus,function()nudge(2,1) end)
 -- (a reduced-motion player gets a still trace)
 local still=self._player:GetAttribute('EHReduceMotion')==true
 local t0=os.clock()
 w.scope:Add(RunService.RenderStepped:Connect(function()
  local t=still and 0 or (os.clock()-t0)
  local sign=os.clock()<mirrorUntil and -1 or 1
  for i=1,DOTS do
   local x=(i-1)/(DOTS-1)
   refDots[i].Position=UDim2.fromScale(x,.5-wave(ref[1],ref[2],x,t))
   liveDots[i].Position=UDim2.fromScale(x,.5-sign*wave(val[1],val[2],x,t))
   liveDots[i].BackgroundColor3=matched and INK or PHOS
  end
 end))
end
------------------------------------------------ JAR (the water sample, R69)
-- The specks hang in the water at different depths, so they only make a shape from one side. Drag the bottle, or hold < >.
-- Nothing is timed. (R81) four shapes: a hand, a face, an eye, a man. The server deals them, no two alike in a run (JarShape); once you have
-- it, it moves, fast, and the bottle is taken.
local Shapes=require(game.ReplicatedStorage.Game.Shared.Config.JarShapes)
local FAR,HOLD=6.5,.3 -- degrees that count as lined up, and for how long
local SPAN=Vector2.new(.197,.425) -- how much of the picture a shape fills (its half width and half height)
function Controller:_Stream(w,n)
 -- the tap runs while you hold the bottle: dark water into the basin, on this screen only
 local floor=self:_Floor();local tap=floor and floor:FindFirstChild('SampleTap'..n,true);local a=tap and tap:FindFirstChild('Spout')
 if not a then return end
 local p=Instance.new('Part');p.Name='SampleStream';p.Shape=Enum.PartType.Cylinder;p.Anchored=true;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false;p.CastShadow=false
 p.Material=Enum.Material.SmoothPlastic;p.Color=Color3.fromRGB(34,30,20);p.Reflectance=.06
 local drop=a:GetAttribute('Drop') or 1
 p.Size=Vector3.new(drop,.07,.07);p.CFrame=CFrame.new(a.WorldPosition-Vector3.new(0,drop/2,0))*CFrame.Angles(0,0,math.pi/2);p.Parent=workspace
 local s=Instance.new('Sound');s.SoundId=SND.water;s.Looped=true;s.Volume=.16;s.PlaybackSpeed=1.5;s.RollOffMaxDistance=40;s.Parent=p;s:Play()
 w.scope:Add(p)
end
function Controller:_JobJar(w,body,n)
 local p=body.Jar;p.Visible=true
 local floor=self:_Floor()
 local goal=nums(floor and floor:GetAttribute('JarTurn'))[n] or 120
 local name=string.split(tostring(floor and floor:GetAttribute('JarShape') or ''),',')[n];if not (name and Shapes[name]) then name=n==1 and 'Hand' or 'Face' end
 local from,to=Shapes[name],Shapes[name..'End']
 local dots={};for i=1,#from do dots[i]=p.Specks['S'..i] end
 -- start well away from the answer, from either side
 local yaw=goal+(math.random()<.5 and -1 or 1)*math.random(48,80);local want=yaw
 local near,burst=0,0
 local still=self._player:GetAttribute('EHReduceMotion')==true
 local function off()local d=(want-goal)%180;return d>90 and d-180 or d end
 local function turn(d)if w.done or w.found then return end;want+=d end
 -- (R110, Ryan: 'do the task so the bottle fills up') the water comes up in the glass first (Jar.Air is what is still empty), and the specks with it
 local FILL,air=2.4,p:FindFirstChild('Air')
 local level=0
 self:_Stream(w,n)
 JobWindow.Dragger(w,p,function(d)turn(d.X*.32) end)
 repeater(w,p.Left,function()turn(-5) end);repeater(w,p.Right,function()turn(5) end)
 local t0=os.clock()
 w.scope:Add(RunService.RenderStepped:Connect(function(dt)
  local t=os.clock()-t0
  level=math.clamp(t/FILL,0,1);level=level*level*(3-2*level)
  if air then air.Size=UDim2.fromScale(air.Size.X.Scale,.8*(1-level)+.06+.006*math.sin(t*5)*(1-level)) end
  if not w.found then
   if level>=1 and math.abs(off())<FAR then near+=dt else near=0 end
   if near>HOLD then
    w.found=true;want-=off();self:_Sound('flip',.35,.7)
    -- it holds still just long enough to see what it is
    task.delay(.55,function()
     if self._window~=w then return end
     burst=os.clock();self:_Sound('glass',.75,(name=='Face' or name=='Man') and .8 or 1)
     task.delay(.6,function()if self._window==w then self._jw:Success(w,math.round(want)) end end)
    end)
   end
  end
  -- heavy water: the specks come round a little after the glass
  yaw+=(want-yaw)*(1-math.exp(-dt*(w.found and 14 or 7)))
  local a=math.rad(yaw-goal);local c,s=math.cos(a),math.sin(a)
  local k=burst>0 and math.min(1,(os.clock()-burst)/.09) or 0
  local calm=(w.found or still) and 0 or 1
  for i,dot in dots do
   local q=from[i];if k>0 then q=q:Lerp(to[i],k) end
   local x=q.X*c+q.Z*s;local depth=-q.X*s+q.Z*c
   local bob=calm*.012
   dot.Position=UDim2.fromScale(.5+(x+math.sin(t*.7+i*2.4)*bob)*SPAN.X,.52-(q.Y+math.cos(t*.6+i*1.7)*bob)*SPAN.Y)
   local r=5+1.6*depth;dot.Size=UDim2.fromOffset(r,r)
   local under=math.clamp((dot.Position.Y.Scale-(.8*(1-level)+.06))*12,0,1)
   dot.BackgroundTransparency=1-(1-(w.found and .04 or .28-.18*depth))*under
  end
 end))
end
------------------------------------------------------------------ lifecycle
local FIRST={Dose=function(b)return b.Dose.Pump.Plus end,Scope=function(b)return b.Scope.Freq.Plus end,Jar=function(b)return b.Jar.Right end}
function Controller:_Open(id)
 local jar=string.match(id,'^Jar(%d)$')
 local build=self['_Job'..(jar and 'Jar' or id)];if not build then return end
 self._jw:Open(id,{build=function(w,body)return build(self,w,body,tonumber(jar)) end,first=FIRST[jar and 'Jar' or id]})
end
-- (R110) the glasses and the chute, on this screen: the glass in a sink goes when somebody takes it, a bottle put in the chute goes down it and
-- turns up behind the window of the machine; and a tap says FILL BOTTLE to the one who has a glass
function Controller:_Samples()
 local f=self:_Floor()
 if f~=self._sf then self._sf=f;self._sm=nil end
 if not f then return end
 local s=self._sm
 if not s then
  s={glass={},taps={},inn={},n=0};self._sm=s
  for i=1,2 do s.taps[i]=f:FindFirstChild('SampleTap'..i,true);local sink=f:FindFirstChild('SampleSink'..i,true);s.glass[i]=sink and sink:FindFirstChild('SampleGlass');s.inn[i]=f:FindFirstChild('ChuteBottle'..i,true) end
  local c=f:FindFirstChild('SampleChute',true);s.mouth=c and c:FindFirstChild('Mouth');s.at=f:GetAttribute('ChuteAt');s.n=f:GetAttribute('ChuteN') or 0
  s.shown=0;if not (s.taps[1] and s.inn[2] and s.mouth) then self._sm=nil;return end -- (still arriving)
 end
 local function see(m,on)for _,p in m:GetChildren() do if p:IsA('BasePart') then p.Transparency=on and (p:GetAttribute('T') or 0) or 1 end end end
 local mine=self._player:GetAttribute('EHSample')
 local label=mine=='Empty' and 'FILL BOTTLE' or mine=='Full' and 'HANDS FULL' or 'TAKE BOTTLE'
 for i=1,2 do
  local t=s.taps[i];if t and t:GetAttribute('EHInteractionLabel')~=label then t:SetAttribute('EHInteractionLabel',label) end
  local g=s.glass[i]
  local gone=f:GetAttribute('Glass'..i..'At')~=nil
  if g and gone and not s['gone'..i] then s['gone'..i]=true;for _,p in g:GetChildren() do if p:IsA('BasePart') then p.Transparency=1 end end end
 end
 local n,at=f:GetAttribute('ChuteN') or 0,f:GetAttribute('ChuteAt')
 if at~=s.at then
  s.at=at;s.fall=n
  task.spawn(function()
   local src=game.ReplicatedStorage.HandProps:FindFirstChild('SampleGlassFull');if not src then return end
   local b=src:Clone();b:ScaleTo(.9);b.Name='ChuteFall';b.Parent=workspace
   local p0=s.mouth.WorldPosition
   local function snd(key,v,sp,late)task.delay(late,function()local a=Instance.new('Attachment');a.WorldPosition=p0-Vector3.new(0,1,0);a.Parent=workspace.Terrain;local x=Instance.new('Sound');x.SoundId=SND[key];x.Volume=v;x.PlaybackSpeed=sp;x.RollOffMaxDistance=45;x.Parent=a;x:Play();game:GetService('Debris'):AddItem(a,5) end) end
   snd('glass',.5,1.25,.28);snd('glass',.35,.8,.62);snd('flip',.4,.7,.95)
   local t0=os.clock()
   while os.clock()-t0<.55 and b.Parent do
    local u=(os.clock()-t0)/.55
    b:PivotTo(CFrame.new(p0+Vector3.new(0,1-2.3*u*u,0))*CFrame.Angles(0,u*1.4,math.rad(5*math.sin(u*9))))
    for _,q in b:GetChildren() do if q:IsA('BasePart') and q.Position.Y<p0.Y-.02 then q.Transparency=1 end end -- (the pipe is round it)
    RunService.RenderStepped:Wait()
   end
   b:Destroy();task.wait(.45);s.fall=nil
  end)
 end
 local show=s.fall and s.fall-1 or n
 for i=1,2 do local on=i<=show;if s['in'..i]~=on and s.inn[i] then s['in'..i]=on;see(s.inn[i],on) end end
end
function Controller:Start()
 task.spawn(function()
  local scripts=self._player:WaitForChild('PlayerScripts');local module=scripts:WaitForChild('PlayerModule',10)
  if module then local ok,controls=pcall(function()return require(module):GetControls()end);if ok then self._controls=controls end end
 end)
 self._scope:Add(self._player:GetAttributeChangedSignal('EHL3Task'):Connect(function()
  local id=self._player:GetAttribute('EHL3Task')
  if id then self:_Open(id) elseif self._window and not self._window.done then self._jw:Close(false) end
 end))
 CAS:BindAction('BlackwaterL3Task',function(_,state)
  if not self._window then return Enum.ContextActionResult.Pass end
  if state==Enum.UserInputState.Begin then self._jw:Close(true) end
  return Enum.ContextActionResult.Sink
 end,false,Enum.KeyCode.Backspace,Enum.KeyCode.ButtonB)
 self._scope:Add(function()CAS:UnbindAction('BlackwaterL3Task')end)
 -- leaving the floor (death, results, the lift) closes any open window
 self._scope:Add(RunService.Heartbeat:Connect(function()
  if os.clock()>(self._sAt or 0) then self._sAt=os.clock()+.1;local ok,e=pcall(self._Samples,self);if not ok and not self._sWarn then self._sWarn=true;warn('[ElevatorHorror] F3 samples: '..tostring(e)) end end
  if self._window and self._input:GetContext()~='ActiveFloor' then self._jw:Close(true) end
 end))
end
function Controller:Destroy()
 if self._window then self._jw:Close(true) end
 if self._scope then self._scope:Destroy() end
end
return table.freeze(Controller)
