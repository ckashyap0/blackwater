-- Client, in a playtest on Floor 3 (stage Filter4): presses every job of batch 3 through the real server path (range, sight,
-- hold time) from a standing place in front of it, and steps the two client modules by hand, since a hidden Studio view
-- runs no RenderStepped. Reads what the parts on this screen did.
local pl=game.Players.LocalPlayer local L=workspace.Runtime.DescentEnvironment.Level3
local Sh=game.ReplicatedStorage.Game.Shared local net=game.ReplicatedStorage.Game.Network
local GC=pl.PlayerScripts:FindFirstChild('GameClient') or game.StarterPlayer.StarterPlayerScripts.GameClient
local W=require(Sh.Utilities.F3WorkProps) local SP=require(GC.Controllers.SetPieceController)
local ref={} for _,d in L:GetDescendants() do local r=d:GetAttribute('Ref') if r then ref[r]=d end end
local root=pl.Character.HumanoidRootPart local o={} local function say(s) o[#o+1]=s end
local view=W.new(L) local fake=setmetatable({_machines={}},{__index=SP})
local function step(dt) local okA,a=pcall(view.Step,view,pl,dt,L:GetAttribute('HallPower')==0 and .05 or 1) local okB,b=pcall(fake._MachineStep,fake,dt) if not okA then say('CLIENT ERROR '..tostring(a)) end if not okB then say('MACHINE ERROR '..tostring(b)) end end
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
-- B4 filter 4 with its gauge and film
local w=ref.F4WheelProp.PrimaryPart local b0=w.CFrame local y=ref.BedPointer4.Position.Y
press('F4Wheel',Vector3.new(-3.5,0,0)) say('  (first try, with the black water still on the wheel)')
local sw=ref.SumpLampSwitch press('SumpLampSwitch',sw.CFrame.LookVector*3) run(2.5)
local gui=ref.GaugeF4.Gauge local texts={} local t0=os.clock()
while L:GetAttribute('Stage')=='Filter4' and os.clock()-t0<70 do
 local lab=tostring(ref.F4Wheel:GetAttribute('EHInteractionLabel')) texts[gui:FindFirstChild('State',true).Text]=true
 if lab:find('HEAVE') and L:GetAttribute('F4Dry')~=false then press('F4Wheel',Vector3.new(-3.5,0,0)) else run(.2) end
 if o[#o] and #o>40 then break end end
run(1) local l={} for k in texts do l[#l+1]=k end say(string.format('  wheel 4 turned %.0f, pointer down %.2f, gauge said %s',deg(w.CFrame,b0),y-ref.BedPointer4.Position.Y,table.concat(l,' / ')))
local e=os.clock()+25 while (L:GetAttribute('Stage')~='Power' or pl:GetAttribute('EHCinematic')) and os.clock()<e do step(task.wait()) end run(2)
say('stage '..tostring(L:GetAttribute('Stage'))..' power '..tostring(L:GetAttribute('HallPower'))..' cut '..tostring(pl:GetAttribute('EHCinematic')))
local function lamps(x) local r={} for _,d in L:GetDescendants() do if d:IsA('BasePart') and d.Material==Enum.Material.Neon and d.Parent.Name=='F3MCC' and d.Parent.Parent.Name=='NorthStrip' and math.abs(d.Position.X-x)<4 then r[#r+1]=d.Name:gsub('F3MCC__','')..' '..math.floor(math.max(d.Color.R,d.Color.G,d.Color.B)*255) end end table.sort(r) return table.concat(r,', ') end
say('  lamps in the dark: '..lamps(-112))
for _,i in {3,1,4,2} do local h=ref['BreakerHandle'..i].PrimaryPart local g=ref['BreakerHandle'..i].BreakerHandle_Grip local b=h.CFrame local gy=g.Position.Y
 press('Breaker'..i,Vector3.new(0,0,-3.2)) run(1.2) say(string.format('  handle turned %.0f, hub moved %.3f, grip up %.2f, gauge %s, lamps %s',deg(h.CFrame,b),(h.Position-b.Position).Magnitude,g.Position.Y-gy,ref['GaugeBreaker'..i].Gauge:FindFirstChild('State',true).Text,lamps(ref['Breaker'..i].Position.X))) end
view:Destroy() c:Disconnect() return table.concat(o,'\n')
