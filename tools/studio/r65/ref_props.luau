-- Read only. Textured props on Floors 5 and 4 near eye height, biggest variety first, for the reference pictures.
local A=workspace.BlackwaterAuthoring
local out={}
for _,L in {"Level5","Level4"} do
	local f=A:FindFirstChild(L) if not f then continue end
	local seen,rows={},{}
	for i,d in f:GetDescendants() do
		if i%4000==0 then task.wait() end
		if d:IsA("MeshPart") and d.Transparency<.5 and d:FindFirstChildOfClass("SurfaceAppearance") then
			local s=d.Size.Magnitude local k=d.Name:gsub("[_%d]+$","")
			if s>1.5 and s<14 and not seen[k] and not d:GetFullName():find("Marty") then seen[k]=true local c=d.CFrame local p=d.Position
				table.insert(rows,("%s|%.0f %.0f %.0f|size %.1f %.1f %.1f|look %.1f %.1f|%s"):format(k,p.X,p.Y,p.Z,d.Size.X,d.Size.Y,d.Size.Z,c.LookVector.X,c.LookVector.Z,d.Parent.Name)) end
		end
	end
	table.insert(out,"## "..L.." "..#rows.." pivot "..tostring(f:GetPivot().Position)) table.sort(rows)
	for j=1,math.min(#rows,110) do table.insert(out,rows[j]) end
end
return table.concat(out,"\n")
