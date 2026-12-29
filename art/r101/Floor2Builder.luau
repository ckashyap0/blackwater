--!nonstrict
-- FLOOR 2, THE CLEARWELL (R101, Ryan 2026-12-29): builds the whole authored model from the Blender kit art/r101.
-- Coordinates are IN-GAME ones (lift dock at 0,20,-8; -Z = away from the lift); OFF moves it to its authoring place.
-- Build(kit) makes Workspace.BlackwaterAuthoring.Level2_New. Studio tool only (ServerStorage.ArtTools).
local M={}
local OFF=Vector3.new(0,-450,0)
M.OFF=OFF
local K={['Column__Conc']={0,18,-0,10,36,10},['Headstock__Green']={0,1.625,-0,2,3.25,2},['Headstock__Steel']={0,2.715,-0,1.728,5.07,1.749},['Headstock__Brass']={0,2.75,0.7,0.56,0.4,0.08},['Wheel__Red']={0.001,0,0,2.497,0.36,2.498},['Wheel__Steel']={0,0.26,-0,0.208,0.16,0.24},['BigWheel__Red']={0.001,0,0,3.657,0.48,3.658},['BigWheel__Steel']={1.7,0.375,-0,0.217,0.75,0.217},['LampSwitch__Grey']={0,0,0.29,1.1,1.6,0.58},['LampSwitch__Steel']={0,4.15,0.315,0.887,10.5,0.63},['LampSwitch__Dark']={0,0,0.59,0.24,0.64,0.06},['Lever__Steel']={0,0.275,-0,0.14,0.55,0.1},['Lever__Red']={0,0.67,-0,0.273,0.34,0.28},['Bulkhead__Grey']={0,0,0.15,1.24,1.24,0.3},['Bulkhead__Glow']={0,0,0.53,0.92,0.92,0.58},['Bulkhead__Dark']={-0.001,-0.001,0.606,1.168,1.168,0.698},['Batten__Grey']={0,-0.275,-0,5.2,0.55,0.68},['Batten__Glow']={0,-0.4,-0,4.8,0.198,0.517},['Intercom__Grey']={0,0,0.21,1.6,2.3,0.42},['Intercom__Dark']={0,0.475,0.43,1.24,0.85,0.06},['Intercom__Steel']={0.012,3.458,0.305,1.145,8.685,0.39},['Intercom__Red']={0.3,-0.6,0.5,0.394,0.4,0.16},['Intercom__Lamp']={-0.35,-0.6,0.51,0.234,0.24,0.18},['Rail__Yellow']={0,1.749,-0,8.197,3.499,0.198},['Rail__Steel']={0,0.04,-0,8.52,0.08,0.52},['Stair__Steel']={0,8.85,11.9,6.2,17.7,24.2},['Stair__Yellow']={0,10.84,12,6.193,20.88,24.18},['Stair__Tread']={0,8.79,12.01,5.8,16.05,22.82},['Cylinder__Tank']={0,2.35,-0,3.02,3.02,7.8},['Cylinder__Yellow']={0,2.35,-0,3.02,3.02,0.44},['Cylinder__Steel']={0,0.775,-0,3.4,1.55,5.4},['Cylinder__Brass']={0,2.95,3.89,0.44,0.44,0.78},['Cylinder__Copper']={0,4.747,4.415,0.14,3.707,0.71},['ValveKey__Red']={0.001,0,-0,0.957,0.958,0.12},['ValveKey__Brass']={0,0,0.02,0.228,0.24,0.28},['Chlorinator__Cream']={0,3.5,0.75,4.4,7,1.5},['Chlorinator__Grey']={0,4.9,1.55,3.9,3.6,0.1},['Chlorinator__Glass']={0,4.75,1.85,2.79,2.3,0.4},['Chlorinator__Brass']={0,4.75,1.85,2.926,2.8,0.54},['Chlorinator__Dark']={0,1.8,1.55,1.5,1.8,0.14},['Chlorinator__Copper']={0,10.25,0.7,3.44,6.5,0.24},['BigLever__Steel']={0,0.73,-0,0.4,1.94,0.48},['BigLever__Red']={0,1.97,-0,0.4,0.74,0.4},['Shower__Yellow']={0,5.429,1.598,1.6,10.859,2.804},['Shower__Steel']={0,3.55,1.25,1,7.1,2.7},['Shower__Conc']={0,0.175,2.3,4.8,0.35,4.6},['Pump__Conc']={0,0.55,-1.1,5.2,1.1,9},['Pump__Dark']={0,1.25,-1.1,4,0.3,8.2},['Pump__Blue']={0,3.475,1,5.52,4.25,3},['Pump__Steel']={0,3,0.05,5.68,2.283,7.1},['Pump__Yellow']={0,3.714,-1.35,1.238,0.812,1.9},['Pump__Grey']={0.166,3.265,-4.075,3.669,3.83,3.75},['Pump__Brass']={0,6,1,0.663,1,0.68},['Starter__Grey']={0,3.1,0.05,2.2,6.2,1.3},['Starter__Dark']={0,4.75,0.715,1.2,1.1,0.07},['Starter__Steel']={0.295,9.15,0.331,1.21,13.1,0.978},['Button__Lamp']={0,0,0.1,0.48,0.48,0.2},['Inlet__Rust']={0,0,0.45,12.2,12.2,2.9},['Inlet__Steel']={0,0,2.025,11.409,11.462,0.25},['Door__Dark']={0,4.75,-0,7,9.5,1.3},['Gauge__Cream']={0,6.8,0.06,1.4,13.6,0.12},['Gauge__Dark']={-0.31,6.78,0.13,0.62,13.06,0.06},['Lifebuoy__Cream']={0,0,0.3,2.421,2.421,0.524},['Lifebuoy__Red']={0,0,0.3,2.434,2.434,0.536},['Lifebuoy__Rope']={-0,-0,0.3,2.756,2.756,0.087},['Lifebuoy__Steel']={0,0.975,0.175,0.24,0.45,0.35},['Bench__Wood']={0,1.85,-0,6,0.2,1.58},['Bench__Dark']={0,0.897,-0.001,4.98,1.81,1.577},['Extinguisher__Red']={0,1.025,0.5,0.792,2.05,0.8},['Extinguisher__Dark']={0.219,1.447,0.6,0.599,1.706,0.6},['Extinguisher__Steel']={0,1.275,0.07,0.6,0.15,0.14},['WallPipe__Blue']={0,0,1.1,16.32,1.637,1.637},['WallPipe__Steel']={0,-0.2,0.92,16.48,2.2,1.84},['PipeRise__Blue']={0,4.75,-0,2.64,9.5,2.64},['PipeRise__Steel']={0,4.75,-0,2.283,9.58,2.302}}
local C={Conc={'8d8f8a','Concrete','BW2_TankWall'},Green={'3f5a4c','Metal','BW5_P_PaintGreen'},Steel={'7d8180','Metal','BW5_P_Galv'},Brass={'8f7440','Metal','BW5_P_Brass'},Red={'8a2f28','Metal','BW5_P_PaintRed'},Grey={'6d7270','Metal','BW5_P_PaintGrey'},Dark={'2b2d2e','Metal','BW5_P_DarkSteel'},Yellow={'a98a2e','Metal','BW5_P_PaintYellow'},Glow={'fff1d6','Neon',''},Lamp={'5a2320','SmoothPlastic',''},Tread={'5e6261','Metal','BW5_S06_GrimyGrate'},Tank={'b08d2c','Metal','BW5_P_PaintYellow'},Copper={'8a5a3c','Metal','BW5_P_CopperOx'},Cream={'bdb69f','Metal','BW5_P_PaintCream'},Glass={'b9d0cb','SmoothPlastic',''},Blue={'2f506b','Metal','BW5_P_PaintBlue'},Rust={'6d4532','CorrodedMetal','BW5_P_HeavyRust'},Rope={'9c8c68','Fabric',''},Wood={'6a4f35','Wood','BW5_P_WoodWorn'}}
local S={ -- plain surfaces
 TankWall={'8b9089','Concrete','BW2_TankWall'},TankFloor={'7c817b','Concrete','BW2_TankFloor'},Soffit={'7d807b','Concrete','BW2_TankSoffit'},
 Cream={'b9b39d','Concrete','BW2_CreamBlock'},Enamel={'4d6656','Concrete','BW2_GreenEnamel'},Tile={'8c978d','Concrete','BW2_FloorTile'},RoomSoffit={'a9a89c','Concrete','BW2_Soffit'},
 ChlorTile={'c3c4b6','Concrete','BW2_ChlorTile'},ChlorDado={'8f9a86','Concrete','BW2_ChlorDado'},Quarry={'7a5a4c','Concrete','BW2_QuarryFloor'},
 Deck={'6b706e','Metal','BW3_GratingDeck'},Dark={'2b2d2e','Metal','BW5_P_DarkSteel'},Void={'050707','SmoothPlastic',''},Water={'0d1b1d','SmoothPlastic',''},
 Blue={'2f506b','Metal','BW5_P_PaintBlue'},Copper={'8a5a3c','Metal','BW5_P_CopperOx'},Plate={'d8d3c2','SmoothPlastic',''},Yellow={'a98a2e','Metal','BW5_P_PaintYellow'},
}
local root,kit,cache
local function folder(n,p) local f=Instance.new('Folder') f.Name=n f.Parent=p or root return f end
local function look(p,s) p.Color=Color3.fromHex(s[1]) p.Material=Enum.Material[s[2]] if s[3]~='' then p.MaterialVariant=s[3] end end
local function base(p) p.Anchored=true p.CastShadow=true p.TopSurface=Enum.SurfaceType.Smooth p.BottomSurface=Enum.SurfaceType.Smooth return p end
-- a box from corner to corner
local function box(f,n,x0,x1,y0,y1,z0,z1,s,o)
 local p=base(Instance.new('Part')) p.Name=n p.Size=Vector3.new(math.abs(x1-x0),math.abs(y1-y0),math.abs(z1-z0)) p.CFrame=CFrame.new((x0+x1)/2,(y0+y1)/2,(z0+z1)/2)+OFF look(p,S[s])
 for k,v in o or {} do if k=='Ref' then p:SetAttribute('Ref',v) else p[k]=v end end p.Parent=f return p
