"""Old and new AssetWarmupController on a pretend slow line. Runs the real script text with stand-ins for the network,
the holders and the screen, ten times faster than real. Places nothing. python tools/studio/r65/warm_sim.py [OLD_COMMIT]
File sizes are a guess: mesh .04 MB, surface pack .5 MB, 110 MB in all as measured on 25 December."""
import subprocess,sys
sys.path.insert(0,'C:/Users/chinm/blackwater/tools/studio')
import studio_bridge as sb
F='places/game/src/StarterPlayer/StarterPlayerScripts/GameClient/Controllers/AssetWarmupController.luau'
new=open(F,encoding='utf-8').read()
old=subprocess.run(['git','show',(sys.argv[1] if len(sys.argv)>1 else 'origin/claude/r65-loading~1')+':'+F],capture_output=True,encoding='utf-8').stdout
size=open('tools/studio/r65/drive_size.luau',encoding='utf-8').read().replace('return (','RESULT=(')
size=size.replace("if STAMP then h:SetAttribute('S',s) h:SetAttribute('T',t<1e6 and t or nil) end","SIZE[h]=s TIME[h]=t<1e6 and t or nil")
HEAD=r'''
local SIZE,TIME={}, {} local RESULT
do SIZEBLOCK end
local K=10 local realClock,realTask=os.clock,task
local function build(MBIT,FAIL,STAMPED)
 local t0=realClock() local function now() return (realClock()-t0)*K end
 local F=Enum.AssetFetchStatus local state,left,active={},{},{} local log={}
 local function ask(id,mb) if not state[id] or state[id]==F.None then state[id]=F.Loading left[id]=mb active[#active+1]=id end end
 local alive=true
 realTask.spawn(function() local last=now() while alive do realTask.wait() local dt=now()-last last+=dt
  local budget=MBIT/8*dt
  while budget>1e-6 and #active>0 do local share=budget/#active local used=0
   for i=#active,1,-1 do local id=active[i] local u=math.min(share,left[id]) left[id]-=u used+=u if left[id]<=1e-6 then state[id]=FAIL[id] and F.Failure or F.Success table.remove(active,i) end end budget-=used if used<=0 then break end end end end)
 local fakeTask={wait=function(t) return realTask.wait((t or 0)/K) end,spawn=realTask.spawn,defer=function() end,delay=function(t,f) return realTask.delay(t/K,f) end}
 local fakeOs={clock=now}
 local function node(name,kids) local n={Name=name,kids=kids or {}} function n:FindFirstChild(x) for _,k in self.kids do if k.Name==x then return k end end end n.WaitForChild=n.FindFirstChild function n:GetChildren() return table.clone(self.kids) end n.ChildAdded={Connect=function() end} return n end
 local H={} H.__index=function(t,k) if k=='Size' then return rawget(t,'sz') end return H[k] end
 H.__newindex=function(t,k,v) if k=='Size' then rawset(t,'sz',v) local p=t.at.P if p and math.max(v.X,v.Y,v.Z)>.5 then ask(p,.5) end elseif k=='Parent' then rawset(t,'par',v) if v then table.insert(v.kids,t) end else rawset(t,k,v) end end
 function H:GetAttribute(k) return self.at[k] end function H:IsA(c) return c=='MeshPart' and self.mesh end
 function H:Clone() return setmetatable({Name=self.Name,at=self.at,mesh=self.mesh,MeshId=self.MeshId,sz=self.sz,CFrame=CFrame.identity},H) end
 function H:Destroy() local p=self.par if p then local i=table.find(p.kids,self) if i then table.remove(p.kids,i) end end end
 local hold={} local man={}
 for _,n in {'SurfaceYard','Elevator'} do local l={} local packs={} for _,h in game.ReplicatedStorage.BW_WarmHolders[n]:GetChildren() do
  local a={P=h:GetAttribute('P'),D=h:GetAttribute('D'),S=STAMPED and SIZE[h] or nil,T=STAMPED and TIME[h] or nil} if a.P then packs[a.P]=true end
  l[#l+1]=setmetatable({Name=h.Name,at=a,mesh=h:IsA('MeshPart'),MeshId=h:IsA('MeshPart') and h.MeshId or nil,sz=h.Size,CFrame=CFrame.identity},H) end
  local pl={} for p in packs do pl[#pl+1]=p end man[n]={packs=pl,maps={}} hold[#hold+1]=node(n,l) end
 local ws=node('Workspace',{}) ws.CurrentCamera={CFrame=CFrame.identity}
 local run={IsStudio=function() return true end,BindToRenderStep=function() end,RenderStepped={Connect=function(_,f) local c=realTask.spawn(function() while true do f() realTask.wait() end end) return {Disconnect=function() realTask.cancel(c) end} end}}
 local cp={GetAssetFetchStatus=function(_,id) return state[id] or F.None end,PreloadAsync=function(_,b) for _,i in b do ask(type(i)=='string' and i or i.MeshId,type(i)=='string' and .1 or .04) end while true do local w=false for _,i in b do if state[type(i)=='string' and i or i.MeshId]==F.Loading then w=true end end if not w then return end realTask.wait() end end}
 local cfg={FloorPackManifest='man'} local rs=node('RS',{node('BW_WarmHolders',hold)}) rs.Game={Shared={Config=cfg,Utilities={CleanupScope='scope'}}}
 local g={GetService=function(_,n) return n=='ContentProvider' and cp or n=='ReplicatedStorage' and rs or run end}
 local req=function(x) if x=='man' then return man end return {new=function() return {Add=function() end,Destroy=function() end} end} end
 local inst={new=function() local f=node('') f.Destroy=function() end return f end}
 local env={game=g,workspace=ws,task=fakeTask,os=fakeOs,require=req,Instance=inst,print=function(s) log[#log+1]=string.format('   %.0fs %s',now(),s) end}
 local out={} local pl={SetAttribute=function(_,k,v) if k=='EHWarmReady' and not out.ready then out.ready=now() out.meshes,out.packs=0,0 for id,s in state do if s==F.Success then if left[id] then out.packs+=1 end end end end end,FindFirstChild=function() end}
 return env,pl,out,log,now,function() alive=false end
end
local function MOD1(env) local game,workspace,task,os,require,Instance,print=env.game,env.workspace,env.task,env.os,env.require,env.Instance,env.print
OLDSRC
end
local function MOD2(env) local game,workspace,task,os,require,Instance,print=env.game,env.workspace,env.task,env.os,env.require,env.Instance,env.print
NEWSRC
end
local function MOD3(env) local game,workspace,task,os,require,Instance,print=env.game,env.workspace,env.task,env.os,env.require,env.Instance,env.print
HIGHSRC
end
local rep={RESULT} local todo=0
local anyBig for h,s in SIZE do if s>=.2 and h:GetAttribute('P') then anyBig=h:GetAttribute('P') break end end
for _,c in {{'old',MOD1,10,false,{}},{'new',MOD2,10,true,{}},{'old',MOD1,50,false,{}},{'new',MOD2,50,true,{}},{'new, copies not stamped',MOD2,50,false,{}},{'new, one big pack refused',MOD2,50,true,{[anyBig]=true}},{'limit .2',MOD3,10,true,{}},{'limit .2',MOD3,50,true,{}},{'new',MOD2,3,true,{}},{'old',MOD1,3,false,{}},{'limit .2',MOD3,3,true,{}}} do
 todo+=1 realTask.spawn(function() local ok,e=pcall(function()
  local env,pl,out,log,now,stop=build(c[3],c[5],c[4]) local C=c[2](env) local s=C.new(pl) s._scope={Add=function() end}
  s._Covered=function() return now()<26 or (not out.ready and now()<41) end
  local bigP,bigM={},{} for h,x in SIZE do if x>=.2 then local q=h:GetAttribute('P') if q then bigP[q]=true end if h:IsA('MeshPart') then bigM[h.MeshId]=true end end end
  local F=Enum.AssetFetchStatus.Success local st=env.game:GetService('ContentProvider') local snap=''
  local function count() local a,b=0,0 for q in bigP do if st:GetAssetFetchStatus(q)==F then a+=1 end end for q in bigM do if st:GetAssetFetchStatus(q)==F then b+=1 end end return string.format('at 30 s big surfaces %d, big meshes %d',a,b) end
  realTask.delay(30/K,function() snap=count() end)
  s:Start() while now()<200 and not (s._stage.SurfaceYard=='done' and s._stage.Elevator=='done') do realTask.wait(.05) end realTask.wait(.1)
  rep[#rep+1]=string.format('%s, %d Mbit/s: ready %s, all done %.0fs, busy %s; %s',c[1],c[3],out.ready and string.format('%.1fs (%d files in)',out.ready,out.packs) or 'NEVER',now(),tostring(s._paging),snap) for _,l in log do rep[#rep+1]=l end s._alive=false stop() end) if not ok then rep[#rep+1]=c[1]..' ERROR '..tostring(e) end todo-=1 end) end
while todo>0 do realTask.wait(.1) end
return table.concat(rep,'\n')
'''
code=HEAD.replace('SIZEBLOCK',size).replace('OLDSRC',old).replace('NEWSRC',new).replace('HIGHSRC',new.replace('FRONT=.4 ','FRONT=.2 '))
b=sb.Bridge(120);r=b.tool('execute_luau',{'code':code,'datamodel_type':'Edit','studio_id':b.studio_id('Game'),'timeout':90})
print(r[1]);b.close()
