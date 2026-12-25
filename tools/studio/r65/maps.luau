-- Edit, read only: size of every colour map per area against the biggest thing that wears it.
local AS=game:GetService('AssetService') local A=workspace.BlackwaterAuthoring local o={} local T0=os.clock()
_G.BWMap=_G.BWMap or {} local C=_G.BWMap
for _,n in {'SurfaceYard','Elevator','Level5','Level4','Level3'} do local U={} local i=0
 for _,d in A[n]:GetDescendants() do i+=1 if i%20000==0 then task.wait() end if d:IsA('SurfaceAppearance') and d.ColorMap~='' and d.Parent:IsA('BasePart') then local u=U[d.ColorMap] or {n=0,big=0,maps=0} U[d.ColorMap]=u u.n+=1 local s=d.Parent.Size local b=math.max(s.X,s.Y,s.Z) if b>u.big then u.big=b u.who=d.Parent:GetFullName():gsub('Workspace.BlackwaterAuthoring.','') end local k=1 for _,m in {'NormalMap','RoughnessMap','MetalnessMap'} do if d[m]~='' then k+=1 end end u.maps=math.max(u.maps,k) end end
 local ids={} for id in U do ids[#ids+1]=id end local h=1
 for _=1,6 do task.spawn(function() while ids[h] do local id=ids[h] h+=1 if not C[id] then local ok,e=pcall(function() return AS:CreateEditableImageAsync(Content.fromUri(id)) end) if ok and e then C[id]=e.Size.X e:Destroy() end end end U._done=(U._done or 0)+1 end) end
 while (U._done or 0)<6 and os.clock()-T0<270 do task.wait(.2) end U._done=nil
 local H,px,bad,no={},0,{},0 local cap,capN=0,0 for id,u in U do local s=C[id] if s then H[s]=(H[s] or 0)+1 px+=s*s*u.maps local w=s while w>128 and w/2/u.big>=60 do w/=2 end cap+=w*w*u.maps capN+=(w<s) and 1 or 0 local r=s/u.big if r>90 and s>=512 then bad[#bad+1]={r=r,t=string.format('%d px on %.1f studs (x%d) %s',s,u.big,u.n,u.who)} end else no+=1 end end
 table.sort(bad,function(a,b) return a.r>b.r end) local hs={} for s,c in H do hs[#hs+1]=s..'px x'..c end table.sort(hs)
 o[#o+1]=string.format('%s: %s, unread %d, all maps at 1 byte per pixel + mips %.0f MB, over 90 px per stud: %d | halved while still 60+ px per stud on the biggest wearer: %.0f MB, %d maps change',n,table.concat(hs,' '),no,px*1.33/1e6,#bad,cap*1.33/1e6,capN) for k=1,0 do o[#o+1]='   '..bad[k].t end
end return table.concat(o,'\n')