end
local function ghost(f,n,x0,x1,y0,y1,z0,z1,solid,ref)
 local p=box(f,n,x0,x1,y0,y1,z0,z1,'Void',{Transparency=1,CanCollide=solid==true,CanQuery=solid==true,CanTouch=false,CastShadow=false}) if ref then p:SetAttribute('Ref',ref) end return p
end
local function mark(f,n,x,y,z,face) local p=ghost(f,n,x-.5,x+.5,y-.5,y+.5,z-.5,z+.5,false,n) p.CFrame=CFrame.new(x,y,z)*CFrame.Angles(0,math.rad(face or 0),0)+OFF return p end
local function meshes(n)
 if cache[n] then return cache[n] end
 local t={} for _,d in kit:GetDescendants() do if d:IsA('MeshPart') then local a,b=d.Name:match('^(.-)__(%w+)') if a==n then t[b]=d end end end
 assert(next(t),'kit item missing: '..n) cache[n]=t return t
end
-- a kit item: cf = where its own origin goes (front = +Z). o: sx,sy scale; ref={Bucket='Ref'}; solid=box collider
local function put(f,n,cf,o)
 o=o or {} cf=cf+OFF local m=Instance.new('Model') m.Name=o.name or n local sx,sy=o.sx or 1,o.sy or 1
 for b,src in meshes(n) do
  local k=K[n..'__'..b] local p=src:Clone() p.Name=b base(p) p.Size=Vector3.new(k[4]*sx,k[5]*sy,k[6]) p.CFrame=cf*CFrame.new(k[1]*sx,k[2]*sy,k[3])*CFrame.Angles(0,math.pi,0)
  look(p,C[b]) p.CanCollide=false p.CanTouch=false p.CanQuery=false p.CollisionFidelity=Enum.CollisionFidelity.Box p.CastShadow=not (b=='Glow' or b=='Glass') p.DoubleSided=(n=='Pump' and b=='Yellow') or b=='Rope' or n=='Shower' or n=='Inlet'
  if b=='Glass' then p.Transparency=.45 end
  local r=o.ref and o.ref[b] if r then p:SetAttribute('Ref',r) p.CanQuery=true end
  p.Parent=m
 end
 m.WorldPivot=cf m.Parent=f
 if o.solid then local s=o.solid local p=ghost(m,'Solid',0,s[1],0,s[2],0,s[3],true) p.CFrame=cf*CFrame.new(s[4] or 0,s[5] or s[2]/2,s[6] or 0) end
 if o.mref then m:SetAttribute('Ref',o.mref) end
 return m
