--!nonstrict
-- F3Struct (Ryan's agent, Dec 25). EDIT-TIME TOOL. Puts the Blender structure models of Floor 3 (stairs, pipes, beams,
-- frames, copings, brackets) where the old block parts stand. Old parts that collide stay as invisible colliders
-- (attribute F3Hid = old transparency); the rest go to ServerStorage.BackupF3_Ryan.Struct with their old parent.
--   T.Run({'Stairs','Pipes'})  -> report.   T.Restore() puts everything back.
local T={}
local SS=game:GetService('ServerStorage') local CS=game:GetService('CollectionService')
local L=workspace.BlackwaterAuthoring.Level3
local kit=SS.BW_ModelKit_F3_ryan
-- min/max of each mesh in its own model frame (from the Blender export)
T.Box={
 GrandStairA={{-11.13,-0.02,-0.33},{11.13,9.7,12.04}},
 GrandStairB={{-11.13,0.0,-0.04},{11.13,15.7,12.04}},
 GalleryStairR={{-3.55,-5.5,-10.0},{3.55,9.56,10.25}},
 PitStairR={{-1.98,0.0,-5.7},{1.98,11.07,5.1}},
 BeamSegR={{-12.5,-0.6,-0.3},{12.5,0.6,0.3}},
 JoistR={{-0.21,-0.7,-7.0},{0.21,0.0,7.0}},
 ColumnR={{-1.02,0.0,-0.75},{1.02,10.02,0.75}},
 DoorFrameS={{-4.19,0.0,-0.72},{4.19,10.44,0.72}},
 DoorFrameL={{-5.19,0.0,-0.72},{5.19,12.19,0.72}},
 CopingR={{-7.49,-0.12,-1.02},{7.49,0.25,0.95}},
 PipeSegR={{-8.01,-1.03,-1.03},{8.01,1.03,1.03}},
 PipeElbowR={{-0.52,-0.52,-0.51},{1.54,1.54,0.51}},
 ClampR={{-0.09,-0.35,-0.4},{0.09,0.35,0.4}},
 CeilPlateR={{-0.25,-0.07,-0.25},{0.25,0.03,0.25}},
 WallArmR={{-1.6,-0.77,-0.35},{1.6,0.33,0.35}},
 LureStandR={{-1.13,0.0,-0.51},{0.52,2.34,0.91}},
 SwitchPostR={{-0.47,0.0,-0.47},{0.47,6.2,0.47}},
 RiserR={{-0.4,-8.0,-1.04},{0.4,8.0,0.54}},
 RosterFrameR={{-1.83,-1.57,-0.35},{1.83,1.53,0.11}},
 LabWindowR={{-20.3,-5.08,-1.03},{20.3,5.0,1.03}},
 BoothWindowR={{-1.88,-1.88,-0.7},{1.88,1.88,0.7}},
 HatchCurbR={{-1.87,-0.92,-1.87},{1.87,0.26,1.87}},
 BundCurbR={{-5.0,0.0,-0.5},{5.0,1.55,0.5}},
}
local function V(t)return Vector3.new(t[1],t[2],t[3])end
local function has(n)return kit:FindFirstChild('BW5_'..n)~=nil end
local function path(s)local n=L for w in s:gmatch('[^%.]+')do n=n and n:FindFirstChild(w)end return n end
local function home(at)local m=at:FindFirstChild('F3Struct')if not m then m=Instance.new('Model')m.Name='F3Struct'm:SetAttribute('PlacedBy','claude56')m.Parent=at end return m end
function T.Put(name,cf,scale,at,tint)
 local b=T.Box[name]local k=kit:FindFirstChild('BW5_'..name)if not(b and k)then return nil end
 local lo,hi=V(b[1]),V(b[2])scale=scale or Vector3.one
 local p=k:Clone()p.Size=(hi-lo)*scale p.CFrame=cf*CFrame.new((lo+hi)/2*scale)p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false
 p.RenderFidelity=Enum.RenderFidelity.Automatic p.CollisionFidelity=Enum.CollisionFidelity.Box
 p:SetAttribute('F3New',true)p:SetAttribute('PlacedBy','claude56')
 local s=p:FindFirstChildOfClass('SurfaceAppearance')if s and tint then s.Color=tint end
 p.Parent=home(at)return p
