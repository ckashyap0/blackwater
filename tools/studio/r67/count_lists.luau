local o={} local H=game.ReplicatedStorage.BW_WarmHolders local A=workspace.BlackwaterAuthoring local St=game:GetService('Stats')
local pl={} for _,p in game.Players:GetPlayers() do pl[#pl+1]=p.Name end
o[#o+1]='v'..game.PlaceVersion..' players '..table.concat(pl,',')..' tex MB '..math.floor(St:GetMemoryUsageMbForTag(Enum.DeveloperMemoryTag.GraphicsTexture))..' quality '..tostring(settings().Rendering.QualityLevel)..' cam '..tostring(workspace.CurrentCamera.CFrame.Position)..' type '..workspace.CurrentCamera.CameraType.Name
local function K(x) return x.ColorMap..'|'..x.NormalMap..'|'..x.RoughnessMap..'|'..x.MetalnessMap end
local allS,allM={},{}
for _,f in H:GetChildren() do for _,x in f:GetChildren() do if x:IsA('MeshPart') then allM[x.MeshId]=1 local s=x:FindFirstChildOfClass('SurfaceAppearance') if s then allS[K(s)]=1 end end end end
local function c(t) local n,e=0,{} for _,v in t do n+=1 if n<7 then e[#e+1]=tostring(v) end end return n..' ('..table.concat(e,',')..')' end
for _,n in {'SurfaceYard','Elevator','Level5','Level4','Level3','Level2'} do local f,h=A:FindFirstChild(n),H:FindFirstChild(n) if f and h then
 local hm,hs,hv={},{},{} for _,x in h:GetChildren() do if x:IsA('MeshPart') then hm[x.MeshId]=1 local s=x:FindFirstChildOfClass('SurfaceAppearance') if s then hs[K(s)]=1 end else hv[x.MaterialVariant]=1 end end
 local mm,ms,mv,vis,sizes={},{},{},{},{} local sm,lights,sh=0,0,0
 for i,d in f:GetDescendants() do if i%3000==0 then task.wait() end
  if d:IsA('MeshPart') and d.Transparency<1 then sm+=1 vis[d.MeshId]=1 if not hm[d.MeshId] then mm[d.MeshId]=d.Name end local s=d:FindFirstChildOfClass('SurfaceAppearance') if s then local k=K(s) sizes[k]=math.max(sizes[k] or 0,d.Size.Magnitude) if not hs[k] then ms[k]=d.Name end end
  elseif d:IsA('BasePart') and d.Transparency<1 and d.MaterialVariant~='' and not hv[d.MaterialVariant] then mv[d.MaterialVariant]=d.MaterialVariant
  elseif d:IsA('Light') then lights+=1 if d.Shadows then sh+=1 end end end
 local hid,tot=0,0 for m in hm do tot+=1 if not vis[m] then hid+=1 end end
 local big,ns=0,0 for _,z in sizes do ns+=1 if z>6 then big+=1 end end
 o[#o+1]=('%s: list %d, meshes on list %d of which hidden-only %d; visible parts %d; MISSING meshes %s | surfaces %s | materials %s; surfaces %d, worn by something over 6 studs %d; lights %d shadow %d'):format(n,#h:GetChildren(),tot,hid,sm,c(mm),c(ms),c(mv),ns,big,lights,sh) end end
local R=game.ReplicatedStorage local t={} for i,d in R:GetDescendants() do if i%4000==0 then task.wait() end if d:IsA('MeshPart') and not d:IsDescendantOf(H) then local p=d while p.Parent~=R and p.Parent.Parent~=R do p=p.Parent end local q=p:GetFullName() t[q]=t[q] or {0,0,0} t[q][1]+=1 if not allM[d.MeshId] then t[q][2]+=1 end local s=d:FindFirstChildOfClass('SurfaceAppearance') if s and not allS[K(s)] then t[q][3]+=1 end end end
for q,v in t do if v[2]+v[3]>0 then o[#o+1]=('scene models %s: mesh parts %d, mesh not on any list %d, surface not on any list %d'):format(q,v[1],v[2],v[3]) end end
return table.concat(o,'\n')