end
local R=function(d) return CFrame.Angles(0,math.rad(d),0) end
local function sign(f,n,cf,w,h,lines,o)
 o=o or {} local p=base(Instance.new('Part')) p.Name=n p.Size=Vector3.new(w,h,.12) p.CFrame=cf+OFF look(p,S[o.s or 'Plate']) p.CanCollide=false p.CanQuery=false p.CastShadow=false p.Parent=f
 local g=Instance.new('SurfaceGui') g.Name='Face' g.Face=Enum.NormalId.Back g.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud g.PixelsPerStud=60 g.LightInfluence=1 g.Parent=p
 for i,l in lines do local t=Instance.new('TextLabel') t.Name=l.name or ('Line'..i) t.BackgroundTransparency=1 t.Position=UDim2.fromScale(.06,l.y) t.Size=UDim2.fromScale(.88,l.h) t.Text=l.text t.TextScaled=true t.FontFace=Font.new('rbxasset://fonts/families/Arimo.json',Enum.FontWeight.Bold) t.TextColor3=l.c or Color3.fromRGB(30,32,32) t.Parent=g end
 return p
end
local lamps
local function lamp(n,cf,group,range,bright,shadow)
 local m=put(lamps,n,cf,{name='Lamp_'..group}) m:SetAttribute('Group',group)
 local g=m.Glow local l=Instance.new('PointLight') l.Name='F2Light' l.Range=range l.Brightness=bright l.Color=Color3.fromRGB(255,232,196) l.Shadows=shadow==true l.Parent=g return m
