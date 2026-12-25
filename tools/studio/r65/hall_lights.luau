-- Edit, read only. Every light whose range reaches the lift hall (box x -34..38, z -62..-8, y 102..130), and how one hall lamp is built.
local Y = workspace.BlackwaterAuthoring.SurfaceYard
local lo, hi = Vector3.new(-34, 102, -62), Vector3.new(38, 130, -8)
local rows, n = {}, 0
for i, d in workspace.BlackwaterAuthoring:GetDescendants() do
	if i % 4000 == 0 then task.wait() end
	if d:IsA("Light") then
		local par = d.Parent
		local cf = par:IsA("Attachment") and par.WorldCFrame or par:IsA("BasePart") and par.CFrame
		if cf then
			local p = cf.Position
			local q = Vector3.new(math.clamp(p.X, lo.X, hi.X), math.clamp(p.Y, lo.Y, hi.Y), math.clamp(p.Z, lo.Z, hi.Z))
			if (p - q).Magnitude < d.Range then
				n += 1
				local dir = d:IsA("PointLight") and "" or string.format(" dir %.1f,%.1f,%.1f angle %d", (cf:VectorToWorldSpace(Vector3.FromNormalId(d.Face))).X, (cf:VectorToWorldSpace(Vector3.FromNormalId(d.Face))).Y, (cf:VectorToWorldSpace(Vector3.FromNormalId(d.Face))).Z, d.Angle)
				local top = d
				while top.Parent and top.Parent ~= Y and top.Parent ~= workspace.BlackwaterAuthoring do top = top.Parent end
				table.insert(rows, string.format("%s | %s.%s %s b%.1f r%.0f %s%s%s rgb %d,%d,%d at %.0f,%.0f,%.0f%s", top.Name, par.Parent.Name, par.Name, d.ClassName, d.Brightness, d.Range, d.Enabled and "on" or "OFF", d.Shadows and " SHADOWS" or "", dir, d.Color.R * 255, d.Color.G * 255, d.Color.B * 255, p.X, p.Y, p.Z, p == q and " INSIDE" or ""))
			end
		end
	end
end
table.sort(rows)
local o = { n .. " lights reach the hall" }
for _, r in rows do table.insert(o, r) end
local H = Y["15_ShaftHall"]
local done = false
for _, d in H:GetDescendants() do
	if not done and d:IsA("Light") and d.Parent.Name == "LampLight" then
		done = true
		local m = d.Parent.Parent
		table.insert(o, "ONE LAMP " .. m:GetFullName())
		for _, e in m:GetDescendants() do
			if e:IsA("BasePart") then table.insert(o, string.format("  %s %s size %.1f,%.1f,%.1f at %.1f,%.1f,%.1f see-through %.2f CastShadow %s mat %s", e.ClassName, e.Name, e.Size.X, e.Size.Y, e.Size.Z, e.Position.X, e.Position.Y, e.Position.Z, e.Transparency, tostring(e.CastShadow), e.Material.Name)) end
			if e:IsA("Light") or e:IsA("Attachment") then table.insert(o, "  " .. e.ClassName .. " " .. e.Name .. " in " .. e.Parent.Name .. " tags " .. table.concat(e:GetTags(), ",")) end
		end
	end
end
return table.concat(o, "\n")
