-- R60 batch 4 grey models on Floor 3 (Edit mode, Studio turn held, batch 3 in first). MODE is set by wash.py: 'in' or 'out'.
-- in:  tables, panel and lever targets come in. The board and the targets live in batch 3's copy of 04_Interactables, so the originals stay untouched
-- out: everything new goes to BackupR60.B4_Wash.New. Batch 3 goes out afterwards
assert(not game:GetService('RunService'):IsRunning(),'edit only')
local L=workspace.BlackwaterAuthoring.Level3
local root=assert(game:GetService('ServerStorage'):FindFirstChild('BackupR60'),'no BackupR60')
local hold=root:FindFirstChild('B4_Wash')
if MODE=='out' then
 assert(hold and hold:GetAttribute('State')=='in','nothing is in')
 local new=hold:FindFirstChild('New') or Instance.new('Folder') new.Name='New' new.Parent=hold new:ClearAllChildren()
 L['19_FilterWash'].Parent=new
 for _,d in L['04_Interactables']:GetChildren() do if d:GetAttribute('BWWashTarget') then d.Parent=new end end
 hold:SetAttribute('State','out') return 'wash out: tables, panel and targets in '..new:GetFullName()
end
assert(root.B3_Stations:GetAttribute('State')=='in','batch 3 has to be in first')
assert(not hold or hold:GetAttribute('State')=='out','already in') assert(not L:FindFirstChild('19_FilterWash'),'19_FilterWash exists')
if not hold then hold=Instance.new('Folder') hold.Name='B4_Wash' hold.Parent=root end
local paint=root:FindFirstChild('B34_PaintKit') -- painted kit (r60b3/paint_kit.py) if it is there, the grey one otherwise
local function V(name,b) if not (paint and b) then return name end local h,t=name:match('^([^_]+)(.*)$') return h..'B'..t end -- the second paint of a model, for its neighbour
local raw=paint or workspace:FindFirstChild('R60 wash grey') or root:FindFirstChild('B4_GreyKit') assert(raw,'no kit')
if raw.Parent==workspace then local k=Instance.new('Folder') k.Name='B4_GreyKit' for _,p in raw:GetDescendants() do if p:IsA('BasePart') then p:Clone().Parent=k end end if root:FindFirstChild('B4_GreyKit') then root.B4_GreyKit:Destroy() end k.Parent=root raw:Destroy() raw=k end
local FX=require(game.ReplicatedStorage.Game.Shared.Config.FX)
local world=Instance.new('Folder') world.Name='19_FilterWash' world:SetAttribute('Note','R60 batch 4 models')
local C=Color3.fromRGB
local GREY={WashTableBody=C(78,98,82),FilterPanel=C(196,188,162),_Legs=C(78,98,82),_Air=C(28,28,28),_Wash=C(28,28,28),_Needle=C(20,20,20),_Float=C(235,235,228),_Glass=C(200,214,210)}
local function piece(name,frame,parent,as,hinge) -- frame: the drawing's origin, front towards -Z. hinge: a point of the drawing the part turns about
 local p=assert(raw:FindFirstChild(name),name):Clone() if not paint then for _,c in p:GetChildren() do c:Destroy() end end
 if not paint then local piv=p.PivotOffset p.Size/=30 p.PivotOffset=CFrame.new(piv.Position/30)
 p.Anchored,p.CanCollide,p.CanTouch,p.CanQuery=true,false,false,false p.Material=Enum.Material.SmoothPlastic
 p.Color=GREY[name] or GREY[name:match('_%a+$') or ''] or C(122,126,120) end p:PivotTo(frame)
 if hinge then p.PivotOffset=p.CFrame:ToObjectSpace(frame*CFrame.new(-hinge[1],hinge[3],hinge[2])) end
 p.Name=as or name p.Parent=parent return p
end
local function at(x,y,z) return CFrame.new(-x,z,y) end
local function box(name,size,cf,parent,colour,t) local p=Instance.new('Part') p.Name=name p.Size=size p.CFrame=cf p.Anchored=true p.CanCollide,p.CanTouch,p.CanQuery=false,false,false p.Material=Enum.Material.SmoothPlastic p.Color=colour or C(128,128,128) p.Transparency=t or 0 p.Parent=parent return p end
local function solid(size,cf,parent) local p=box('Collider',size,cf,parent,nil,1) p.CanCollide,p.CanQuery=true,true p.CastShadow=false p:AddTag('EHInvisibleCollider') end
local ARIMO=Font.fromEnum(Enum.Font.Arimo) ARIMO.Weight=Enum.FontWeight.Bold
local function words(text,w,h,cf,parent,colour) local p=box('Text',Vector3.new(w,h,.01),cf,parent,nil,1) p.CastShadow=false local g=Instance.new('SurfaceGui') g.Face=Enum.NormalId.Front g.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud g.PixelsPerStud=100 g.LightInfluence=1 g.MaxDistance=60 g.Parent=p
 local t=Instance.new('TextLabel') t.Name='Label' t.BackgroundTransparency=1 t.Size=UDim2.fromScale(1,1) t.TextScaled=true t.FontFace=ARIMO t.TextColor3=colour or C(20,20,18) t.Text=text t.Parent=g end