end
local bk=SS:FindFirstChild('BackupF3_Ryan')
local st=bk:FindFirstChild('Struct')or Instance.new('Folder')st.Name='Struct'st.Parent=bk
local function live(p)return #CS:GetTags(p)>0 or p:GetAttribute('Ref')~=nil end
function T.Off(p,keep)
 if p:GetAttribute('F3Hid')~=nil then return end
 if keep or p.CanCollide or live(p)then p:SetAttribute('F3Hid',p.Transparency)p:SetAttribute('F3Shadow',p.CastShadow)p.Transparency=1 p.CastShadow=false
 else local v=Instance.new('ObjectValue')v.Name=p.Name v.Value=p.Parent v.Parent=st p.Parent=v end
end
function T.Restore()
 for _,m in L:GetDescendants()do if m.Name=='F3Struct'and m:GetAttribute('PlacedBy')=='claude56'then m:Destroy()end end
 for _,p in L:GetDescendants()do local h=p:GetAttribute('F3Hid')if h~=nil then p.Transparency=h p.CastShadow=p:GetAttribute('F3Shadow')p:SetAttribute('F3Hid',nil)p:SetAttribute('F3Shadow',nil)end end
 for _,v in st:GetChildren()do for _,p in v:GetChildren()do p.Parent=v.Value end v:Destroy()end
end
local function on(p)return p:IsA('BasePart')and p.Transparency<1 and p:GetAttribute('F3Hid')==nil and not p:GetAttribute('F3New')end
local Y90=CFrame.Angles(0,math.pi/2,0)
local R={}
function R.Stairs()
 if not(has'GrandStairA'and has'GrandStairB'and has'GalleryStairR'and has'PitStairR')then return 'missing kit'end
 local g=path('01_Shell.GrandStair')if g:FindFirstChild('F3Struct')then return 'already'end
 T.Put('GrandStairA',CFrame.new(0,-292.5,-104.5),nil,g)T.Put('GrandStairB',CFrame.new(0,-292.5,-92.5),nil,g)
 for _,p in g:GetChildren()do if on(p)then T.Off(p)end end
 local k=path('00_Kept.Stairs')T.Put('GalleryStairR',CFrame.new(0,-287,-240),nil,k)
 for _,p in k:GetChildren()do if on(p)and(p.Name=='GalleryStep'or p.Name:find('^Stair'))then T.Off(p)end end
 local q=path('01_Shell.PumpPit.PitStair')T.Put('PitStairR',CFrame.new(52.17,-300,-155),nil,q)
 for _,p in q:GetChildren()do if on(p)then T.Off(p)end end
 return 4
end
function R.Mezz()
 local m=path('01_Shell.Mezzanine')local n=0 if m:FindFirstChild('F3Struct')or not(has'BeamSegR'and has'ColumnR'and has'JoistR')then return 'skip'end
 for _,p in m:GetChildren()do if on(p)then
  if p.Name=='Beam'then for i=0,11 do T.Put('BeamSegR',CFrame.new(-137.5+25*i,p.Position.Y,p.Position.Z),nil,m)n+=1 end T.Off(p,true)
  elseif p.Name=='Column'then T.Put('ColumnR',CFrame.new(p.Position.X,-292.5,p.Position.Z),nil,m)n+=1 T.Off(p,true)
  elseif p.Name=='BasePlate'then T.Off(p,true)end end end
 for i=0,23 do local x=-143.75+12.5*i for _,z in{-272.35,-257.65}do T.Put('JoistR',CFrame.new(x,-281.25,z),nil,m)n+=1 end end
 return n
