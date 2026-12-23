-- R59 fix: the pump tag floated at the skid (its "box face" was only the outer bounds of a mesh). Hang it on the front of feed pipe A,
-- between the valve wheel and the pump (measured: pipe front z -64.319, x -93.0, clear from y -278.65 to -275.9). Edit mode, turn held.
local skid = workspace.BlackwaterAuthoring.Level3["06_Props"].Dosing.F3DosingSkid
local t = skid.F3PumpTag
local face = CFrame.lookAt(Vector3.new(-93, -277.1, -64.317), Vector3.new(-93, -277.1, -60))
t.CFrame = face * CFrame.new(0, 0, -t.Size.Z / 2)
local ov = {}
for _, p in workspace:GetPartBoundsInBox(t.CFrame * CFrame.new(0, 0, -.4), Vector3.new(1.3, 1.2, .7)) do if p ~= t then table.insert(ov, p.Name) end end
return "tag at " .. tostring(t.Position) .. " front " .. tostring(t.CFrame.LookVector) .. " in front of it: " .. table.concat(ov, ",")
