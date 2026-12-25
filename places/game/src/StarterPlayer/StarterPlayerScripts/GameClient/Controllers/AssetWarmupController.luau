--!nonstrict
-- NO POP-IN. Layers that keep models and textures from appearing late when you turn or look up:
--  1. every floor (and the yard, shaft and lift) is authored with ModelStreamingMode = Persistent,
--     so its parts reach this client as soon as the floor exists and are never streamed out;
--  2. every MeshPart 6+ studs uses RenderFidelity = Precise (no low-detail stand-in swapped in by
--     distance or angle; small props stay Automatic to keep phones fast);
--  3. (Dec 22, Ryan: 'when I join the models still load') this controller loads a place BEFORE you see it, from
--     ReplicatedStorage.BW_WarmHolders (tiny copies of every mesh and surface, made by ArtTools.WarmHolders):
--       meshes   PreloadAsync on the MeshPart itself (a mesh id string never loads), several batches at once, failures
--                asked for again;
--       surfaces what the renderer draws is a surface's TexturePack, not its four maps, and PreloadAsync does not load
--                packs. They load when something in the world uses them, so the tiny copies stand under the ground
--                below you until the real floor is there. The pack ids are only ever read here, never preloaded (that
--                fails and marks them failed).
--     Order: where you start (yard and lift), then the next floor down, then on floor N floor N-1.
--     The loading screen and the black before the arrival drive wait for EHWarmReady (each with its own time limit,
--     so a bad connection can never hang the game).
--     (R65, Dec 25) That wait covers only what the drive shows big: copies with attribute S (biggest apparent size in
--     radians on the drive's camera path, stamped by tools/studio/r65/drive_size.luau) of FRONT or more. They load
--     first, the rest of the yard and then the lift follow. With no S on the copies all works as before.
-- (R51) the shadow budget that lived here moved to LightingTiersController (one owner for Light.Shadows).
local ContentProvider=game:GetService('ContentProvider')
local ReplicatedStorage=game:GetService('ReplicatedStorage')
local RunService=game:GetService('RunService')
local Scope=require(ReplicatedStorage.Game.Shared.Utilities.CleanupScope)
local Controller={};Controller.__index=Controller
local WORKERS,BATCH=8,16
local CALL_TIMEOUT=15  -- a batch with no answer for this long counts as failed
local TRIES=4          -- per item, with a growing pause between
local QUIET=2
local PACK_LIMIT=40    -- seconds a stage waits for its surfaces before moving on
-- (Dec 23, Ryan: 'I saw grey textures for a few seconds, this should never happen') see _FloorReady / _Fallback
local IMAGE_TRIES=2    -- a loose picture that is refused stays refused: never hold a place up for it
local READY_LIMIT=18   -- seconds a floor may keep the lift doors shut (the server's own limit is FloorReadyGate.LIMIT)
local FRONT=.4         -- radians: what looks at least this big from the drive must be there before it starts
local SECOND=.2        -- then these, in the order the drive reaches them (attribute T), so the far end of the road comes last
local NEXT_AFTER=3     -- seconds after a floor is ready before the one below starts loading
function Controller.new(player)return setmetatable({Name='AssetWarmupController',Dependencies={},_player=player,_seen={},_warmed=setmetatable({},{__mode='k'}),_stage={},_queue={},_live={},_stood={},_meshes={},_front={},_second={},_alive=true},Controller)end
local function group(h)local s=h:GetAttribute('S') or 0;return s>=FRONT and 1 or s>=SECOND and 2 or 3 end
-- loading order of two copies: group 1 biggest first, group 2 as the drive reaches it, the rest nearest first
local function before(a,b)
 local x,y=group(a),group(b);if x~=y then return x<y end
 local k,sign=x==1 and 'S' or x==2 and 'T' or 'D',x==1 and -1 or 1
 local none=x==1 and 0 or 1e6
 return sign*(a:GetAttribute(k) or none)<sign*(b:GetAttribute(k) or none)
end
function Controller:Init()self._scope=Scope.new()end
-- everything that is not a mesh or a surface: sounds, particles, beams, old-style meshes, decals, images
local PROPS={
 MeshPart={'MeshId','TextureID'},Decal={'Texture'},Texture={'Texture'},
 SpecialMesh={'MeshId','TextureId'},ImageLabel={'Image'},ImageButton={'Image'},ParticleEmitter={'Texture'},
 Beam={'Texture'},Trail={'Texture'},Sound={'SoundId'},
}
function Controller:_Collect(root,list)
 local function take(inst)
  local p=PROPS[inst.ClassName];if not p then return end
  for _,k in p do
   local ok,v=pcall(function()return inst[k] end)
   -- (the instance itself is preloaded, not the id string: a bare id is fetched as an image, which
   -- fails for meshes and sounds)
   if ok and type(v)=='string' and v~='' and not self._seen[v] then self._seen[v]=true;if list[#list]~=inst then table.insert(list,inst) end end
  end
 end
 take(root)
 for _,d in root:GetDescendants()do take(d) end
end
local function status(id)local ok,s=pcall(function()return ContentProvider:GetAssetFetchStatus(id)end);return ok and s or nil end
-- one batch; returns the items that did not arrive. Each one is judged by its own fetch status (the call's result
-- reports failures for images that did load). Never hangs: gives up after CALL_TIMEOUT.
local function idOf(it)return type(it)=='string' and it or (it:IsA('MeshPart') and it.MeshId) or nil end
local function load(batch)
 local done=false
 task.spawn(function()pcall(function()ContentProvider:PreloadAsync(batch)end);done=true end)
 local t=os.clock();local bad
 repeat
  task.wait(.05);bad={}
  for _,it in batch do local id=idOf(it);if id then if status(id)~=Enum.AssetFetchStatus.Success then table.insert(bad,it) end elseif not done then table.insert(bad,it) end end
 until #bad==0 or done or os.clock()-t>CALL_TIMEOUT
 return bad
end
-- loads a list with several batches at once; a failed batch is split up so only the bad ones are asked for again.
-- Returns how many failed for good and how many retries it took.
function Controller:_Fetch(list,workers,batchSize,tries)
 tries=tries or TRIES
 local jobs,open,failed,retries={},0,0,0
 for i=1,#list,batchSize do table.insert(jobs,{items=table.move(list,i,math.min(i+batchSize-1,#list),1,{}),try=1}) end
 local head,running=1,0
 for _=1,workers do
  running+=1
  task.spawn(function()
   while self._alive and (jobs[head] or open>0) do
    local j=jobs[head]
    if j then
     jobs[head]=false;head+=1;open+=1
     if j.try>1 then task.wait(2^(j.try-2)) end
     local bad=load(j.items)
     if #bad>0 then
      if j.try>=tries then failed+=#bad else retries+=1;table.insert(jobs,{items=bad,try=j.try+1}) end
     end
     open-=1
    end
    task.wait()
   end
   running-=1
  end)
 end
 while running>0 and self._alive do task.wait() end
 return failed,retries
end
-- the tiny copies, in a small block well under your feet
function Controller:_Stand(name)
 local src=ReplicatedStorage:FindFirstChild('BW_WarmHolders');src=src and src:FindFirstChild(name)
 if not src or self._live[name] then return self._live[name] end
 local folder=Instance.new('Folder');folder.Name='BW_Warm_'..name;folder.Parent=workspace;self._live[name]=folder;self._stood[name]=os.clock()
 local cam=workspace.CurrentCamera;local at=(cam and cam.CFrame.Position or Vector3.zero)-Vector3.new(0,30,0)
 -- (what stands nearest to where you arrive comes first: attribute D, studs, from ArtTools.WarmHolders)
 -- (R65) what the drive shows comes before that, see before()
 local order=src:GetChildren();table.sort(order,before)
 for i,h in order do
  local c=h:Clone();c.Position=at+Vector3.new((i%32)*.12,0,(i//32)*.12);c.Parent=folder
  if i%60==0 then task.wait() end
 end
 return folder
end
function Controller:_Release(name)local f=self._live[name];if f then self._live[name]=nil;f:Destroy() end end
-- is the screen solid black right now? (the loading card, or the opening lines before the drive is under way)
function Controller:_Covered()
 local pg=self._player:FindFirstChild('PlayerGui');if not pg then return false end
 local card=pg:FindFirstChild('BlackwaterLoading');local b=card and card:FindFirstChild('Black')
 if b and b.BackgroundTransparency<=0 then return true end
 local drive=pg:FindFirstChild('ArrivalDrive');b=drive and drive:FindFirstChild('Black')
 if not b or b.BackgroundTransparency>0 then return false end
 local rt=workspace:FindFirstChild('Runtime');local yard=rt and rt:FindFirstChild('SurfaceYard',true)
 return yard~=nil and yard:GetAttribute('ArrivalDriveAt')==nil
end
-- the renderer only fetches a surface once it covers enough of the screen, so while the screen is black the copies
-- still waiting are held up to the camera a page at a time; the moment it is not black they drop back underground
local PAGE,PAGE_TIME=48,1.5
function Controller:_ShowPages(folder,name)
 if not folder or not self:_Covered() then return end
 while self._paging and self._alive do task.wait(.1) end -- (one place at a time in front of the camera)
 if not self:_Covered() then return end
 self._paging=true;pcall(self._Pages,self,folder,name);self._paging=false
end
function Controller:_Pages(folder,name)
 local want={}
 for _,h in folder:GetChildren()do local p=h:GetAttribute('P');if p and status(p)~=Enum.AssetFetchStatus.Success then table.insert(want,h) end end
 table.sort(want,before)
 local split=want[1]~=nil and group(want[1])==1
 for i=1,#want,PAGE do
  -- (R65) the small ones are not even asked for until the drive's big ones are in: on a slow line they would share it
  while split and self._alive and self:_Covered() do
   local g=group(want[i]);if g==1 or (g==2 and self._front[name]) or self._second[name] then break end
   task.wait(.1)
  end
  if not self._alive or not self:_Covered() then return end
  local page={}
  for j=i,math.min(i+PAGE-1,#want)do local h=want[j];local s=h.Size;table.insert(page,{h=h,size=s,cf=h.CFrame});h.Size=s*(.9/math.max(s.X,s.Y,s.Z)) end
  local t=os.clock();local up=true
  local function drop()if up then up=false;for _,x in page do if x.h.Parent then x.h.Size=x.size;x.h.CFrame=x.cf end end end end
  local conn=RunService.RenderStepped:Connect(function()
   if not up then return end
   if not self._alive or not self:_Covered() then drop();return end
   local cam=workspace.CurrentCamera.CFrame
   for k,x in page do k-=1;x.h.CFrame=cam*CFrame.new((k%8-3.5)*1.05,(k//8-2.5),-7)*CFrame.Angles(.5,.6,0) end
  end)
  while up and os.clock()-t<PAGE_TIME do task.wait() end
  conn:Disconnect();drop()
 end
end
function Controller:_RunStage(name)
 local t0=os.clock()
 local ok,M=pcall(require,ReplicatedStorage.Game.Shared.Config.FloorPackManifest)
 local info=ok and M[name];if not info then self._meshes[name]=true;self._stood[name]=0;return end
 local folder=self:_Stand(name)
 local items,images,front,second,frontPacks={},{},{},{},{}
 if folder then for _,h in folder:GetChildren()do if h:IsA('MeshPart') and not self._seen[h.MeshId] then self._seen[h.MeshId]=true;local g=group(h);table.insert(g==1 and front or g==2 and second or items,h) end end end
 if folder then for _,h in folder:GetChildren()do local p=h:GetAttribute('P');if p and group(h)==1 then frontPacks[p]=true end end end
 local split=#front>0
 for _,id in info.maps do if not self._seen[id] then self._seen[id]=true;table.insert(images,id) end end
 -- meshes, loose pictures and surfaces all load at once (one after the other cost the first place 10 s and more)
 local failed,retries,open,tMesh=0,0,2,0
 -- (R65) the big things of the drive have the line to themselves first; a slow phone starts on those
 local frontIn=not split
 task.spawn(function()
  if split then local f,r=self:_Fetch(front,WORKERS,BATCH);failed+=f;retries+=r;frontIn=true end
  while split and self._alive and not self._front[name] do task.wait() end -- (its big surfaces too)
  if #second>0 then local f,r=self:_Fetch(second,WORKERS,BATCH);failed+=f;retries+=r end
  self._second[name]=true
  local f,r=self:_Fetch(items,WORKERS,BATCH);failed+=f;retries+=r;tMesh=os.clock()-t0;self._meshes[name]=true;open-=1
 end)
 task.spawn(function()
  while split and self._alive and not self._second[name] do task.wait() end
  local f,r=self:_Fetch(images,4,BATCH,IMAGE_TRIES);failed+=f;retries+=r;open-=1
 end)
 -- surfaces: wait until every pack has arrived. One that failed is asked for again once with a fresh copy (the engine
 -- falls back to the four maps for it). Studio can give a surface a new pack after the list was made, so an id nothing
 -- asks for must not hold the game up: once downloads have been quiet for QUIET seconds the stage is done
 local again,arrived={},0
 task.spawn(function()task.wait(.5);self:_ShowPages(folder,name) end)
 local quiet,lastSum=os.clock(),''
 while self._alive and folder and folder.Parent and os.clock()-t0<PACK_LIMIT do
  local waiting,none=0,0;arrived=0
  for _,id in info.packs do
   local s=status(id)
   if s==Enum.AssetFetchStatus.Success then arrived+=1
   elseif s==Enum.AssetFetchStatus.Failure or s==Enum.AssetFetchStatus.TimedOut then
    local a=again[id] or {n=0,at=0}
    if a.n<1 then waiting+=1
     if os.clock()>=a.at then
      a.n+=1;a.at=os.clock()+2^a.n;again[id]=a;retries+=1
      for _,h in folder:GetChildren()do if h:GetAttribute('P')==id then local c=h:Clone();h:Destroy();c.Parent=folder;break end end
     end
    end
   else waiting+=1;if s==nil or s==Enum.AssetFetchStatus.None then none+=1 end end
  end
  local sum=arrived..'/'..waiting
  -- Only this stage's pack changes reset its quiet timer. Other rooms and audio load independently.
  if sum~=lastSum then lastSum=sum;quiet=os.clock() end
  if split and frontIn and not self._front[name] then
   -- an id nothing asked for (None) may be left over here too, once the first page has been up
   local still=os.clock()-quiet>QUIET
   local busy=false;for id in frontPacks do local s=status(id);if s==Enum.AssetFetchStatus.Loading or (s~=Enum.AssetFetchStatus.Success and not still) then busy=true;break end end
   if not busy then
    self._front[name]=true
    if RunService:IsStudio() then print(('[Warmup] %s: what the drive shows is in after %.1fs (%d meshes)'):format(name,os.clock()-t0,#front)) end
   end
  end
  -- (only ids nothing ever asked for may be left over, never one that is still on its way)
  if open==0 and not self._paging and (waiting==0 or (waiting==none and os.clock()-quiet>QUIET)) then break end
  task.wait(.25)
 end
 self._front[name]=true;self._second[name]=true -- (out of time: nobody waits for them any longer)
 if RunService:IsStudio() then print(('[Warmup] %s: %d meshes/images in %.1fs, %d/%d surfaces, %.1fs in all, %d failed, %d retries'):format(name,#front+#second+#items+#images,tMesh,arrived,#info.packs,os.clock()-t0,failed,retries)) end
end
-- how many of a place's surfaces are still on their way
function Controller:_Loading(name)
 local ok,M=pcall(require,ReplicatedStorage.Game.Shared.Config.FloorPackManifest)
 local n=0;for _,id in (ok and M[name] and M[name].packs or {})do if status(id)==Enum.AssetFetchStatus.Loading then n+=1 end end
 return n
end
-- a surface whose picture was refused for good (no pack and no colour map) would draw blank grey or white. On this
-- screen only, its parts get their plain base material in the picture's own average colour (Config.SurfaceTones)
function Controller:_Fallback(name,root)
 local src=ReplicatedStorage:FindFirstChild('BW_WarmHolders');src=src and src:FindFirstChild(name);if not src then return 0 end
 local m=ReplicatedStorage.Game.Shared.Config:FindFirstChild('SurfaceTones');if not m then return 0 end
 local Tones=require(m)
 local F=Enum.AssetFetchStatus
 local function dead(map,pack)
  if map=='' or not Tones[map] then return false end
  local s=status(map);if s~=F.Failure and s~=F.TimedOut then return false end
  return not pack or status(pack)~=F.Success
 end
 -- (a game script may not read a surface's own picture ids: attribute M on the tiny copies holds the colour map, and
 -- a real part is matched by its mesh, or by its material)
 local meshes,vars,any={},{},false
 local packs={};for _,h in src:GetChildren()do local m,p=h:GetAttribute('M'),h:GetAttribute('P');if m and p then packs[m]=p end end
 for _,h in src:GetChildren()do
  local m=h:GetAttribute('M')
  if m and dead(m,packs[m]) then
   any=true;if h.Name=='V' then vars[h.MaterialVariant]=Tones[m] else meshes[h.MeshId]=Tones[m] end
  end
 end
 if not any then return 0 end
 local n=0
 for i,d in root:GetDescendants()do
  if d:IsA('BasePart') then
   local sa=d:FindFirstChildOfClass('SurfaceAppearance')
   if sa and d:IsA('MeshPart') and meshes[d.MeshId] then d.Color=meshes[d.MeshId];d.Material=Enum.Material.SmoothPlastic;sa.Parent=nil;n+=1
   elseif not sa and vars[d.MaterialVariant] then local t,c=vars[d.MaterialVariant],d.Color;d.MaterialVariant='';d.Color=Color3.new(c.R*t.R,c.G*t.G,c.B*t.B);n+=1 end
  end
  if i%1500==0 then task.wait() end
 end
 return n
end
-- the real floor is here: tell the server once nothing of it is still on its way (the lift doors wait for that)
function Controller:_FloorReady(c)
 local name=c.Name;local t0=os.clock()
 self:_Ask(name,true)
 while self._alive and c.Parent and c:GetAttribute('EncounterId')==nil and os.clock()-t0<60 do task.wait(.1) end
 local t=os.clock();local calm=0
 while self._alive and c.Parent and os.clock()-t<READY_LIMIT and calm<3 do
  local stood=self._stood[name]
  local ok=self._meshes[name] and stood and os.clock()-stood>1.5 and self:_Loading(name)==0
  calm=ok and calm+1 or 0
  task.wait(.2)
 end
 if not self._alive or not c.Parent then return end
 local okF,plain=pcall(self._Fallback,self,name,c)
 local left=self:_Loading(name)
 local net=ReplicatedStorage.Game:FindFirstChild('Network');local r=net and net:WaitForChild('FloorWarm',5)
 if r then r:FireServer(c) end
 if RunService:IsStudio() then print(('[Warmup] %s ready %.1fs after it arrived, %d still loading, %s parts plain'):format(name,os.clock()-t0,left,tostring(plain))) end
end
-- the ride runs on past its planned end while the doors wait for textures: the cabin keeps its faint tremble
function Controller:_Overrun()
 local rt=workspace:FindFirstChild('Runtime');local env=rt and rt:FindFirstChild('DescentEnvironment');local cabin=env and env:FindFirstChild('Elevator')
 local at=cabin and cabin:GetAttribute('TravelStartedAt');local over=at and workspace:GetServerTimeNow()-at-(cabin:GetAttribute('TravelSeconds') or 5) or 0
 if over<=0 or self._player:GetAttribute('EHReduceMotion')==true then return end
 local k=math.min(over,1)*.005;local t=os.clock();local cam=workspace.CurrentCamera
 cam.CFrame*=CFrame.new(math.sin(t*37)*k,math.sin(t*41+1.1)*k,0)
end
-- one place at a time, in the order asked for (now=true: this one is about to be seen, it does not queue)
function Controller:_Ask(name,now)
 local i=table.find(self._queue,name)
 if now and (not self._stage[name] or i) then
  if i then table.remove(self._queue,i) end
  self._stage[name]=true
  task.spawn(function()pcall(self._RunStage,self,name);self._stage[name]='done' end)
  return
 end
 if self._stage[name] then return end
 self._stage[name]=true;table.insert(self._queue,name)
 if self._busy then return end
 self._busy=true
 task.spawn(function()
  while self._alive and #self._queue>0 do
   local n=table.remove(self._queue,1)
   pcall(self._RunStage,self,n);self._stage[n]='done'
  end
  self._busy=false
 end)
end
-- sounds, particles and the rest of a real floor once it is here, quietly behind the meshes and surfaces
function Controller:_Warm(root)
 if not root or self._warmed[root] then return end
 self._warmed[root]=true
 local list={};self:_Collect(root,list)
 if #list==0 then return end
 task.spawn(function()self:_Fetch(list,3,BATCH) end)
end
function Controller:Start()
 local player=self._player
 RunService:BindToRenderStep('BWLiftOverrun',Enum.RenderPriority.Camera.Value+5,function()self:_Overrun() end)
 self._scope:Add(function()RunService:UnbindFromRenderStep('BWLiftOverrun') end)
 -- (Nov 25) Marty's body under his new face is cut once, now, so the first catch never waits for it
 task.defer(function() local ok,Rig=pcall(require,ReplicatedStorage.Game.Shared.Utilities.MartyRig);if ok and Rig.Prewarm then Rig.Prewarm() end end)
 local function arrived(env,c)
  local n=tonumber(string.match(c.Name,'^Level(%d)'))
  if n and not env:FindFirstChild('SurfaceYard') then
   task.spawn(function()
    self:_FloorReady(c);task.wait(NEXT_AFTER)
    if n>1 and self._alive then self:_Ask('Level'..(n-1)) end
   end)
  elseif c.Name=='SurfaceYard' then
   task.spawn(function()while self._alive and self._stage.SurfaceYard~='done' do task.wait(.1) end;if c.Parent then pcall(self._Fallback,self,'SurfaceYard',c) end end)
  end
  -- (its meshes and surfaces first, then the sounds and the rest)
  task.spawn(function()
   local t=os.clock();while self._alive and self._stage[c.Name]~='done' and os.clock()-t<20 do task.wait(.25) end
   if self._alive and c.Parent then self:_Warm(c) end
  end)
  -- (a floor arrives in pieces while it streams in: look it over again once it has settled, and then the tiny
  -- copies have done their job)
  task.delay(24,function()if self._alive and c.Parent then self._warmed[c]=nil;self:_Warm(c) end end)
  task.delay(15,function()
   local name=c.Name
   while self._alive and self._live[name] and self._stage[name]~='done' do task.wait(1) end
   if self._alive and c.Parent then self:_Release(name) end
  end)
 end
 task.spawn(function()
  ReplicatedStorage:WaitForChild('BW_WarmHolders',15)
  -- where do you start? the yard, unless a run is already under way on some floor
  local runtime=workspace:WaitForChild('Runtime',5)
  local env=runtime and runtime:WaitForChild('DescentEnvironment',2)
  local first
  if env and not env:FindFirstChild('SurfaceYard') then for _,c in env:GetChildren()do if c.Name:match('^Level%d$') then first=c.Name end end end
  local start=first or 'SurfaceYard'
  self:_Ask(start,true)
  -- the lift is not in the drive: it follows once the drive's own things are in (on a floor, or with no S: at once)
  local src=ReplicatedStorage:FindFirstChild('BW_WarmHolders');src=src and src:FindFirstChild(start)
  local split=false;if not first and src then for _,h in src:GetChildren()do if group(h)==1 then split=true;break end end end
  if split then
   while self._alive and not (self._front[start] or self._stage[start]=='done') do task.wait(.1) end
   -- (the opening lines run on after this and everything keeps loading under their black: a fast line has the
   -- second group in before the drive starts, a slow one starts without it)
   if self._alive then player:SetAttribute('EHWarmReady',true) end
   while self._alive and not (self._second[start] or self._stage[start]=='done') do task.wait(.1) end
   self:_Ask('Elevator',true)
  else
   self:_Ask('Elevator',true)
   while self._alive and not (self._stage[start]=='done' and self._stage.Elevator=='done') do task.wait(.1) end
   if self._alive then player:SetAttribute('EHWarmReady',true) end
  end
  if split then while self._alive and not (self._stage[start]=='done' and self._stage.Elevator=='done') do task.wait(.25) end end
  if not first then self:_Ask('Level5') end
 end)
 task.spawn(function()
  local runtime=workspace:WaitForChild('Runtime',60);if not runtime then return end
  local function watchEnv(env)
   for _,c in env:GetChildren()do arrived(env,c) end
   self._scope:Add(env.ChildAdded:Connect(function(c)arrived(env,c) end))
  end
  self._scope:Add(runtime.ChildAdded:Connect(function(c)if c.Name=='DescentEnvironment' then watchEnv(c) end end))
  local env=runtime:FindFirstChild('DescentEnvironment')
  if env then watchEnv(env) end
 end)
end
function Controller:Destroy()self._alive=false;for n in table.clone(self._live)do self:_Release(n) end;if self._scope then self._scope:Destroy() end end
return table.freeze(Controller)