end
function R.Frames()
 local n=0 for _,p in L['01_Shell']:GetDescendants()do if p:IsA('BasePart')and p.Name=='Threshold'and p.Parent.Name=='DoorFrame'and on(p)then
  local big=math.max(p.Size.X,p.Size.Z)>8.5 local floor=big and -292.5 or -280
  if T.Put(big and'DoorFrameL'or'DoorFrameS',CFrame.new(p.Position.X,floor,p.Position.Z)*(p.Size.Z>p.Size.X and Y90 or CFrame.identity),nil,p.Parent)then n+=1 T.Off(p,true)
   for _,j in p.Parent:GetChildren()do if on(j)and(j.Name=='FrameJamb'or j.Name=='FrameHead')and(j.Position-p.Position).Magnitude<14 then T.Off(j,true)end end end end end
 return n
end
function R.Coping()
 local n=0 if not has'CopingR'then return 'skip'end
 for _,b in path('01_Shell.Beds'):GetChildren()do local c=b:FindFirstChild('Water')if c then for _,p in b:GetChildren()do if p.Name=='Coping'and on(p)then
  local lx=p.Size.X>p.Size.Z local len=lx and p.Size.X or p.Size.Z local k=math.max(1,math.round(len/15))
  local to=c.Position-p.Position to=lx and Vector3.new(0,0,math.sign(to.Z))or Vector3.new(math.sign(to.X),0,0)
  local base=CFrame.lookAlong(p.Position,to)
  for i=1,k do T.Put('CopingR',base*CFrame.new(-len/2+len/k*(i-.5),0,0),Vector3.new(len/k/15,1,1),b)n+=1 end T.Off(p,true)end end end end
 return n
end
local function c3(a,b,c)return Color3.fromRGB(a,b,c)end
local function tint(p)local v=p.MaterialVariant
 if v=='BW3_PipeBlue'then return c3(74,108,150)elseif v=='BW5_P_PaintRed'then return c3(168,58,48)elseif v=='BW5_P_PaintYellow'then return c3(206,160,58)
 elseif v:find('Galv')then return c3(176,181,184)elseif p.Color.B<.8 and p.Color.R>.8 then return c3(184,173,148)end return c3(160,170,166)end
T.Tint=tint
function R.Pipes()
 local n=0 if not(has'PipeSegR'and has'PipeElbowR')then return 'skip'end
 local all=L:GetDescendants()
 for _,p in all do if p:IsA('Part')and p.Shape==Enum.PartType.Cylinder and(p.Name=='Run'or(p.Name=='Pipe'and p.Parent.Name=='PipeRuns'))and on(p)then
  local len,r=p.Size.X,p.Size.Y/2 local k=math.max(1,math.round(len/16))
  for i=1,k do if T.Put('PipeSegR',p.CFrame*CFrame.new(-len/2+len/k*(i-.5),0,0),Vector3.new(len/k/16,r,r),p.Parent,tint(p))then n+=1 end end T.Off(p)
  if n%60==0 then task.wait()end end end
 for _,p in all do if p:IsA('MeshPart')and p.Name:find('^RailElbow90')and on(p)and p.Size.X>.7 then
  local s=p.Size.X/2 -- old box 2 x 2 x 1 centred on (1,1) of the bend
  if T.Put('PipeElbowR',p.CFrame*CFrame.new(-.5*s,-.5*s,0),Vector3.new(s,s,p.Size.Z),p.Parent,tint(p))then n+=1 T.Off(p)end end end
 return n
