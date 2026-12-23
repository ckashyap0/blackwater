-- R56, Edit, READ ONLY: four player-height sides of each job machine (y +150 for Play)
local L=workspace.BlackwaterAuthoring.Level4 local out={}
local function V(p) return p:IsA('BasePart') and p.Transparency<.9 end
local list={MainControlDesk=1,BreakerBank=1,WirePanel=1,UploadTerminal=1,RadioSet=1,CardReader=1,ServerDoor=1,Keycard=1,RebootConsole=1}
local rp=RaycastParams.new() rp.FilterType=Enum.RaycastFilterType.Exclude
local function ray(o,d,ex) local f=table.clone(ex) for _=1,14 do rp.FilterDescendantsInstances=f local h=workspace:Raycast(o,d,rp) if not h then return nil end if V(h.Instance) then return h end table.insert(f,h.Instance) end end
local info={}
for k in list do local m=L.Interactables:FindFirstChild(k)
 local mn,mx=Vector3.one*1e9,-Vector3.one*1e9
 for _,p in m:GetDescendants() do if V(p) and p.Size.Magnitude<25 then mn=mn:Min(p.Position-p.Size/2) mx=mx:Max(p.Position+p.Size/2) end end
 local c,s=(mn+mx)/2,mx-mn if c.Y>-122 then c=Vector3.new(c.X,-125.5,c.Z) end
 table.insert(info,k..' '..tostring(c)..' '..tostring(s))
 for n,d in {N=Vector3.new(0,0,-1),S=Vector3.new(0,0,1),E=Vector3.new(1,0,0),W=Vector3.new(-1,0,0),NE=Vector3.new(.7,0,-.7),SW=Vector3.new(-.7,0,.7),SE=Vector3.new(.7,0,.7),NW=Vector3.new(-.7,0,-.7)} do
  for _,dist in {math.max(s.X,s.Z)*.75+4,math.max(s.X,s.Z)*.5+2.5} do
   local cam=Vector3.new(c.X,-125,c.Z)+d*dist local t=c-cam local h=ray(cam,t,{m}) local dn=ray(cam,Vector3.new(0,-8,0),{}) local tight=false
   for _,w in {Vector3.xAxis,-Vector3.xAxis,Vector3.zAxis,-Vector3.zAxis} do if ray(cam,w*.7,{}) then tight=true end end
   if (not h or h.Distance>=t.Magnitude-1.5) and dn and not tight then table.insert(out,{id='M_'..k..'_'..n,cam={cam.X,cam.Y+150,cam.Z},at={c.X,c.Y+150,c.Z}}) break end end end end
print(table.concat(info,'\n'))
return game:GetService('HttpService'):JSONEncode({info=info,v=out})
