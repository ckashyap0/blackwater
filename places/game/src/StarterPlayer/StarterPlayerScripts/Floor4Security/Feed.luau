-- Floor 4 only. The original desk story screens and their text take priority.
local Players=game:GetService("Players")
local Scene={}
local function copy(p)
 local part=p:Clone()
 if not part then return end
 for _,d in part:GetChildren() do
  if not (d:IsA("SurfaceAppearance") or d:IsA("DataModelMesh") or d:IsA("Decal")) then d:Destroy() end
 end
 part.Anchored=true;part.CanCollide=false;part.CanQuery=false;part.CanTouch=false;part.CastShadow=false
 return part
end
function Scene.index(f)
 local set={floor=f,monitors={},parts={},cameras={}}
 local group=f:FindFirstChild("SecurityCameras")
 if not (group and f:FindFirstChild('Architecture') and f:FindFirstChild('Dressing')) then return set end
 local roots={}
 for _,n in {'Architecture','Dressing','Interactables','RoomPipework','LightingGroups','Services'} do local folder=f:FindFirstChild(n);if folder then roots[folder]=true end end
 for _,m in group:GetChildren() do
  local lens=m:FindFirstChild("Shell")
  if lens then set.cameras[tonumber(m.Name:match("%d+"))]=lens end
 end
 for _,p in f:GetDescendants() do
  if not p:IsA("BasePart") then continue end
  local ch=p:GetAttribute("BW4Channel")
  if ch then table.insert(set.monitors,p) end
  if p.Transparency>=.85 or p:IsDescendantOf(group) or p.Size.Magnitude<.48 then continue end
  local ancestor=p.Parent;while ancestor and ancestor.Parent~=f do ancestor=ancestor.Parent end
  if roots[ancestor] then
   table.insert(set.parts,p)
  end
 end
 return set
end
local function inShot(cf,pos,r)
 local q=cf:PointToObjectSpace(pos)
 return q.Z<r and q.Z> -58-r and math.abs(q.X)<-q.Z*.81+r and math.abs(q.Y)<-q.Z*.77+r
end
function Scene.open(set,p,template,parent)
 local ch=p:GetAttribute("BW4Channel")
 local lens=set.cameras[ch]
 if not lens then return end
 local cf=lens.CFrame*CFrame.new(0,0,-1.09)
 local g=template:Clone();g.Adornee=p;g.Name="BW4Monitor";g.Enabled=true
 local bg=g.Bg
 bg.Cam.Text=string.format("CAM %02d",ch)
 local view=bg.Feed
 local w=Instance.new("WorldModel");w.Parent=view
 local cam=Instance.new("Camera");cam.CFrame=cf;cam.FieldOfView=72;cam.Parent=view;view.CurrentCamera=cam
 local list={}
 for _,v in set.parts do
  if v.Parent and v~=p and inShot(cf,v.Position,v.Size.Magnitude*.5) then
   local size=v.Size.Magnitude
   local dist=(v.Position-cf.Position).Magnitude
   table.insert(list,{v,dist/math.min(size,12)})
  end
 end
 table.sort(list,function(a,b)return a[2]<b[2] end)
 local n=0
 for i=1,math.min(#list,148) do
  local obj=copy(list[i][1])
  if obj then obj.Parent=w;n+=1 end
 end
 g.Parent=parent
 return {gui=g,world=w,cam=cam,cf=cf,actors={},noisy=p:GetAttribute("BW4Fault"),channel=ch,count=n}
end
local function actors(s)
 local live={}
 for _,pl in Players:GetPlayers() do
  local c=pl.Character
  local r=c and c:FindFirstChild("HumanoidRootPart")
  if r and inShot(s.cf,r.Position,2) then
   for _,p in c:GetChildren() do
    if p:IsA("BasePart") and p~=r and p.Transparency<1 then
     local d=s.actors[p]
     if not d then d=copy(p);if d then d.LocalTransparencyModifier=0;d.Parent=s.world;s.actors[p]=d end end
     if d then d.CFrame=p.CFrame;live[p]=true end
    end
   end
  end
 end
 for p,d in s.actors do if not live[p] then d:Destroy();s.actors[p]=nil end end
end
function Scene.step(s,t)
 local bg=s.gui.Bg
 local phase=t+s.channel*2.73
 local bad=s.noisy and phase%8.1<.58
 bg.Time.Text=string.format("03:%02d:%02d",math.floor(t/60+12)%60,math.floor(t)%60)
 bg.Rec.Visible=t%2<1.5
 bg.Roll.Position=UDim2.fromScale(0,(phase*(bad and 1.77 or .092))%1.12-.09)
 bg.Roll.BackgroundTransparency=bad and .73 or .94
 bg.Static.Visible=bad==true
 if bad then
  for _,line in bg.Static:GetChildren() do
   if line:IsA("Frame") then
    local v=math.random(32,151)
    line.BackgroundColor3=Color3.fromRGB(v,v+5,v)
    line.BackgroundTransparency=math.random(26,78)/100
    line.Position=UDim2.fromScale(math.random(-7,55)/64,math.random(0,98)/100)
   end
  end
 end
 bg.Feed.Position=UDim2.fromScale(bad and math.noise(phase*28,.6)*.083 or 0,0)
 bg.Feed.ImageColor3=bad and Color3.fromRGB(122,148,138) or Color3.fromRGB(193,212,193)
 actors(s)
end
return Scene