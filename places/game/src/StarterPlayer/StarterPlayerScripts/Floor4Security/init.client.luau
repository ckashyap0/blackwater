local player=game:GetService("Players").LocalPlayer
local pg=player:WaitForChild("PlayerGui")
local Scene=require(script:WaitForChild("Feed"))
local template=script:WaitForChild("Monitor")
local opened={}
local set,nextScan,check=nil,0,0
local function close(p)
 opened[p].gui:Destroy()
 opened[p]=nil
end
local function refresh(t)
 local runtime=workspace:FindFirstChild("Runtime")
 local env=runtime and runtime:FindFirstChild("DescentEnvironment")
 local floor=env and env:FindFirstChild("Level4")
 if not floor and env then for _,m in env:GetChildren() do if m:GetAttribute("EncounterId")=="Level4" then floor=m;break end end end
 if set and set.floor~=floor then
  for p in opened do close(p) end
  set=nil
 end
 if not floor then return end
 if not set or t>=nextScan then
  set=Scene.index(floor)
  nextScan=t+((#set.monitors<18 or #set.parts<100) and 2 or 30)
 end
 local cam=workspace.CurrentCamera
 if not cam then return end
 local visible={}
 for _,p in set.monitors do
  if not p.Parent then continue end
  local d=cam.CFrame.Position-p.Position
  if d.Magnitude>40 or d:Dot(p.CFrame.LookVector)<0 then continue end
  local _,on=cam:WorldToViewportPoint(p.Position)
  if not on and d.Magnitude>4 then continue end
  local blocked=false
  for _,v in pg:GetChildren() do if v:IsA("SurfaceGui") and v.Enabled and v.Adornee==p and v.Name~="BW4Monitor" then blocked=true;break end end
  if not blocked then table.insert(visible,{p,d.Magnitude}) end
 end
 table.sort(visible,function(a,b)return a[2]<b[2] end)
 local wanted={}
 for i=1,math.min(6,#visible) do wanted[visible[i][1]]=true end
 for p,s in opened do
  if not wanted[p] or not s.gui.Parent or s.count<10 and t>s.since+3 then close(p) end
 end
 for i=1,math.min(6,#visible) do
  local p=visible[i][1]
  if not opened[p] then
   local s=Scene.open(set,p,template,pg)
   if s then opened[p]=s;s.since=t end
   break
  end
 end
end
local last=0
game:GetService("RunService").Heartbeat:Connect(function()
 local t=os.clock()
 if t<last+.12 then return end
 last=t
 if t>=check then refresh(t);check=t+(set and .15 or 1) end
 for p,s in opened do
  if p.Parent and s.gui.Parent then Scene.step(s,workspace:GetServerTimeNow()) else close(p) end
 end
end)