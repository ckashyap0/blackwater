-- Edit, reads only. Railing pieces: triangles, lamps that reach them, and how many can be seen from the drive or the walk (rays, 2 points each).
local Y=workspace.BlackwaterAuthoring.SurfaceYard
local at={} for x=-260,0,20 do at[#at+1]=Vector3.new(x,107,-447) end for z=-440,-240,20 do at[#at+1]=Vector3.new(0,107,z) end for z=-239,-67,16 do at[#at+1]=Vector3.new(-15,107,z) end for z=-60,-10,12 do at[#at+1]=Vector3.new(0,107,z) end
local lamps={} for _,d in Y:GetDescendants() do if d:IsA('Light') and d.Shadows and d.Enabled then local p=d.Parent local q=p:IsA('Attachment') and p.WorldPosition or p:IsA('BasePart') and p.Position if q then lamps[#lamps+1]={q,d.Range} end end end
local AS=game:GetService('AssetService') local tri={} local K={}
local rp=RaycastParams.new() rp.FilterType=Enum.RaycastFilterType.Exclude
local n=0 for _,d in Y:GetDescendants() do if d:IsA('MeshPart') and d.Name:find('^Rail_') and d.Transparency<1 then n+=1 if n%40==0 then task.wait() end
 if not tri[d.MeshId] then local e=AS:CreateEditableMeshAsync(Content.fromUri(d.MeshId)) tri[d.MeshId]=#e:GetFaces() e:Destroy() end
 local k=K[d.Name] or {n=0,t=tri[d.MeshId],l=0,seen=0,near=0,big=0,tall=0} K[d.Name]=k k.n+=1
 for _,l in lamps do if (l[1]-d.Position).Magnitude<l[2]+d.Size.Magnitude/2 then k.l+=1 end end
 local s,vis,best=d.Size.Magnitude,false,0 rp.FilterDescendantsInstances={d}
 for _,c in at do local r=(d.Position-c).Magnitude local a=s/r if a>best and a>.01 then for _,o in {0,.4} do local v=d.Position+Vector3.new(0,d.Size.Y*o,0)-c local h=workspace:Raycast(c,v,rp) if not h or (h.Position-c).Magnitude>v.Magnitude-1.5 or h.Instance.Name:find('^Rail_') then best=a break end end end end
 if best>0 then k.seen+=1 end if best>.05 then k.near+=1 end if best>.2 then k.big+=1 end end end
local o={'name | pieces | triangles each | lamps reaching one (average) | in sight | over .05 rad | over .2 rad'} for m,k in K do o[#o+1]=('%s | %d | %d | %.1f | %d | %d | %d'):format(m,k.n,k.t,k.l/k.n,k.seen,k.near,k.big) end return table.concat(o,'\n')
