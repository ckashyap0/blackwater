local root=game.ServerScriptService.GameServer
local Marty=require(root.Floors.MartyFloor4) local Survival=require(root.Services.SurvivalService)
local Interaction=require(root.Services.InteractionService) local Machine=require(root.Data.RunStateMachine)
local Revive=require(root.Services.ReviveService)
local out={}
local function now() return workspace:GetServerTimeNow() end
local base=20000
local function fixture(count,fn,name)
 base+=600
 local folder=Instance.new('Folder') folder.Name='R57Checks' folder.Parent=workspace
 local pad=Instance.new('Part') pad.Anchored=true pad.Size=Vector3.new(200,1,200) pad.Position=Vector3.new(base,46.5,10000) pad.Parent=folder
 local users={} local all,roster={},{}
 function users:GetPlayers() local l={} for _,p in all do if p.Parent==self then table.insert(l,p) end end return l end
 function users:GetPlayerByUserId(id) for _,p in self:GetPlayers() do if p.UserId==id then return p end end end
 for i=1,count do
  local c=Instance.new('Model') c.Parent=folder
  local r=Instance.new('Part') r.Name='HumanoidRootPart' r.Anchored=true r.Size=Vector3.new(2,2,1) r.Position=Vector3.new(base+(i-1)*20,50,10000) r.Parent=c
  Instance.new('Humanoid').Parent=c
  local a={EHLifeState='Alive',EHCharacterEpoch=1}
  local p={UserId=100+i,Name='T'..i,DisplayName='T'..i,Parent=users,Character=c}
  function p:GetAttribute(k) return a[k] end function p:SetAttribute(k,v) a[k]=v end
  table.insert(all,p) table.insert(roster,p.UserId)
 end
 local mc=Machine.new('R57',roster,'Standard',0,os.time) local runs={}
 function runs:GetSnapshot() return mc:GetSnapshot() end function runs:GetToken() return mc:GetToken() end
 function runs:GetViewFor(id) return mc:IsParticipant(id) and mc:GetView() end function runs:Dispatch(c) return mc:Dispatch(c) end
 function runs:SetParticipantSurvival(r,id,s) return mc:SetParticipantSurvival(r,id,s) end
 for _,x in {'Queue','BeginIntro','PrepareFloor','ActivateFloor'} do local r=mc:Dispatch({action=x,payload={},token=mc:GetToken()}) assert(r.ok,r.code) end
 local chars={} function chars:SetLifeState(p,l) p:SetAttribute('EHLifeState',l) return true end function chars:SetSuspended() end function chars:RestoreForFloor(p) p:SetAttribute('EHLifeState','Alive') return true end
 local inter=Interaction.new({players=users,clock=now,holdBonus=0}) inter._runs=runs inter._active=true
 local s=Survival.new({players=users,clock=now}) s:Init({GameRunService=runs,CharacterService=chars,InteractionService=inter,InventoryService={Drop=function()end},EnvironmentService={}}) s:_Sync()
 local model=Instance.new('Model') model.Parent=folder
 local m=Marty.new({Model=model,_InCore=function()return false end})
 m.context={GetPlayers=function() return users:GetPlayers() end,Damage=function(d) return s:Damage(d) end}
 local sp=Instance.new('Part') sp.Anchored=true sp.CanCollide=false sp.CanQuery=false sp.CFrame=CFrame.new(base+60,47,10060) sp.Parent=folder
 m._ChaseSpawn=function() return sp end
 m.finalChase=true m.state='Chase' m.chaseAt=os.clock()-10 m.repath=0 m:_Publish(Vector3.new(base,47,9996),0,0)
 local f={m=m,s=s,i=inter,all=all,mc=mc,model=model,base=base,sp=sp}
 function f.root(i) return all[i].Character.HumanoidRootPart end
 function f.life(i) return s:GetLifeState(100+i) end
 function f.prot(i,t) s._states[100+i].protectionUntil=t all[i]:SetAttribute('EHProtectionUntil',t) end
 function f.kill(i) m.state='Chase' m:_Kill({p=all[i],pos=f.root(i).Position}) end
 function f.settle(t) local e=os.clock()+(t or 8) while m.state=='Kill' and os.clock()<e do task.wait() end end
 function f.run(t,stop) local e=os.clock()+t while os.clock()<e do local dt=task.wait() m:Step(dt) s:_Step() inter:_Step() if stop and stop() then return true end end return false end
 function f.revive(a,b) f.root(a).Position=f.root(b).Position+Vector3.new(3,0,0) local ok,why=inter:Begin(all[a],'Revive_'..(100+b),1) assert(ok,'begin '..tostring(why))
  return f.run(6,function() inter:Continue(all[a],'Revive_'..(100+b),1) return f.life(b)=='Alive' end) end
 local ok,err=xpcall(function() return fn(f) end,debug.traceback)
 m.stopped=true s:Destroy() inter:Destroy() folder:Destroy()
 table.insert(out,(ok and 'PASS ' or 'FAIL ')..name..' '..tostring(err):sub(1,ok and 160 or 420))
