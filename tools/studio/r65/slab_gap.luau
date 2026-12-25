-- Read only. Ground tiles whose top lies less than .05 studs above another visible ground part that carries textures or a surface.
local Y=workspace.BlackwaterAuthoring.SurfaceYard
local flat={}
for i,d in Y:GetDescendants() do if i%4000==0 then task.wait() end
	if d:IsA("BasePart") and d.Transparency<.98 and d.Size.Y<4 and math.max(d.Size.X,d.Size.Z)>6 and math.abs(d.CFrame.UpVector.Y)>.99 and (d:GetFullName():find("Ground") or d.Name:find("Slab") or d.Name:find("Apron")) then table.insert(flat,d) end end
local big={} for _,d in flat do if d.Size.X*d.Size.Z>150 then table.insert(big,d) end end
local by={}
for i,t in flat do if i%60==0 then task.wait() end
	local top=t.Position.Y+t.Size.Y/2
	for _,b in big do if b~=t then
		local g=top-(b.Position.Y+b.Size.Y/2)
		if g>=0 and g<.05 then local o=b.CFrame:PointToObjectSpace(t.Position)
			if math.abs(o.X)<b.Size.X/2 and math.abs(o.Z)<b.Size.Z/2 then
				local n=0 for _,c in b:GetChildren() do if c:IsA("Decal") then n+=1 end end
				local k=t.Name.." ("..t.Parent.Name..") over "..b.Name.." ("..b.Parent.Name..") overlays "..n
				local r=by[k] or {0,9} by[k]=r r[1]+=1 r[2]=math.min(r[2],g)
			end end end end end
local o={#flat.." flat parts"} for k,r in by do table.insert(o,("%s: %d places, smallest gap %.3f"):format(k,r[1],r[2])) end table.sort(o) return table.concat(o,"\n")
