for i=1,100 do if workspace:FindFirstChild("Runtime") and workspace.Runtime:FindFirstChild("BarrierArm",true) then break end task.wait(.25) end
task.wait(55)
local v=Instance.new("CFrameValue") v.Name="R55Cam" v.Parent=workspace v.Value=CFrame.lookAt(Vector3.new(-44,27,-88),Vector3.new(-30,23.5,-100))
local a=Instance.new("Part") a.Name="R55Light" a.Anchored=true a.CanCollide=false a.CanQuery=false a.Transparency=1 a.Size=Vector3.one a.Parent=workspace
local l=Instance.new("SpotLight") l.Face=Enum.NormalId.Front l.Angle=110 l.Range=60 l.Brightness=1.5 l.Shadows=false l.Color=Color3.fromRGB(255,244,230) l.Parent=a
game:GetService("RunService"):BindToRenderStep("R55Cam",Enum.RenderPriority.Last.Value+50,function() workspace.CurrentCamera.CFrame=v.Value a.CFrame=v.Value*CFrame.new(0,3,0) end)
return "pinned"