end
local jobs={
{2,'downed, 7 s away, revived, others first, 2nd catch dies',function(f)
 f.kill(1) f.settle() assert(f.life(1)=='Downed','life '..tostring(f.life(1))) assert(f.m.state=='Vanish','st '..f.m.state)
 assert(not f.root(1).Anchored and f.all[1]:GetAttribute('EHMartyHeldAt')==nil) local t=os.clock()
 assert(f.revive(2,1),'not revived') local rt=os.clock()-t assert(f.m.state~='Chase','back too early')
 assert(f.run(10,function() return f.m.state=='Chase' end)) local back=os.clock()-t assert(back>7 and back<9.5,'back '..back)
 f.prot(1,now()+30) f.root(1).Position=Vector3.new(f.base+45,50,10060) f.root(2).Position=Vector3.new(f.base+30,50,10060)
 f.m.chaseAt=os.clock()-10 assert(f.run(8,function() return f.m.state=='Kill' end)) assert(f.model:GetAttribute('MartyKillUserId')==102,'took the protected one')
 f.settle() assert(f.life(2)=='Downed') f.prot(1,0)
 assert(f.revive(1,2)) f.kill(1) f.settle() assert(f.life(1)=='Dead','2nd: '..f.life(1)) return string.format('revive %.1fs back %.1fs',rt,back) end},
{1,'solo catch is death',function(f) f.kill(1) f.settle() assert(f.life(1)=='Dead',f.life(1)) assert(f.m.state=='Chase') return f.mc:GetSnapshot().phase end},
{2,'both caught',function(f) f.s:SetWipeGrace(function() return f.life(1)=='Dead' or f.life(2)=='Dead' end) f.kill(1) f.settle() assert(f.life(1)=='Downed') f.kill(2) f.settle() f.s:_Step() assert(f.life(2)=='Dead' and f.life(1)=='Dead',f.life(1)..f.life(2)) return f.mc:GetSnapshot().phase end},
{2,'timer runs out',function(f) f.kill(1) f.settle() assert(f.life(1)=='Downed') local d=f.all[1]:GetAttribute('EHDownedDeadline')-now() f.s._states[101].downedDeadline=now()-1 f.s:_Step() assert(f.life(1)=='Dead') return 'had '..math.round(d)..' s' end},
{2,'leaves while held / while downed',function(f) f.kill(1) task.wait(1) f.all[1].Parent=nil f.settle() assert(f.m.state~='Kill') f.all[1].Parent=nil f.m.state='Chase' f.s:_Step() assert(f.life(2)=='Alive') return f.m.state end},
{2,'core back mid-catch',function(f) f.m.finalChase=false f.m.coreHunt=true f.kill(1) task.wait(1) f.m.powerBack=true f.settle() assert(f.m.state=='Done' and f.life(1)=='Downed') assert(f.revive(2,1)) return 'ok' end},
{1,'protected and still: stands off, position stays a number',function(f) f.prot(1,now()+4) f.root(1).Position=Vector3.new(f.base,50,10020)
 local low=1e9 assert(not f.run(3.7,function() local d=(f.m.pos-Vector3.new(f.base,47,10020)).Magnitude low=math.min(low,d) assert(d==d,'NaN') return f.m.state=='Kill' end),'caught while protected')
 f.m:_Publish(Vector3.new(f.base,47,10020),0,0) f.prot(1,now()+1) f.run(.5) assert(f.m.pos==f.m.pos,'NaN on top')
 assert(f.run(6,function() return f.m.state=='Kill' end),'never caught after') return string.format('closest %.1f',low) end},
{2,'R62 open floor, no snap',function(f) local snap=f.model:GetAttribute('MartySnapAt') f.kill(1) assert(f.model:GetAttribute('MartySnapAt')==snap,'snapped') f.settle() assert(f.life(1)=='Downed') local d=f.root(1).Position-Vector3.new(f.base,50,10000) assert(d.Magnitude>.5 and d.Magnitude<4,tostring(d)) assert(f.revive(2,1)) return tostring(d) end},
{2,'R62 hand blocked',function(f) local b=Instance.new('Part') b.Anchored=true b.Size=Vector3.new(2,6,1) b.Position=Vector3.new(f.base,50,9998.4) b.Parent=workspace
 f.kill(1) f.settle() b:Destroy() local d=f.root(1).Position-Vector3.new(f.base,50,10000) assert(d.Magnitude<.3,'moved '..tostring(d)) assert(f.life(1)=='Downed') assert(f.revive(2,1)) return tostring(d) end},
{2,'R62 caught on a landing above him',function(f) local b=Instance.new('Part') b.Anchored=true b.Size=Vector3.new(12,1,12) b.Position=Vector3.new(f.base,50.5,10000) b.Parent=workspace f.root(1).Position=Vector3.new(f.base,54,10000)
 f.kill(1) f.settle() local y=f.root(1).Position.Y b:Destroy() assert(y>53,'put under it '..y) return 'y '..y end},
{2,'R62 both blocked',function(f) local b=Instance.new('Part') b.Anchored=true b.Size=Vector3.new(4,1.4,4) b.Position=Vector3.new(f.base,48.5,9999) b.Parent=workspace
 f.kill(1) f.settle() local p=f.root(1).Position local n=#workspace:GetPartBoundsInBox(CFrame.new(p+Vector3.new(0,.3,0)),Vector3.new(1.7,3.1,1.7),(function() local q=OverlapParams.new() q.FilterType=Enum.RaycastFilterType.Exclude q.FilterDescendantsInstances={f.all[1].Character} return q end)())
 b:Destroy() assert(n==0,'inside something') assert(f.life(1)=='Downed') return tostring(p-Vector3.new(f.base,50,10000)) end},
}
for _,j in jobs do fixture(j[1],j[3],j[2]) end
-- ReviveService payments
local function rev(name,fn)
 local p={UserId=101,Name='T',Parent=game.Players,Character=nil} local a={EHTokensReady=true,EHDeadAt=now()}
 function p:GetAttribute(k) return a[k] end function p:SetAttribute(k,v) a[k]=v end
 local n={use=0,refund=0,res=0} local s=Revive.new()
 s._runs={GetSnapshot=function() return {phase=n.phase or 'FloorActive',currentFloorInstanceId='x',id='r'} end}
 s._survival={CanResurrect=function() return true end,GetLifeState=function() return 'Dead' end,Resurrect=function() n.res+=1 return true end}
 s._tokens={Use=function() n.use+=1 if n.onUse then n.onUse(s) end return true end,Refund=function() task.wait(.5) n.refund+=1 end}
 s._Open=function() return true end s._PublishPass=function() end s._RunId=function() return 'r' end s._Frame=function() return CFrame.new(0,50,0) end
 local ok,err=xpcall(function() return fn(s,p,n) end,debug.traceback) table.insert(out,(ok and 'PASS ' or 'FAIL ')..name..' '..tostring(err):sub(1,300))
end
rev('token: last player leaves in the wait',function(s,p,n) n.phase='Transit' local r task.spawn(function() r={s:_Revive(p,'Token')} end) task.wait(1) assert(n.use==1 and not r) p.Parent=nil task.wait(.4)
 assert(r and r[1]==false) assert(s._moving==1,'not counted') task.wait(.7) assert(n.refund==1 and n.res==0 and s._moving==0) return 'one refund, no revive' end)
rev('token: server closes during payment',function(s,p,n) n.onUse=function(x) x._closing=true end local ok,w=s:_Revive(p,'Token') assert(not ok and w=='TokensUnavailable') task.wait(.7) assert(n.refund==1 and n.res==0 and s._moving==0) return w end)
rev('token: already closing is not charged',function(s,p,n) s._closing=true local ok=s:_Revive(p,'Token') assert(not ok and n.use==0 and n.refund==0) return 'ok' end)
rev('token: payment errors',function(s,p,n) n.onUse=function() error('boom') end local ok,w=s:_Revive(p,'Token') assert(not ok and w=='TokensUnavailable' and n.refund==0 and s._moving==0 and not s._busy[p]) return w end)
return table.concat(out,'\n')
