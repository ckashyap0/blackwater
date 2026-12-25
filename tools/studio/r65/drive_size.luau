-- Edit. Biggest apparent size (radians) of every yard mesh and surface on the drive's camera path, for the preload
-- order (AssetWarmupController FRONT). STAMP=false only reports; true writes S (size) and T (first place on the road where it looks .2 or bigger) on the yard's tiny copies
-- in ReplicatedStorage.BW_WarmHolders. Run it again after every ArtTools.WarmHolders.Build(). Walls are ignored.
local STAMP=false
local Y=workspace.BlackwaterAuthoring.SurfaceYard
local H=game.ReplicatedStorage.BW_WarmHolders.SurfaceYard
local at={} -- highway, turn, wide shot, gatehouse, bay (camera places are approximate)
for x=-260,0,20 do at[#at+1]=Vector3.new(x,107,-447) end
for z=-440,-300,20 do at[#at+1]=Vector3.new(0,107,z) end
at[#at+1]=Vector3.new(-40,106,-447) at[#at+1]=Vector3.new(-3,114,-359) at[#at+1]=Vector3.new(27,117,-459)
local size,first={}, {} local function seen(k,a,t) if k and k~='' then if a>(size[k] or 0) then size[k]=a end if t and t<(first[k] or 1e6) then first[k]=t end end end
for i,d in Y:GetDescendants() do
 if i%2500==0 then task.wait() end
 if d:IsA('BasePart') and d.Transparency<1 then
  local s,a,t=d.Size.Magnitude,0,nil
  for i2,c in at do local v=s/math.max((d.Position-c).Magnitude-s/2,4) a=math.max(a,v) if v>=.2 and not t then t=i2 end end
  if d:IsA('MeshPart') then seen(d.MeshId,a,t) end
  local sa=d:FindFirstChildOfClass('SurfaceAppearance')
  if sa then seen('M'..sa.ColorMap,a,t) elseif d.MaterialVariant~='' then seen('V'..d.MaterialVariant,a,t) end
 end
end
local n,front,packs,fp=0,0,{},{}
for _,h in H:GetChildren() do
 local s=math.max(h:IsA('MeshPart') and size[h.MeshId] or 0,h:GetAttribute('M') and size['M'..h:GetAttribute('M')] or 0,h.Name=='V' and size['V'..h.MaterialVariant] or 0)
 s=math.round(s*1000)/1000 n+=1
 local p=h:GetAttribute('P') if p then packs[p]=true end
 if s>=.4 then front+=1 if p then fp[p]=true end end
 local t=math.min(h:IsA('MeshPart') and first[h.MeshId] or 1e6,h:GetAttribute('M') and first['M'..h:GetAttribute('M')] or 1e6,h.Name=='V' and first['V'..h.MaterialVariant] or 1e6)
 if STAMP then h:SetAttribute('S',s) h:SetAttribute('T',t<1e6 and t or nil) end
end
local function c(t) local k=0 for _ in t do k+=1 end return k end
return ('%d copies, %d at .4 or more; %d packs, %d at .4 or more; stamped %s'):format(n,front,c(packs),c(fp),tostring(STAMP))
