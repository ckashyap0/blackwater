-- R67: how late does a surface get sharp? Run on the CLIENT of a playtest in a freshly opened Studio, nothing in the place changes.
-- Replace @F (Level3, Level4, Elevator), @T (name of this set of spots), @M (new, then again). The second run is the control.
-- client of this playtest only. FLOOR, TAG, MODE new|again
local FLOOR,TAG,MODE='@F','@T','@M'
local CP,St,RS,RSv=game:GetService('ContentProvider'),game:GetService('Stats'),game.ReplicatedStorage,game:GetService('RunService')
local MT=Enum.DeveloperMemoryTag.GraphicsTexture local lp=game.Players.LocalPlayer
local f=workspace.Runtime.DescentEnvironment:FindFirstChild(FLOOR) if not f then return 'no floor' end
local pack={} for _,h in RS.BW_WarmHolders[FLOOR]:GetChildren() do local p=h:GetAttribute('P') if p and h:IsA('MeshPart') then pack[h.MeshId]=p end end
_G.BWSpots=_G.BWSpots or {}
_G.BWSpots[FLOOR..TAG]=_G.BWSpots[FLOOR..TAG] and #_G.BWSpots[FLOOR..TAG]>0 and _G.BWSpots[FLOOR..TAG] or nil local key=FLOOR..TAG local spots=_G.BWSpots[key]
if not spots then
 spots={} local c={} for _,d in f:GetDescendants() do if d:IsA('MeshPart') and d.Transparency<.1 and pack[d.MeshId] and d:FindFirstChildOfClass('SurfaceAppearance') and d.Size.Magnitude>=4 and d.Size.Magnitude<40 then c[#c+1]=d end end
 table.sort(c,function(a,b) return a.Size.Magnitude>b.Size.Magnitude end)
 local used={} local rp=RaycastParams.new() rp.FilterDescendantsInstances={lp.Character} local t0=os.clock()
 for _,d in c do local p=pack[d.MeshId] if #spots>=10 then break end if os.clock()-t0>.5 then task.wait() t0=os.clock() end
  if not used[p] then local near=false for _,s in spots do if (s.at-d.Position).Magnitude<14 then near=true end end
   if not near then for i=0,7 do local a=i*math.pi/4 local dir=Vector3.new(math.cos(a),.15,math.sin(a)) local eye=d.Position+dir*(d.Size.Magnitude*.45+3.5)
    local ex={lp.Character} local hit for _=1,6 do local q=RaycastParams.new() q.FilterDescendantsInstances=ex hit=workspace:Raycast(eye,d.Position-eye,q) if hit and hit.Instance~=d and hit.Instance.Transparency>.4 then ex[#ex+1]=hit.Instance else break end end
    local full=(d.Position-eye).Magnitude local inside=false for _,q in workspace:GetPartBoundsInRadius(eye,.5) do if q.Transparency<.5 then inside=true end end
    if not inside and (not hit or hit.Instance==d or hit.Distance>full-d.Size.Magnitude*.25) then used[p]=true spots[#spots+1]={eye=eye,at=d.Position,p=p,n=d.Name,part=d} break end end end end end
 _G.BWSpots[key]=spots end
local cam=workspace.CurrentCamera local old=cam.CameraType local want=cam.CFrame
local lamp=Instance.new('Part') lamp.Anchored=true lamp.CanCollide=false lamp.CanQuery=false lamp.Transparency=1 lamp.Size=Vector3.one*.1 local pl=Instance.new('PointLight',lamp) pl.Range=22 pl.Brightness=1.6 pl.Shadows=false lamp.Parent=workspace
local tr={} local cur local t0=0
RSv:BindToRenderStep('BWProbe',3000,function() cam.CameraType=Enum.CameraType.Scriptable cam.CFrame=want lamp.CFrame=want if cur then cur[#cur+1]={os.clock()-t0,St:GetMemoryUsageMbForTag(MT)} end end)
local function st(id) local ok,x=pcall(function() return CP:GetAssetFetchStatus(id) end) return ok and x.Name or '?' end
-- rest view: straight up at nothing
local M=require(RS.Game.Shared.Config.FloorPackManifest)[FLOOR].packs local o={('%s %s %s spots %d quality %s view %s'):format(FLOOR,TAG,MODE,#spots,tostring(settings().Rendering.QualityLevel),tostring(cam.ViewportSize))}
local w0=workspace:GetServerTimeNow()
for i,s in spots do
 want=CFrame.lookAt(s.eye+Vector3.new(0,900,0),s.eye+Vector3.new(0,1900,1)) task.wait(.7)
 local m0=St:GetMemoryUsageMbForTag(MT) local b=st(s.p) t0=os.clock() cur={} want=CFrame.lookAt(s.eye,s.at)
 local lateOwn,lateAny,maxw=0,0,0 while os.clock()-t0<2.6 do task.wait(.1) if st(s.p)~='Success' then lateOwn=os.clock()-t0 end local w=0 for _,id in M do if st(id)=='Loading' then w+=1 end end if w>0 then lateAny=os.clock()-t0 end maxw=math.max(maxw,w) end
 local c=cur cur=nil local fin=c[#c][2] local t90=0 for _,x in c do if fin-m0>.5 and x[2]<m0+(fin-m0)*.9 then t90=x[1] end end
 o[#o+1]=('%2d %-26s before %-8s own surface not ready until %.1fs | other surfaces loading up to %2d, until %.1fs | memory %+5.1f MB, 90%% after %.2fs | at %.1f'):format(i,s.n:sub(1,26),b,lateOwn,maxw,lateAny,fin-m0,t90,t0) end
RSv:UnbindFromRenderStep('BWProbe') lamp:Destroy() cam.CameraType=old
return table.concat(o,'\n')
