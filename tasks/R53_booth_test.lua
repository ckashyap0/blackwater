--!strict
-- texlua tasks/R53_booth_test.lua <scratch Game src> <R53_marty_cut_test.lua>
local function read(p)
 local file=assert(io.open(p));local s=file:read('*a');file:close();return s
end
local function section(text,start,stop)
 local i=assert(text:find(start,1,true),start)
 return text:sub(i,assert(text:find(stop,i,true),stop)-1)
end
local floors=arg[1]..'/ServerScriptService/GameServer/Floors/'
local shared=arg[1]..'/ReplicatedStorage/Game/Shared/'
local harness=read(arg[2])
local new,advance=assert(load(harness:sub(1,harness:find('local function advance',1,true)-1)..
 section(harness,'local function advance','\nend')..'\nend\nreturn new,advance','roof','t',setmetatable({arg={floors..'MartyF3.luau'}},{__index=_G})))()
local floorSrc=read(floors..'Level3Floor.luau')
local grey=read(shared..'Utilities/MartyGrey.luau')
local monitor=read(arg[1]..'/StarterPlayer/StarterPlayerScripts/GameClient/Controllers/BlackWaterController.luau')
local config=read(shared..'Config/Level3.luau')
local cfg=assert(load('return '..assert(config:match('Grey=(%b{})')),'config','t',{}))()
assert(cfg.Line.Text=="It's open. Go back up to the lift.")
local function noop()end
local time=100
local taskMock={delay=noop,wait=function(dt)coroutine.yield(dt)end}
local E=setmetatable({Config={Grey=cfg,Work={BypassWheel=3},Sounds={},Stands={C='stand'}},Floor={},Controller={},task=taskMock,workspace={GetServerTimeNow=function()return time end,CurrentCamera={}}},{__index=_G})
local wheel=assert(floorSrc:match("done=(function%(%)self:_Noise%(pos%('BypassWheel'%).-end)%,?}"))
E.pos=function()return {}end
local lib=section(floorSrc,'function Floor:_OpenBypass()','function Floor:_Payoff()')..floorSrc:match('function Floor:_Noise[^\n]+')..'\nreturn function(self)return ('..wheel..')() end'
local turn=assert(load(lib,'wheel','t',E))()
local function open(state,landing)
 local roof=new()
 roof.floor._npc=landing and {Parent=true} or nil
 roof:_Enter(state,{})
 roof.huntArmed=0
 local model=roof.model
 model.Parent=true
 model.GetAttribute=function(self,k)return self[k]end
 local old=model.SetAttribute
 function model:SetAttribute(k,value)
  if k=='GreyFaceAt' and self.BoothMartyAt then assert(roof.stopped and roof.state=='Gone') end
  old(self,k,value)
 end
 local floor=setmetatable({_boothFigure=true,_marty=roof,Model=model,_Now=function()return 100 end,_ReachIn=noop,_Publish=noop},{__index=E.Floor})
 assert(turn(floor))
 assert(model.GreyFaceAt and math.abs(model.GreyFaceAt-102.7)<.0001,tostring(model.GreyFaceAt)..' '..tostring(cfg.Delay))
 if landing then
  assert(not model.BoothMartyAt and roof:_OnLanding())
 elseif state=='Hidden' or state=='Overhead' then
  assert(model.BoothMartyAt==model.GreyFaceAt and roof.stopped and not roof.noise and not roof.huntArmed)
  for i=1,80 do advance(roof,.2);assert(roof.state=='Gone') end
 else
  assert(not model.BoothMartyAt and roof.state==state and roof.noise.amount==1)
 end
 return model
