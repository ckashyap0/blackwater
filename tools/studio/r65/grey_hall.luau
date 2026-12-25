-- R65 lift room, grey test (gate 2). Runs on the SERVER of a playtest only: nothing here ever reaches the saved place, stopping Play takes it all out.
-- grey_hall.py puts ID, INFO (middle and size of every mesh in car axes, from hall_grey.json) and MODE ('grey' or 'old') and ONLY (one prop name, or '' for all) in front.
local RS=game:GetService('RunService') assert(RS:IsRunning() and RS:IsServer(),'server of a playtest only')
local yard=workspace.Runtime:FindFirstChild('SurfaceYard',true) or error('no yard')
local D=yard:FindFirstChild('MartyMarker_ShaftHall',true):GetPivot().Position-Vector3.new(-17,104.605,-67) -- Play stands lower than Edit
local hall=yard['15_ShaftHall'] local kit=hall.ShaftHallKit
local out={} local function say(f,...) out[#out+1]=string.format(f,...) end
local V=Vector3.new local function vec(t) return V(t[1],t[2],t[3]) end
local function ext(p) local r,s=p.CFrame.Rotation,p.Size local a,b,c=r.RightVector*s.X,r.UpVector*s.Y,r.LookVector*s.Z -- size along the world axes
 return V(math.abs(a.X)+math.abs(b.X)+math.abs(c.X),math.abs(a.Y)+math.abs(b.Y)+math.abs(c.Y),math.abs(a.Z)+math.abs(b.Z)+math.abs(c.Z)) end
local old={} local function hide(i) if i then for _,d in {i,table.unpack(i:GetDescendants())} do if d:IsA('BasePart') then old[#old+1]=d end end else say('MISSING an old part') end end
local OLD={HallCrane={'SH_CraneBridge','SH_CraneDark'},HallHighBay={'SH_HighBayBody','SH_HighBayGear','SH_HighBayLens'},HallNoticeBoard={'SH_NoticeCork','SH_NoticeFrame','SH_NoticePapers','SH_Pins'},
 HallBench={'SH_BenchFrame','SH_BenchTools','SH_BenchWood','SH_Clipboard','SH_Mug','SH_Papers','SH_Pegboard','SH_ToolboxRed','SH_ToolboxTrim'}}
local function wanted(prop) return ONLY=='' or ONLY==prop end -- ONLY: one model for a first try
for prop,l in OLD do if wanted(prop) then for _,n in l do hide(kit:FindFirstChild(n)) end end end
if wanted('HallDrumRack') then hide(hall.Dressing:FindFirstChild('F4DrumRack')) end if wanted('HallCrane') then hide(hall.Interior:FindFirstChild('CraneCapacity')) end
local new=workspace:FindFirstChild('R65Grey') if new and new:GetAttribute('Only')~=ONLY then new:Destroy() new=nil end
if not new then
 local raw=game:GetService('InsertService'):LoadAsset(ID)
 local P,n,want={},0,0 for _,p in raw:GetDescendants() do if p:IsA('MeshPart') and INFO[p.Name] then P[p.Name]=p n+=1 end end
 for _ in INFO do want+=1 end say('meshes %d of %d',n,want)
 -- scale of the import, from the biggest mesh
 local big for name,i in INFO do if P[name] and (not big or vec(i.size).Magnitude>vec(INFO[big].size).Magnitude) then big=name end end
 local k=vec(INFO[big].size).Magnitude/ext(P[big]).Magnitude say('import scale %.4f from %s',k,big)
 -- which way round the import lies: the turn about Y that brings all middles to the drawing
 local best,turn=1e9,0
 for q=0,3 do local R=CFrame.Angles(0,q*math.pi/2,0) local t,worst=vec(INFO[big].mid)-R*(P[big].Position*k),0
  for name,p in P do worst=math.max(worst,(R*(p.Position*k)+t-vec(INFO[name].mid)).Magnitude) end if worst<best then best,turn=worst,q end end
 say('turn %d deg, worst middle off by %.4f studs',turn*90,best) assert(best<.05,'the import does not match the drawing: '..table.concat(out,' / '))
 local T=CFrame.Angles(0,turn*math.pi/2,0) local worstSize=0
 local tone={HallSteel=Color3.fromRGB(122,126,122),HallWood=Color3.fromRGB(112,92,68),HallDark=Color3.fromRGB(58,60,62),HallBolt=Color3.fromRGB(96,96,94),HallPaper=Color3.fromRGB(198,192,172)}
 local FL=102.112 local function yaw(x,y,z,d) return CFrame.new(x,y,z)*CFrame.Angles(0,math.rad(d),0) end
 local place={HallBench={yaw(30,FL,-52.0,180)},HallDrumRack={yaw(-23.63,FL,-27,-90)},HallNoticeBoard={yaw(-25.29,108.2,-24,-90)},HallCrane={yaw(6,117.84,-35.4,0)},HallHighBay={}}
 for _,q in {{12,-40},{-12,-40},{28,-30},{28,-50},{-16,-50},{-12,-20},{12,-20}} do table.insert(place.HallHighBay,yaw(q[1],117.5,q[2],0)) end
 new=Instance.new('Folder') new.Name='R65Grey' new:SetAttribute('Only',ONLY)
 for name,i in INFO do local p=P[name] if p and wanted(i.prop) then
  local e,s=ext(p)*k,vec(i.size) if turn%2==1 then e=V(e.Z,e.Y,e.X) end worstSize=math.max(worstSize,(e-s).Magnitude)
  for j,f in place[i.prop] do local c=p:Clone() c:ClearAllChildren() c.TextureID='' c.Size=p.Size*k c.CFrame=CFrame.new(D)*f*CFrame.new(vec(i.mid))*T*p.CFrame.Rotation
   c.Anchored,c.CanCollide,c.CanTouch,c.CanQuery=true,false,false,false c.Material,c.Color=Enum.Material.SmoothPlastic,tone[i.surf] or Color3.new(.5,.5,.5) c.Name=i.prop..j..'_'..i.surf
   c.CastShadow=i.prop~='HallHighBay' if i.prop=='HallHighBay' and i.surf=='HallPaper' then c.Material,c.Color=Enum.Material.Neon,Color3.fromRGB(255,214,150) end c.Parent=new end end end
 say('worst size off by %.4f studs',worstSize) new.Parent=workspace
 -- what the new parts run into: boxes against boxes, so a hint and no proof
 local seen={} for _,p in new:GetChildren() do local e=ext(p) for _,q in hall:GetDescendants() do
  if q:IsA('BasePart') and q.Transparency<1 and not table.find(old,q) and q.Size.Magnitude<30 then local d=(p.Position-q.Position):Abs()-(e+ext(q))/2
   if d.X<-.05 and d.Y<-.05 and d.Z<-.05 then seen[p.Name:gsub('_.*','')..' in '..q.Name]=true end end end end
 local l={} for s in seen do l[#l+1]=s end table.sort(l) say('boxes that touch: %s',table.concat(l,'; '))
end
local grey=MODE=='grey'
for _,d in old do if d:GetAttribute('R65T')==nil then d:SetAttribute('R65T',d.Transparency) d:SetAttribute('R65S',d.CastShadow) end
 d.Transparency=grey and 1 or d:GetAttribute('R65T') d.CastShadow=not grey and d:GetAttribute('R65S') for _,g in d:GetChildren() do if g:IsA('SurfaceGui') then g.Enabled=not grey end end end
for _,p in new:GetChildren() do p.Transparency=grey and 0 or 1 if not p.Name:match('^HallHighBay') then p.CastShadow=grey end end
say('%s: %d old parts, %d new parts',MODE,#old,#new:GetChildren())
return table.concat(out,'\n')
