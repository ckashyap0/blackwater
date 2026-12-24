--!nonstrict
-- (Nov 25, Ryan: 'connect the wires to the module') THE WIRES IN THE WIRING ROOM BOX (Level 4, Interactables.WirePanel,
-- the BW32 Blender box). Each of the four coloured wires is a real cable on the terminal blocks:
--   Build(panel, false) - not fixed yet: every wire is screwed into its LEFT terminal and hangs loose inside the box,
--                         bare copper at the cut end (never out of the box)
--   Build(panel, true)  - fixed (the Wires job done): every wire runs across into the RIGHT terminal of the same colour
-- Cables are cylinders + ball joints along a sagging curve, in the panel's own space (the floor moves at runtime).
-- Terminal layout = the box's blocks (BW_F4_WireBox.blend): left blocks at x -2.38, right at 1.82 (pivot space).
local Refs=require(script.Parent.FloorRefs)
local M={}
local ROWS={
 {name='Pink',bc='Pink',L=1.33,R=-1.07,z=-1.42},
 {name='Yellow',bc='Bright yellow',L=.53,R=-.27,z=-1.38},
 {name='Blue',bc='Royal blue',L=-.27,R=.53,z=-1.34},
 {name='Red',bc='Bright red',L=-1.07,R=1.33,z=-1.30},
}
local XL,XR=-2.17,1.61 -- the inner faces of the left / right terminal blocks
local THICK=.14
local function bez(a,b,c,d,t) local u=1-t return a*u*u*u+b*3*u*u*t+c*3*u*t*t+d*t*t*t end
local function part(name,col,mat)
 local p=Instance.new('Part');p.Name=name;p.Anchored=true;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false;p.CastShadow=false
 p.BrickColor=BrickColor.new(col);p.Material=mat or Enum.Material.Rubber;p.TopSurface=Enum.SurfaceType.Smooth;p.BottomSurface=Enum.SurfaceType.Smooth
 return p
end
function M.Build(panel,fixed)
 if not panel then return end
 local old=panel:FindFirstChild('Wires');if old then old:Destroy() end
 -- (the old hand-placed loose cables go: these replace them)
 for _,d in panel:GetChildren() do if d:IsA('BasePart') and (d.Name=='Cable' or d.Name=='CableJoint') then d:Destroy() end end
 local pv=panel:GetPivot()
 local f=Instance.new('Folder');f.Name='Wires'
 for i,r in ROWS do
  local a=Vector3.new(XL,r.L,r.z)
  local p0,p1,p2,p3
  if fixed then
   local b=Vector3.new(XR,r.R,r.z)
   local sag=.35+.12*i
   p0,p1,p2,p3=a,a+Vector3.new(1.1,-sag,0),b+Vector3.new(-1.1,-sag,0),b
  else
   -- loose: out of the terminal, then down under its own weight, the cut end resting on the box floor
   local e=Vector3.new(XL+.95+.42*i,-1.63,r.z+.04)
   p0,p1,p2,p3=a,a+Vector3.new(.55,0,0),e+Vector3.new(-.55,.25,0),e
  end
  local N=10;local prev=nil
  for k=0,N do
   local q=pv*bez(p0,p1,p2,p3,k/N)
   if prev then
    local seg=part('Cable',r.bc);seg.Shape=Enum.PartType.Cylinder
    local len=(q-prev).Magnitude
    seg.Size=Vector3.new(len+.02,THICK,THICK)
    seg.CFrame=CFrame.lookAt((q+prev)/2,q)*CFrame.Angles(0,math.pi/2,0)
    seg.Parent=f
   end
   if k>0 and k<N then local j=part('CableJoint',r.bc);j.Shape=Enum.PartType.Ball;j.Size=Vector3.one*THICK;j.CFrame=CFrame.new(q);j.Parent=f end
   prev=q
  end
  -- the end at the terminal: a ferrule into the block
  local fe=part('Ferrule','Medium stone grey',Enum.Material.Metal);fe.Shape=Enum.PartType.Cylinder;fe.Size=Vector3.new(.16,.1,.1)
  fe.CFrame=pv*CFrame.new(a-Vector3.new(.06,0,0))*CFrame.Angles(0,0,0);fe.Parent=f
  if fixed then
   local fe2=fe:Clone();fe2.CFrame=pv*CFrame.new(Vector3.new(XR+.06,r.R,r.z));fe2.Parent=f
  else
   -- bare copper at the cut end
   local tip=part('BareEnd','Copper',Enum.Material.Metal);tip.Shape=Enum.PartType.Cylinder;tip.Size=Vector3.new(.14,.06,.06)
   local q0=pv*bez(p0,p1,p2,p3,.95);local q1=pv*p3
   tip.CFrame=CFrame.lookAt(q1,q1+(q1-q0).Unit)*CFrame.Angles(0,math.pi/2,0)*CFrame.new(.06,0,0);tip.Parent=f
  end
 end
 f.Parent=panel
 panel:SetAttribute('WiresFixed',fixed==true)
 return f