end
function R.Small()
 local n=0 for i,p in L:GetDescendants()do if on(p)then local q=p.Parent
  if p.Name=='Bracket'and q.Name=='PipeRuns'then local out=p.Position.X>0 and CFrame.identity or CFrame.Angles(0,math.pi,0)
   if T.Put('WallArmR',CFrame.new(p.Position)*out,nil,q)then n+=1 T.Off(p)end
  elseif p.Name=='HangerClamp'and p:IsA('MeshPart')then if T.Put('ClampR',p.CFrame,Vector3.new(1,p.Size.Y/.7,p.Size.Z/.8),q)then n+=1 T.Off(p)end
  elseif p.Name=='HangerPlate'and p.Size.X<.2 and p.Size.Y>.4 then if T.Put('CeilPlateR',CFrame.new(p.Position),nil,q)then n+=1 T.Off(p)end
  elseif p.Name=='Curb'and q.Name=='Bund'and has'BundCurbR'then local lx=p.Size.X>p.Size.Z local len=lx and p.Size.X or p.Size.Z local k=math.max(1,math.round(len/10))
   local b=CFrame.new(p.Position.X,p.Position.Y-p.Size.Y/2,p.Position.Z)*(lx and CFrame.identity or Y90)
   for i=1,k do T.Put('BundCurbR',b*CFrame.new(-len/2+len/k*(i-.5),0,0),Vector3.new(len/k/10,p.Size.Y/1.5,1),q)n+=1 end T.Off(p,true)
  elseif p.Name=='CurbCap'and q.Name=='Bund'and has'BundCurbR'then T.Off(p)end end
  if i%6000==0 then task.wait()end end
 return n
