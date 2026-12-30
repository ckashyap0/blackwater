--!nonstrict
-- FLOOR 2, THE CLEARWELL (R101, Ryan 2026-12-29): builds the whole authored model from the Blender kit art/r101.
-- Coordinates are IN-GAME ones (lift dock at 0,20,-8; -Z = away from the lift); OFF moves it to its authoring place.
-- Build(kit) makes Workspace.BlackwaterAuthoring.Level2_New. Studio tool only (ServerStorage.ArtTools).
local M={}
local OFF=Vector3.new(0,-450,0)
M.OFF=OFF
local K={['FloodDoor__Dark']={0,5.5,-0,14.8,11,0.5},['FloodDoor__Grey']={0,5.5,-0,14.6,10.8,1.1},['FloodDoor__Steel']={0,5.5,-0,13.24,8.04,0.76},['FloodDoor__Rubber']={0,-0.03,-0,14.6,0.18,0.4},['FloodDoor__Yellow']={0,0.935,-0,14.7,0.63,0.58},['DoorGear__Grey']={0,0,0.35,2,2.4,0.7},['DoorGear__Steel']={-1.15,0,0.996,2.9,0.6,1.608},['DoorGear__Brass']={0,0.875,0.715,1,0.25,0.05},['Column__Conc']={0,18,-0,10,36,10},['Headstock__Green']={0,1.625,-0,2,3.25,2},['Headstock__Steel']={0,2.715,-0,1.728,5.07,1.749},['Headstock__Brass']={0,2.75,0.7,0.56,0.4,0.08},['Wheel__Red']={0.001,0,0,2.497,0.36,2.498},['Wheel__Steel']={0,0.26,-0,0.208,0.16,0.24},['BigWheel__Red']={0.001,0,0,3.657,0.48,3.658},['BigWheel__Steel']={1.7,0.375,-0,0.217,0.75,0.217},['LampSwitch__Grey']={0,0,0.29,1.1,1.6,0.58},['LampSwitch__Steel']={0,4.15,0.315,0.887,10.5,0.63},['LampSwitch__Dark']={0,0,0.59,0.24,0.64,0.06},['Lever__Steel']={0,0.275,-0,0.14,0.55,0.1},['Lever__Red']={0,0.67,-0,0.273,0.34,0.28},['Bulkhead__Grey']={0,0,0.15,1.24,1.24,0.3},['Bulkhead__Glow']={0,0,0.53,0.92,0.92,0.58},['Bulkhead__Dark']={-0.001,-0.001,0.606,1.168,1.168,0.698},['Batten__Grey']={0,-0.275,-0,5.2,0.55,0.68},['Batten__Glow']={0,-0.4,-0,4.8,0.198,0.517},['Intercom__Grey']={0,0,0.21,1.6,2.3,0.42},['Intercom__Dark']={0,0.475,0.43,1.24,0.85,0.06},['Intercom__Steel']={0.012,3.458,0.305,1.145,8.685,0.39},['Intercom__Red']={0.3,-0.6,0.5,0.394,0.4,0.16},['Intercom__Lamp']={-0.35,-0.6,0.51,0.234,0.24,0.18},['Rail__Yellow']={0,1.749,-0,8.197,3.499,0.198},['Rail__Steel']={0,0.04,-0,8.52,0.08,0.52},['Stair__Steel']={0,8.85,11.9,6.2,17.7,24.2},['Stair__Yellow']={0,10.84,12,6.193,20.88,24.18},['Stair__Tread']={0,8.79,12.01,5.8,16.05,22.82},['Cylinder__Tank']={0,2.35,-0,3.02,3.02,7.8},['Cylinder__Yellow']={0,2.35,-0,3.02,3.02,0.44},['Cylinder__Steel']={0,0.775,-0,3.4,1.55,5.4},['Cylinder__Brass']={0,2.95,3.89,0.44,0.44,0.78},['Cylinder__Copper']={0,4.747,4.415,0.14,3.707,0.71},['ValveKey__Red']={0.001,0,-0,0.957,0.958,0.12},['ValveKey__Brass']={0,0,0.02,0.228,0.24,0.28},['Chlorinator__Cream']={0,3.5,0.75,4.4,7,1.5},['Chlorinator__Grey']={0,4.9,1.55,3.9,3.6,0.1},['Chlorinator__Glass']={0,4.75,1.85,2.79,2.3,0.4},['Chlorinator__Brass']={0,4.75,1.85,2.926,2.8,0.54},['Chlorinator__Dark']={0,1.8,1.55,1.5,1.8,0.14},['Chlorinator__Copper']={0,10.25,0.7,3.44,6.5,0.24},['BigLever__Steel']={0,0.73,-0,0.4,1.94,0.48},['BigLever__Red']={0,1.97,-0,0.4,0.74,0.4},['Shower__Yellow']={0,5.429,1.598,1.6,10.859,2.804},['Shower__Steel']={0,3.55,1.25,1,7.1,2.7},['Shower__Conc']={0,0.175,2.3,4.8,0.35,4.6},['Pump__Conc']={0,0.55,-1.1,5.2,1.1,9},['Pump__Dark']={0,1.25,-1.1,4,0.3,8.2},['Pump__Blue']={0,3.475,1,5.52,4.25,3},['Pump__Steel']={0,3,0.05,5.68,2.283,7.1},['Pump__Yellow']={0,3.714,-1.35,1.238,0.812,1.9},['Pump__Grey']={0.166,3.265,-4.075,3.669,3.83,3.75},['Pump__Brass']={0,6,1,0.663,1,0.68},['Starter__Grey']={0,3.1,0.05,2.2,6.2,1.3},['Starter__Dark']={0,4.75,0.715,1.2,1.1,0.07},['Starter__Steel']={0.295,9.15,0.331,1.21,13.1,0.978},['Button__Lamp']={0,0,0.1,0.48,0.48,0.2},['Inlet__Rust']={0,0,0.45,12.2,12.2,2.9},['Inlet__Steel']={0,0,2.025,11.409,11.462,0.25},['Door__Dark']={0,4.75,-0,7,9.5,1.3},['Gauge__Cream']={0,6.8,0.06,1.4,13.6,0.12},['Gauge__Dark']={-0.31,6.78,0.13,0.62,13.06,0.06},['Lifebuoy__Cream']={0,0,0.3,2.421,2.421,0.524},['Lifebuoy__Red']={0,0,0.3,2.434,2.434,0.536},['Lifebuoy__Rope']={-0,-0,0.3,2.756,2.756,0.087},['Lifebuoy__Steel']={0,0.975,0.175,0.24,0.45,0.35},['Bench__Wood']={0,1.85,-0,6,0.2,1.58},['Bench__Dark']={0,0.897,-0.001,4.98,1.81,1.577},['Extinguisher__Red']={0,1.025,0.5,0.792,2.05,0.8},['Extinguisher__Dark']={0.219,1.447,0.6,0.599,1.706,0.6},['Extinguisher__Steel']={0,1.275,0.07,0.6,0.15,0.14},['WallPipe__Blue']={0,0,1.1,16.32,1.637,1.637},['WallPipe__Steel']={0,-0.2,0.92,16.48,2.2,1.84},['PipeRise__Blue']={0,4.75,-0,2.64,9.5,2.64},['PipeRise__Steel']={0,4.75,-0,2.283,9.58,2.302},
 -- (R104) kit 3
 ['Arcade__Conc']={0,17.85,1.7,24,35.7,3.4},['Arcade__Trim']={0,15.45,1.925,24,30.9,3.85},['Arcade__Tide']={0,7.821,3.43,24,12.202,0},['ColumnTide__Tide']={0,7.596,-0,3.07,12.552,3.07},['ColumnTide__Moss']={0,2.766,-0,3.12,2.872,3.12},['Grate__Steel']={0,-0.17,-0,8,0.34,10},['Grate__Dark']={0,-0.22,-0,8,0.46,10},['Hatch__Conc']={0,4.2,-0,6.2,9.6,6.2},['Hatch__Rust']={-0.45,-0.1,-0,4.3,17.8,5.2},['Hatch__Glow']={2.1,8.75,-0,0.7,0.06,4.9},['Roots__Root']={-0.158,-6.405,0.519,4.908,13.069,5.112},['Drips__Lime']={-0.658,-1.175,-0,6.043,2.39,4.8},['Boat__Boat']={-0.001,1.046,0,4.454,2.093,12.154},['Boat__BoatIn']={0,1.072,-0,4.136,1.964,12.028},['Boat__Wood']={0.342,1.6,1.04,3.217,0.44,10.121},['Boat__Rope']={1.75,0.971,6.607,3.608,1.941,2.098},['Rubble__Conc']={0.208,0.284,0.098,7.384,1.507,6.35},['Rubble__Rust']={0.384,1.257,0.239,2.861,2.147,2.689},['Silt__Silt']={0.805,0.21,0.002,9.204,0.42,5.439},['SamplePost__Dark']={0,1.8,-0,1.072,3.6,1.1},['SamplePost__Yellow']={0,3.5,-0,2.08,0.8,0.7},['SamplePost__Red']={0,2.3,0.32,1.12,1.12,0.12},['SamplePost__Steel']={0.062,2.3,0.495,0.725,0.6,0.71},['SamplePost__Rope']={0.3,0.853,1.302,0.048,2.926,2.035},['Bottles__Glass']={0,3.63,-0,1.54,0.74,0.34},['Bottles__Dark']={0,4.05,-0,1.371,0.14,0.18},['Tester__Grey']={0,1.6,-0,5.2,3.2,2.2},['Tester__Cream']={0,3.475,0.05,5,6.25,2.2},['Tester__Steel']={0,7.5,0.04,5.4,12.2,2.48},['Tester__Dark']={-0.26,4.84,-0.025,3.68,2.28,0.75},['Tester__Brass']={1.55,5.6,-0.28,1.1,1.1,0.14},['Crack__Void']={-0.307,4.056,1.276,1.794,4.911,0.568},['Clamp__Steel']={0,4,0.165,3.44,2.64,3.77},['Clamp__Rubber']={0,4,-0,3.26,2.5,3.26},['Clamp__Dark']={0,4,2.15,0.785,2.06,0.2},['Chain__Rust']={0.016,-4.54,0.002,0.748,9.098,0.313},
 -- (R105) kit 4
 ['Flywheel__Red']={0,0,-0,2.68,2.68,0.32},['Flywheel__Steel']={0,0,-0,0.68,0.68,0.48},['Flywheel__Dark']={-0,0,0.25,0.436,0.478,0.06},['FuseBox__Grey']={-0.405,0,0.996,2.51,2.1,1.993},['FuseBox__Brass']={0,0,0.19,0.96,1.14,0.22},['FuseBox__Steel']={-0.88,0.07,0.44,0.12,1.14,0.12},['Fuse__Cream']={0,0.45,0.26,0.68,0.26,0.26},['Fuse__Brass']={0,0.45,0.26,1.08,0.3,0.3},['HookStand__Yellow']={0,2.221,0.851,2.419,4.516,4.107},['HookStand__Dark']={0,0.04,-0.075,2.9,0.08,2.65},['HookStand__Steel']={0,3.279,1.406,2.2,2.355,3.609},['Winch__Rope']={0,0,-0,1.2,0.76,0.76},['Winch__Steel']={0.295,0.228,-0,2.05,1.445,1},['Winch__Red']={1.595,0.85,-0,0.55,0.28,0.28},['Winch__Dark']={1.22,0,-0,0.2,0.32,0.32},['Clog__Root']={0.035,0.005,-0.242,3.846,2.018,3.684},['Clog__Silt']={-0.022,-0.071,0.096,2.401,2.1,2.012},['Clog__Rope']={0.003,0.689,0.009,2.359,3.029,2.149}}
