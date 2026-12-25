-- R60 batch 3 grey models on Floor 3 (Edit mode, Studio turn held). MODE is set by stations.py: 'in' or 'out'.
-- in:  the original folders and props move to ServerStorage.BackupR60.B3_Stations, copies of the two folders take their place
-- out: the originals go back exactly as they were, everything new goes to B3_Stations.NewStations
assert(not game:GetService('RunService'):IsRunning(),'edit only')
local L=workspace.BlackwaterAuthoring.Level3
local SS=game:GetService('ServerStorage')
local root=assert(SS:FindFirstChild('BackupR60'),'no BackupR60')
local Assets=game.ReplicatedStorage.Game.Assets
local out={} local function say(...) out[#out+1]=table.concat({...},' ') end
local hold=root:FindFirstChild('B3_Stations')
local function pathOf(i) return i:GetFullName() end
if MODE=='out' then
 assert(hold and hold:GetAttribute('State')=='in','nothing is in')
 local new=hold:FindFirstChild('NewStations') or Instance.new('Folder') new.Name='NewStations' new.Parent=hold
 new:ClearAllChildren()
 for _,n in {'04_Interactables','07_StepGauges','18_WorkAtHand'} do L[n].Parent=new end
 Assets.F3SampleBottle.Parent=new
 for _,h in hold.Originals:GetChildren() do h.Item:GetChildren()[1].Parent=h.Was.Value h:Destroy() end
 hold:SetAttribute('State','out')
 return 'out: originals back, new ones in '..new:GetFullName()
end
-- a run that broke off half way: throw its copies away, put the originals back, start again
if hold and hold:GetAttribute('State')=='busy' then
 for _,n in {'04_Interactables','07_StepGauges'} do if hold.Originals:FindFirstChild(n) and L:FindFirstChild(n) then L[n]:Destroy() end end
 local w=L:FindFirstChild('18_WorkAtHand') if w then w:Destroy() end local b=Assets:FindFirstChild('F3SampleBottle') if b then b:Destroy() end
 for _,h in hold.Originals:GetChildren() do h.Item:GetChildren()[1].Parent=h.Was.Value h:Destroy() end
 hold:SetAttribute('State','out')
end
assert(not hold or hold:GetAttribute('State')=='out','already in')
local refsBefore={} for _,d in L:GetDescendants() do local r=d:GetAttribute('Ref') if r then refsBefore[r]=(refsBefore[r] or 0)+1 end end
if not hold then hold=Instance.new('Folder') hold.Name='B3_Stations' hold.Parent=root end
hold:ClearAllChildren() hold:SetAttribute('State','busy') hold:SetAttribute('BackupOf','Level3 04_Interactables, 07_StepGauges, filter stands and wheels, F3Analyser, two SAMPLE TAP boards')
local originals=Instance.new('Folder') originals.Name='Originals' originals.Parent=hold
local function stash(i)
 local h=Instance.new('Folder') h.Name=i.Name h:SetAttribute('BackupOf',pathOf(i))
 local w=Instance.new('ObjectValue') w.Name='Was' w.Value=i.Parent w.Parent=h
 local b=Instance.new('Folder') b.Name='Item' b.Parent=h
 h.Parent=originals i.Parent=b return i
end
local paint=root:FindFirstChild('B34_PaintKit') -- painted kit (paint_kit.py) if it is there, the grey one otherwise
local function V(name,b) if not (paint and b) then return name end local h,t=name:match('^([^_]+)(.*)$') return h..'B'..t end -- the second paint of a model, for its neighbour
local raw=assert(paint or workspace:FindFirstChild('R60_Grey') or root:FindFirstChild('B3_GreyKit'),'no kit')
if raw.Parent==workspace then local k=Instance.new('Folder') k.Name='B3_GreyKit' for _,p in raw:GetChildren() do if p:IsA('BasePart') then p:Clone().Parent=k end end k.Parent=root raw:Destroy() raw=k end
local world=Instance.new('Folder') world.Name='18_WorkAtHand' world:SetAttribute('Note','R60 batch 3 models')
local GREY={PedestalWheel=Color3.fromRGB(112,52,42),PlateRaw=Color3.fromRGB(214,205,178),PlateFilter=Color3.fromRGB(214,205,178),PedestalScale=Color3.fromRGB(214,205,178),BreakerHandle_Grip=Color3.fromRGB(28,28,28),PedestalScale_Pointer=Color3.fromRGB(150,118,62),SamplePointTaps=Color3.fromRGB(150,118,62),SamplePointTaps_Lever=Color3.fromRGB(150,118,62),GaugeCase=Color3.fromRGB(52,54,52)}
local function piece(name,frame,parent,ref) -- frame: the drawing's origin, front towards -Z
 local p=assert(raw:FindFirstChild(name),name):Clone()
 if paint then p:PivotTo(frame) if ref then p:SetAttribute('Ref',ref) end p.Parent=parent return p end
 for _,c in p:GetChildren() do c:Destroy() end
 local piv=p.PivotOffset
 p.Size/=30 p.PivotOffset=CFrame.new(piv.Position/30) -- its rotation is Blender's, not ours
 p.Anchored,p.CanCollide,p.CanTouch,p.CanQuery=true,false,false,false
 p.Material,p.Color=Enum.Material.SmoothPlastic,GREY[name] or Color3.fromRGB(122,126,120)
 p:PivotTo(frame) if ref then p:SetAttribute('Ref',ref) end p.Parent=parent return p
end
local function at(x,y,z) return CFrame.new(-x,z,y) end -- a point of the drawing (Blender studs) in the piece's frame
local function box(name,size,cf,parent,colour,t) local p=Instance.new('Part') p.Name=name p.Size=size p.CFrame=cf p.Anchored=true p.CanCollide,p.CanTouch,p.CanQuery=false,false,false p.Material=Enum.Material.SmoothPlastic p.Color=colour or Color3.new(.5,.5,.5) p.Transparency=t or 0 p.Parent=parent return p end
local function solid(size,cf,parent) local p=box('Collider',size,cf,parent,nil,1) p.CanCollide,p.CanQuery=true,true p.CastShadow=false p:AddTag('EHInvisibleCollider') return p end
local ARIMO=Font.fromEnum(Enum.Font.Arimo) ARIMO.Weight=Enum.FontWeight.Bold
local function words(text,w,h,cf,parent) local p=box('Text',Vector3.new(w,h,.01),cf,parent,nil,1) p.CastShadow=false local g=Instance.new('SurfaceGui') g.Face=Enum.NormalId.Front g.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud g.PixelsPerStud=100 g.LightInfluence=1 g.MaxDistance=60 g.Parent=p
 local t=Instance.new('TextLabel') t.Name='Label' t.BackgroundTransparency=1 t.Size=UDim2.fromScale(1,1) t.TextScaled=true t.FontFace=ARIMO t.TextColor3=Color3.fromRGB(20,20,18) t.Text=text t.Parent=g return p end
local function model(name,parent) local m=Instance.new('Model') m.Name=name m.Parent=parent return m end
-- copies first, then the originals go away
local oldI,oldG=L['04_Interactables'],L['07_StepGauges']
local I,G=oldI:Clone(),oldG:Clone()
stash(oldI) stash(oldG) I.Parent=L G.Parent=L
local byRef={} for _,f in {I,G} do for _,d in f:GetDescendants() do local r=d:GetAttribute('Ref') if r then byRef[r]=d end end end
local function outline(ref,to) local t=byRef[ref] local v=t:FindFirstChild('OutlineTarget') or Instance.new('ObjectValue') v.Name='OutlineTarget' v.Value=to v.Parent=t end
for _,n in {'SampleTap3','TankValve1','TankValve2','TankValve3','PitPump1','PitPump2','PitPump3'} do byRef[n]:Destroy() end
for _,d in G:GetChildren() do if d.Name:match('Bracket$') and (d.Name:match('F4') or d.Name:match('Dosing')) or d.Name=='GaugeDosingPost' then d:Destroy() end end
local Hall=L['06_Props'].Hall
-- B4 pedestals
local FLOOR=-292.5
for i=1,6 do
 local right=i>3 local z=({-110,-160,-210})[(i-1)%3+1]
 local ref=i==4 and 'F4Wheel' or 'BedStand'..i
 stash(Hall['BedStand'..i]) stash(Hall['BedWheel'..i])
 local f=CFrame.new(right and 67.65 or -67.65,FLOOR,z)*CFrame.Angles(0,math.rad(right and 90 or -90),0)
 local B=i%2==0 local m=model('F3FilterPedestal'..i,world) local body=model('Body',m)
 body.PrimaryPart=piece(V('PedestalBody',B),f,body) piece(V('PedestalScale',B),f,body)
 if paint then words('FILTER '..i,.68,.17,f*at(0,-.392,2.02),body) else piece('PlateFilter',f,body)
 words('FILTER '..i,.6,.2,f*at(0,-.378,1.9),body) words('OPEN',.36,.14,f*at(.5,.088,4.96),body) words('SHUT',.36,.14,f*at(.5,.088,4.36),body) end
 solid(Vector3.new(1.3,3.8,1.3),f*at(0,0,1.9),body)
 local w=model('Wheel',m) w:SetAttribute('Ref',i==4 and 'F4WheelProp' or 'BedWheelProp'..i)
 local hub=box('Hub',Vector3.new(.1,.1,.1),f*at(0,-1.05,3.4),w,nil,1) hub.CastShadow=false w.PrimaryPart=hub piece(V('PedestalWheel',B),f,w)
 local p=piece(V('PedestalScale_Pointer',B),f*CFrame.new(0,4.96-4.72,0),m,'BedPointer'..i) p.Name='Pointer'
 local t=byRef[ref] t.CFrame=CFrame.new((right and 1 or -1)*66.6,t.Position.Y,t.Position.Z)*t.CFrame.Rotation
 outline(ref,m)
 if i==4 then
  local g=f*at(-1.4,-.1,4.9)
  local c=model('GaugeF4Case',m) piece('GaugeCase',g,c) box('Arm',Vector3.new(.14,.14,.16),f*at(-1.05,.03,4.0),c) box('ArmFoot',Vector3.new(.62,.14,.14),f*at(-.78,.03,3.9),c)
  local gp=byRef.GaugeF4 gp.Size=Vector3.new(1.35,.87,.02) gp.CFrame=g*at(0,-.356,0)
 end
end
-- B5 dosing gauge on feed pipe B
do local g=CFrame.new(-91,-277.1,-64.1)*CFrame.Angles(0,math.pi,0) local c=model('GaugeDosingCase',world) piece(V('GaugeCase',true),g,c)
 local gp=byRef.GaugeDosing gp.Size=Vector3.new(1.35,.87,.02) gp.CFrame=g*at(0,-.356,0) end
-- B5 breakers: the door right of the cabinet's middle seam (a cabinet has six doors 2.333 wide)
for i,x in {-112,-88,88,112} do
 local door,face=x+1.05,-82.805
 local f=CFrame.new(door,-290,face)
 local m=model('BreakerHandle'..i,world) m.PrimaryPart=piece(V('BreakerHandle',i%2==0),f,m)
 local grip=model('Grip',m) grip:SetAttribute('Ref','BreakerHandle'..i)
 local hub=box('Hub',Vector3.new(.1,.1,.1),f,grip,nil,1) hub.CastShadow=false grip.PrimaryPart=hub piece(V('BreakerHandle_Grip',i%2==0),f,grip)
 local t=byRef['Breaker'..i] t.Size=Vector3.new(2.2,2.8,.5) t.CFrame=CFrame.new(door,-289.4,-83.6)
 t:SetAttribute('LeverRef','BreakerHandle'..i) t:SetAttribute('LeverAxis','Z') t:SetAttribute('LeverDeg',180) outline('Breaker'..i,m)
 local gp=byRef['GaugeBreaker'..i] gp.Size=Vector3.new(1.62,.5,.04) gp.CFrame=CFrame.new(x+1.17,-288.3,face-.03)
 local g=gp.Gauge local ti,st=g:FindFirstChild('Title',true),g:FindFirstChild('State',true)
 ti.Position,ti.Size=UDim2.fromScale(.04,.16),UDim2.fromScale(.6,.68) st.Position,st.Size=UDim2.fromScale(.68,.16),UDim2.fromScale(.28,.68)
end
for _,r in {'GaugeF4','GaugeDosing','GaugeBreaker1','GaugeBreaker2','GaugeBreaker3','GaugeBreaker4'} do byRef[r].Gauge:FindFirstChild('Title',true).TextColor3=Color3.fromRGB(232,224,196) end
-- B1, B3 sample points
local signs={} for _,m in L['06_Props'].Wayfinding:GetChildren() do local s=m:FindFirstChild('SignFace',true) if s then for _,t in s:GetDescendants() do local n=t:IsA('TextLabel') and t.Text:match('^SAMPLE TAP (%d)') if n then signs[tonumber(n)]={m=m,s=s} end end end end
for i,x in {-66.5,38} do
 local f=CFrame.new(x,FLOOR,-80.5) local m=model('F3SamplePoint'..i,world)
 local o=model('Outlined',m) -- the white outline takes board, taps and plate only: not the bottle crate, the water or the colliders
 m.PrimaryPart=piece('SamplePointBoard',f,o) piece('SamplePointTaps',f,o) do local l=piece('SamplePointTaps_Lever',f,o,'TapLever'..i) l.PivotOffset=l.CFrame:ToObjectSpace(f*at(0,-.78,4.87)) end if not paint then piece('PlateRaw',f,o) elseif i==1 then piece('SamplePointBoard_PlateRaw',f,o) else piece('SamplePointBoard_PlateFiltered',f*CFrame.new(0,-.8,0),o) end if raw:FindFirstChild('SamplePointBoard_Crate') then piece('SamplePointBoard_Crate',f,m) end
 if not paint then words(i==1 and 'RAW WATER' or 'FILTERED WATER',1.8,.31,f*at(0,-.218,5.3),o) end
 local s=box('Stream',Vector3.new(.07,1.45,.07),f*at(0,-1.1,3.5),m,i==1 and Color3.fromRGB(74,56,34) or Color3.fromRGB(150,166,166),.3) s:SetAttribute('Ref','TapStream'..i) s.CastShadow=false
 solid(Vector3.new(3.4,3.2,1.2),f*at(0,-.6,1.6),m)
 local t=byRef['SampleTap'..i] t.Size=Vector3.new(1.6,1.6,1.2) t.CFrame=f*at(0,-1.2,4.3) outline('SampleTap'..i,o)
 local sg=assert(signs[i],'sign '..i) local copy=sg.m:Clone() local parent=sg.m.Parent stash(sg.m) copy.Parent=world copy.Name='SampleTapSign'..i
 local cs=copy:FindFirstChild('SignFace',true) local rel=cs.CFrame:ToObjectSpace(copy:GetPivot())
 copy:PivotTo(CFrame.new(x,-283.7,-81.02)*rel)
end
-- C1 comparator
do
 stash(L['06_Props'].Lab.F3Analyser)
 local f=CFrame.new(90,-280,-30.5) local m=model('F3Comparator',world) m:SetAttribute('Ref','AnalyserModel')
 m.PrimaryPart=piece('ComparatorCabinet',f,m) piece('ComparatorUnit',f,m)
 piece('ComparatorUnit_Milk',f,m,'UnitMilk') piece('ComparatorUnit_Tubes',f,m,'UnitTubes') piece('ComparatorUnit_Pen',f,m,'UnitPen')
 local tube=f*at(-.75,-1.17,3.42) local b=box('Black',Vector3.new(.22,.15,.15),tube*CFrame.Angles(0,0,math.pi/2),m,Color3.fromRGB(8,8,8)) b.Shape=Enum.PartType.Cylinder b:SetAttribute('Ref','UnitBlack') b.PivotOffset=CFrame.Angles(0,0,-math.pi/2)
 local ang=math.atan2(.75,.95) local n=Vector3.new(0,math.cos(ang),-math.sin(ang)) local up=Vector3.new(0,math.sin(ang),math.cos(ang))
 local mid=(f*at(.95,-1.025,3.675)).Position+n*.062
 local chart=box('Chart',Vector3.new(.72,.92,.01),CFrame.fromMatrix(mid,up:Cross(-n),up,-n),m,Color3.fromRGB(214,205,178)) chart:SetAttribute('Ref','UnitChart')
 assert(chart.CFrame.LookVector:Dot(n)>.99,'chart frame')
 local g=Instance.new('SurfaceGui') g.Name='Chart' g.Face=Enum.NormalId.Front g.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud g.PixelsPerStud=300 g.LightInfluence=1 g.Parent=chart
 local tr=Instance.new('Frame') tr.Name='Trace' tr.BackgroundTransparency=1 tr.Size=UDim2.fromScale(1,.46) tr.Parent=g
 for i=1,60 do local d=Instance.new('Frame') d.Name=tostring(i) d.BorderSizePixel=0 d.BackgroundColor3=Color3.fromRGB(40,34,90) d.AnchorPoint=Vector2.new(.5,.5) d.Size=UDim2.fromOffset(6,6) local q=i/60 d.Position=UDim2.fromScale(.06+.88*q,.5+.4*(math.sin(q*31)*.7+math.sin(q*73)*.3)) d.Parent=tr end
 local s=Instance.new('TextLabel') s.Name='Strip' s.BackgroundColor3=Color3.fromRGB(236,230,208) s.BorderSizePixel=0 s.Position=UDim2.fromScale(0,.46) s.Size=UDim2.fromScale(1,.36) s.TextScaled=true s.TextWrapped=true s.FontFace=ARIMO s.TextColor3=Color3.fromRGB(20,20,18) s.Text='Same water as 4 March 1974. The filters need washing' s.Parent=g
 solid(Vector3.new(3.1,4.75,1.7),f*at(0,-.9,2.375),m)
 local t=byRef.Analyser t.Size=Vector3.new(2.8,1.8,.8) t.CFrame=CFrame.new(90,-276.2,-32.4) outline('Analyser',m)
end
-- the bottle in the hand
do local b=Instance.new('Model') b.Name='F3SampleBottle'
 for _,n in {'Raw','Clear'} do local m=model(n,b) local p=piece('SampleBottle'..n,CFrame.new(),m) m.PrimaryPart=p
  if paint then piece('SampleBottle'..n..'_Glass',CFrame.new(),m) piece('SampleBottle'..n..'_Water',CFrame.new(),m) if n=='Raw' then piece('SampleBottleRaw_Black',CFrame.new(),m).Name='Black' end else p.Transparency=.45 end
  if not paint and n=='Raw' then local k=box('Black',Vector3.new(.11,.3,.3),CFrame.new(0,.09,0)*CFrame.Angles(0,0,math.pi/2),m,Color3.fromRGB(8,8,8)) k.Shape=Enum.PartType.Cylinder end end
 b.Parent=Assets end
world.Parent=L
hold:SetAttribute('State','in')
local seen={} for _,d in L:GetDescendants() do local r=d:GetAttribute('Ref') if r then seen[r]=(seen[r] or 0)+1 end end
for r,n in seen do assert(n<=(refsBefore[r] or 1),'two parts with Ref '..r) end for r in refsBefore do if not seen[r] then say('Ref gone:',r) end end
for _,d in I:GetDescendants() do if d:IsA('ObjectValue') then assert(d.Value and d.Value:IsDescendantOf(L),d:GetFullName()..' outline is off the floor') end end
say('in:',tostring(#world:GetDescendants()),'new objects,',tostring(#originals:GetChildren()),'originals kept')
return table.concat(out,'\n')