local I=L['04_Interactables']
local byRef={} for _,d in I:GetDescendants() do local r=d:GetAttribute('Ref') if r then byRef[r]=d end end
local FLOOR,T=-292.5,3.2
for _,i in {1,2,3,5,6} do
 local right=i>3 local z=({-110,-160,-210})[(i-1)%3+1]+6
 local f=CFrame.new(right and 67.65 or -67.65,FLOOR,z)*CFrame.Angles(0,math.rad(right and 90 or -90),0)
 local m=Instance.new('Model') m.Name='F3WashTable'..i m:SetAttribute('Ref','WashTable'..i) m.Parent=world
 local B=i%2==0 m.PrimaryPart=piece(V('WashTableBody',B),f,m) piece(V('WashTableTop',B),f,m)
 piece(V('WashTableTop_Needle',B),f,m,'Needle',{-.82,.16,4.02}) piece(V('WashTableTop_Float',B),f,m,'Float',{.82,.24,T+1.22})
 local lever={Air=piece(V('WashTableTop_Air',B),f,m,'Air',{-.28,-.3,T+.17}),Wash=piece(V('WashTableTop_Wash',B),f,m,'Wash',{.28,-.3,T+.17})}
 local g=piece(V('WashTableTop_Glass',B),f,m,'Glass') g.Transparency=.75 g.CastShadow=false
 for n,d in {Water=.36,Black=.3} do local p=box(n,Vector3.new(1.1,d,d),f*at(.82,.24,T+.83)*CFrame.Angles(0,0,math.pi/2),m,n=='Black' and C(8,8,8) or C(158,176,174),n=='Water' and .45 or 0) p.Shape=Enum.PartType.Cylinder p.CastShadow=false end
 words('AIR',.42,.11,f*at(-.28,-.706,3.135),m,C(214,205,178)) words('WASH',.42,.11,f*at(.28,-.706,3.135),m,C(214,205,178))
 words(tostring(i),.36,.24,f*at(0,.42,T+.19)*CFrame.Angles(.35,0,0)*CFrame.new(0,0,-.026),m)
 solid(Vector3.new(2.5,3.2,1.3),f*at(0,0,1.6),m) solid(Vector3.new(.5,.5,1.7),f*at(0,1.5,1),m)
 local s=box('SprayFrom',Vector3.new(2.4,.1,.6),f*at(0,2.95,5.1),m,nil,1) s.CastShadow=false
 local e=Instance.new('ParticleEmitter') e.Name='Spray' e.Enabled=false e.Texture=FX.Textures.Spray e.Rate=45 e.Lifetime=NumberRange.new(.7,.95) e.Speed=NumberRange.new(7,9.5) e.Acceleration=Vector3.new(0,-22,0) e.SpreadAngle=Vector2.new(14,14) e.EmissionDirection=Enum.NormalId.Top e.LightInfluence=1 e.LightEmission=0 e.Color=ColorSequence.new(C(150,136,112))
 e.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.5),NumberSequenceKeypoint.new(1,1.4)}) e.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.35),NumberSequenceKeypoint.new(1,1)}) e.Parent=s
 for n,x in {Air=-.28,Wash=.28} do
  local ref=(n=='Air' and 'WashAir' or 'WashLever')..i assert(not byRef[ref],ref..' exists')
  local t=box(ref,Vector3.new(.5,1.2,.8),f*at(x,-.35,T+.6),I,nil,1) t.CastShadow=false t.CanQuery=true t:SetAttribute('Ref',ref) t:SetAttribute('EHAimAssist',.8) t:SetAttribute('BWWashTarget',true)
  local v=Instance.new('ObjectValue') v.Name='OutlineTarget' v.Value=lever[n] v.Parent=t
 end
end
-- C2: the panel on its legs beside the stair foot, turned 25 degrees to the stair. Not x 0: there it narrows the way to the hatch (16 studs become 49 from the centre line)
-- and stands 2 studs in front of the solo checkpoint
do
 local f=CFrame.new(18,FLOOR+5.7,-115)*CFrame.Angles(0,math.pi-math.rad(25),0)
 local m=Instance.new('Model') m.Name='F3FilterPanel' m:SetAttribute('Ref','FilterPanel') m.Parent=world
 m.PrimaryPart=piece('FilterPanel',f,m) piece(raw:FindFirstChild('FilterPanelBack') and 'FilterPanelBack' or 'FilterPanel_Legs',f,m,'Back')
 if not paint then words('FILTERS',1.1,.22,f*at(0,-.183,1.5),m,C(214,205,178)) end
 for n=1,6 do local s=n>3 and 1 or -1 local x,z=s*1.62,-.86+.86*((n-1)%3)
  if not paint then words(tostring(n),.5,.42,f*at(x-.92,-.187,z),m) end
  for _,k in {'Service','Wash','Washing'} do piece('FilterPanel_Lamp_'..n..'_'..k,f,m,'Lamp_'..n..'_'..k) end end
 if not paint then for _,s in {-1,1} do for w,dx in {['IN SERVICE']=.28,WASH=.74,WASHING=1.2} do words(w,.4,.09,f*at(s*1.62-.52+dx,-.169,1.36),m) end end end
 solid(Vector3.new(6,3.6,.3),f*at(0,-.05,0),m) for _,s in {-1,1} do solid(Vector3.new(.5,3.9,.6),f*at(s*2.4,.08,-3.75),m) end
 local b=byRef.BedBoard b.CFrame=f*at(0,-.3,0) b.BoardGui:Destroy() b.OutlineTarget.Value=m
end
world.Parent=L hold:SetAttribute('State','in')
local seen={} for _,d in L:GetDescendants() do local r=d:GetAttribute('Ref') if r then seen[r]=(seen[r] or 0)+1 end end
for _,i in {1,2,3,5,6} do for _,r in {'WashAir','WashLever','WashTable'} do assert(seen[r..i]==1,r..i) end end
return 'wash in: '..#world:GetDescendants()..' new objects'