end
function R.Extra()
 local n=0 local r45=path('15_R45')
 for _,m in r45:GetChildren()do local b,bulb=m:FindFirstChild('Base'),m:FindFirstChild('Bulb')if b and bulb and m.Name~='HatchLamp'and on(b)then -- (the hatch lamp post is Chinmay's)
  if T.Put('LureStandR',CFrame.new(b.Position-Vector3.new(0,b.Size.Y/2,0)),nil,m)then n+=1 for _,p in m:GetDescendants()do if on(p)and p~=bulb then T.Off(p)end end end end end
 -- (17_Anomalies.B.HatRail stays: F3Beats.Hats moves its pins and hats one by one)
 local rs=path('17_Anomalies.B.PlantRemembers.Risers')
 for _,m in rs:GetChildren()do local p,s=m:FindFirstChild('Pipe'),m:FindFirstChild('Stem')if p and s and on(p)then
  local d=(s.Position-p.Position)*Vector3.new(1,0,1)if T.Put('RiserR',CFrame.lookAlong(p.Position,d.Unit),nil,m)then n+=1 for _,q in m:GetDescendants()do if on(q)then T.Off(q)end end end end end
 local rb=path('17_Anomalies.E.RosterBoard')local f=rb:FindFirstChild('Felt')if f and rb:FindFirstChild('FrameTop')and on(rb.FrameTop)then
  if T.Put('RosterFrameR',f.CFrame,nil,rb)then n+=1 for _,k in{'FrameTop','FrameBot','FrameL','FrameR','Ledge'}do T.Off(rb[k])end end end
 local h=path('01_Shell.Hall')if on(h.LabWindowSill)and T.Put('LabWindowR',CFrame.new(h.LabWindowGlass.Position),nil,h)then n+=1 T.Off(h.LabWindowSill,true)end
 local bo=r45.Booth if on(bo.BoothWindowFrame)and T.Put('BoothWindowR',CFrame.new(bo.BoothWindow.Position),nil,bo)then n+=1 for _,p in bo:GetChildren()do if p.Name=='BoothWindowFrame'then T.Off(p)end end end
 return n
end
-- pieces that Floor 5 already has: lift surround, ducts, ladder, collars, flanges
local M=nil
local function lib(n)if not M then local c=SS.ArtTools.F3Redo:Clone()c.Parent=SS.ArtTools M=require(c)c:Destroy()end return M.Kit(n)end
function T.Clone(src,cf,size,at)
 local p=src:Clone()for _,c in p:GetChildren()do if not c:IsA('SurfaceAppearance')then c:Destroy()end end
 for a in p:GetAttributes()do p:SetAttribute(a,nil)end for _,t in p:GetTags()do p:RemoveTag(t)end
 p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false p.Transparency=0 p.CastShadow=true p.Size=size p.CFrame=cf p:SetAttribute('F3New',true)p:SetAttribute('PlacedBy','claude56')p.Parent=home(at)return p
end
function R.Reuse()
 local n=0 local wc,ds,lad=lib('WallCollar'),lib('DuctSection'),lib('FixedLadder')local fl
 local all=L:GetDescendants()
 for _,p in all do if p.Name=='Flange'and p:IsA('MeshPart')and p.Transparency<1 and p:FindFirstChildOfClass('SurfaceAppearance')then fl=p break end end
 for i,p in all do if on(p)and p:IsA('Part')then local q=p.Parent
  if p.Shape==Enum.PartType.Cylinder and p.Size.X<.5 and(p.Name=='Flange'or p.Name=='ClampRing')and p.Size.Y>.4 and fl then T.Clone(fl,p.CFrame,Vector3.new(math.max(p.Size.X,.16),p.Size.Y,p.Size.Z),q)T.Off(p)n+=1
  elseif p.Shape==Enum.PartType.Cylinder and p.Size.X<.5 and(p.Name=='FloorCollar'or p.Name=='WallCollar'or p.Name=='RoofCollar')and wc then T.Clone(wc,p.CFrame,p.Size,q)T.Off(p)n+=1
  elseif p.Name=='Duct'or p.Name=='DuctRiser'then local s=p.Size local len=math.max(s.X,s.Y,s.Z)
   local a,w,h=nil,nil,nil if s.X==len or(p.Name=='Duct'and s.X>s.Y and s.X>s.Z)then a=CFrame.Angles(0,math.pi/2,0)w,h,len=s.Z,s.Y,s.X elseif s.Y==len or p.Name=='DuctRiser'then a=CFrame.Angles(math.pi/2,0,0)w,h,len=s.X,s.Z,s.Y else a=CFrame.identity w,h=s.X,s.Y end
   if p.Name=='DuctRiser'then a=CFrame.Angles(math.pi/2,0,0)w,h,len=s.X,s.Z,s.Y end
   local k=math.max(1,math.round(len/8))local base=p.CFrame*a
   for j=1,k do T.Clone(ds,base*CFrame.new(0,0,-len/2+len/k*(j-.5)),Vector3.new(w,h,len/k),q)n+=1 end T.Off(p)
  elseif(p.Name=='DuctBand'or p.Name=='Seam')and(q.Name=='Services'or q.Name=='DuctRun')then T.Off(p)end end end
 local ll=path('01_Shell.LiftLanding')local src=workspace.BlackwaterAuthoring.Level5:FindFirstChild('LiftSurround',true)
 if src and ll:FindFirstChild('LandingLintel')and on(ll.LandingLintel)then
  local hd,jb=src:FindFirstChild('LiftSurroundHead',true),src:FindFirstChild('LiftSurroundJamb',true)
  for _,p in ll:GetChildren()do if p.Name=='LandingJamb'then T.Clone(jb,CFrame.new(p.Position)*jb.CFrame.Rotation,Vector3.new(.9,p.Size.Y,.7),ll)T.Off(p,true)n+=1 elseif p.Name=='LandingLintel'then T.Clone(hd,CFrame.new(p.Position)*hd.CFrame.Rotation,Vector3.new(17.45,4.02,1.56),ll)T.Off(p,true)n+=1 end end end
 local hl=path('01_Shell.Chamber.HatchLadder')local rail=hl:FindFirstChild('LadderRail')if rail and on(rail)and lad then local so for _,d in path('01_Shell.Chamber'):GetDescendants()do if d.Name=='Standoff'then so=d break end end
  local z=rail.Position.Z local back=(so and so.Position.Z<z)and -1 or 1 local dep=so and math.abs(so.Position.Z-z)+so.Size.Z/2+.08 or .6
  T.Clone(lad,CFrame.new(0,rail.Position.Y,z-back*.08+back*dep/2)*CFrame.Angles(0,back<0 and math.pi or 0,0),Vector3.new(2.06,rail.Size.Y,dep),hl)n+=1
  for _,p in path('01_Shell.Chamber'):GetDescendants()do if on(p)and(p.Name=='LadderRail'or p.Name=='Rung'or p.Name=='Standoff')then T.Off(p)end end end
 return n
end
function T.Run(list)local o={}for _,k in list do o[#o+1]=k..' '..tostring(R[k]())task.wait()end return table.concat(o,', ')end
return T
