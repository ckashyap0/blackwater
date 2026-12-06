--!nonstrict
-- Every floor is an authored model (Workspace.BlackwaterAuthoring.Level<n>, parked here as a
-- template by EnvironmentService). Floors are cloned, never generated.
local Registry={}
function Registry.Build(number)
	local folder=assert(script.Parent:FindFirstChild("FloorTemplates"),"Missing authored floor templates")
	-- (Dec 5) Floor 3 has two versions while the owners compare them: attribute Floor3Variant='R44' on GameAssets
	-- (set by the admin "/floor transfer 3b") builds Level3R44 instead of the Chemical Plant (Level3)
	local name="Level"..tostring(number)
	if number==3 and script.Parent:GetAttribute("Floor3Variant")=="R44" and folder:FindFirstChild("Level3R44") then name="Level3R44" end
	local template=folder:FindFirstChild(name)
	return assert(template,"Missing authored Level"..tostring(number).." template"):Clone()
end
return table.freeze(Registry)

