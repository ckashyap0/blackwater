-- Measured from the collision treads, relative to ElevatorDock. No per-frame scene scans.
local M={}
local V=Vector3.new
local function ramp(x)
 x=math.clamp(x,0,1)
 return x*x*(3-2*x)
end
-- Pathfinding can interpolate a ramp through several risers at once.
-- Retain the route X/Z. Only snap the hunter inside the two stair corridors.
function M.Ground(pos,offset)
 local p=pos-offset
 local y
 if math.abs(p.X)<9.85 and p.Z>=-108 and p.Z<=-78 then
  y=math.clamp(-292+(p.Z+104)*.5,-292.5,-280)
 elseif math.abs(p.X)<3 and p.Z>=-252 and p.Z<=-227.5 then
  y=math.clamp(-292-(p.Z+230.625)*.6,-292.5,-280.75)
 end
 if not y or math.abs(p.Y-y)>5 then return pos end
 return V(pos.X,offset.Y+y,pos.Z)
end
function M.Surface(pos,yaw,offset)
 local p=pos-offset
 local gallery=p.Z < -180
 local grade=gallery and .6 or .5
 local sign=gallery and -1 or 1
 local start=gallery and -230.625 or -104
 local length=(gallery and 11.25 or 12)/grade
 local along=(p.Z-start)*sign
 local y=-292+math.clamp(along,0,length)*grade
 local blend=ramp((along+1.7)/3.4)*ramp((length-along+1.7)/3.4)
   *ramp(((gallery and 3.6 or 10.5)-math.abs(p.X))/.65)*ramp((2.6-math.abs(p.Y-y))/1.6)
 if blend<=0 then return CFrame.new(pos)*CFrame.Angles(0,yaw,0),0 end
 local slope=grade*blend*sign
 local fwd=-math.cos(yaw)*slope
 local right=-math.sin(yaw)*slope
 local h=pos.Y+(offset.Y+y+grade*.38-pos.Y)*blend
 local root=CFrame.new(pos.X,h,pos.Z)*CFrame.Angles(0,yaw,0)*CFrame.Angles(math.atan(fwd),0,math.atan(right))
 return root,math.clamp(fwd*2,0,1)
end
-- Retiming inside the server's .9 second drop. No change to the camera or simulation.
function M.Fall(t)
 if t<=.25 then return t end
 if t<=.52 then return .25+(t-.25)*.24 end
 if t>=.74 then return .55+(t-.74) end
 local x=(t-.52)/.22
 return .3148+.0528*x+.1824*x*x
end
return M