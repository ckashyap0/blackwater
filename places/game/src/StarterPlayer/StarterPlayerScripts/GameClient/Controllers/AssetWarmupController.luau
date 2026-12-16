--!nonstrict
-- NO POP-IN. Three layers keep models and textures from appearing late when you turn or look up:
--  1. every floor (and the yard, shaft and lift) is authored with ModelStreamingMode = Persistent,
--     so its parts reach this client as soon as the floor exists and are never streamed out;
--  2. every MeshPart 6+ studs uses RenderFidelity = Precise (no low-detail stand-in swapped in by
--     distance or angle; small props stay Automatic to keep phones fast);
--  3. this controller downloads every mesh, texture and material map a floor uses the moment the
--     floor appears in the shaft (during the lift ride, before the doors open), plus every
--     MaterialVariant at start, so nothing is fetched for the first time when it comes into view.
-- Anything already in the cache is skipped, so a floor is only ever warmed once per session.
-- (R51) the shadow budget that lived here moved to LightingTiersController (one owner for Light.Shadows).
local ContentProvider=game:GetService('ContentProvider')
local MaterialService=game:GetService('MaterialService')
local Scope=require(game.ReplicatedStorage.Game.Shared.Utilities.CleanupScope)
local Controller={};Controller.__index=Controller
function Controller.new(player)return setmetatable({Name='AssetWarmupController',Dependencies={},_player=player,_seen={},_warmed=setmetatable({},{__mode='k'})},Controller)end
function Controller:Init()self._scope=Scope.new()end
local PROPS={
 MeshPart={'MeshId','TextureID'},SurfaceAppearance={'ColorMap','NormalMap','RoughnessMap','MetalnessMap'},
 Decal={'Texture'},Texture={'Texture'},MaterialVariant={'ColorMap','NormalMap','RoughnessMap','MetalnessMap'},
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
-- downloads in small batches on its own thread: never blocks a frame or the game's own loading
function Controller:_Warm(root)
 if not root or self._warmed[root] then return end
 self._warmed[root]=true
 local list={};self:_Collect(root,list)
 if #list==0 then return end
 task.spawn(function()
  for i=1,#list,40 do
   local batch=table.move(list,i,math.min(i+39,#list),1,{})
   pcall(function()ContentProvider:PreloadAsync(batch)end)
   task.wait()
  end
 end)
end
-- (Dec 6, Ryan: 'on mobile it loads everything and then the shaders come on - make it smooth') 4. the NEXT
-- floor's texture maps are fetched while you are still on the current one, from the edit-time list in
-- Config.FloorTextureManifest (ArtTools.TextureManifest.Build()), so its surfaces are already in the cache when its
-- parts arrive. Low priority: small batches with a pause between them, so it never competes with the floor you are on.
function Controller:_WarmIds(name)
 if not name or self._warmed[name] then return end
 self._warmed[name]=true
 local ok,M=pcall(require,game.ReplicatedStorage.Game.Shared.Config.FloorTextureManifest)
 local ids=ok and M[name];if not ids then return end
 local list={}
 for _,id in ids do if not self._seen[id] then self._seen[id]=true;table.insert(list,id) end end
 task.spawn(function()
  for i=1,#list,12 do
   local batch=table.move(list,i,math.min(i+11,#list),1,{})
   pcall(function()ContentProvider:PreloadAsync(batch)end)
   task.wait(.15)
  end
 end)
end
function Controller:Start()
 -- the yard, the lift and the first floor down, straight away
 task.delay(2,function()self:_WarmIds('SurfaceYard');self:_WarmIds('Elevator');self:_WarmIds('Level5')end)
 -- (Nov 25) Marty's body under his new face is cut once, now, so the first catch never waits for it
 task.defer(function() local ok,Rig=pcall(require,game.ReplicatedStorage.Game.Shared.Utilities.MartyRig);if ok and Rig.Prewarm then Rig.Prewarm() end end)
 -- every material map first (walls, floors, ceilings, props on every floor)
 self:_Warm(MaterialService)
 local function watchEnv(env)
  for _,c in env:GetChildren()do self:_Warm(c)
   local n=tonumber(string.match(c.Name,'^Level(%d)'));if n and n>1 then task.delay(2,function()self:_WarmIds('Level'..n);self:_WarmIds('Level'..(n-1))end) end
  end
  self._scope:Add(env.ChildAdded:Connect(function(c)
   -- (a floor arrives in pieces while it streams in: warm it once now and once it has settled)
   self:_Warm(c)
   -- on floor N, quietly fetch floor N-1's textures for the next ride down
   local n=tonumber(string.match(c.Name,'^Level(%d)'))
   if n and n>1 then task.delay(2,function()self:_WarmIds('Level'..n);self:_WarmIds('Level'..(n-1))end) end
   task.delay(4,function()if c.Parent then self._warmed[c]=nil;self:_Warm(c) end end)
  end))
 end
 task.spawn(function()
  local runtime=workspace:WaitForChild('Runtime',60);if not runtime then return end
  local env=runtime:FindFirstChild('DescentEnvironment') or runtime:WaitForChild('DescentEnvironment',120)
  if env then watchEnv(env) end
  self._scope:Add(runtime.ChildAdded:Connect(function(c)if c.Name=='DescentEnvironment' then watchEnv(c) end end))
 end)
end
function Controller:Destroy()if self._scope then self._scope:Destroy() end end
return table.freeze(Controller)
