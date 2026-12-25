-- R65: parts that carried two SurfaceAppearances keep one. Edit mode. MODE: 'fix' or 'undo'. The other goes to ServerStorage.BackupR65.TwoPaints.
local MODE = 'fix'
local A = workspace.BlackwaterAuthoring
local KEEP = { -- part = ColorMap that stays (the pump railing is yellow; the lift doors' second paint was empty)
	{ A.SurfaceYard['04_PumpHouse'], 'PumpSkid_Rail', '121455748862814' },
	{ A.SurfaceYard['16_Approach'], 'Kiosk_Metal', '129139767905462' },
	{ A.SurfaceYard['16_Approach'], 'Prop_CRT_BackPanel', '136266288058821' },
	{ A.SurfaceYard['16_Approach'], 'Stall_Phone', '136266288058821' },
	{ A.Elevator, 'DoorL_Trim', '105065701211908' },
	{ A.Elevator, 'DoorR_Trim', '105065701211908' },
}
local B = game.ServerStorage.BackupR65
local F = B:FindFirstChild('TwoPaints') or Instance.new('Folder')
F.Name = 'TwoPaints'
F.Parent = B
local o = {}
if MODE == 'undo' then
	for _, v in F:GetChildren() do
		if v.Value then
			for _, x in v:GetChildren() do x.Parent = v.Value end
			o[#o + 1] = 'back ' .. v.Name
			v:Destroy()
		end
	end
	return table.concat(o, '\n')
end
for _, k in KEEP do
	for _, d in k[1]:GetDescendants() do
		if d:IsA('MeshPart') and d.Name == k[2] then
			local s = {}
			for _, x in d:GetChildren() do if x:IsA('SurfaceAppearance') then s[#s + 1] = x end end
			local stay
			for _, x in s do if x.ColorMap:find(k[3], 1, true) then stay = x break end end
			if stay and #s > 1 then
				for _, x in s do
					if x ~= stay then
						local v = Instance.new('ObjectValue')
						v.Name, v.Value = d.Name, d
						v:SetAttribute('BackupOf', d:GetFullName())
						v.Parent = F
						x.Parent = v
					end
				end
			end
			local n = 0
			for _, x in d:GetChildren() do if x:IsA('SurfaceAppearance') then n += 1 end end
			o[#o + 1] = d.Name .. ' had ' .. #s .. ' now ' .. n
		end
	end
end
return table.concat(o, '\n') .. '\nin backup ' .. #F:GetChildren()
