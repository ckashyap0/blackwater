-- Edit. MODE 'list' reads only; 'off' switches CastShadow off and remembers it in attribute R65ShadowWas; 'undo' puts it back.
-- Needs the Studio turn for 'off' and 'undo'. SETS: which reasons to use (a part counts under the first that fits).
local MODE='list'
local SETS={backdrop=true,buried=true,small=true,paper=true,nolamp=false} -- nolamp: refused by the lead: little gain, and the crew car's headlamps and the torch move while this list knows lamps only where they stand in Edit
local Y=workspace.BlackwaterAuthoring.SurfaceYard
if MODE=='undo' then local n=0 for i,d in Y:GetDescendants() do if i%4000==0 then task.wait() end if d:GetAttribute('R65ShadowWas')~=nil then d.CastShadow=d:GetAttribute('R65ShadowWas') d:SetAttribute('R65ShadowWas',nil) n+=1 end end return 'put back '..n end
local lamps={} for _,d in Y:GetDescendants() do if d:IsA('Light') and d.Shadows then local p=d.Parent local q=p:IsA('Attachment') and p.WorldPosition or p:IsA('BasePart') and p.Position if q then lamps[#lamps+1]={q,d.Range} end end end
local cars={} for _,d in Y:GetDescendants() do if d:IsA('Model') and d.Name=='ArrivalCar' then cars[d]=true end end
local function inCar(d) for c in cars do if d:IsDescendantOf(c) then return true end end return false end
-- people, Hale's counter and the lift hall's notices are seen from an arm's length: they keep their shadow
local function near(d,top) return top=='19_MartyMarkers' or d:FindFirstAncestorWhichIsA('Model') and d:FindFirstAncestorWhichIsA('Model'):FindFirstChildOfClass('Humanoid')~=nil or d.Name:find('^FD_') or d.Name:find('^Stall_') or d.Name:find('^Prop_') or d.Name:find('^Reader') or d.Name:find('^SH_') end
local C,names={}, {} local function why(d,top)
 local s=math.max(d.Size.X,d.Size.Y,d.Size.Z)
 if d.Name:find('Buried',1,true) then return 'buried' end
 if s>=200 and (top=='18_Outskirts' or top=='21_Borderlands' or top=='20_Horizon') then return 'backdrop' end
 if d.Name:find('Paper',1,true) then return 'paper' end
 if s<1 then return 'small' end
 local r=d.Size.Magnitude/2 for _,l in lamps do if (l[1]-d.Position).Magnitude<l[2]+r then return end end
 return 'nolamp'
end
local n=0
for i,d in Y:GetDescendants() do if i%1500==0 then task.wait() end
 if d:IsA('BasePart') and d.CastShadow and d.Transparency<1 and not inCar(d) and not d.Name:find('^BW28_') then
  local t0=d while t0.Parent~=Y do t0=t0.Parent end if near(d,t0.Name) then continue end
  local t=d while t.Parent~=Y do t=t.Parent end local w=why(d,t.Name)
  if w and SETS[w] then C[w]=(C[w] or 0)+1 n+=1 local k=w..' '..t.Name..'/'..d.Name:gsub('%d+$','') names[k]=(names[k] or 0)+1
   if MODE=='off' then d:SetAttribute('R65ShadowWas',true) d.CastShadow=false end end end end
local o={MODE..' '..n} for k,v in C do o[#o+1]=k..' '..v end local L={} for k,v in names do L[#L+1]=k..' x'..v end table.sort(L) return table.concat(o,', ')..'\n'..table.concat(L,'\n')
