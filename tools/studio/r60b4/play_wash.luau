-- Client, in a playtest on Floor 3 at stage Beds, alone (two filters). Presses every step of the wash through the server's own
-- checks and steps the client modules by hand (a hidden Studio view runs no RenderStepped). play_guard.luau runs on the server first.
local pl=game.Players.LocalPlayer local L=workspace.Runtime.DescentEnvironment.Level3
local Sh=game.ReplicatedStorage.Game.Shared local net=game.ReplicatedStorage.Game.Network
local GC=pl.PlayerScripts:FindFirstChild('GameClient') or game.StarterPlayer.StarterPlayerScripts.GameClient
local W=require(Sh.Utilities.F3WorkProps) local V=require(Sh.Utilities.F3WashView) local SP=require(GC.Controllers.SetPieceController)
local ref={} for _,d in L:GetDescendants() do local r=d:GetAttribute('Ref') if r then ref[r]=d end end
local STAND=ref.BedStand1.Position.Y-.2 -- the floor plays at another height than in Edit
local root=pl.Character.HumanoidRootPart local o={} local function say(s) o[#o+1]=s end
local view,glass=W.new(L),V.new(L) local fake=setmetatable({_machines={}},{__index=SP})
local bad={} local function guard(n,f,...) local ok,e=pcall(f,...) if not ok and not bad[n] then bad[n]=true say(n..' ERROR '..tostring(e)) end end
local function step(dt) guard('PROPS',view.Step,view,pl,dt,1) guard('MACHINE',fake._MachineStep,fake,dt) guard('WASHVIEW',glass.Step,glass,dt,1,false) end
local function run(t,each) local e=os.clock()+t while os.clock()<e do step(task.wait()) if each then each() end end end
local ver=require(Sh.Constants).SchemaVersion workspace:SetAttribute('BWSeq',math.max(workspace:GetAttribute('BWSeq') or 0,100000))
local function send(a,p) p.characterEpoch=pl:GetAttribute('EHCharacterEpoch') local q=workspace:GetAttribute('BWSeq')+1 workspace:SetAttribute('BWSeq',q) net.ClientAction:FireServer({schemaVersion=ver,requestId=q,action=a,payload=p}) end
local why local c=pl:GetAttributeChangedSignal('EHInteractionReason'):Connect(function() why=pl:GetAttribute('EHInteractionReason') end)
local function lamps() local r={} for n=1,6 do local s='' for k,ch in {Service='g',Wash='r',Washing='a'} do if ref.FilterPanel['Lamp_'..n..'_'..k].Material==Enum.Material.Neon then s..=ch end end r[n]=n..(s=='' and '-' or s) end return table.concat(r,' ') end
local clock0=os.clock()
local function press(r,each)
 local t=ref[r] local id=t:GetAttribute('EHInteractionId') why=nil local side=t.Position.X>0 and -1 or 1
 local p=t.Position+Vector3.new(3.4*side,0,0) root.AssemblyLinearVelocity=Vector3.zero root.CFrame=CFrame.lookAt(Vector3.new(p.X,STAND,p.Z),Vector3.new(t.Position.X,STAND,t.Position.Z)) run(.4,each)
 local label=t:GetAttribute('EHInteractionLabel') local s0=os.clock()
 send('BeginInteraction',{interactionId=id}) local n=0 run(.15,each) local held=pl:GetAttribute('EHInteractionState')=='Holding' local e=os.clock()+5
 while pl:GetAttribute('EHInteractionState')=='Holding' and os.clock()<e do n+=1 if n%20==0 then send('ContinueInteraction',{interactionId=id}) end step(task.wait()) if each then each() end end
 local took=os.clock()-s0 run(.2,each)
 say(string.format('%s "%s": started %s, %s %s, %.1f s | %s | lamps %s',r,tostring(label),tostring(held),tostring(pl:GetAttribute('EHInteractionState')),tostring(why),took,tostring(L:GetAttribute('TaskText')),lamps()))
end
local function tilt(p,base) local _,a=(base:Inverse()*p:GetPivot()):ToAxisAngle() return math.deg(a) end
local function near(a,b) return math.abs(a.R-b.R)+math.abs(a.G-b.G)+math.abs(a.B-b.B)<.03 end
local BROWN,CLEAR=Color3.fromRGB(84,62,36),Color3.fromRGB(158,176,174)
local set={} for n=1,6 do if L:GetAttribute('Wash'..n)=='Due' then set[#set+1]=n end end
run(.2) say('drawn: '..table.concat(set,',')..' | outline '..tostring(L:GetAttribute('TaskTargets'))..' | '..tostring(L:GetAttribute('TaskText'))..' | lamps '..lamps())
for k,n in set do
 local T=ref['WashTable'..n] local air,wash,needle,float,water,black=T.Air,T.Wash,T.Needle,T.Float,T.Water,T.Black local spray=T:FindFirstChildWhichIsA('ParticleEmitter',true)
 local b={a=air:GetPivot(),w=wash:GetPivot(),n=needle:GetPivot(),f=float:GetPivot()} local hinge=wash:GetPivot().Position
 local tipDir=(wash.Position-hinge).Unit
 press('BedStand'..n)
 local maxA,maxN,sprayed,front=0,0,false,0 local toPlayer=Vector3.new(n>3 and -1 or 1,0,0)
 press('WashAir'..n,function() maxA=math.max(maxA,tilt(air,b.a)) maxN=math.max(maxN,tilt(needle,b.n)) sprayed=sprayed or spray.Enabled end)
 run(1,function() maxA=math.max(maxA,tilt(air,b.a)) maxN=math.max(maxN,tilt(needle,b.n)) sprayed=sprayed or spray.Enabled front=math.max(front,(air.Position-b.a.Position):Dot(toPlayer)) end)
 say(string.format('  AIR lever %.0f deg, tip towards player %.2f, needle swung %.0f, spray %s, glass brown %s',maxA,front,maxN,tostring(sprayed),tostring(near(water.Color,BROWN))))
 run(2.5) say(string.format('  after the blow: lever back at %.0f, spray %s',tilt(air,b.a),tostring(spray.Enabled)))
 press('WashLever'..n)
 if k==1 then
  press('WashLever'..n) say('  stopped early: step '..tostring(L:GetAttribute('WashStep'..n)))
  press('WashLever'..n) say('  this hold landed after another player had started it: step '..tostring(L:GetAttribute('WashStep'..n))..' (4 = still washing)')
 end
 local s0,half=os.clock(),nil
 while workspace:GetServerTimeNow()<(L:GetAttribute('WashClearAt'..n) or 0)+.1 and os.clock()-s0<12 do step(task.wait()) half=half or (not near(water.Color,BROWN) and not near(water.Color,CLEAR)) end
 run(k==1 and .1 or 3)
 say(string.format('  water: in between seen %s, clear %s, float sank %.2f, WASH lever %.0f deg, black in the glass %s, height %.2f of 1.10, foot %.2f above the desk',tostring(half),tostring(near(water.Color,CLEAR)),b.f.Position.Y-float:GetPivot().Position.Y,tilt(wash,b.w),tostring(black.LocalTransparencyModifier==0),black.Size.X,black.Position.Y-black.Size.X/2-T.PrimaryPart:GetPivot().Position.Y-3.2))
 press('WashLever'..n) run(.8) say(string.format('  WASH lever back at %.0f',tilt(wash,b.w)))
 if k==1 then press('BedStand'..n) end
 say('  Wash'..n..' = '..tostring(L:GetAttribute('Wash'..n))..', stage '..tostring(L:GetAttribute('Stage')))
end
say(string.format('hands and water: %.0f s in all',os.clock()-clock0))
local e=os.clock()+20 while (L:GetAttribute('Stage')~='Filter4' or pl:GetAttribute('EHCinematic')) and os.clock()<e do step(task.wait()) end
local blink={} run(2.2,function() blink[lamps():match('4%S+')]=true end) local l={} for x in blink do l[#l+1]=x end
say('stage '..tostring(L:GetAttribute('Stage'))..', Filter 4 lamps over 2 s: '..table.concat(l,' / '))
view:Destroy() glass:Destroy() c:Disconnect() return table.concat(o,'\n')
