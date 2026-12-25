local S=game:GetService('Stats') local R=game:GetService('RunService')
local function read() task.wait(3) local t,d=0,0 for _=1,30 do R.RenderStepped:Wait() t+=S.SceneTriangleCount d+=S.SceneDrawcallCount end return string.format('%.2fM draws %d',t/30e6,d/30) end
local h for _,c in workspace:GetChildren() do if c:IsA('Highlight') then h=c end end if not h then return 'no highlight in workspace' end
local cam=workspace.CurrentCamera.CFrame local o={'at '..tostring(cam.Position)..' look '..tostring(cam.LookVector)}
o[#o+1]='in workspace: '..read() h.Parent=nil o[#o+1]='taken out: '..read() h.Parent=workspace o[#o+1]='back in workspace: '..read() h.Parent=game.ReplicatedStorage o[#o+1]='in ReplicatedStorage: '..read() h.Parent=workspace o[#o+1]='back again: '..read() return table.concat(o,'\n')