end
-- a wall with a hole in it. axis 'x' = the wall runs along x at z0..z1; 'z' = along z at x0..x1. bands: {{y0,y1,style}}
local function wall(f,axis,a0,a1,t0,t1,bands,hole)
 for _,b in bands do
  local function piece(p0,p1,y0,y1) if p1-p0>.01 and y1-y0>.01 then if axis=='x' then box(f,'Wall',p0,p1,y0,y1,t0,t1,b[3]) else box(f,'Wall',t0,t1,y0,y1,p0,p1,b[3]) end end end
  if hole and b[1]<hole[4] and b[2]>hole[3] then
   piece(a0,hole[1],b[1],b[2]) piece(hole[2],a1,b[1],b[2]) piece(hole[1],hole[2],b[1],math.max(b[1],hole[3])) piece(hole[1],hole[2],math.min(b[2],hole[4]),b[2])
  else piece(a0,a1,b[1],b[2]) end
 end
end
M.PANX={-48,-32,-16,0,16,32,48} M.PANZ={-82,-98,-114,-130}
function M.Build(kitModel)
 local A=workspace.BlackwaterAuthoring local old=A:FindFirstChild('Level2_New') if old then old:Destroy() end
 kit=kitModel cache={} root=Instance.new('Model') root.Name='Level2_New'
 root:SetAttribute('EncounterId','Level2') root:SetAttribute('L2Built',true) root:SetAttribute('AuthoringOffset',OFF) root:SetAttribute('BuiltBy','R101 Ryan')
 lamps=folder('Lamps')
 local an=folder('Anchors')
 mark(an,'ElevatorDock',0,20,-8) mark(an,'PlayerRecovery',0,23,-16) mark(an,'ObjectiveRecovery',0,21,-21) ghost(an,'FloorBounds',-100,110,-38,42,-155,-7,false,'FloorBounds')
 mark(an,'GalleryCheckpoint',-34,21,-57)
 ------------------------------------------------ the landing and the corridor: clean, painted, too tidy
 local f=folder('01_Landing')
 box(f,'Floor',-15,15,19,20,-33,-7.95,'Tile') box(f,'Ceiling',-15,15,36,37,-33,-6.5,'RoomSoffit')
 local two={{20,25,'Enamel'},{25,36,'Cream'}}
 wall(f,'z',-32,-9.65,-15,-14,two) wall(f,'z',-32,-9.65,14,15,two) wall(f,'x',-15,15,-33,-32,two,{-7,7,20,31})
 box(f,'CorridorFloor',-8,8,19,20,-52,-33,'Tile') box(f,'CorridorCeiling',-8,8,31,32,-51,-33,'RoomSoffit')
 local cor={{20,25,'Enamel'},{25,31,'Cream'}} wall(f,'z',-51,-33,-8,-7,cor) wall(f,'z',-51,-33,7,8,cor)
 for _,x in {-14,14} do box(f,'Skirting',x-math.sign(x)*.18,x,20,20.6,-32,-9.65,'Dark') end
 for _,x in {-7,7} do box(f,'Skirting',x-math.sign(x)*.18,x,20,20.6,-51,-33,'Dark') end
 put(f,'Intercom',CFrame.new(10.5,25,-32),{ref={Red='Intercom'},mref='IntercomBox'})
 put(f,'Bench',CFrame.new(-12.9,20,-20)*R(90),{solid={6,2,1.5}}) put(f,'Extinguisher',CFrame.new(-10.6,20,-32))
 put(f,'WallPipe',CFrame.new(14,30.4,-20.6)*R(-90))
 sign(f,'SignClearwell',CFrame.new(0,33.2,-31.93),11,2.6,{{text='CLEARWELL',y=.1,h=.5},{text='FINISHED WATER. KEEP IT CLEAN.',y=.64,h=.22}})
 lamp('Batten',CFrame.new(-7,36,-20.5),'Landing',26,1.1) lamp('Batten',CFrame.new(7,36,-20.5),'Landing',26,1.1,true)
 lamp('Batten',CFrame.new(0,31,-38),'CorrA',20,1) lamp('Batten',CFrame.new(0,31,-47),'CorrB',20,1,true)
 task.wait()
 ------------------------------------------------ the tank
 f=folder('02_Tank')
 local tw={{-34.5,2.3,'TankWall'},{2.3,38,'TankWall'}}
 wall(f,'x',-57,57,-52,-51,tw,{-7,7,20,31}) wall(f,'x',-57,57,-149,-148,tw)
 wall(f,'z',-148,-52,-57,-56,tw,{-109.5,-102.5,2.3,11.8}) wall(f,'z',-148,-52,56,57,tw,{-109.5,-102.5,2.3,11.8})
 for x=-42,42,28 do box(f,'Ceiling',x-14.25+(x==-42 and -.75 or .25),x+14+(x==42 and 1 or .25)-.0,38,39,-149,-51,'Soffit') end
 box(f,'VoidBottom',-57,57,-35.5,-34.5,-149,-51,'Void',{CastShadow=false})
 -- the floor: dry strips between shallow pans. A pan is a window into the mirrored tank under it
 local rows={-74,-90,-106,-122} box(f,'Slab',-56,56,1.3,2.3,-71,-52,'TankFloor') box(f,'Slab',-56,56,1.3,2.3,-148,-135,'TankFloor')
 for _,z in rows do box(f,'Slab',-56,56,1.3,2.3,z-3,z+3,'TankFloor') end
 local pans=folder('Pans')
 for _,z in M.PANZ do
  for _,x in {-40,-24,-8,8,24,40} do box(f,'Slab',x-3,x+3,1.3,2.3,z-5,z+5,'TankFloor') end
  for _,s in {-1,1} do box(f,'Slab',s*53,s*56,1.3,2.3,z-5,z+5,'TankFloor') end
  for _,x in M.PANX do
   if x==-48 and z==-82 then box(f,'Slab',-53,-43,1.3,2.3,-87,-77,'TankFloor') else
    box(pans,'PanWater',x-5,x+5,1.92,2,z-5,z+5,'Water',{Transparency=.42,CanCollide=false,CanQuery=false,CanTouch=false,CastShadow=false,Reflectance=.04})
    ghost(pans,'PanBed',x-5,x+5,.9,1.5,z-5,z+5,true)
   end
  end
 end
 task.wait()
 local cols=folder('Columns')
 for _,z in {-74,-90,-106,-122,-138} do for _,x in {-40,-24,-8,8,24,40} do
  put(cols,'Column',CFrame.new(x,2.3,z),{sy=.9917,solid={3,35,3}})
  local mir=put(cols,'Column',CFrame.new(x,1.7,z)*CFrame.Angles(math.pi,0,0),{name='MirrorColumn'}) for _,d in mir:GetChildren() do d.CastShadow=false d.Color=Color3.fromHex('4e5553') end
 end task.wait() end
 put(f,'Inlet',CFrame.new(0,13,-148),{ref={Rust='InletMouth'}}) box(f,'InletBack',-4.6,4.6,8.4,17.6,-148,-147.9,'Void',{CanCollide=false,CastShadow=false})
 put(f,'Gauge',CFrame.new(8,2.3,-72.5)) put(f,'Gauge',CFrame.new(-8,2.3,-104.5))
 for _,z in {-70,-86,-118.5,-134.5} do put(f,'WallPipe',CFrame.new(56,14,z)*R(-90)) if z<-100 then put(f,'WallPipe',CFrame.new(-56,14,z)*R(90)) end end
 ------------------------------------------------ the gallery and its one stair
 f=folder('03_Gallery')
 box(f,'Deck',-56,56,19.2,20,-62,-52,'Deck')
 for x=-48,48,16 do box(f,'Beam',x-.4,x+.4,18.2,19.2,-62,-52,'Dark') end box(f,'EdgeBeam',-56,56,18.4,19.2,-62.4,-62,'Dark')
 for _,x in {-40,-16,16,40} do box(f,'Post',x-.45,x+.45,2.3,18.4,-62.1,-61.2,'Dark') end
 for i=0,12 do put(f,'Rail',CFrame.new(-47+103/13*(i+.5),20,-61.8),{sx=103/13/8*.999}) end put(f,'Rail',CFrame.new(-54.5,20,-61.8),{sx=.37})
 ghost(f,'RailBlock',-46.9,56,20,37.9,-62.1,-61.7,true) ghost(f,'RailBlock',-56,-53.1,20,37.9,-62.1,-61.7,true)
 put(f,'Stair',CFrame.new(-50,2.3,-86))
 local a,b=Vector3.new(-50,2.3,-86),Vector3.new(-50,20,-62) local cf,len=CFrame.lookAt((a+b)/2,b),(b-a).Magnitude
 for _,e in {{0,-.2,6,.4},{-3.15,3.5,.3,8},{3.15,3.5,.3,8}} do local p=ghost(f,'StairSolid',0,e[3],0,e[4],0,len,true) p.CFrame=cf*CFrame.new(e[1],e[2],0)+OFF end
 local gate=Instance.new('Model') gate.Name='StairGate' gate:SetAttribute('Ref','StairGate') gate.Parent=f
 for _,y in {21.4,23} do box(gate,'Bar',-53,-47,y-.12,y+.12,-61.95,-61.7,'Yellow',{CanCollide=false}) end sign(gate,'GateSign',CFrame.new(-50,22.2,-61.6),2.6,1,{{text='TANK FULL',y=.2,h=.6}}) ghost(gate,'Block',-53,-47,20,37,-62.1,-61.6,true,'StairGateBlock')
 for i,k in {'A','B'} do local x=k=='A' and -40 or 48
  put(f,'Headstock',CFrame.new(x,20,-60.2),{solid={1.6,3.2,1.6}}) put(f,'Wheel',CFrame.new(x,25,-60.2),{ref={Red='Drain'..k}})
  sign(f,'SignDrain',CFrame.new(x,28.2,-51.93),4,1.5,{{text='DRAIN '..k,y=.2,h=.6}}).CFrame=CFrame.new(x,28.2,-52.07)*R(180)+OFF
  local w=k=='A' and -17 or 17 put(f,'Headstock',CFrame.new(w,20,-60),{name='BigHeadstock',solid={2,3.2,2}}) put(f,'BigWheel',CFrame.new(w,25.1,-60),{ref={Red='Outlet'..k}})
  sign(f,'SignOutlet',CFrame.new(w,28.2,-52.07)*R(180),4,1.5,{{text='OUTLET '..k,y=.2,h=.6}})
 end
 put(f,'Lifebuoy',CFrame.new(28,25,-52)*R(180)) put(f,'Lifebuoy',CFrame.new(-28,25,-52)*R(180))
 for _,x in {-48,-24,24,48} do lamp('Bulkhead',CFrame.new(x,32,-52)*R(180),'Gallery',34,1.5,math.abs(x)==24) end
 lamp('Bulkhead',CFrame.new(-56,9.5,-90)*R(90),'Stair',24,1.1)
 task.wait()
 ------------------------------------------------ pillar lamps: four switches, each wakes a quarter of the tank
 f=folder('04_PillarLamps')
 for i,e in {{-24,-90},{24,-90},{-24,-122},{24,-122}} do
  put(f,'LampSwitch',CFrame.new(e[1],6,e[2]+1.42),{ref={Grey='Pillar'..i},mref='PillarBox'..i})
  put(f,'Lever',CFrame.new(e[1],6,e[2]+2.02)*CFrame.Angles(math.rad(150),0,0),{mref='PillarLever'..i})
  lamp('Bulkhead',CFrame.new(e[1]-1.45,13,e[2])*R(-90),'Hall'..i,36,1.7,true) lamp('Bulkhead',CFrame.new(e[1]+1.45,13,e[2])*R(90),'Hall'..i,36,1.7)
  local far=e[1]<0 and -40 or 40 lamp('Bulkhead',CFrame.new(far,13,e[2]+1.45),'Hall'..i,30,1.3)
 end
 ------------------------------------------------ the chlorine room (west)
 f=folder('05_Chlorine')
 box(f,'Floor',-86,-57,1.3,2.3,-119,-93,'ChlorDado') box(f,'Ceiling',-86,-57,16,17,-119,-93,'RoomSoffit') box(f,'Sill',-57,-56,1.3,2.3,-109.5,-102.5,'ChlorDado')
 local ch={{2.3,8,'ChlorTile'},{8,16,'Cream'}} wall(f,'x',-86,-57,-94,-93,ch) wall(f,'x',-86,-57,-119,-118,ch) wall(f,'z',-118,-94,-86,-85,ch)
 for _,e in {{-57,-94,-109.5+7},{-57,-109.5,-118}} do for _,b in ch do box(f,'Lining',-57.2,-57,b[1],b[2],e[3],e[2],b[3]) end end box(f,'Lining',-57.2,-57,11.8,16,-109.5,-102.5,'Cream')
 put(f,'Door',CFrame.new(-56.5,2.3,-106)*R(90))
 for i,x in {-64,-71.5,-79} do
  put(f,'Cylinder',CFrame.new(x,2.3,-113),{solid={3.4,4,7.8}}) put(f,'ValveKey',CFrame.new(x,5.25,-108.55),{ref={Red='Cylinder'..i}})
  sign(f,'CylNo',CFrame.new(x,4,-109.35),.9,.9,{{text=tostring(i),y=.1,h=.8}})
  mark(f,'Leak'..i,x,5.8,-108.8)
 end
 local h=box(f,'Header',-82,-64,8.8,9,-108.4,-108.2,'Copper',{CanCollide=false}) h.Shape=Enum.PartType.Cylinder h.Size=Vector3.new(18,.22,.22)
 local d=box(f,'HeaderDrop',-82.1,-81.9,8.9,16,-108.4,-108.2,'Copper',{CanCollide=false}) d.Shape=Enum.PartType.Cylinder d.Size=Vector3.new(7.1,.22,.22) d.CFrame=CFrame.new(-82,12.45,-108.3)*CFrame.Angles(0,0,math.pi/2)+OFF
 put(f,'Chlorinator',CFrame.new(-85,2.3,-100)*R(90),{solid={4.4,7,1.6,0,3.5,.8},ref={Dark='ChlorLever'}})
 put(f,'BigLever',CFrame.new(-83.3,3.6,-100)*R(90)*CFrame.Angles(math.rad(20),0,0),{mref='ChlorLeverArm'})
 put(f,'Shower',CFrame.new(-61.5,2.3,-94)*R(180),{mref='Shower'}) mark(f,'ShowerSpot',-61.5,2.4,-96.2,180)
 sign(f,'SignLever',CFrame.new(-84.93,11.4,-100)*R(90),4,1.7,{{text='DO NOT ISOLATE',y=.1,h=.46,c=Color3.fromRGB(140,34,28)},{text='WHILE THE TOWN IS SUPPLIED',y=.62,h=.24}})
 sign(f,'SignChlorine',CFrame.new(-55.93,13.2,-106)*R(90),6,1.6,{{text='CHLORINE',y=.18,h=.64}})
 lamp('Batten',CFrame.new(-65,16,-103),'Chlor',22,1.2,true) lamp('Batten',CFrame.new(-77,16,-103),'Chlor',22,1.2)
 task.wait()
 ------------------------------------------------ the pump hall (east)
 f=folder('06_Pumps')
 box(f,'Floor',57,98,1.3,2.3,-127,-85,'Quarry') box(f,'Ceiling',57,98,18,19,-127,-85,'RoomSoffit') box(f,'Sill',56,57,1.3,2.3,-109.5,-102.5,'Quarry')
 local ph={{2.3,8,'Enamel'},{8,18,'Cream'}} wall(f,'x',57,98,-86,-85,ph) wall(f,'x',57,98,-127,-126,ph) wall(f,'z',-126,-86,97,98,ph)
 for _,e in {{-86,-102.5},{-109.5,-126}} do for _,b in ph do box(f,'Lining',57,57.2,b[1],b[2],e[2],e[1],b[3]) end end box(f,'Lining',57,57.2,11.8,18,-109.5,-102.5,'Cream')
 put(f,'Door',CFrame.new(56.5,2.3,-106)*R(90))
 for i,x in {66,77.5,89} do
  put(f,'Pump',CFrame.new(x,2.3,-117.5),{mref='PumpBody'..i,solid={5.2,5.4,9,0,2.7,-1.1}})
  for _,s in {-1,1} do put(f,'PipeRise',CFrame.new(x+s*3.9,2.3,-116.5),{solid={2,9.5,2}}) end
  put(f,'Starter',CFrame.new(x,2.3,-109.6),{solid={2.2,6.2,1.2}}) put(f,'Button',CFrame.new(x,5.5,-108.82),{ref={Lamp='Pump'..i}})
  sign(f,'PumpNo',CFrame.new(x,7.05,-108.82),1.05,.95,{{text=tostring(i),y=.08,h=.84}})
 end
 local hp=box(f,'MainPipe',57.2,97,11.8,13.8,-117.5,-115.5,'Blue',{CanCollide=false}) hp.Shape=Enum.PartType.Cylinder
 for _,z in {-96,-118} do box(f,'CraneBeam',57.2,97,16.8,18,z-.4,z+.4,'Dark',{CanCollide=false}) end
 local card=sign(f,'PumpCard',CFrame.new(57.28,7,-97)*R(90),3.4,3.6,{{text='START ORDER',y=.1,h=.2},{name='Order',text='1  2  3',y=.4,h=.42}}) card:SetAttribute('Ref','PumpCard') card.CanQuery=true
 sign(f,'SignPumps',CFrame.new(55.93,13.2,-106)*R(-90),6,1.6,{{text='PUMPS',y=.18,h=.64}})
 put(f,'Extinguisher',CFrame.new(97,2.3,-92)*R(-90)) put(f,'Bench',CFrame.new(76,2.3,-87.1)*R(180),{solid={6,2,1.5}})
 for i,x in {64,77.5,91} do lamp('Batten',CFrame.new(x,18,-104),'Pump',28,1.2,i==2) end
 ------------------------------------------------ the water itself (level: Floors.RisingWater; drawn by ClearwellController)
 local cw=folder('Clearwell') cw:SetAttribute('Ref','Clearwell') cw:SetAttribute('Stages','14;0;14') cw:SetAttribute('Drain',4) cw:SetAttribute('Slow',.72)
 local sf=box(cw,'Surface',-56,56,1.8,2,-148,-52,'Water',{Transparency=1,CanCollide=false,CanQuery=false,CanTouch=false,CastShadow=false}) sf:SetAttribute('Ref','ClearwellSurface')
 ghost(cw,'Volume',-56,56,0,19.4,-148,-52.1,false)
 ------------------------------------------------ hidden coin spots
 local cs=folder('CoinSpots')
 for i,e in {{-12.6,22,-23.4},{12.4,20,-11},{-12.4,20,-29.8},{-54.4,20,-54},{54.4,20,-53.6},{33,20,-53.4},{-54,2.3,-54},{-20,2.3,-54},{4,2.3,-53.6},{30,2.3,-54},{54,2.3,-60},{-54,2.3,-146},{-20,2.3,-146.4},{12,2.3,-146.4},{38,2.3,-146},{54.4,2.3,-140},{44,2.3,-138},{-43.4,2.3,-122},{27.6,2.3,-106},{-83.4,2.3,-116.6},{-83.6,2.3,-95.6},{-67.8,2.3,-116.4},{95.4,2.3,-88},{95.4,2.3,-124.6},{59,2.3,-88},{71.7,2.3,-124.6},{76,4.3,-87.1}} do ghost(cs,'Spot'..i,e[1]-.2,e[1]+.2,e[2],e[2]+.4,e[3]-.2,e[3]+.2,false) end
 ------------------------------------------------ the lift's own surround: the very pieces Floor 3 has round its doors, so the car meets the floor flush
 local L3=A.Level3 local d3=OFF-(L3:GetAttribute('AuthoringOffset')) local seal=folder('00_LiftSurround') local got=0
 for _,p in L3:GetDescendants() do if p:IsA('BasePart') and (p.Name:find('^LiftSurround') or p.Name=='ShaftSealSide') then local c=p:Clone() for k in c:GetAttributes() do c:SetAttribute(k,nil) end c.CFrame+=d3 c.Parent=seal got+=1 end end
 local parts=0 for _,p in root:GetDescendants() do if p:IsA('BasePart') then parts+=1 end end
 root.Parent=A
 return got,parts
end
return M