end
------------------------------------------------------------------ the V2 box (R64, C3): worked with the hands
-- Everything is placed from the box's own Ref'd terminals (WireLead1..4 on the left, WirePost1..4 on the right), so no
-- number here has to match the model. The server draws the four wires with Draw; the client draws the wire in a hand.
M.COLOURS={Color3.fromRGB(150,30,24),Color3.fromRGB(34,62,120),Color3.fromRGB(214,150,40),Color3.fromRGB(224,220,206)} -- red, blue, amber, white
local STEPS=10
-- one cable that can be moved: strand.Set(p0,p1,p2,p3) bends it along that curve
function M.Strand(folder,colour)
 local segs,balls={},{}
 for k=1,STEPS do
  local s=part('Cable','White');s.Color=colour;s.Shape=Enum.PartType.Cylinder;segs[k]=s
  if k<STEPS then local j=part('CableJoint','White');j.Color=colour;j.Shape=Enum.PartType.Ball;j.Size=Vector3.one*THICK;balls[k]=j end
 end
 local strand={}
 function strand.Set(p0,p1,p2,p3)
  local prev=p0
  for k=1,STEPS do
   local q=bez(p0,p1,p2,p3,k/STEPS);local len=(q-prev).Magnitude
   if len>1e-4 then
    segs[k].Size=Vector3.new(len+.02,THICK,THICK)
    segs[k].CFrame=CFrame.lookAt((q+prev)/2,q)*CFrame.Angles(0,math.pi/2,0)
   end
   if balls[k] then balls[k].CFrame=CFrame.new(q) end
   prev=q
  end
 end
 function strand.Show()for _,s in segs do s.Parent=folder end;for _,j in balls do j.Parent=folder end end
 function strand.Destroy()for _,s in segs do s:Destroy() end;for _,j in balls do j:Destroy() end end
 return strand
end
-- the box's terminals and its own directions: right as seen from the front, and out of the open front
function M.Terminals(floor)
 local leads,posts={},{}
 for i=1,4 do
  leads[i]=Refs.Find(floor,'WireLead'..i);posts[i]=Refs.Find(floor,'WirePost'..i)
  if not (leads[i] and posts[i]) then return nil end
 end
 local across=posts[1].Position-leads[1].Position;across=Vector3.new(across.X,0,across.Z)
 if across.Magnitude<.1 then return nil end
 local right=across.Unit
 return {leads=leads,posts=posts,right=right,out=right:Cross(Vector3.yAxis)}
end
M.INSET=.35 -- from a terminal's middle to where its wire comes out
-- order[post]=the lead whose letter that post carries; joined[lead]=post; held[lead]=true (that one is in a hand)
function M.Draw(floor,order,joined,held)
 local t=M.Terminals(floor);local box=Refs.Find(floor,'WirePanel');local panel=box and box.Parent
 if not t or not panel then return nil end
 local old=panel:FindFirstChild('Wires');if old then old:Destroy() end
 local f=Instance.new('Folder');f.Name='Wires'
 local right,out,down=t.right,t.out,-Vector3.yAxis
 local floorY=math.huge;for i=1,4 do floorY=math.min(floorY,t.leads[i].Position.Y) end;floorY-=.7
 local count=0
 for i=1,4 do
  local a=t.leads[i].Position+right*M.INSET
  if joined[i] then
   count+=1
   local b=t.posts[joined[i]].Position-right*M.INSET
   local sag=down*(.3+.1*i)+out*(.05*i)
   local s=M.Strand(f,M.COLOURS[i]);s.Set(a,a+right*.9+sag,b-right*.9+sag,b);s.Show()
  elseif not held[i] then
   -- loose: out of the terminal, then down under its own weight, the cut end near the bottom of the box
   local e=a+right*(.55+.3*i);e=Vector3.new(e.X,floorY,e.Z)+out*.05
   local s=M.Strand(f,M.COLOURS[i]);s.Set(a,a+right*.5,e-right*.4-down*.25,e);s.Show()
   local tip=part('BareEnd','Copper',Enum.Material.Metal);tip.Shape=Enum.PartType.Cylinder;tip.Size=Vector3.new(.14,.06,.06)
   tip.CFrame=CFrame.lookAt(e,e+right)*CFrame.Angles(0,math.pi/2,0)*CFrame.new(.06,0,0);tip.Parent=f
  end
  -- a coloured sleeve on both blocks of a pair
  for _,e in {{t.leads[i],right,M.COLOURS[i]},{t.posts[i],-right,M.COLOURS[order[i]]}} do
   local sl=part('Sleeve','White');sl.Color=e[3];sl.Shape=Enum.PartType.Cylinder;sl.Size=Vector3.new(.22,THICK*1.5,THICK*1.5)
   sl.CFrame=CFrame.lookAt(e[1].Position+e[2]*(M.INSET-.1),e[1].Position+e[2])*CFrame.Angles(0,math.pi/2,0);sl.Parent=f
  end
  -- the letter on the blank tag beside each right-hand block (WireTag<n> > SurfaceGui > Letter)
  local tag=Refs.Find(floor,'WireTag'..i);local letter=tag and tag:FindFirstChild('Letter',true)
  if letter and letter:IsA('TextLabel') then letter.Text=string.sub('ABCD',order[i],order[i]) end
 end
 f.Parent=panel;panel:SetAttribute('WiresFixed',count==4)
 return f
end
return M
