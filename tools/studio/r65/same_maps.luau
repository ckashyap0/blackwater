-- Edit, read only: colour maps that are the same picture under different asset ids (16 x 16 fingerprint).
local AS=game:GetService('AssetService') local H=game.ReplicatedStorage.BW_WarmHolders
local where,todo={}, {} for _,f in H:GetChildren() do for _,h in f:GetChildren() do local m=h:GetAttribute('M') if m and m~='' then if not where[m] then where[m]={} todo[#todo+1]=m end where[m][f.Name]=true end end end
local fp,size,bad,head,run={}, {},0,1,0 local t0=os.clock()
for _=1,8 do run+=1 task.spawn(function() while todo[head] and os.clock()-t0<200 do local id=todo[head] head+=1
 local ok=pcall(function() local im=AS:CreateEditableImageAsync(Content.fromUri(id)) local s=AS:CreateEditableImage({Size=Vector2.new(16,16)}) s:DrawImageTransformed(Vector2.new(8,8),Vector2.new(16/im.Size.X,16/im.Size.Y),0,im)
  local b=s:ReadPixelsBuffer(Vector2.zero,s.Size) local t={} for i=0,255 do for k=0,2 do t[#t+1]=buffer.readu8(b,i*4+k) end end fp[id]=t size[id]=im.Size.X im:Destroy() s:Destroy() end)
 if not ok then bad+=1 end end run-=1 end) end
while run>0 do task.wait(.2) end
local ids={} for id in fp do ids[#ids+1]=id end table.sort(ids) local o={'read '..#ids..' of '..#todo..', refused '..bad}
local grp,groups={}, {}
for i,a in ids do for _,g in groups do local x,y=fp[a],fp[g[1]] if size[a]==size[g[1]] then local d=0 for k=1,768 do d+=math.abs(x[k]-y[k]) if d>80 then break end end if d<=80 then g[#g+1]=a grp[a]=g break end end end if not grp[a] then grp[a]={a} groups[#groups+1]=grp[a] end if i%60==0 then task.wait() end end
local function mb(id) return size[id]^2*4/3*4/1e6 end -- four maps, 1 byte a pixel, mips: upper limit
local ex,exmb=0,0 for _,g in groups do if #g>1 then ex+=#g-1 exmb+=(#g-1)*mb(g[1]) local x=fp[g[1]] local r,gg,b,v=0,0,0,0 for k=1,768,3 do r+=x[k]/256 gg+=x[k+1]/256 b+=x[k+2]/256 end for k=1,768,3 do v+=math.abs(x[k]-r)/256 end
 local names={} for _,id in g do for _,f in H:GetChildren() do for _,h in f:GetChildren() do if h:GetAttribute('M')==id and h.Name=='V' then names[h.MaterialVariant]=true end end end end local nn={} for k in names do nn[#nn+1]=k end
 o[#o+1]=string.format('%d x %d px tone %d,%d,%d spread %.1f %s [%s]',#g,size[g[1]],r,gg,b,v,table.concat(nn,'/'),table.concat(g,' '):gsub('rbxassetid://','')) end end
o[#o+1]=string.format('whole game: %d groups, %d extra copies, %.0f MB upper limit',#groups,ex,exmb)
for _,f in H:GetChildren() do local seen,s,n,m={}, {},0,0 for _,h in f:GetChildren() do local id=h:GetAttribute('M') if id and grp[id] and not s[id] then s[id]=true if seen[grp[id]] then n+=1 m+=mb(id) end seen[grp[id]]=true end end o[#o+1]=string.format('%s: %d extra copies, %.0f MB',f.Name,n,m) end
return table.concat(o,'\n')