local C={Conc={'8d8f8a','Concrete','BW2_TankWall'},Green={'3f5a4c','Metal','BW5_P_PaintGreen'},Steel={'7d8180','Metal','BW5_P_Galv'},Brass={'8f7440','Metal','BW5_P_Brass'},Red={'8a2f28','Metal','BW5_P_PaintRed'},Grey={'6d7270','Metal','BW5_P_PaintGrey'},Dark={'2b2d2e','Metal','BW5_P_DarkSteel'},Yellow={'a98a2e','Metal','BW5_P_PaintYellow'},Glow={'fff1d6','Neon',''},Lamp={'5a2320','SmoothPlastic',''},Tread={'5e6261','Metal','BW5_S06_GrimyGrate'},Tank={'b08d2c','Metal','BW5_P_PaintYellow'},Copper={'8a5a3c','Metal','BW5_P_CopperOx'},Cream={'bdb69f','Metal','BW5_P_PaintCream'},Glass={'b9d0cb','SmoothPlastic',''},Blue={'2f506b','Metal','BW5_P_PaintBlue'},Rust={'6d4532','CorrodedMetal','BW5_P_HeavyRust'},Rope={'9c8c68','Fabric',''},Rubber={'17181a','Rubber','BW5_P_Rubber'},Wood={'6a4f35','Wood','BW5_P_WoodWorn'},
 Trim={'7f817b','Concrete','BW2_TankWall'},Tide={'60645a','Concrete','BW3N_TideWall'},Moss={'3f4c36','Concrete','BW3N_TideWall'},Root={'4a3a2a','Wood','BW5_P_WoodWorn'},Lime={'b9b39f','Concrete','BW2_TankSoffit'},Boat={'4c5f57','WoodPlanks','BW5_S10_MoldyWood'},BoatIn={'6b5c48','WoodPlanks','BW5_S10_MoldyWood'},Silt={'4a4436','Concrete','BW3N_PitFloor'},Void={'050606','SmoothPlastic',''}}
