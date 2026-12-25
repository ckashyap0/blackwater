-- BeatTest (Dec 25): run one Floor 3 beat in Edit with a stand-in player, to catch script errors. Results go to this module's attribute Log
local M={} local V=Vector3.new
function M.Run(name,stage,attrs,p,at)
 local Sh=game.ReplicatedStorage.Game.Shared local L=workspace.BlackwaterAuthoring.Level3 local log=game.ServerStorage.ArtTools.BeatTest
 local function fresh(m) local k=m:Clone() k.Parent=m.Parent local x=require(k) k:Destroy() return x end
 local cam=workspace.CurrentCamera local cf0=cam.CFrame
 local rig=game.Players:CreateHumanoidModelFromDescription(Instance.new('HumanoidDescription'),Enum.HumanoidRigType.R15) rig.Name='TestDummy' rig.Parent=workspace local root=rig.HumanoidRootPart root.Anchored=true
 cam.CameraType=Enum.CameraType.Scriptable cam.CFrame=CFrame.lookAt(p,at) root.CFrame=CFrame.lookAlong(p-V(0,1.5,0),((at-p)*V(1,0,1)).Unit)
 local ended,made=false,{} local t=os.clock() local out
 if name=='OldShift' then local ok,r=pcall(fresh(Sh.Utilities.F3OldShift).Play,L,workspace:GetServerTimeNow(),function() return not ended end) out=tostring(ok)..' '..tostring(r) else
 local c={floor=L,player={Character=rig,GetAttribute=function() return nil end},rng=Random.new(3),id='t'}
 c.alive=function() return not ended end c.busy=function() return false end c.free=function() return true end c.stage=function() return stage end c.attr=function(n) return attrs[n] end c.root=function() return root end c.alone=function() return true end c.claim=function() return true end
 c.guard=function(f) local d=false local function r() if not d then d=true f() end end return r,function() return d or ended end end
 c.track=function(i) made[#made+1]=i return i end c.part=function(q) local x=Instance.new('Part') x.Anchored=true x.CanCollide=false for k,v in q do x[k]=v end x.Parent=workspace made[#made+1]=x return x end
 c.sound=function() return nil end c.find=function(n) return L:FindFirstChild(n,true) end c.lookingAt=function() return false end
 local B=fresh(Sh.Utilities.F3Beats[name]) c._t=os.clock()-60 local ok,can=pcall(B.canRun,c) c._off,c._pick,c._beds,c._t=nil,nil,nil,nil local ok2,r=pcall(B.run,c) out='can '..tostring(ok)..' '..tostring(can)..' run '..tostring(ok2)..' '..tostring(r) end
 ended=true for _,m in made do pcall(function() m:Destroy() end) end rig:Destroy() cam.CameraType=Enum.CameraType.Fixed cam.CFrame=cf0
 local n=0 for _,x in workspace:GetChildren() do if x.Name=='MartyF3Figure' or x.Name=='HushDrop' or x.Name=='SwimRing' or x.Name=='F3GasMan' then n+=1 end end
 log:SetAttribute('Log',(log:GetAttribute('Log') or '')..'\n'..name..': '..out..string.format(' %.1fs left %d',os.clock()-t,n))
end
return M
