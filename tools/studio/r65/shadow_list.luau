-- Edit, reads only. Which yard parts could stop casting a shadow, and which meshes weigh most.
-- Rules (lead, 25 December): under 1 stud; never seen from the path; out of reach of every shadow lamp.
local Y=workspace.BlackwaterAuthoring.SurfaceYard
local path={} for x=-260,0,20 do path[#path+1]=Vector3.new(x,107,-447) end for z=-440,-300,20 do path[#path+1]=Vector3.new(0,107,z) end
local lamps,sun={},game.Lighting.GlobalShadows
for _,d in Y:GetDescendants() do if d:IsA('Light') and d.Shadows and d.Enabled then local p=d.Parent local q=p:IsA('Attachment') and p.WorldPosition or p:IsA('BasePart') and p.Position if q then lamps[#lamps+1]={q,d.Range} end end end
local G={} local tot={n=0,small=0,noLamp=0,far=0,any=0,inCar=0} local M={}
for i,d in Y:GetDescendants() do
 if i%1500==0 then task.wait() end
 if d:IsA('BasePart') and d.Transparency<1 then
  local top=d while top.Parent~=Y do top=top.Parent end
  if d:IsA('MeshPart') then local k=d.MeshId local m=M[k] or {n=0,cast=0,precise=0,name=d.Name,top=top.Name,size=0} M[k]=m m.n+=1 m.size=math.max(m.size,d.Size.Magnitude) if d.CastShadow then m.cast+=1 end if d.RenderFidelity==Enum.RenderFidelity.Precise then m.precise+=1 end end
  if d.CastShadow then
   local g=G[top.Name] or {n=0,small=0,noLamp=0,any=0} G[top.Name]=g
   local s=math.max(d.Size.X,d.Size.Y,d.Size.Z) local r=d.Size.Magnitude/2
   local small=s<1 local lit=false for _,l in lamps do if (l[1]-d.Position).Magnitude<l[2]+r then lit=true break end end
   g.n+=1 tot.n+=1 if small then g.small+=1 tot.small+=1 end if not lit then g.noLamp+=1 tot.noLamp+=1 end if small or not lit then g.any+=1 tot.any+=1 end
  end
 end
end
local o={('GlobalShadows %s, technology %s, %d shadow lamps'):format(tostring(sun),tostring(game.Lighting.LightingStyle),#lamps),('cast %d: under 1 stud %d, out of lamp reach %d, either %d'):format(tot.n,tot.small,tot.noLamp,tot.any)}
local L={} for k,g in G do L[#L+1]={k,g} end table.sort(L,function(a,b) return a[2].n>b[2].n end)
for _,x in L do o[#o+1]=('%s cast %d, small %d, no lamp %d'):format(x[1],x[2].n,x[2].small,x[2].noLamp) end
local AS=game:GetService('AssetService') local W={} for k,m in M do W[#W+1]={k,m} end table.sort(W,function(a,b) return a[2].n*a[2].size>b[2].n*b[2].size end)
local open,head=0,1 local lim=os.clock()+150
for _=1,8 do open+=1 task.spawn(function() while W[head] and head<=800 and os.clock()<lim do local w=W[head] head+=1 pcall(function() local e=AS:CreateEditableMeshAsync(Content.fromUri(w[1])) w[2].tri=#e:GetFaces() e:Destroy() end) end open-=1 end) end
while open>0 do task.wait(.1) end
local un=0 for _,w in W do if not w[2].tri then un+=1 end end table.sort(W,function(a,b) return (a[2].tri or 0)*a[2].n>(b[2].tri or 0)*b[2].n end)
o[#o+1]=('meshes %d, not readable %d'):format(#W,un)
for i=1,45 do local w=W[i] local m=w and w[2] if m and m.tri then o[#o+1]=('%s/%s x%d, %d tri each, %d k in all, cast %d, precise %d, size %.0f'):format(m.top,m.name,m.n,m.tri,m.tri*m.n/1000,m.cast,m.precise,m.size) end end
return table.concat(o,'\n')
