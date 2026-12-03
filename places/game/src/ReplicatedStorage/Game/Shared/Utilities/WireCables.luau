--!nonstrict
-- (Nov 25, Ryan: 'connect the wires to the module') THE WIRES IN THE WIRING ROOM BOX (Level 4, Interactables.WirePanel,
-- the BW32 Blender box). Each of the four coloured wires is a real cable on the terminal blocks:
--   Build(panel, false) - not fixed yet: every wire is screwed into its LEFT terminal and hangs loose inside the box,
--                         bare copper at the cut end (never out of the box)
--   Build(panel, true)  - fixed (the Wires job done): every wire runs across into the RIGHT terminal of the same colour
-- Cables are cylinders + ball joints along a sagging curve, in the panel's own space (the floor moves at runtime).
-- Terminal layout = the box's blocks (BW_F4_WireBox.blend): left blocks at x -2.38, right at 1.82 (pivot space).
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
return M
