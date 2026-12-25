-- Read only: each near-path group with its size, block and mesh counts, triangles unknown. Edit mode.
local Y=workspace.BlackwaterAuthoring.SurfaceYard
local out={}
local function row(m,depth)
	local blocks,meshes,sa,lo,hi=0,0,0,Vector3.one*1e9,Vector3.one*-1e9
	for _,d in m:GetDescendants() do
		if d:IsA('BasePart') and d.Transparency<.95 then
			if d:IsA('MeshPart') then meshes+=1 if d:FindFirstChildOfClass('SurfaceAppearance') then sa+=1 end else blocks+=1 end
			local h=d.ExtentsSize/2 lo=lo:Min(d.Position-h) hi=hi:Max(d.Position+h)
		end
	end
	if blocks+meshes>0 then local s=hi-lo local c=(hi+lo)/2
		table.insert(out,('%s%s | b%d m%d sa%d | %.0fx%.0fx%.0f @ %.0f,%.0f'):format(('  '):rep(depth),m.Name,blocks,meshes,sa,s.X,s.Y,s.Z,c.X,c.Z)) end
end
for _,g in Y:GetChildren() do
	local n=g.Name
	if n:match('^14') or n:match('^17') or n:match('^16') or n:match('^02') or n:match('^15') or n:match('^05') or n:match('^04') or n:match('^03') or n:match('^01') or n:match('^18') then
		row(g,0) for _,c in g:GetChildren() do if not c:IsA('BasePart') then row(c,1) end end
	end
end
return table.concat(out,'\n')
