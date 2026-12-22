-- Edit, reads only: triangles, surface/UV area and texture sizes per distinct mesh on Floor 4. Batch A..B
local A,B=__A,__B
local AS=game:GetService('AssetService')
local L=workspace.BlackwaterAuthoring.Level4
local seen,list={}, {}
for _,d in L:GetDescendants() do if d:IsA('MeshPart') and d.Transparency<.9 then local id=d.MeshId
 if id~='' then local s=seen[id] if not s then s={d=d,n=0} seen[id]=s table.insert(list,{id=id,s=s}) end s.n+=1
 local v=d.Size.X*d.Size.Y*d.Size.Z if v>(s.v or 0) then s.v=v s.d=d end end end end
table.sort(list,function(a,b) return a.id<b.id end)
local out={#list}
local tex={}
local function tsize(id) if not id or id=='' then return '-' end if tex[id] then return tex[id] end
 local ok,e=pcall(function() return AS:CreateEditableImageAsync(Content.fromUri(id)) end)
 local r=ok and e and (e.Size.X..'x'..e.Size.Y) or 'x' if ok and e then e:Destroy() end tex[id]=r return r end
for i=A,math.min(B,#list) do local it=list[i] local d=it.s.d
 local ok,em=pcall(function() return AS:CreateEditableMeshAsync(d.MeshContent,{FixedSize=true}) end)
 local tri,sa,uva=0,0,0
 if ok and em then local ms=d.MeshSize local k=Vector3.new(d.Size.X/ms.X,d.Size.Y/ms.Y,d.Size.Z/ms.Z)
  local fs=em:GetFaces() tri=#fs
  for j,f in fs do local v=em:GetFaceVertices(f) local a,b,c=em:GetPosition(v[1])*k,em:GetPosition(v[2])*k,em:GetPosition(v[3])*k
   sa+=(b-a):Cross(c-a).Magnitude/2
   local u=em:GetFaceUVs(f) if u and #u==3 then local p,q,r=em:GetUV(u[1]),em:GetUV(u[2]),em:GetUV(u[3]) if p and q and r then uva+=math.abs((q-p):Cross(r-p))/2 end end end
  em:Destroy() end
 local sa0=d:FindFirstChildOfClass('SurfaceAppearance') local col=sa0 and sa0.ColorMap or d.TextureID
 local ts=tsize(col) local px='' local w=tonumber(ts:match('^(%d+)')) if w and sa>0 then px=string.format('%.0f',w*math.sqrt(uva/sa)) end
 table.insert(out,table.concat({it.id:match('%d+') or it.id,it.s.n,ok and tri or ('ERR '..tostring(em):sub(1,40)),string.format('%.1f',sa),string.format('%.3f',uva),ts,px,sa0 and 'SA' or (d.MaterialVariant~='' and 'V:'..d.MaterialVariant or d.Material.Name),string.format('%.1fx%.1fx%.1f',d.Size.X,d.Size.Y,d.Size.Z),(d:GetFullName():gsub('^.-Level4%.',''))},'|'))
 if i%4==0 then task.wait() end end
return table.concat(out,'\n')
