local set = workspace.BlackwaterAuthoring.Level2_R50["06_Props"].Arrival.ControlRoomSet.HQ_Props_R51.L2H_DeskLampSet
local lamp, bulb = set.L2H_DeskLamp, set.L2H_DeskLamp_Bulb
local spot = bulb:FindFirstChildOfClass("SpotLight") or set:FindFirstChild("SpotLight", true)
local fwd = lamp:GetPivot().LookVector
local dir = (Vector3.new(0, -1, 0) * math.cos(math.rad(20)) + fwd * math.sin(math.rad(20))).Unit
local pos = bulb.Position + Vector3.new(0, -0.17, 0)
local p = set:FindFirstChild("L2H_DeskLampLight") or Instance.new("Part")
p.Name = "L2H_DeskLampLight"
p.Size = Vector3.new(0.05, 0.05, 0.05)
p.Transparency = 1
p.Anchored = true
p.CanCollide = false; p.CanTouch = false; p.CanQuery = false; p.CastShadow = false
p.CFrame = CFrame.lookAt(pos, pos + dir)
p:SetAttribute("R51Built", true)
p:SetAttribute("NoCheck", true)
p.Parent = set
spot.Parent = p
spot.Face = Enum.NormalId.Front
spot:SetAttribute("R51BrightnessFrom", spot.Brightness)
spot.Brightness = 1.6
spot.Range = 8
spot.Angle = 80
return "light at " .. tostring(pos) .. " dir " .. tostring(dir)
