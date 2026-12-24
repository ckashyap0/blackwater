-- Playtest, Client: does the engine skip what a solid wall hides? A 300 x 300 stud wall 6 studs before the held camera, this screen only.
local S=game:GetService('Stats') local R=game:GetService('RunService')
local function read() task.wait(3) local t,d=0,0 for _=1,30 do R.RenderStepped:Wait() t+=S.SceneTriangleCount d+=S.SceneDrawcallCount end return string.format('%.2fM draws %d',t/30e6,d/30) end
local o={'open '..read()} local w=Instance.new('Part') w.Anchored=true w.CanCollide=false w.CanQuery=false w.Size=Vector3.new(300,300,2) w.Material=Enum.Material.Concrete
w.CFrame=workspace.CurrentCamera.CFrame*CFrame.new(0,0,-6) w.Parent=workspace o[#o+1]='wall in front '..read() o[#o+1]='again '..read() w:Destroy() o[#o+1]='wall gone '..read()
local h=0 for _,d in game:GetDescendants() do if d:IsA('Highlight') and d.Enabled then h+=1 end end o[#o+1]='highlights on '..h return table.concat(o,'\n')
