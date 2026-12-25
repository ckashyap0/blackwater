-- R65, Edit, reads only: Floor 3's nine work lamps. How far is the first solid surface along the beam, and how much range is left behind it?
-- LightingTiersController keeps shadows for a few near lamps only; a lamp without its shadow also lights what stands behind that surface.
local L3 = workspace.BlackwaterAuthoring.Level3
local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Include
rp.FilterDescendantsInstances = { L3 }
local out = {}
for _, l in L3["06_Props"].HighBays.WorkLamps:GetDescendants() do
	if l:IsA("SpotLight") then
		local p = l.Parent
		local dir = p.CFrame:VectorToWorldSpace(Vector3.fromNormalId(l.Face))
		local origin, hits = p.Position + dir * 1, {}
		local left = l.Range - 1
		for _ = 1, 6 do
			local r = workspace:Raycast(origin, dir * left, rp)
			if not r then break end
			local big = r.Instance.Size.Magnitude > 8 and r.Instance.Transparency < 0.5
			hits[#hits + 1] = string.format("%s%s %.0f", big and "*" or "", r.Instance.Name, (r.Position - p.Position).Magnitude)
			left -= (r.Position - origin).Magnitude + 0.3
			origin = r.Position + dir * 0.3
			if left <= 0 then break end
		end
		out[#out + 1] = string.format("%.0f,%.0f,%.0f dir %.1f,%.1f,%.1f b%.1f r%.0f a%.0f sh %s | %s", p.Position.X, p.Position.Y, p.Position.Z, dir.X, dir.Y, dir.Z, l.Brightness, l.Range, l.Angle, tostring(l.Shadows), table.concat(hits, " > "))
	end
end
return table.concat(out, "\n")
