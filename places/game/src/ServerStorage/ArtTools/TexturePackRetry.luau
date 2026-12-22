--!nonstrict
-- (Dec 22) EDIT-TIME TOOL, never run in a playtest. Studio bakes the four maps of every MaterialVariant and
-- SurfaceAppearance into one TexturePack and is limited in how many it may send; the ones refused (HTTP 429) draw plain
-- white or grey. This asks again for the ones still missing, one at a time with a pause. Nothing new is uploaded by
-- hand: it only makes Studio repeat its own step, by setting NormalMap (or ColorMap) off and straight back on.
-- The maps are put back in the same step, before anything else can run, and checked again at the end.
--   T.Missing()            -> list of what has no pack (most used floors first)
--   T.Run(seconds, pause)  -> works for that long, returns a report. Call it again until nothing is missing, then run
--                             ArtTools.WarmHolders.Build() and save.
local SS=game:GetService('SerializationService')
local T={}
local MAPS={'ColorMap','NormalMap','RoughnessMap','MetalnessMap'}
function T.PackOf(inst)
 local s=buffer.tostring(SS:SerializeInstancesAsync({inst}))
 local a=s:find('TexturePackContent',1,true)
 local id=a and s:sub(a,a+140):match('rbxassetid://%d+')
 return id and #id>20 and id or nil -- (a shorter one was cut by the format's own compression)
end
function T.Missing()
 local A=workspace:FindFirstChild('BlackwaterAuthoring');local rank={Level5=1,Elevator=2,SurfaceYard=3,Level4=4,Level3=5,Level2=6}
 local used,sas={},{}
 for _,f in A:GetChildren()do local r=rank[f.Name] or 9
  for i,d in f:GetDescendants()do
   if d:IsA('BasePart') and d.MaterialVariant~='' then used[d.MaterialVariant]=math.min(used[d.MaterialVariant] or 99,r)
   elseif d:IsA('SurfaceAppearance') then local k=d.ColorMap..d.NormalMap..d.RoughnessMap..d.MetalnessMap;if not sas[k] then sas[k]={d=d,r=r} end end
   if i%4000==0 then task.wait() end
  end
 end
 local out,n={},0
 local function look(d,r)n+=1;if n%15==0 then task.wait() end;if (d.ColorMap..d.NormalMap..d.RoughnessMap..d.MetalnessMap)~='' and not T.PackOf(d) then table.insert(out,{d=d,r=r}) end end
 for _,d in game:GetService('MaterialService'):GetDescendants()do if d:IsA('MaterialVariant') then look(d,used[d.Name] or 50) end end
 for _,x in sas do look(x.d,x.r) end
 table.sort(out,function(a,b)if a.r~=b.r then return a.r<b.r end;return a.d.Name<b.d.Name end)
 return out
end
function T.Run(seconds,pause)
 assert(not game:GetService('RunService'):IsRunning(),'Edit only')
 local t0=os.clock();local list=T.Missing();local before=#list;local asked,wrong={},0
 for _,x in list do
  if os.clock()-t0>(seconds or 40) then break end
  local d=x.d;local k=d.NormalMap~='' and 'NormalMap' or (d.ColorMap~='' and 'ColorMap' or 'RoughnessMap')
  local keep=d[k]
  local ok=pcall(function()d[k]='' end)
  d[k]=keep
  if d[k]~=keep then wrong+=1 end
  table.insert(asked,d);task.wait(pause or 5)
 end
 local got=0;for _,d in asked do if T.PackOf(d) then got+=1 end end
 return ('missing %d, asked for %d, got %d, maps not restored %d'):format(before,#asked,got,wrong)
end
return T
