-- Read only. 1: visible blocks and bare meshes within 90 studs of the walked line, by group and name. 2: every colour map, its users and the size of what wears it.
local Y=workspace.BlackwaterAuthoring.SurfaceYard
local line={Vector3.new(0,0,-440),Vector3.new(0,0,-300),Vector3.new(0,0,-245),Vector3.new(-12,0,-239),Vector3.new(-17,0,-67),Vector3.new(0,0,-50),Vector3.new(0,0,-10)}
local function dist(p) p=Vector3.new(p.X,0,p.Z) local b=1e9 for i=1,#line-1 do local a,c=line[i],line[i+1] local d=c-a local t=math.clamp((p-a):Dot(d)/d:Dot(d),0,1) b=math.min(b,(p-a-d*t).Magnitude) end return b end
local near,maps={},{}
for i,d in Y:GetDescendants() do
	if i%4000==0 then task.wait() end
	if not d:IsA("BasePart") or d.Transparency>=.98 then continue end
	local sa=d:FindFirstChildOfClass("SurfaceAppearance")
	local id=sa and sa.ColorMap or (d:IsA("MeshPart") and d.TextureID~="" and d.TextureID) or nil
	local dd=dist(d.Position)
	if id then
		local m=maps[id] or {n=0,big=0,near=1e9,ex=d.Name,f={}} maps[id]=m
		m.n+=1 m.near=math.min(m.near,dd) if d.Size.Magnitude>m.big then m.big=d.Size.Magnitude m.ex=d.Name end
		m.f[d:GetFullName():match("SurfaceYard%.([^%.]+)")]=true
	elseif dd<90 and d.Size.Magnitude>.6 then
		local rel=d:GetFullName():match("SurfaceYard%.(.+)") local seg=rel:split(".")
		local k=seg[1].."/"..(seg[2] or "").."/"..d.Name:gsub("%d+$","")
		local r=near[k] or {n=0,near=1e9,max=0,mv=d.MaterialVariant,mat=d.Material.Name,mesh=d:IsA("MeshPart")} near[k]=r
		r.n+=1 r.near=math.min(r.near,dd) r.max=math.max(r.max,d.Size.Magnitude)
	end
end
local a={} for k,r in near do table.insert(a,{r.near,("%s x%d near%d max%.0f %s %s%s"):format(k,r.n,r.near,r.max,r.mat,r.mv,r.mesh and " MESH" or "")}) end
table.sort(a,function(x,y) return x[1]<y[1] end)
local out={"NEAR"} for _,v in a do table.insert(out,v[2]) end
local b={} local tot=0 for id,m in maps do tot+=1 local f={} for k in m.f do table.insert(f,k:sub(1,2)) end table.insert(b,{m.big,("%s ..%s n%d biggest%.1f near%d %s"):format(m.ex,id:sub(-6),m.n,m.big,m.near,table.concat(f,","))}) end
table.sort(b,function(x,y) return x[1]<y[1] end)
table.insert(out,"MAPS "..tot) for _,v in b do table.insert(out,v[2]) end
return table.concat(out,"\n")