local S={ -- plain surfaces
 TankWall={'8b9089','Concrete','BW2_TankWall'},TankFloor={'7c817b','Concrete','BW2_TankFloor'},Soffit={'7d807b','Concrete','BW2_TankSoffit'},
 Cream={'97938a','Concrete','BW2_CreamBlock'},Enamel={'4d6656','Concrete','BW2_GreenEnamel'},Tile={'8c978d','Concrete','BW2_FloorTile'},RoomSoffit={'a9a89c','Concrete','BW2_Soffit'},
 ChlorTile={'c3c4b6','Concrete','BW2_ChlorTile'},ChlorDado={'8f9a86','Concrete','BW2_ChlorDado'},Quarry={'5a4c48','Concrete','BW2_QuarryFloor'},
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
  look(p,C[b]) p.CanCollide=false p.CanTouch=false p.CanQuery=false p.CollisionFidelity=Enum.CollisionFidelity.Box p.CastShadow=not (b=='Glow' or b=='Glass' or b=='Tide' or b=='Moss' or b=='Void' or n=='Grate' or n=='Drips' or n=='Silt' or n=='Roots') p.DoubleSided=(n=='Pump' and b=='Yellow') or b=='Rope' or n=='Shower' or n=='Inlet' or n=='Boat' or n=='Arcade'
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
local function lamp(n,cf,group,range,bright,shadow,mirror)
 local m=put(lamps,n,cf,{name='Lamp_'..group}) m:SetAttribute('Group',group)
 local g=m.Glow local warm=group=='Night' and Color3.fromRGB(196,220,216) or Color3.fromRGB(255,232,196)
 local l=Instance.new('PointLight') l.Name='F2Light' l.Range=range l.Brightness=bright l.Color=warm l.Shadows=false l.Parent=g
 -- (the shadow comes from a wide spot in front of the glass: R51's lighting rule)
 if shadow then local q=Instance.new('SpotLight') q.Name='F2Spot' q.Face=n=='Batten' and Enum.NormalId.Bottom or Enum.NormalId.Front q.Angle=150 q.Range=60 q.Brightness=bright*1.3 q.Color=warm q.Shadows=true q.Parent=g end
 -- the same lamp in the mirrored tank under the floor, so the pans have something to show
 if mirror then local k=Instance.new('Model') k.Name='LampMirror' k:SetAttribute('Group',group) k:SetAttribute('Mirror',true) local p=base(Instance.new('Part')) p.Name='Glow' p.Shape=Enum.PartType.Ball p.Size=Vector3.one*.9 p.Color=Color3.fromHex('fff1d6') p.Material=Enum.Material.Neon p.CanCollide=false p.CanQuery=false p.CanTouch=false p.CastShadow=false
  local at=g.Position-OFF p.CFrame=CFrame.new(at.X,4-at.Y,at.Z)+OFF local e=l:Clone() e.Range=math.min(range,40) e.Brightness=bright*.8 e.Parent=p p.Parent=k k.Parent=lamps end
 return m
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
M.PANX={-120,-96,-72,-48,-24,0,24,48,72,96,120} M.PANZ={-88,-112,-136,-160,-184,-208,-232,-256,-280}
function M.Build(kitModel)
 local A=workspace.BlackwaterAuthoring local old=A:FindFirstChild('Level2_New') if old then old:Destroy() end
 kit=kitModel cache={} root=Instance.new('Model') root.Name='Level2_New'
 root:SetAttribute('EncounterId','Level2') root:SetAttribute('L2Built',true) root:SetAttribute('AuthoringOffset',OFF) root:SetAttribute('BuiltBy','R101 Ryan')
 lamps=folder('Lamps')
 local an=folder('Anchors')
 mark(an,'ElevatorDock',0,20,-8) mark(an,'PlayerRecovery',0,23,-16) mark(an,'ObjectiveRecovery',0,21,-21) ghost(an,'FloorBounds',-162,210,-40,46,-380,-7,false,'FloorBounds')
 mark(an,'GalleryCheckpoint',-34,21,-57)
 ------------------------------------------------ the landing and the corridor: clean, painted, too tidy
 local f=folder('01_Landing')
 box(f,'Floor',-15,15,19,20,-33,-7.95,'Tile') box(f,'Ceiling',-15,15,36,37,-33,-6.5,'RoomSoffit')
 local two={{20,25,'Enamel'},{25,36,'Cream'}}
 wall(f,'z',-32,-9.65,-15,-14,two) wall(f,'z',-32,-9.65,14,15,two) wall(f,'x',-15,15,-33,-32,two,{-7,7,20,31})
 box(f,'CorridorFloor',-8,8,19,20,-51,-33,'Tile') box(f,'Threshold',-7,7,19,20,-52,-51,'Tile') box(f,'CorridorCeiling',-8,8,31,32,-49.8,-33,'RoomSoffit')
 local cor={{20,25,'Enamel'},{25,31,'Cream'}} wall(f,'z',-51,-33,-8,-7,cor) wall(f,'z',-51,-33,7,8,cor)
 for _,x in {-14,14} do box(f,'Skirting',x-math.sign(x)*.18,x,20,20.6,-32,-9.65,'Dark') end
 for _,x in {-7,7} do box(f,'Skirting',x-math.sign(x)*.18,x,20,20.6,-51,-33,'Dark') end
 put(f,'Intercom',CFrame.new(10.5,25,-32),{ref={Red='Intercom'},mref='IntercomBox'})
 put(f,'Bench',CFrame.new(-12.9,20,-20)*R(90),{solid={6,2,1.5}}) put(f,'Extinguisher',CFrame.new(-10.6,20,-32))
 put(f,'WallPipe',CFrame.new(14,30.4,-20.6)*R(-90))
 sign(f,'SignClearwell',CFrame.new(0,33.2,-31.93),11,2.6,{{text='CLEARWELL',y=.1,h=.5},{text='FINISHED WATER. KEEP IT CLEAN.',y=.64,h=.22}})
 lamp('Batten',CFrame.new(-7,36,-20.5),'Landing',30,1.7) lamp('Batten',CFrame.new(7,36,-20.5),'Landing',30,1.7,true)
 lamp('Batten',CFrame.new(0,31,-38),'CorrA',26,1.6) lamp('Batten',CFrame.new(0,31,-47),'CorrB',26,1.6,true)
 task.wait()
 ------------------------------------------------ the tank: 304 x 264: with its rooms a little bigger than Floor 3
 f=folder('02_Tank')
 local tw={{-34.5,2.3,'TankWall'},{2.3,38,'TankWall'}}
 wall(f,'x',-153,153,-52,-51,tw,{-7,7,19,31}) wall(f,'x',-153,153,-317,-316,tw,{-3.5,3.5,2.3,11.8})
 wall(f,'z',-316,-52,-153,-152,tw) wall(f,'z',-316,-52,152,153,tw,{-163.5,-156.5,2.3,11.8})
 -- (R104) three old access shafts go up through the roof
 local shafts={{0,-208},{-96,-112},{96,-256}}
 for x=-153,119,34 do for _,z in {-317,-184} do
  local h for _,e in shafts do if e[1]>x and e[1]<x+34 and e[2]>z and e[2]<z+133 then h=e end end
  if h then local a,b,c,d=h[1]-3,h[1]+3,h[2]-3,h[2]+3 box(f,'Ceiling',x,a,38,39,z,z+133,'Soffit') box(f,'Ceiling',b,x+34,38,39,z,z+133,'Soffit') box(f,'Ceiling',a,b,38,39,z,c,'Soffit') box(f,'Ceiling',a,b,38,39,d,z+133,'Soffit')
  else box(f,'Ceiling',x,x+34,38,39,z,z+133,'Soffit') end
 end end
 box(f,'VoidBottom',-153,153,-35.5,-34.5,-317,-51,'Void',{CastShadow=false})
 -- the floor: dry strips between shallow pans. A pan is a window into the mirrored tank under it
 local colX,rowZ={},{} for x=-132,132,24 do table.insert(colX,x) end for z=-76,-292,-24 do table.insert(rowZ,z) end
 box(f,'Slab',-152,152,1.3,2.3,-73,-52,'TankFloor') box(f,'Slab',-152,152,1.3,2.3,-316,-289,'TankFloor')
 for i,z in rowZ do if i<#rowZ then box(f,'Slab',-152,152,1.3,2.3,z-3,z+3,'TankFloor') end end
 local pans=folder('Pans')
 for _,z in M.PANZ do
  for _,x in colX do if math.abs(x)<132 then box(f,'Slab',x-3,x+3,1.3,2.3,z-9,z+9,'TankFloor') end end
  for _,q in {-1,1} do box(f,'Slab',q*129,q*152,1.3,2.3,z-9,z+9,'TankFloor') end
  for _,x in M.PANX do
   ghost(pans,'PanBed',x-9,x+9,.9,1.5,z-9,z+9,true)
  end
 end
 task.wait()
 local cols=folder('Columns')
 for _,z in rowZ do for _,x in colX do
  put(cols,'Column',CFrame.new(x,2.3,z),{sy=.9917,solid={3,35,3}}) put(cols,'ColumnTide',CFrame.new(x,2.3,z)*R((x*7+z*3)%360))
  local mir=box(cols,'MirrorColumn',x-1.5,x+1.5,-34,1.3,z-1.5,z+1.5,'TankWall',{CanCollide=false,CanQuery=false,CanTouch=false,CastShadow=false}) mir.Shape=Enum.PartType.Cylinder mir.Size=Vector3.new(35.3,3,3) mir.CFrame=CFrame.new(x,-16.35,z)*CFrame.Angles(0,0,math.pi/2)+OFF mir.Color=Color3.fromHex('4e5553')
 end task.wait() end
 -- two baffle walls make three lanes (a real clearwell has them, so the water takes the long way round). Lower than the full water line:
 -- from the gallery you look over them. Way through: the first by the gallery, the second at the far end
 for _,w in {{-36,-315.9,-97},{36,-271,-52.1}} do box(f,'Baffle',w[1]-.6,w[1]+.6,2.3,13,w[2],w[3],'TankWall') box(f,'BaffleCap',w[1]-.85,w[1]+.85,13,13.4,w[2],w[3],'Soffit') end
 sign(f,'SignWay',CFrame.new(-35.35,8,-110)*R(90),3.4,1.3,{{text='LANE 1',y=.2,h=.6}}) sign(f,'SignWay',CFrame.new(35.35,8,-254)*R(-90),3.4,1.3,{{text='LANE 2',y=.2,h=.6}}) sign(f,'SignWay',CFrame.new(36.65,8,-254)*R(90),3.4,1.3,{{text='LANE 3',y=.2,h=.6}})
 for i,x in {-72,72} do put(f,'Inlet',CFrame.new(x,13,-316),{ref={Rust='InletMouth'..(i==1 and '' or '2')}}) box(f,'InletBack',x-4.6,x+4.6,8.4,17.6,-316,-315.9,'Void',{CanCollide=false,CastShadow=false}) end
 put(f,'Gauge',CFrame.new(12,2.3,-74.5)) put(f,'Gauge',CFrame.new(-84,2.3,-170.5)) put(f,'Gauge',CFrame.new(60,2.3,-242.5))
 task.wait()
 ------------------------------------------------ (R104) the reservoir: blind arches round three walls, stains to the old water line, shafts, roots, the boat
 f=folder('07_Reservoir')
 local function bay(cf) local m=put(f,'Arcade',cf) for _,q in {-1,1} do local p=ghost(m,'Pier',0,3.5,0,35.7,0,3.4,true) p.CFrame=cf*CFrame.new(q*10.25,17.85,1.7)+OFF end end
 for x=-144,144,24 do bay(CFrame.new(x,2.3,-316)) end task.wait()
 for z=-64,-304,-24 do bay(CFrame.new(-152,2.3,z)*R(90)) bay(CFrame.new(152,2.3,z)*R(-90)) end task.wait()
 for i,e in shafts do local m=put(f,'Hatch',CFrame.new(e[1],38,e[2])*R(i*90)) local l=Instance.new('SpotLight') l.Name='ShaftLight' l.Face=Enum.NormalId.Bottom l.Angle=34 l.Range=60 l.Brightness=3.2 l.Color=Color3.fromRGB(176,206,214) l.Shadows=true l.Parent=m.Glow put(f,'Roots',CFrame.new(e[1]+3.6,38,e[2]+1)*R(i*70)) end
 for i,e in {{-118,-150},{-60,-196},{12,-136},{66,-112},{120,-202},{-22,-286},{-130,-262}} do put(f,'Roots',CFrame.new(e[1]+3,38.05,e[2])*R(i*51)) end
 for i,e in {{-108,-90},{-72,-160},{-48,-230},{-96,-280},{0,-110},{22,-184},{-20,-250},{72,-90},{100,-160},{48,-230},{126,-280},{-140,-190}} do put(f,'Drips',CFrame.new(e[1],38,e[2])*R(i*77)) end
 for _,e in {{-84,-208},{24,-232},{108,-136}} do put(f,'Chain',CFrame.new(e[1],38,e[2])) end
 put(f,'Boat',CFrame.new(-73,2.36,-124.4)*R(82)*CFrame.Angles(0,0,math.rad(-6)),{solid={3.6,1.8,11}})
 for i,e in {{-146,-240},{-52,-311},{30,-60},{145,-120},{60,-310},{-128,-68}} do put(f,'Rubble',CFrame.new(e[1],2.3,e[2])*R(i*63),{solid={4.4,1.3,3.4}}) end
 for i,e in {{-108,-124},{-60,-172},{-132,-220},{-84,-292},{-36,-76},{0,-148},{24,-196},{-12,-244},{12,-300},{60,-124},{108,-100},{132,-172},{84,-268},{48,-60},{120,-300},{-100,-66}} do put(f,'Silt',CFrame.new(e[1]+(i%2==0 and 3.6 or -3.4),2.29,e[2]+(i%3-1)*.8)*R(i*37)) end
 task.wait()
 -- three pillars that have split: water stands in them and sprays out. The clamp is there, unseen, until somebody fits it
 for i,e in {{108,-220,40},{132,-172,-60},{60,-196,120}} do
  local cf=CFrame.new(e[1],2.3,e[2])*R(e[3]) put(f,'Crack',cf,{ref={Void='Crack'..i}}) local g=put(f,'Clamp',cf,{mref='Clamp'..i}) for _,p in g:GetChildren() do p.Transparency=1 end
  local t=mark(f,'CrackJet'..i,0,0,0) t.CFrame=cf*CFrame.new(0,4,1.62)+OFF
 end
 -- three breakers in the arches of the end wall
 for i,x in {120,48,-24} do put(f,'LampSwitch',CFrame.new(x,6,-316),{ref={Grey='Breaker'..i}}) put(f,'Lever',CFrame.new(x,6,-315.4)*CFrame.Angles(math.rad(150),0,0),{mref='BreakerLever'..i})
  lamp('Bulkhead',CFrame.new(x,16.6,-316),'Break'..i,46,3.4) sign(f,'BreakerNo',CFrame.new(x,8.6,-315.9),1.6,1,{{text='B'..i,y=.12,h=.76}}) end
 -- (R105) the second breaker has lost its fuse: an empty box beside it, a spare in the one on the pillar. The third throws itself out
 put(f,'FuseBox',CFrame.new(50.6,6.4,-316),{name='FuseBoxB2'}) put(f,'Fuse',CFrame.new(50.6,6.4,-316),{mref='FuseFitted'}) sign(f,'FuseNo',CFrame.new(50.6,8.6,-315.9),1.9,.8,{{text='FUSE',y=.12,h=.76}})
 put(f,'FuseBox',CFrame.new(60,6.2,-290.6)) put(f,'Fuse',CFrame.new(60,6.2,-290.6),{mref='FuseLoose',ref={Cream='FuseSpare'}}) sign(f,'FuseNo',CFrame.new(60,7.9,-290.44),1.9,.8,{{text='SPARES',y=.12,h=.76}})
 mark(f,'BreakerSpark',-24,6.4,-315.2)
 -- the winch at the blocked intake
 do local cf=CFrame.new(-24,2.3,-173.2)*R(180) put(f,'HookStand',cf,{solid={2.8,3.8,2.6}}) put(f,'Winch',cf*CFrame.new(0,2.2,-.3),{mref='Winch',ref={Red='WinchCrank'}}) put(f,'Clog',CFrame.new(-24,-4,-176.15),{mref='Clog'}) mark(f,'WinchRim',-24,2.3,-175) end
 -- three places to take the water from
 for i,e in {{72,-269.4},{24,-197.4},{-24,-245.4}} do local cf=CFrame.new(e[1],2.3,e[2])*R(180) put(f,'SamplePost',cf,{ref={Red='Sample'..i},solid={1,3.9,.9}}) put(f,'Bottles',cf,{mref='SampleBottles'..i}) end
 -- lamps low in some of the arches, with the pillar lamps of their part of the tank
 for _,e in {{1,-152,-112,90},{0,-152,-208,90},{1,-152,-280,90},{0,152,-112,-90},{3,152,-232,-90},{0,96,-316,0},{0,-48,-316,0},{0,-120,-316,0},{0,152,-280,-90}} do lamp('Bulkhead',CFrame.new(e[2],20.5,e[3])*R(e[4]),e[1]==0 and 'Night' or 'Hall'..e[1],46,e[1]==0 and 1.6 or 1.8) end
 task.wait()
 ------------------------------------------------ the gallery and its one stair
 f=folder('03_Gallery')
 -- (R104) steel plate at the ends, open grating between the stair and the lift's corridor: you see the water through it
 for _,e in {{-152,-120},{-8,40},{40,96},{96,152}} do box(f,'Deck',e[1],e[2],19.2,20,-62,-52,'Deck') end
 for x=-116,-12,8 do put(f,'Grate',CFrame.new(x,20,-57),{sy=.5}) end ghost(f,'GrateSolid',-120,-8,19.4,20,-62,-52,true)
 for x=-144,144,16 do box(f,'Beam',x-.4,x+.4,18.2,19.2,-62,-52,'Dark') end box(f,'EdgeBeam',-152,152,18.4,19.2,-62.4,-62,'Dark')
 for x=-112,144,32 do box(f,'Post',x-.45,x+.45,2.3,18.2,-62.1,-61.2,'Dark') end
 local step=291/36 for i=0,35 do put(f,'Rail',CFrame.new(-139+step*(i+.5),20,-61.8),{sx=step/8*.999}) end put(f,'Rail',CFrame.new(-148.5,20,-61.8),{sx=.85})
 ghost(f,'RailBlock',-138.9,152,20,37.9,-62.1,-61.7,true) ghost(f,'RailBlock',-152,-145.1,20,37.9,-62.1,-61.7,true)
 put(f,'Stair',CFrame.new(-142,2.3,-86))
 local a,b=Vector3.new(-142,2.3,-86),Vector3.new(-142,20,-62) local cf,len=CFrame.lookAt((a+b)/2,b),(b-a).Magnitude
 for _,e in {{0,-.2,6,.4},{-3.15,3.5,.3,8},{3.15,3.5,.3,8}} do local p=ghost(f,'StairSolid',0,e[3],0,e[4],0,len,true) p.CFrame=cf*CFrame.new(e[1],e[2],0)+OFF end
 local gate=Instance.new('Model') gate.Name='StairGate' gate:SetAttribute('Ref','StairGate') gate.Parent=f
 for _,y in {21.4,23} do box(gate,'Bar',-145,-139,y-.12,y+.12,-61.95,-61.7,'Yellow',{CanCollide=false}) end sign(gate,'GateSign',CFrame.new(-142,22.2,-61.6),2.6,1,{{text='TANK FULL',y=.2,h=.6}}) ghost(gate,'Block',-145,-139,20,37,-62.1,-61.6,true,'StairGateBlock')
 for i,k in {'A','B'} do local x=k=='A' and -84 or 84
  put(f,'Headstock',CFrame.new(x,20,-60.2),{solid={1.6,3.2,1.6}}) put(f,'Wheel',CFrame.new(x,25,-60.2),{ref={Red='Drain'..k}})
  sign(f,'SignDrain',CFrame.new(x,28.2,-52.07)*R(180),4,1.5,{{text='DRAIN '..k,y=.2,h=.6}})
  local w=k=='A' and -22 or 22 put(f,'Headstock',CFrame.new(w,20,-60),{name='BigHeadstock',solid={2,3.2,2}}) put(f,'BigWheel',CFrame.new(w,25.1,-60),{ref={Red='Outlet'..k}})
  sign(f,'SignOutlet',CFrame.new(w,28.2,-52.07)*R(180),4,1.5,{{text='OUTLET '..k,y=.2,h=.6}})
 end
 sign(f,'SignDown',CFrame.new(-142,28.2,-52.07)*R(180),5,1.5,{{text='TANK FLOOR',y=.2,h=.6}})
 for _,x in {-96,-46,46,96} do put(f,'Lifebuoy',CFrame.new(x,25,-52)*R(180)) end
 for _,x in {-136,-104,-66,-30,30,66,104,136} do lamp('Bulkhead',CFrame.new(x,32,-52)*R(180),'Gallery',50,2.6,math.abs(x)==30 or math.abs(x)==104) end
 lamp('Bulkhead',CFrame.new(-148.6,9.5,-76)*R(90),'Stair',40,2.4)
 -- the flood door: parked over the corridor's mouth, behind the tank wall
 local gd=put(f,'FloodDoor',CFrame.new(0,31.3,-50.4),{mref='FloodDoor'}) local gb=ghost(gd,'Slab',-7.4,7.4,31.3,42.3,-50.65,-50.15,true)
 for _,x in {-7.5,7.5} do box(f,'DoorGuide',x-.35,x+.35,20,31,-51,-49.8,'Dark',{CanCollide=false}) end
 put(f,'DoorGear',CFrame.new(10.6,24.6,-52)*R(180)) put(f,'Wheel',CFrame.new(10.6,24.6,-53.55)*CFrame.Angles(math.rad(-90),0,0),{name='FloodWheel',ref={Red='FloodWheel'}})
 sign(f,'SignFlood',CFrame.new(10.6,28.2,-52.07)*R(180),5,1.5,{{text='FLOOD DOOR',y=.2,h=.6}})
 mark(an,'DrownCheckpoint',0,21,-13)
 task.wait()
 ------------------------------------------------ pillar lamps: four switches, each wakes a part of the tank
 f=folder('04_PillarLamps')
 for i,e in {{-84,-148,{-108,-100},{-60,-220},{-108,-268}},{-12,-196,{12,-124},{12,-268},{-12,-292}},{84,-244,{60,-196},{132,-268},{108,-292}},{84,-124,{60,-100},{132,-148},{108,-196}}} do
  put(f,'LampSwitch',CFrame.new(e[1],6,e[2]+1.42),{ref={Grey='Pillar'..i},mref='PillarBox'..i})
  put(f,'Lever',CFrame.new(e[1],6,e[2]+2.02)*CFrame.Angles(math.rad(150),0,0),{mref='PillarLever'..i})
  lamp('Bulkhead',CFrame.new(e[1]-1.45,14,e[2])*R(-90),'Hall'..i,60,4,true,true) lamp('Bulkhead',CFrame.new(e[1]+1.45,14,e[2])*R(90),'Hall'..i,60,4)
  for n=3,5 do lamp('Bulkhead',CFrame.new(e[n][1],14,e[n][2]+1.45),'Hall'..i,60,3.6,n==3,true) end
 end
 -- dim night lamps high on nine columns: never off, never under the water. They only tell you how big it is
 for _,x in {-84,-12,84} do for _,z in {-124,-196,-268} do lamp('Bulkhead',CFrame.new(x,27,z+1.45),'Night',60,1.5,false,true) end end
 task.wait()
 ------------------------------------------------ the chlorine room (east, off lane 3)
 OFF=M.OFF+Vector3.new(24,0,0) f=folder('05_Chlorine')
 box(f,'Floor',129,174,1.3,2.3,-185,-149,'Tile') box(f,'Ceiling',129,174,16,17,-185,-149,'RoomSoffit') box(f,'Sill',128,129,1.3,2.3,-163.5,-156.5,'Tile')
 local ch={{2.3,8,'ChlorTile'},{8,16,'Cream'}} wall(f,'x',129,174,-150,-149,ch) wall(f,'x',129,174,-185,-184,ch) wall(f,'z',-184,-150,173,174,ch)
 for _,e in {{-184,-163.5},{-156.5,-150}} do for _,b in ch do box(f,'Lining',129,129.2,b[1],b[2],e[1],e[2],b[3]) end end box(f,'Lining',129,129.2,11.8,16,-163.5,-156.5,'Cream')
 put(f,'Door',CFrame.new(128.5,2.3,-160)*R(90))
 for i=1,5 do local x=127+8*i+1
  put(f,'Cylinder',CFrame.new(x,2.3,-179),{solid={3.4,4,7.8}}) put(f,'ValveKey',CFrame.new(x,5.25,-174.55),{ref={Red='Cylinder'..i}})
  sign(f,'CylNo',CFrame.new(x,4,-175.35),.9,.9,{{text=tostring(i),y=.1,h=.8}}) mark(f,'Leak'..i,x,5.8,-174.8)
 end
 local h=box(f,'Header',136,170,8.8,9,-174.4,-174.2,'Copper',{CanCollide=false}) h.Shape=Enum.PartType.Cylinder
 local d=box(f,'HeaderDrop',0,7.1,0,.22,0,.22,'Copper',{CanCollide=false}) d.Shape=Enum.PartType.Cylinder d.CFrame=CFrame.new(170,12.45,-174.3)*CFrame.Angles(0,0,math.pi/2)+OFF
 put(f,'Chlorinator',CFrame.new(173,2.3,-162)*R(-90),{solid={4.4,7,1.6,0,3.5,.8},ref={Dark='ChlorLever'}})
 put(f,'BigLever',CFrame.new(171.3,3.6,-162)*R(-90)*CFrame.Angles(math.rad(20),0,0),{mref='ChlorLeverArm'})
 put(f,'Shower',CFrame.new(134.5,2.3,-150)*R(180),{mref='Shower'}) mark(f,'ShowerSpot',134.5,2.4,-152.2,180)
 sign(f,'SignLever',CFrame.new(172.93,11.4,-162)*R(-90),4,1.7,{{text='DO NOT ISOLATE',y=.1,h=.46,c=Color3.fromRGB(140,34,28)},{text='WHILE THE TOWN IS SUPPLIED',y=.62,h=.24}})
 sign(f,'SignChlorine',CFrame.new(127.93,13.2,-160)*R(-90),6,1.6,{{text='CHLORINE',y=.18,h=.64}})
 put(f,'Bench',CFrame.new(152,2.3,-151.1)*R(180),{solid={6,2,1.5}}) put(f,'Extinguisher',CFrame.new(144,2.3,-150)*R(180))
 for i,x in {138,151,164} do lamp('Batten',CFrame.new(x,16,-164),'Chlor',30,1.9,i==2) end
 task.wait() OFF=M.OFF
 ------------------------------------------------ the pump hall (the far end, off lane 2)
 OFF=M.OFF+Vector3.new(0,0,-48) f=folder('06_Pumps')
 box(f,'Floor',-43,43,1.3,2.3,-322,-269,'Quarry') box(f,'Ceiling',-43,43,18,19,-322,-269,'RoomSoffit') box(f,'Sill',-3.5,3.5,1.3,2.3,-269,-268,'Quarry')
 local ph={{2.3,8,'Enamel'},{8,18,'Cream'}} wall(f,'z',-321,-269,-43,-42,ph) wall(f,'z',-321,-269,42,43,ph) wall(f,'x',-43,43,-322,-321,ph)
 for _,e in {{-42,-3.5},{3.5,42}} do for _,b in ph do box(f,'Lining',e[1],e[2],b[1],b[2],-269.2,-269,b[3]) end end box(f,'Lining',-3.5,3.5,11.8,18,-269.2,-269,'Cream')
 put(f,'Door',CFrame.new(0,2.3,-268.5))
 for i,x in {-30,-10,10,30} do
  put(f,'Pump',CFrame.new(x,2.3,-311),{mref='PumpBody'..i,solid={5.2,5.4,9,0,2.7,-1.1}})
  for _,q in {-1,1} do put(f,'PipeRise',CFrame.new(x+q*3.9,2.3,-310),{solid={2,9.5,2}}) end
  put(f,'Flywheel',CFrame.new(x,5.8,-307.25),{mref='Flywheel'..i})
  put(f,'Starter',CFrame.new(x,2.3,-302),{solid={2.2,6.2,1.2}}) put(f,'Button',CFrame.new(x,5.5,-301.22),{ref={Lamp='Pump'..i}})
  sign(f,'PumpNo',CFrame.new(x,7.05,-301.22),1.05,.95,{{text=tostring(i),y=.08,h=.84}})
 end
 local hp=box(f,'MainPipe',-42,42,11.8,13.8,-311,-309,'Blue',{CanCollide=false}) hp.Shape=Enum.PartType.Cylinder
 for _,x in {-20,20} do box(f,'CraneBeam',x-.4,x+.4,16.8,18,-321,-269.2,'Dark',{CanCollide=false}) end
 local card=sign(f,'PumpCard',CFrame.new(-10,7,-269.28)*R(180),4.4,3.6,{{text='START ORDER',y=.1,h=.2},{name='Order',text='1  2  3  4',y=.4,h=.42}}) card:SetAttribute('Ref','PumpCard') card.CanQuery=true
 -- (R104) the bench where the samples are tested
 put(f,'Tester',CFrame.new(-24,2.3,-270.4)*R(180),{solid={5.4,3.4,2.4},ref={Cream='Tester'}}) put(f,'Bottles',CFrame.new(-23.32,2.8,-270.35)*R(180),{name='TesterVials',mref='TesterVials'}) for _,p in f.TesterVials:GetChildren() do p.Transparency=1 end
 local tp=box(f,'TesterPipe',0,2.3,0,.24,0,.24,'Copper',{CanCollide=false}) tp.Shape=Enum.PartType.Cylinder tp.CFrame=CFrame.new(-26.1,16.9,-269.7)*CFrame.Angles(0,0,math.pi/2)+OFF
 sign(f,'SignTester',CFrame.new(-24,10.4,-269.28)*R(180),4.4,1.3,{{text='WATER TEST',y=.2,h=.6}})
 sign(f,'SignPumps',CFrame.new(0,13.2,-267.93),6,1.6,{{text='PUMPS',y=.18,h=.64}})
 put(f,'Extinguisher',CFrame.new(10,2.3,-269.2)*R(180)) put(f,'Bench',CFrame.new(26,2.3,-270.4)*R(180),{solid={6,2,1.5}}) put(f,'Bench',CFrame.new(-40.9,2.3,-285)*R(90),{solid={6,2,1.5}})
 for i,x in {-28,0,28} do lamp('Batten',CFrame.new(x,18,-284),'Pump',32,.95,i==2) end for _,x in {-20.8,20.8} do lamp('Batten',CFrame.new(x+(x<0 and 3.4 or -3.4),18,-306),'Pump',26,.8) end
 OFF=M.OFF
 ------------------------------------------------ the water itself (level: Floors.RisingWater; drawn by ClearwellController)
 local cw=folder('Clearwell') cw:SetAttribute('Ref','Clearwell') cw:SetAttribute('Stages','14;0;14') cw:SetAttribute('Drain',3) cw:SetAttribute('Slow',.84)
 local sf=box(cw,'Surface',-152,152,1.8,2,-316,-52,'Water',{Transparency=1,CanCollide=false,CanQuery=false,CanTouch=false,CastShadow=false}) sf:SetAttribute('Ref','ClearwellSurface')
 ghost(cw,'Volume',-152,152,0,19.4,-316,-52.1,false)
 ------------------------------------------------ hidden coin spots
 local cs=folder('CoinSpots')
 for i,e in {{-12.6,22,-23.4},{12.4,20,-11},{-12.4,20,-29.8},{-147,20,-54},{147,20,-53.6},{100,20,-53.4},{-146.6,2.3,-54},{-60,2.3,-54},{4,2.3,-53.6},{31,2.3,-54},{60,2.3,-54},{150,2.3,-60},{-140,2.3,-314},{-50,2.3,-314.4},{-45,2.3,-314.6},{20,2.3,-314.4},{100,2.3,-314},{150.4,2.3,-280},{135,2.3,-220},{-135,2.3,-196},{-38.4,2.3,-190},{33.6,2.3,-100},{38.4,2.3,-70},{195.4,2.3,-182.4},{195.6,2.3,-151.6},{163.6,2.3,-182.4},{40.4,2.3,-319},{40.4,2.3,-367.6},{-40.4,2.3,-367.6},{0,2.3,-367.4},{-40.9,4.3,-333}} do ghost(cs,'Spot'..i,e[1]-.2,e[1]+.2,e[2],e[2]+.4,e[3]-.2,e[3]+.2,false) end
 ------------------------------------------------ the lift's own surround: the very pieces Floor 3 has round its doors, so the car meets the floor flush
 local L3=A.Level3 local d3=OFF-(L3:GetAttribute('AuthoringOffset')) local seal=folder('00_LiftSurround') local got=0
 for _,p in L3:GetDescendants() do if p:IsA('BasePart') and (p.Name:find('^LiftSurround') or p.Name=='ShaftSealSide') then local c=p:Clone() for k in c:GetAttributes() do c:SetAttribute(k,nil) end c.CFrame+=d3 c.Parent=seal got+=1 end end
 local parts=0 for _,p in root:GetDescendants() do if p:IsA('BasePart') then parts+=1 end end
 root.Parent=A
 return got,parts
end
return M
