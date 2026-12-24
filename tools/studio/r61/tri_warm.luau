-- Playtest, Client: what do the preload copies (workspace.BW_Warm_*) cost at the spot held now? Hidden on this screen only, put back.
local S=game:GetService('Stats') local R=game:GetService('RunService')
local function read() task.wait(2.5) local t,d,s=0,0,0 for _=1,30 do R.RenderStepped:Wait() t+=S.SceneTriangleCount d+=S.SceneDrawcallCount s+=S.ShadowsTriangleCount end return string.format('%.2fM draws %d shadow %.2fM',t/30e6,d/30,s/30e6) end
local o={} local cam=workspace.CurrentCamera.CFrame o[#o+1]='all '..read()
local W={} for _,c in workspace:GetChildren() do if c.Name:find('^BW_Warm_') then W[#W+1]=c end end
for _,c in W do local pr,sz,p=0,0,nil for _,m in c:GetDescendants() do if m:IsA('MeshPart') then p=p or m.Position if m.RenderFidelity==Enum.RenderFidelity.Precise then pr+=1 end sz=math.max(sz,m.Size.Magnitude) end end
	o[#o+1]=string.format('%s: %d parts, precise %d, biggest %.1f studs, at %s, %.0f studs from the eye',c.Name,#c:GetChildren(),pr,sz,tostring(p),p and (p-cam.Position).Magnitude or -1)
	c.Parent=nil o[#o+1]='  without it '..read() c.Parent=workspace end
for _,c in W do c.Parent=nil end o[#o+1]='without all of them '..read() for _,c in W do c.Parent=workspace end o[#o+1]='all back '..read()
return table.concat(o,'\n')
