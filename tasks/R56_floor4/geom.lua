-- R56, Edit, READ ONLY. Floating/sunk props, overlapping props, invisible blockers with nothing visible near them.
local L=workspace.BlackwaterAuthoring.Level4
local box={Circulation=1,BreakRoom=1,StoreRoom=1,SupervisorOffice=1,MonitoringRoom=1,LockerRoom=1,CoreRoom=1,ControlRoom=1,ServerRoom=1,WiringRoom=1,RecordsOffice=1,CorridorServices=1,CoreSurrounds=1}
local function fold(u) return u:IsA('Folder') or box[u.Name]~=nil end
local function V(p) return p:IsA('BasePart') and p.Transparency<.9 end
local function ext(p) local c,s=p.CFrame,p.Size return Vector3.new(math.abs(c.RightVector.X)*s.X+math.abs(c.UpVector.X)*s.Y+math.abs(c.LookVector.X)*s.Z,math.abs(c.RightVector.Y)*s.X+math.abs(c.UpVector.Y)*s.Y+math.abs(c.LookVector.Y)*s.Z,math.abs(c.RightVector.Z)*s.X+math.abs(c.UpVector.Z)*s.Y+math.abs(c.LookVector.Z)*s.Z)/2 end
local items={}
local function walk(o,path) for _,m in o:GetChildren() do if fold(m) then walk(m,path..'.'..m.Name) elseif m:IsA('Model') or m:IsA('BasePart') then
 local mn,mx=Vector3.one*1e9,-Vector3.one*1e9 local n=0 local hid,hidc=0,0 local cmn,cmx=Vector3.one*1e9,-Vector3.one*1e9
 for _,p in (m:IsA('BasePart') and {m} or m:GetDescendants()) do if p:IsA('BasePart') then local e=ext(p) if V(p) then n+=1 mn=mn:Min(p.Position-e) mx=mx:Max(p.Position+e) else hid+=1 end if p.CanCollide then hidc+=1 cmn=cmn:Min(p.Position-e) cmx=cmx:Max(p.Position+e) end end end
 table.insert(items,{m=m,path=path..'.'..m.Name,mn=mn,mx=mx,n=n,hid=hid,col=hidc,cmn=cmn,cmx=cmx}) end end end
walk(L.Dressing,'Dressing') walk(L.Interactables,'Interactables') walk(L.Dressing_Nov26,'Nov26') task.wait()
local rp=RaycastParams.new() rp.FilterType=Enum.RaycastFilterType.Exclude
local out={'ITEMS '..#items}
local hidT,colOnly=0,0
for i,it in items do hidT+=it.hid
 if it.n==0 then if it.col>0 then colOnly+=1 local s=it.cmx-it.cmn table.insert(out,string.format('GHOST %s col %s at %s',it.path,tostring(s),tostring((it.cmn+it.cmx)/2))) end
 else
  local s=it.mx-it.mn
  -- support below
  if it.mn.Y<-118 and not it.path:find('Conduit') and not it.path:find('Wires') then local best=1e9
   for _,q in {{0,0},{.35,.35},{-.35,.35},{.35,-.35},{-.35,-.35}} do local o=Vector3.new((it.mn.X+it.mx.X)/2+q[1]*s.X,it.mn.Y+.6,(it.mn.Z+it.mx.Z)/2+q[2]*s.Z)
    local f={it.m} for _=1,8 do rp.FilterDescendantsInstances=f local h=workspace:Raycast(o,Vector3.new(0,-14,0),rp) if not h then break end if V(h.Instance) then best=math.min(best,it.mn.Y-h.Position.Y) break end table.insert(f,h.Instance) end end
   it.gap=best
   if best>.06 or best<-.12 then table.insert(out,string.format('GAP %.2f %s y %.2f size %.1f,%.1f,%.1f',best,it.path,it.mn.Y,s.X,s.Y,s.Z)) end end
  -- collision box against the picture
  if it.col>0 then local a=(it.cmn-it.mn) local b=(it.mx-it.cmx) local big=math.max(-a.X,-a.Z,-b.X,-b.Z) if big>.6 then table.insert(out,string.format('COLWIDER %.1f %s vis %s col %s',big,it.path,tostring(s),tostring(it.cmx-it.cmn))) end
  elseif s.Magnitude>4 and it.mn.Y<-126 and it.mx.Y>-128 then table.insert(out,'NOCOLLIDE '..it.path..' '..tostring(s)) end end
 if i%60==0 then task.wait() end end
for i=1,#items do local a=items[i] if a.n>0 then for j=i+1,#items do local b=items[j] if b.n>0 then
 local lo,hi=a.mn:Max(b.mn),a.mx:Min(b.mx) local d=hi-lo if d.X>.12 and d.Y>.12 and d.Z>.12 then local v=d.X*d.Y*d.Z if v>.25 and not (a.path..b.path):find('Conduit') and not (a.path..b.path):find('Brackets') and not (a.path..b.path):find('CableTray') then
 table.insert(out,string.format('OVER %.2f,%.2f,%.2f %s | %s',d.X,d.Y,d.Z,a.path,b.path)) end end end end end if i%40==0 then task.wait() end end
table.insert(out,'HIDDEN parts '..hidT..' ghosts with collision '..colOnly)
return table.concat(out,'\n')
