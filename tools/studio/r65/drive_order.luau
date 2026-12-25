local o={} local function p(...) o[#o+1]=string.format(...) end
local A=workspace.BlackwaterAuthoring local Y=A.SurfaceYard
for _,f in A:GetChildren() do for _,d in f:GetDescendants() do if d:IsA('BasePart') and (d:GetAttribute('Ref')=='PlayerRecovery' or d.Name=='YardSpawnLocation1') then p('%s from %s %.0f,%.0f,%.0f',f.Name,d.Name,d.Position.X,d.Position.Y,d.Position.Z) break end end end
local car=Y:FindFirstChild('12_Props') and Y['12_Props']:FindFirstChild('ArrivalCar') if car then local c=car:GetPivot().Position p('car %.0f,%.0f,%.0f',c.X,c.Y,c.Z) end
-- camera stations: highway, wide shot, gate turn, gatehouse, bay, then on foot at the gate
local st={} for x=-260,0,20 do st[#st+1]=Vector3.new(x,107,-447) end for z=-440,-300,20 do st[#st+1]=Vector3.new(0,107,z) end
st[#st+1]=Vector3.new(-40,106,-447) st[#st+1]=Vector3.new(-3,114,-359) st[#st+1]=Vector3.new(27,117,-459)
local best,packBest={}, {} local H=game.ReplicatedStorage.BW_WarmHolders.SurfaceYard
local packOf={} for _,h in H:GetChildren() do local m,k=h:GetAttribute('M'),h:GetAttribute('P') if m and k then packOf[m]=k end if h.Name=='V' and k then packOf['V'..h.MaterialVariant]=k end end
local n=0
for _,d in Y:GetDescendants() do n+=1 if n%2500==0 then task.wait() end
 if d:IsA('BasePart') and d.Transparency<1 then local s=d.Size.Magnitude local a=0 for _,c in st do a=math.max(a,s/math.max((d.Position-c).Magnitude,4)) end
  if d:IsA('MeshPart') then best[d.MeshId]=math.max(best[d.MeshId] or 0,a) end
  local sa=d:FindFirstChildOfClass('SurfaceAppearance') local k=sa and packOf[sa.ColorMap] or d.MaterialVariant~='' and packOf['V'..d.MaterialVariant] if k then packBest[k]=math.max(packBest[k] or 0,a) end end end
local function c(t,x) local n=0 for _,v in t do if v>=x then n+=1 end end return n end
local tot,pt=c(best,0),c(packBest,0)
for _,x in {.01,.02,.05,.1,.2,.5} do p('apparent size >= %.2f rad: meshes %d of %d, packs %d of %d',x,c(best,x),tot,c(packBest,x),pt) end
-- how badly does the present order serve the drive?
local D={} for _,h in H:GetChildren() do if h:IsA('MeshPart') then D[h.MeshId]=math.min(D[h.MeshId] or 1e9,h:GetAttribute('D')) end end
local r={} for id,d in D do r[#r+1]={id,d} end table.sort(r,function(a,b) return a[2]<b[2] end) local need,last,sum=0,0,0 for i,x in r do if (best[x[1]] or 0)>=.05 then need+=1 last=i sum+=i end end p('meshes >=.05: %d, last of them is number %d of %d in the present order, average place %.0f',need,last,#r,sum/math.max(need,1))
return table.concat(o,'\n')
