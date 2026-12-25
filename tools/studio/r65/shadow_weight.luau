-- Edit, reads only. Shadow work per lamp: triangles of every casting part in its reach. Upper limit: a lamp draws a
-- part once per face it touches and the engine skips lamps that are out of view, so compare numbers, don't add them up.
local Y=workspace.BlackwaterAuthoring.SurfaceYard
local lamps={} for _,d in Y:GetDescendants() do if d:IsA('Light') and d.Shadows and d.Enabled then local p=d.Parent local q=p:IsA('Attachment') and p.WorldPosition or p:IsA('BasePart') and p.Position if q then local t=d while t.Parent~=Y do t=t.Parent end lamps[#lamps+1]={q=q,r=d.Range,k=d.ClassName,g=t.Name,n=d.Parent.Name,t=0,c=0} end end end
local parts,ids={},{} for i,d in Y:GetDescendants() do if i%3000==0 then task.wait() end if d:IsA('BasePart') and d.Transparency<1 and d.CastShadow then parts[#parts+1]=d if d:IsA('MeshPart') then ids[d.MeshId]=0 end end end
local L={} for k in ids do L[#L+1]=k end local head,open=1,0 local AS=game:GetService('AssetService')
for _=1,8 do open+=1 task.spawn(function() while L[head] do local k=L[head] head+=1 pcall(function() local e=AS:CreateEditableMeshAsync(Content.fromUri(k)) ids[k]=#e:GetFaces() e:Destroy() end) end open-=1 end) end while open>0 do task.wait(.05) end
local W,bySize={}, {} local sum,noReach,noReachTri=0,0,0
for i,d in parts do if i%800==0 then task.wait() end
 local tri=d:IsA('MeshPart') and ids[d.MeshId] or 12 local r=d.Size.Magnitude/2 local n=0
 for _,l in lamps do if (l.q-d.Position).Magnitude<l.r+r then n+=1 l.t+=tri l.c+=1 end end
 if n==0 then noReach+=1 noReachTri+=tri end
 local top=d while top.Parent~=Y do top=top.Parent end local k=top.Name..'/'..d.Name:gsub('%d+$','') local w=W[k] or {0,0,0,0} W[k]=w w[1]+=tri*n w[2]+=1 w[3]+=tri w[4]=math.max(w[4],math.max(d.Size.X,d.Size.Y,d.Size.Z)) sum+=tri*n
 local s=math.max(d.Size.X,d.Size.Y,d.Size.Z) local b=s<1 and '<1' or s<2 and '1-2' or s<3 and '2-3' or s<6 and '3-6' or '6+' bySize[b]=bySize[b] or {0,0} bySize[b][1]+=tri*n bySize[b][2]+=1 end
local o={('sum over lamps %.2f M; no lamp reaches %d parts, %.2f M triangles'):format(sum/1e6,noReach,noReachTri/1e6)}
for b,v in bySize do o[#o+1]=('size %s: %d parts, %.2f M'):format(b,v[2],v[1]/1e6) end
table.sort(lamps,function(a,b) return a.t>b.t end) for i=1,14 do local l=lamps[i] if l then o[#o+1]=('lamp %s/%s %s range %.0f at %d,%d,%d: %d parts %d k'):format(l.g,l.n,l.k,l.r,l.q.X,l.q.Y,l.q.Z,l.c,l.t/1000) end end
local K={} for k,w in W do K[#K+1]={k,w} end table.sort(K,function(a,b) return a[2][1]>b[2][1] end)
for i=1,35 do local x=K[i] o[#o+1]=('%s x%d: %d k over lamps, %d k once, biggest %.1f'):format(x[1],x[2][2],x[2][1]/1000,x[2][3]/1000,x[2][4]) end
return table.concat(o,'\n')
