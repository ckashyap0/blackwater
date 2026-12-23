-- R60 batch 1, A9: the dosing gauge stood in front of the wheel. Edit mode, Studio turn held. Safe to run twice.
-- Lower and 3 studs aside; the post is cut so its foot stays on the floor and its top stays on the bracket.
local G = workspace.BlackwaterAuthoring.Level3['07_StepGauges']
assert(game.ServerStorage.BackupR60.B1_Screens:FindFirstChild('07_StepGauges'), 'no backup yet: run ui.luau first')
local WANT = {
	{ Vector3.new(-95.75, -275, -64.75), Vector3.new(-98.75, -276.5, -64.75) },
	{ Vector3.new(-95.70, -275, -64.84), Vector3.new(-98.70, -276.5, -64.84) },
	{ Vector3.new(-95.70, -277.95, -64.84), Vector3.new(-98.70, -278.7, -64.84), Vector3.new(.2, 2.6, .2) },
}
local out = {}
for i, w in WANT do
	local hit
	for _, d in G:GetDescendants() do
		if d:IsA('BasePart') and (d.Position - w[1]).Magnitude < .06 then
			assert(not hit, 'two parts at place ' .. i)
			hit = d
		end
	end
	if hit then
		hit.CFrame = CFrame.new(w[2]) * hit.CFrame.Rotation
		if w[3] then hit.Size = w[3] end
		table.insert(out, hit.Name .. ' moved')
	else
		table.insert(out, 'part ' .. i .. ' not at its old place')
	end
end
return table.concat(out, ', ')
