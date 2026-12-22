-- run on the CLIENT datamodel in Play (R56): one clear close view per distinct prop kind on the running Floor 4. Read-only.
local env=workspace.Runtime.DescentEnvironment local L
for _,m in env:GetChildren() do if m:GetAttribute('EncounterId')=='Level4' then L=m end end
if not L then return '[]' end
local skip={CeilingPlate=1,WallCollar=1,ClevisStrap=1,Coupling=1,Glove=1,MartyMarker_Level4Return=1,KeycardSpots=1,LiveWires=1,LockerRoom=1,WiringRoom=1,Radios=1,Wiring=1,WestC=1,SpineS=1,SpineN=1,Server=1,HallB=1,HallA=1,EastC=1,Ctrl=1}
local kinds,order={}, {}
for _,m in L:GetDescendants() do if m:IsA('Model') or (m:IsA('Folder') and m.Parent.Name=='Interactables') then
  local vis=0 for _,p in m:GetDescendants() do if p:IsA('BasePart') and p.Transparency<.9 then vis+=1 end end
  if vis>0 then
    local k=m.Name:gsub('[_ ]?%d+$',''):gsub('^Clutter_','')
    if k:find('^Conduit') then k='Conduit' elseif k:find('^VentRoute') then k='VentRoute' elseif k:find('^CeilingDrip') then k='CeilingDrip' elseif k:find('^RoomPlate') then k='RoomPlate' end
    if not skip[k] then if not kinds[k] then kinds[k]={} table.insert(order,k) end table.insert(kinds[k],m) end
  end
end end
local rp=RaycastParams.new() rp.FilterType=Enum.RaycastFilterType.Exclude
local ch=game.Players.LocalPlayer.Character
local out={} local n=0
for _,k in order do
  local best
  for i,m in kinds[k] do if i>8 then break end
    local cf,s if m:IsA('Model') then cf,s=m:GetBoundingBox() else local mn,mx=Vector3.one*1e9,-Vector3.one*1e9 for _,p in m:GetDescendants() do if p:IsA('BasePart') then mn=mn:Min(p.Position-p.Size/2) mx=mx:Max(p.Position+p.Size/2) end end cf,s=CFrame.new((mn+mx)/2),mx-mn end
    local big=math.max(s.X,s.Y,s.Z) local d=math.clamp(big*.95+1.2,1.6,17)
    rp.FilterDescendantsInstances={m,ch}
    for a=0,11 do local ang=a*math.pi/6
      local dir=Vector3.new(math.cos(ang),.22,math.sin(ang)).Unit
      local hit=workspace:Raycast(cf.Position,dir*(d+.6),rp)
      local clear=hit and hit.Distance or d+.6
      local score=math.min(clear/(d+.6),1)
      -- face the wide side
      local loc=cf:VectorToObjectSpace(dir) local wide=(s.X>=s.Z) and math.abs(loc.Z) or math.abs(loc.X)
      score+=wide*.35
      if clear>1.3 and (not best or score>best.score) then best={score=score,m=m,c=cf.Position+dir*math.min(d,clear-.5),a=cf.Position,s=s} end
    end
  end
  n+=1 if n%25==0 then task.wait() end
  if best then table.insert(out,{id=k,cam={best.c.X,best.c.Y,best.c.Z},at={best.a.X,best.a.Y,best.a.Z},path=(best.m:GetFullName():gsub('^.-Level4','Level4')),size=string.format('%.1fx%.1fx%.1f',best.s.X,best.s.Y,best.s.Z),n=#kinds[k],mesh=(function() local t={} for _,p in best.m:GetDescendants() do if p:IsA('MeshPart') and #t<8 then table.insert(t,(p.MeshId:match('%d+'))) end end return t end)()})
  else table.insert(out,{id=k,none=true}) end
end
return game:GetService('HttpService'):JSONEncode(out)
