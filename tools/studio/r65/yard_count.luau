-- Read only. Per group in SurfaceYard: plain blocks, meshes with and without a pack, distance to the player's path.
local Y=workspace.BlackwaterAuthoring.SurfaceYard
local path={}
for _,d in Y:GetDescendants() do
	if d:IsA("BasePart") and (d:HasTag("MartyStand") or d.Name:find("^MartyMarker") or d.Name=="MartyStand") then table.insert(path,d.Position) end
end
local out={"PATHPTS "..#path}
for _,p in path do table.insert(out,("  %d %d %d"):format(p.X,p.Y,p.Z)) end
local n=0
local function scan(root,name)
	local r={blk=0,bare=0,pack=0,big=0,lights=0,ids={},near=1e9,vars={}}
	local lo,hi=Vector3.one*1e9,Vector3.one*-1e9
	local list=root:GetDescendants() table.insert(list,root)
	for _,d in list do
		n+=1 if n%4000==0 then task.wait() end
		if d:IsA("Light") then r.lights+=1 end
		if d:IsA("BasePart") and d.Transparency<.98 then
			lo=lo:Min(d.Position-d.Size/2) hi=hi:Max(d.Position+d.Size/2)
			for _,p in path do r.near=math.min(r.near,((d.Position-p)*Vector3.new(1,0,1)).Magnitude) end
			if d:IsA("MeshPart") then
				local sa=d:FindFirstChildOfClass("SurfaceAppearance")
				if sa then r.pack+=1 r.ids[sa.ColorMap]=true elseif d.TextureID~="" then r.pack+=1 r.ids[d.TextureID]=true else r.bare+=1 end
			else r.blk+=1 end
			if d.MaterialVariant~="" then r.vars[d.MaterialVariant]=true end
		end
	end
	if r.blk+r.bare+r.pack==0 then return end
	local k,v=0,0 for _ in r.ids do k+=1 end for _ in r.vars do v+=1 end
	local s=hi-lo
	table.insert(out,("%s|blk %d|bare %d|pack %d|maps %d|var %d|lt %d|near %d|size %d %d %d|at %d %d"):format(name,r.blk,r.bare,r.pack,k,v,r.lights,r.near,s.X,s.Y,s.Z,(lo.X+hi.X)/2,(lo.Z+hi.Z)/2))
end
for _,f in Y:GetChildren() do
	table.insert(out,"## "..f.Name)
	local kids=f:GetChildren()
	if #kids>45 then scan(f,"(all "..#kids..")")
		local by={}
		for _,c in kids do local k=c.Name:gsub("%d+$","") by[k]=(by[k] or 0)+1 end
		local t={} for k,c in by do table.insert(t,k.."x"..c) end table.sort(t)
		table.insert(out,"   "..table.concat(t," "):sub(1,900))
	else for _,c in kids do scan(c,c.Name) end end
end
return table.concat(out,"\n")
