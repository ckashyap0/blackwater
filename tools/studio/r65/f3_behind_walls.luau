local L3=workspace.BlackwaterAuthoring.Level3 local rp=RaycastParams.new() rp.FilterType=Enum.RaycastFilterType.Include rp.FilterDescendantsInstances={L3} local o={}
for _,l in L3["06_Props"].HighBays.WorkLamps:GetDescendants() do if l:IsA("SpotLight") then local p=l.Parent local dir=p.CFrame:VectorToWorldSpace(Vector3.fromNormalId(l.Face)) local r=workspace:Raycast(p.Position+dir,dir*22,rp)
 if r and r.Instance.Name:find("Wall") then
  -- first real wall along the beam
  local rr=r local origin=r.Position
  if r.Instance.Name~="Wall" then rr=workspace:Raycast(r.Position+dir*.3,dir*12,rp) or r end
  local w=rr.Instance local line=string.format("%.0f,%.0f,%.0f -> %s size %.1f,%.1f,%.1f under %s |",p.Position.X,p.Position.Y,p.Position.Z,w:GetFullName():match("Level3%.(.*)"),w.Size.X,w.Size.Y,w.Size.Z,"")
  for _,k in {2,5,9} do local q=rr.Position+dir*k local d=workspace:Raycast(q,Vector3.yAxis*-40,rp) local u=workspace:Raycast(q,Vector3.yAxis*40,rp)
   local n=0 for _,v in {Vector3.xAxis,-Vector3.xAxis,Vector3.zAxis,-Vector3.zAxis} do if workspace:Raycast(q,v*150,rp) then n+=1 end end
   line..=string.format(" +%d (%.0f,%.0f,%.0f) down %s %s up %s sides %d;",k,q.X,q.Y,q.Z,d and d.Instance.Name or "none",d and math.floor(d.Distance) or "",u and u.Instance.Name.." "..math.floor(u.Distance) or "none",n) end
  o[#o+1]=line end end end return table.concat(o,"\n")
