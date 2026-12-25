-- Edit. Yard meshes under 6 studs that go from Precise to Automatic. MODE 'list' reads only, 'auto' changes (attribute
-- R65PreciseWas), 'undo' puts back. Stays Precise: 6 studs or more, the crew car, and what looks bigger than BIG
-- radians from the drive or the walk to the lift (walls ignored).
local MODE='list' local BIG=.35
local Y=workspace.BlackwaterAuthoring.SurfaceYard
local P,A=Enum.RenderFidelity.Precise,Enum.RenderFidelity.Automatic
if MODE=='undo' then local n=0 for i,d in Y:GetDescendants() do if i%4000==0 then task.wait() end if d:GetAttribute('R65PreciseWas') then d.RenderFidelity=P d:SetAttribute('R65PreciseWas',nil) n+=1 end end return 'put back '..n end
local at={} for x=-260,0,10 do at[#at+1]=Vector3.new(x,107,-447) end for z=-440,-240,10 do at[#at+1]=Vector3.new(0,107,z) end
for z=-239,-67,8 do at[#at+1]=Vector3.new(-15,107,z) end for z=-60,-10,8 do at[#at+1]=Vector3.new(0,107,z) end
local tot,large,car,close,go=0,0,0,0,0 local names,kept={}, {}
for i,d in Y:GetDescendants() do if i%2500==0 then task.wait() end
 if d:IsA('MeshPart') and d.RenderFidelity==P and d.Transparency<1 then tot+=1
  local s=math.max(d.Size.X,d.Size.Y,d.Size.Z) local t=d while t.Parent~=Y do t=t.Parent end local k=t.Name..'/'..d.Name:gsub('%d+$','')
  if s>=6 then large+=1 elseif d:FindFirstAncestor('ArrivalCar') or d.Name:find('^BW28_') then car+=1 else
   local a=0 for _,c in at do a=math.max(a,s/math.max((d.Position-c).Magnitude,3)) end
   if a>BIG then close+=1 kept[k]=(kept[k] or 0)+1 else go+=1 names[k]=(names[k] or 0)+1 if MODE=='auto' then d:SetAttribute('R65PreciseWas',true) d.RenderFidelity=A end end end end end
local function l(t) local o={} for k,n in t do o[#o+1]=k..' x'..n end table.sort(o) return table.concat(o,'\n') end
return ('%s: Precise %d, go %d; stay: 6 studs or more %d, crew car %d, seen close %d\nGO\n%s\nSTAY, SEEN CLOSE\n%s'):format(MODE,tot,go,large,car,close,l(names),l(kept))
