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
function Controller.new(player)return setmetatable({Name='AssetWarmupController',Dependencies={},_player=player,_seen={},_warmed=setmetatable({},{__mode='k'}),_stage={},_queue={},_live={},_alive=true},Controller)end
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
function Controller:_Fetch(list,workers,batchSize)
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
      if j.try>=TRIES then failed+=#bad else retries+=1;table.insert(jobs,{items=bad,try=j.try+1}) end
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
 local folder=Instance.new('Folder');folder.Name='BW_Warm_'..name;folder.Parent=workspace;self._live[name]=folder
 local cam=workspace.CurrentCamera;local at=(cam and cam.CFrame.Position or Vector3.zero)-Vector3.new(0,30,0)
 for i,h in src:GetChildren()do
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
function Controller:_ShowPages(folder)
 if not folder or not self:_Covered() then return end
 local want={}
 for _,h in folder:GetChildren()do local p=h:GetAttribute('P');if p and status(p)~=Enum.AssetFetchStatus.Success then table.insert(want,h) end end
 for i=1,#want,PAGE do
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
 local info=ok and M[name];if not info then return end
 local folder=self:_Stand(name)
 local items={}
 if folder then for _,h in folder:GetChildren()do if h:IsA('MeshPart') and not self._seen[h.MeshId] then self._seen[h.MeshId]=true;table.insert(items,h) end end end
 for _,id in info.maps do if not self._seen[id] then self._seen[id]=true;table.insert(items,id) end end
 local failed,retries=self:_Fetch(items,WORKERS,BATCH)
 local tMesh=os.clock()-t0
 -- surfaces: wait until every pack has arrived. One that failed is asked for again once with a fresh copy (the engine
 -- falls back to the four maps for it). Studio can give a surface a new pack after the list was made, so an id nothing
 -- asks for must not hold the game up: once downloads have been quiet for QUIET seconds the stage is done
 local again,arrived={},0
 pcall(self._ShowPages,self,folder)
 local quiet,lastSum=os.clock(),''
 while self._alive and folder and folder.Parent and os.clock()-t0<PACK_LIMIT do
  local waiting=0;arrived=0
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
   else waiting+=1 end
  end
  local sum=arrived..'/'..waiting
  if sum~=lastSum or ContentProvider.RequestQueueSize>8 then lastSum=sum;quiet=os.clock() end
  if waiting==0 or os.clock()-quiet>QUIET then break end
  task.wait(.25)
 end
 if RunService:IsStudio() then print(('[Warmup] %s: %d meshes/images in %.1fs, %d/%d surfaces, %.1fs in all, %d failed, %d retries'):format(name,#items,tMesh,arrived,#info.packs,os.clock()-t0,failed,retries)) end
end
-- one place at a time, in the order asked for
function Controller:_Ask(name)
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
 -- (Nov 25) Marty's body under his new face is cut once, now, so the first catch never waits for it
 task.defer(function() local ok,Rig=pcall(require,ReplicatedStorage.Game.Shared.Utilities.MartyRig);if ok and Rig.Prewarm then Rig.Prewarm() end end)
 local function arrived(env,c)
  local n=tonumber(string.match(c.Name,'^Level(%d)'))
  if n and not env:FindFirstChild('SurfaceYard') then self:_Ask(c.Name);if n>1 then self:_Ask('Level'..(n-1)) end end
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
  self:_Ask(first or 'SurfaceYard');self:_Ask('Elevator')
  while self._alive and not (self._stage[first or 'SurfaceYard']=='done' and self._stage.Elevator=='done') do task.wait(.1) end
  if self._alive then player:SetAttribute('EHWarmReady',true) end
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
