-- Client, in a playtest on Floor 3 (stage Samples): presses every job of batch 3 through the real server path (range, sight,
-- hold time) from a standing place in front of it, and steps the two client modules by hand, since a hidden Studio view
-- runs no RenderStepped. Reads what the parts on this screen did.
local pl=game.Players.LocalPlayer local L=workspace.Runtime.DescentEnvironment.Level3
local Sh=game.ReplicatedStorage.Game.Shared local net=game.ReplicatedStorage.Game.Network
local GC=pl.PlayerScripts:FindFirstChild('GameClient') or game.StarterPlayer.StarterPlayerScripts.GameClient
local W=require(Sh.Utilities.F3WorkProps) local SP=require(GC.Controllers.SetPieceController)
local ref={} for _,d in L:GetDescendants() do local r=d:GetAttribute('Ref') if r then ref[r]=d end end
local root=pl.Character.HumanoidRootPart local o={} local function say(s) o[#o+1]=s end
local view=W.new(L) local fake=setmetatable({_machines={}},{__index=SP})
local function step(dt) local okA,a=pcall(view.Step,view,pl,dt,1) local okB,b=pcall(fake._MachineStep,fake,dt) if not okA then say('CLIENT ERROR '..tostring(a)) end if not okB then say('MACHINE ERROR '..tostring(b)) end end
local function run(t,each) local e=os.clock()+t while os.clock()<e do step(task.wait()) if each then each() end end end
local ver=require(Sh.Constants).SchemaVersion workspace:SetAttribute('BWSeq',math.max(workspace:GetAttribute('BWSeq') or 0,100000))
local function send(a,p) p.characterEpoch=pl:GetAttribute('EHCharacterEpoch') local q=workspace:GetAttribute('BWSeq')+1 workspace:SetAttribute('BWSeq',q) net.ClientAction:FireServer({schemaVersion=ver,requestId=q,action=a,payload=p}) end
local function stand(p,look) root.AssemblyLinearVelocity=Vector3.zero root.CFrame=CFrame.lookAt(p,Vector3.new(look.X,p.Y,look.Z)) run(.7) end
local why local c=pl:GetAttributeChangedSignal('EHInteractionReason'):Connect(function() why=pl:GetAttribute('EHInteractionReason') end)
local function press(r,from,each) -- from: studs in front of the target
 local t=ref[r] local id=t:GetAttribute('EHInteractionId') why=nil
 stand(t.Position+from,t.Position) local d=(root.Position-t.Position).Magnitude
 send('BeginInteraction',{interactionId=id}) local n=0
 run(.15) local held=pl:GetAttribute('EHInteractionState')=='Holding' local e=os.clock()+4
 while pl:GetAttribute('EHInteractionState')=='Holding' and os.clock()<e do n+=1 if n%20==0 then send('ContinueInteraction',{interactionId=id}) end step(task.wait()) if each then each() end end
 run(.25) say(string.format('%s %s: started %s, ended %s %s, %.1f studs away, stage %s | %s',r,tostring(id),tostring(held),tostring(pl:GetAttribute('EHInteractionState')),tostring(why),d,tostring(L:GetAttribute('Stage')),tostring(L:GetAttribute('TaskText'))))
end
local S=Vector3.new(0,0,-4)
local function deg(cf,base) local _,a=(base:Inverse()*cf):ToAxisAngle() return math.deg(a) end
local function hands() local l={} for _,x in workspace.CurrentCamera:GetChildren() do if x.Name=='Raw' or x.Name=='Clear' then l[#l+1]=x.Name end end return '['..table.concat(l,',')..']' end
-- B1, B3
for i=1,2 do local lev=ref['TapLever'..i] local b=lev:GetPivot() local most,wet=0,false
 press('SampleTap'..i,Vector3.new(0,0,-3.4),function() most=math.max(most,deg(lev:GetPivot(),b)) wet=wet or ref['TapStream'..i].LocalTransparencyModifier==0 end)
 run(1) say(string.format('  lever turned %.0f, stem moved %.3f, water ran %s, back at %.1f, in hand %s',most,(lev:GetPivot().Position-b.Position).Magnitude,tostring(wet),deg(lev:GetPivot(),b),hands())) end
-- C1
press('Analyser',Vector3.new(0,0,-3.6)) say('  window '..tostring(pl:GetAttribute('EHL3Task'))..', bottles in unit '..tostring(L:GetAttribute('SamplesInUnit'))..', tubes seen '..tostring(ref.UnitTubes.LocalTransparencyModifier==0)..', in hand '..hands())
run(3) local a,b=tostring(L:GetAttribute('ScopeRef')):match('(%d+),(%d+)') net.Level3Task:FireServer('Done','Scope',pl:GetAttribute('EHL3TaskSerial'),{tonumber(a),tonumber(b)}) run(.6)
root.CFrame=CFrame.new(60,24,-60) local pen0,far=ref.UnitPen.Position,0 local t0=os.clock() local seenDots,ans,nxt=0,nil,nil
while os.clock()-t0<14 and not nxt do step(task.wait()) far=math.max(far,(ref.UnitPen.Position-pen0).Magnitude) if L:GetAttribute('AnalysedAt') and not ans then ans=os.clock()-t0 for _,d in ref.UnitChart.Chart.Trace:GetChildren() do if d.Visible then seenDots+=1 end end say('  answer on the bar: '..tostring(L:GetAttribute('TaskText'))) end if L:GetAttribute('Stage')=='Beds' then nxt=os.clock()-t0 end end
say(string.format('  player %d studs away: answer after %.1f s, filters after %.1f s, pen moved %.2f, dots %d of 60, strip %s',(Vector3.new(60,24,-60)-ref.Analyser.Position).Magnitude,ans or -1,nxt or -1,far,seenDots,tostring(ref.UnitChart.Chart.Strip.Visible)))
-- back on the ground: a fall ends a solo run
stand(ref.Analyser.Position+Vector3.new(0,.5,-3.6),ref.Analyser.Position)
-- B4
for n in tostring(L:GetAttribute('BedOrder')):gmatch('%d') do local side=tonumber(n)>3 and -1 or 1 local w=ref['BedWheelProp'..n].PrimaryPart local b0=w.CFrame local p=ref['BedPointer'..n] local y=p.Position.Y
 press('BedStand'..n,Vector3.new(3.5*side,0,0)) run(1.2) say(string.format('  wheel turned %.0f, moved %.3f, pointer down %.2f',deg(w.CFrame,b0),(w.Position-b0.Position).Magnitude,y-p.Position.Y)) end
view:Destroy() c:Disconnect() return table.concat(o,'\n')
