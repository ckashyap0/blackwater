return function()
local A=workspace.BlackwaterAuthoring local R50=game.ServerStorage.BackupR101.Level2_R50
local T=game.ServerStorage.ArtTools local old=T:FindFirstChild('F2Lib') if old then old:Destroy() end
local lib=Instance.new('Folder') lib.Name='F2Lib' lib.Parent=T
-- {name, source root, how, yaw}: how = model name | {mesh names nearest to each other}
local L5,L4,L3=A.Level5,A.Level4,A.Level3
local D={
 {'Container',R50,{'L2H_ContainerScale','L2H_ChlorContainer','L2H_ChlorContainer_Lower'},90},{'ContainerValve',R50,{'L2H_CylinderValve'},90},
 {'Header',R50,{'L2H_ChlorHeader'},90},{'Chlorinator',R50,{'L2H_Chlorinator','L2H_Chlorinator_Tube'},180},{'EShower',R50,{'L2H_EmergencyShower'},-90},{'GasDetector',R50,{'L2H_GasDetector','L2H_GasDetector_Green','L2H_GasDetector_Red'},-90},{'GasMask',R50,{'L2H_GasMask'},0},{'PPELocker',R50,{'L2H_PPELocker','L2H_PPELockerDoor'},0},{'IsoLever',R50,{'L2H_IsolatorLever'},90},{'IsoHandle',R50,{'L2H_IsolatorHandle'},90},{'ExtractGrille',R50,{'L2H_ExtractGrille'},180},{'NoticeFrame',R50,{'L2H_NoticeFrame'},90},
 {'DrainStand',R50,{'L2H_DrainValveStand'},90},{'StandGauge',R50,{'L2H_StandGauge','L2H_StandGauge_Glass'},90},{'DrainWheel',R50,{'DrainWheelPropA'},90},{'Penstock',R50,{'L2H_Headstock'},0},{'OutletWheel',R50,{'OutletWheelPropA'},0},{'PenstockGate',R50,{'L2H_PenstockGate','L2H_PenstockDoor'},0},{'PenstockSpindle',R50,{'L2H_PenstockSpindle','L2H_PenstockSpindle_Guides'},0},
 {'Deck',R50,{'L2H_GalleryDeck'},0},{'DeckBare',R50,{'L2H_GalleryDeckBare'},0},{'Handrail',R50,{'L2H_Handrail'},0},{'HandrailEnd',R50,{'L2H_HandrailEnd'},0},{'Inlet',R50,{'L2H_InletMouth'},90},{'LevelBoard',R50,{'L2H_LevelBoard'},180},{'DepthGauge',R50,{'L2H_DepthGauge'},0},{'Overflow',R50,{'L2H_OverflowBox','L2H_OverflowBox_Foot'},-90},{'Ladder',R50,{'L2H_FixedLadder_Main'},-90},{'Manhole',R50,{'L2H_ManholeFrame','L2H_ManholeCover'},0},{'Sodium',R50,{'L2H_SodiumLamp','L2H_SodiumLamp_Bowl'},0},{'Bulkhead',R50,{'L2H_BulkheadLamp'},-90},{'WellGlass',R50,{'L2H_WellGlassLamp','L2H_WellGlassLamp_Well'},0},{'Festoon',R50,{'L2H_FestoonCable','L2H_FestoonLamp'},90},{'Beacon',R50,{'L2H_AmberBeacon','L2H_AmberBeacon_Dome'},180},{'Bell',R50,{'L2H_AlarmBell'},0},{'Dial',R50,{'L2H_TrunkMainDial','L2H_TrunkMainDial_Glass'},0},{'SampleTap',R50,{'L2H_SamplingTap'},180},{'Bellmouth',R50,{'L2H_OutletBellmouth','L2H_OutletBellmouth_Grating'},0},
 {'Column',R50,{'L2H_Column_A1'},0},{'WallA',R50,{'L2H_WallPanel'},180},{'WallB',R50,{'L2H_WallPanelB'},180},{'WallDoor',R50,{'L2H_WallPanelDoor'},180},{'WallDoorR',R50,{'L2H_WallPanelDoor_Right'},180},
 {'Fluoro',R50,{'L2H_FluoroFitting','L2H_FluoroFitting_Diffuser','L2H_FluoroFitting_Tube'},90},{'Intercom',R50,{'L2H_IntercomPost','L2H_IntercomPost_Button','L2H_IntercomPost_Lamp'},24},{'NoticeBoard',R50,{'L2H_NoticeBoard'},0},{'Plaque',R50,{'L2H_Plaque'},0},{'Bench',R50,{'L2H_Bench'},0},{'PhotoA',R50,{'L2H_PhotoFrame_A'},-90},{'PhotoB',R50,{'L2H_PhotoFrame_B'},-90},{'PhotoC',R50,{'L2H_PhotoFrame_C'},-90},{'Radiator',R50,{'L2_Radiator'},-90},{'HoseReel',R50,{'L2_HoseReel','L2_HoseReel_Glass'},90},{'Extinguisher',R50,{'L2H_Extinguisher','L2H_ExtBracket'},90},{'WallPhone',R50,{'L2H_WallPhone'},0},{'WallClock',R50,{'L2_WallClock','L2_WallClock_Glass'},-90},{'SandBuckets',R50,{'L2B_SandBuckets'},-90},{'WalkSteps',R50,{'L2H_WalkSteps','L2H_WalkSteps_Grating','L2H_WalkSteps_Guard'},0},{'HandLamp',R50,{'L2H_HandLamp'},0},{'Glove',R50,{'L2H_Glove1974'},0},{'DoorFrame1',R50,{'L2_DoorFrameSingle'},-90},{'DoorFrame2',R50,{'L2_DoorFrameDouble'},0},
 {'PipeBlue',R50,{'L2_PipeBlue_Straight'},90},{'PipeBlueFlange',R50,{'L2_PipeBlue_Flange'},90},{'PipeBlueHanger',R50,{'L2_PipeHanger_Blue'},90},{'SleeveBlue',R50,{'L2_WallSleeve_Blue'},0},
}
local M3={'F3BigPump','F3MCC','F3Scaffold','F3JibCrane','F3Gantry','F3ToolChest','F3StepLadder','F3GlassCabinet','F3LabBench','F3Turbidimeter','F3SampleSink','F3ControlCab','F3HoseReel','F3JunctionBox','F3GaugeBoard','F3SpillKit','F3TrenchGrate','F3SparesRack','F3Bollard','F3HighBay','F3PipeRack','F3TonCylinders','F3ActValve','F3SampleBottle','F3EyewashWall','F3KeyHook','EmergencyLight_LabN'}
local M5={'BreakerPanel','FuseDisconnect','MainDisconnect','HazardCone','LiftingTrolley','PipeManifold','ScaffoldTower','RepairBarrier','CableReel','WetFloorSign','FixedLadder','WorkPendant','ToolShadowBoard','StoresShelving','GateValve','MotorOnStand','WallTelephone','Toolbox','PipeCouplingShelf','LandingValveSet','AirMain'}
for _,n in M3 do table.insert(D,{n,L3,n,'auto'}) end for _,n in M5 do table.insert(D,{n,L5,n,'auto'}) end
table.insert(D,{'DoorFrame4',L4,'DoorFrame',90}) table.insert(D,{'IsolatorSwitch',L4,'IsolatorSwitch','auto'}) table.insert(D,{'F4Hoist',L4,'F4Hoist',0}) table.insert(D,{'F4HoseReel',L4,'F4HoseReel','auto'})
local miss={} local out={}
local idx={} for _,r in {R50,L3,L4,L5} do idx[r]={} for _,d in r:GetDescendants() do if d:IsA('MeshPart') or d:IsA('Model') then local n=d.Name idx[r][n]=idx[r][n] or {} table.insert(idx[r][n],d) local g=n:gsub('%d+$','') if g~=n and d:IsA('Model') then idx[r][g]=idx[r][g] or {} table.insert(idx[r][g],d) end end end task.wait() end
for _,e in D do
 local parts={} local how=e[3]
 if type(how)=='string' then local m=idx[e[2]][how] m=m and m[1] if m and m:IsA('Model') then for _,p in m:GetDescendants() do if p:IsA('BasePart') and p.Transparency<1 then table.insert(parts,p) end end end
 else local first=idx[e[2]][how[1]] or idx[e[2]][how[1]..'1'] first=first and first[1] if first then parts={first} for i=2,#how do local b,bd for _,q in idx[e[2]][how[i]] or {} do local dd=(q.Position-first.Position).Magnitude if not bd or dd<bd then b,bd=q,dd end end if b then table.insert(parts,b) else table.insert(miss,how[i]) end end end end
 if #parts==0 then table.insert(miss,e[1]) else
  local m=Instance.new('Model') m.Name=e[1]
  if e[4]=='auto' then -- the wall behind it says which way it looks
   local lo,hi for _,p in parts do lo=lo and lo:Min(p.Position) or p.Position hi=hi and hi:Max(p.Position) or p.Position end local c=(lo+hi)/2
   local big for _,p in parts do if not big or p.Size.Magnitude>big.Size.Magnitude then big=p end end c=big.Position
   local rp=RaycastParams.new() rp.FilterType=Enum.RaycastFilterType.Exclude local top=big.Parent while top.Parent and top.Parent:IsA('Model') and not top.Parent.Name:find('^Level') do top=top.Parent end rp.FilterDescendantsInstances={idx[e[2]][how][1]}
   local bd,by=99,0 for _,y in {0,90,180,270} do local v=CFrame.Angles(0,math.rad(y),0):VectorToWorldSpace(Vector3.new(0,0,1)) -- (front=v needs the wall at -v)
    local h=workspace:Raycast(c,-v*9,rp) if h and h.Distance<bd then bd,by=h.Distance,y end end e[4]=-by m:SetAttribute('WallAt',bd) end
  local rot=CFrame.Angles(0,math.rad(e[4]),0) local lo,hi
  local cl={} for _,p in parts do local c=p:Clone() for _,q in c:GetDescendants() do if not q:IsA('SurfaceAppearance') and not q:IsA('SurfaceGui') and not q:FindFirstAncestorOfClass('SurfaceGui') then q:Destroy() end end for k in c:GetAttributes() do c:SetAttribute(k,nil) end for _,t in c:GetTags() do c:RemoveTag(t) end c.Anchored=true c.CanCollide=false c.CanTouch=false c.CanQuery=false c.CFrame=rot*p.CFrame table.insert(cl,c)
   local s=c.Size local cf=c.CFrame local h=Vector3.new(math.abs(cf.RightVector.X)*s.X+math.abs(cf.UpVector.X)*s.Y+math.abs(cf.LookVector.X)*s.Z,math.abs(cf.RightVector.Y)*s.X+math.abs(cf.UpVector.Y)*s.Y+math.abs(cf.LookVector.Y)*s.Z,math.abs(cf.RightVector.Z)*s.X+math.abs(cf.UpVector.Z)*s.Y+math.abs(cf.LookVector.Z)*s.Z)/2
   lo=lo and lo:Min(cf.Position-h) or cf.Position-h hi=hi and hi:Max(cf.Position+h) or cf.Position+h end
  local base=Vector3.new((lo.X+hi.X)/2,lo.Y,(lo.Z+hi.Z)/2) for _,c in cl do c.CFrame=c.CFrame-base c.Parent=m end
  m.WorldPivot=CFrame.new() m:SetAttribute('Box',hi-lo) m.Parent=lib table.insert(out,string.format('%s %.1f,%.1f,%.1f y%d w%.1f',e[1],(hi-lo).X,(hi-lo).Y,(hi-lo).Z,e[4],m:GetAttribute('WallAt') or 0))
 end
end
return table.concat(out,'; ')..'\nMISSING '..table.concat(miss,' ')

end