end
for _,state in ipairs({'Hidden','Overhead','Telegraph','Drop','Hunt','Search','Kill','Climb'}) do open(state) end
print('PASS final wheel and real Noise, Stop and Step. Eight states')
local function case(state,late,remove,landing,revoke)
 local model=open(state,landing)
 local at=model.GreyFaceAt
 local cap={IsA=function()return true end,TextTransparency=1}
 local player={Parent=true,GetAttribute=function()return true end}
 player.FindFirstChild=function()return {FindFirstChild=function()return {FindFirstChild=function()return cap end}end}end
 local actor,turned,disconnected
 local light={Enabled=false,IsA=function()return true end}
 local bulb={GetDescendants=function()return {light}end}
 local tpl={PrimaryPart=true}
 function tpl:Clone()
  local jacket={TextureID='original',IsA=function(_,k)return k=='BasePart'end}
  actor={PrimaryPart={CFrame={ToObjectSpace=function()return 1 end}},jacket=jacket,
   GetDescendants=function()return {jacket}end,
   FindFirstChild=function(self,k)return self[k]end,GetPivot=function()return 1 end,
   PivotTo=noop,GetBoundingBox=function()return {Position={Y=1}},{Y=2} end,
   Destroy=function(self)self.Parent=nil end}
  actor.GreyLooks={Destroy=function()actor.GreyLooks=nil end}
  return actor
 end
 E.ReplicatedStorage={FindFirstChild=function()return {FindFirstChild=function()return tpl end}end}
 E.Vector3={new=function(_,y)return setmetatable({Y=y},{__add=function()return 1 end})end}
 E.CFrame={lookAt=function()return 1 end}
 local stand={CFrame={LookVector=setmetatable({},{__mul=function()return {Unit=1} end})},Position={Y=1},Size={Y=2}}
 model.FindFirstChild=function()return {FindFirstChild=function()return {FindFirstChild=function()return stand end}end}end
 model.EncounterId='Level3'
 E.RunService={IsClient=function()return true end}
 E.workspace.FindFirstChild=function()return {FindFirstChild=function()return {GetChildren=function()return {model}end}end}end
 E.Players={LocalPlayer=player};E.G=cfg;E.M={};E.REALISM=true
 E.Refs={Find=function(_,key)if key=='BoothBulb' then return bulb end end};E.Color3={fromRGB=noop};E.oneShot=noop;E.warn=error
 E.gaze=function()turned=true;return {Disconnect=function()disconnected=true end}end
 E.TweenService={Create=function(_,target,_,fields)return {Play=function()target.TextTransparency=fields.TextTransparency end,Cancel=noop}end}
 E.TweenInfo={new=noop};E.Enum={Material={},EasingStyle={Quart=true}}
 local function convert(s)return (s:gsub('for ([%w_, ]+) in (.-) do','for %1 in pairs(%2) do'))end
 local script='local started=false; local played={}\n'..convert(section(grey,'local function build','-- (R48) the head turn')..section(grey,'local visible =','return M\n'))..'\n'..section(monitor,'function Controller:_Monitor','function Controller:Start()')..'\nreturn run'
 assert(load(script,'run + monitor','t',E))()
 E.MartyGrey=E.M
 local gui={FindFirstChild=noop}
 local binding={monitor={FindFirstChildOfClass=function()return gui end}}
 player.GetAttribute=function()return false end
 for _,delta in ipairs({-1,.4,3.25,4.15,4.9,6})do
  E.Controller:_Monitor(binding,model,at+delta)
  local stateNow=binding.monitorState
  local showsMarty=stateNow=='Lit' or stateNow=='Eyes'
  assert(showsMarty==(state=='Overhead' and delta>=0 and delta<4),'remote mismatch')
  if delta==4.9 then assert(stateNow=='Empty') end
 end
 player.GetAttribute=function()return true end
 local poll,co
 taskMock.spawn=function(fn,...)
  if not poll then poll=coroutine.create(fn)
  else
   local args={...}
   co=coroutine.create(function()fn(table.unpack(args))end)
  end
 end
 time=at+late
 E.M.Start()
 assert(coroutine.resume(poll))
 assert(coroutine.resume(poll))
 assert(co,'entry loop failed')
 local seen,emptyLight=false,false
 for i=1,240 do
  local age=time-at
  if remove and age>=remove then if revoke then model.BoothMartyAt=nil else model.Parent=nil end end
  local ok,dt=coroutine.resume(co);assert(ok,dt)
  E.Controller:_Monitor(binding,model,time)
  local present=actor and actor.Parent~=nil or false
  local cam=binding.monitorState
  if actor then assert(not actor.GreyLooks and actor.jacket.TextureID=='original' and actor.jacket.Anchored)end
  if age<0 and state=='Overhead' and model.Parent and model.BoothMartyAt then assert(present and not light.Enabled)end
  if late>=3.5 and time<at+cfg.Hold+cfg.Dark then assert(not actor and not light.Enabled and not cap.Text) end
  if landing and age>=0 and age<4 then assert(cam=='Empty' and not actor and not cap.Text) end
  assert((cam=='Lit' or cam=='Eyes')==(present and light.Enabled) or (age>=cfg.Hold and cam=='Static'),cam..' '..age)
  if age>4.29 and light.Enabled and not present then emptyLight=true end
  if present and light.Enabled then seen=true end
  if not model.Parent or (revoke and not model.BoothMartyAt) then assert(not present and cap.TextTransparency==1)end
  if coroutine.status(co)=='dead' then break end
  time=time+dt
 end
 assert(coroutine.status(co)=='dead' and not E.M.Active)
 local expected=state=='Overhead' and late<3.5 and (not remove or remove>0)
 if late>=3.5 then assert(emptyLight)end
 assert(not actor or not actor.Parent)
 assert(seen==expected and (not seen or (turned and disconnected)))
 assert((cap.Text==cfg.Line.Text)==(expected and (not remove or remove>3)))
 print('PASS',state,late,remove)
end
case('Overhead',-2.7);case('Hunt',0);case('Overhead',3.3);case('Overhead',4.5)
case('Overhead',0,2);case('Overhead',0,3.5)



case('Hidden',-2.7,nil,true)
case('Overhead',-2.7,-1)
case('Overhead',-2.7,-1,false,true)
for _,t in ipairs({3.49,3.5,3.9})do case('Overhead',t)end

