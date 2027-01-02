--!strict
-- (R51) Device lighting tiers, client only. Spec: tasks/research/R51_lighting.md 4.2-4.3.
-- Tiers: T1 PC/console, T2 phone/tablet (PreferredInput Touch), T3 low. The automatic tier steps down one when the
-- median frame time over 10 s is above 30 ms, and back up after 30 s under 20 ms. The player attribute
-- EHLightingPref (Auto/High/Medium/Low) overrides it; in Studio the workspace attribute BWForceTier (1-3) beats both.
-- What a tier changes on this screen, in Runtime.DescentEnvironment (every floor, the lift and the yard):
--  * lamp shadows. Candidates are lamps authored with Shadows on or tagged BWHeroShadow; others are never touched.
--      T1: the 6 candidates nearest the camera within 110 studs (12 during a blackout), the budget that used to live
--          in AssetWarmupController; a lamp keeps its shadow until another is 18 studs closer (Nov 24, no pops)
--      T2: only BWHeroShadow lamps, the 2 nearest whose Range reaches the camera. Where no lit hero lamp reaches
--      the camera it falls back to the old phone rule: authored-shadow lamps with Range over MINOR_RANGE.  T3: none.
--  * particle rates x1 / .5 / .25 through MobilePerf (the one owner of ParticleEmitter.Rate scaling)
--  * Lighting.FixtureBloom off on T3
--  * (Dec 24 e5, Ryan) your own flashlight always casts shadows, whatever the tier, the room or the red light; only a
--      phone on T3 goes without. Teammates' flashlights cast them on T1. Never inside a duct (the arms cut the beam)
-- It writes only Light.Shadows, the FixtureBloom's Enabled, the moon on sealed floors (moonPass) and (through MobilePerf) rates. Enabled and Brightness on
-- lamps stay with beats, blackouts and flicker. Authored values come back when an instance leaves or this stops.
local Lighting = game:GetService('Lighting')
local RunService = game:GetService('RunService')
local Input = game:GetService('UserInputService')
local Utilities = game.ReplicatedStorage.Game.Shared.Utilities
local Scope = require(Utilities.CleanupScope)
local MobilePerf = require(Utilities.MobilePerf)

local STUDIO = RunService:IsStudio()
local PREFERENCES: { [string]: number } = { High = 1, Medium = 2, Low = 3 }
local PARTICLE_SCALE = { 1, 0.5, 0.25 }
local PERIOD, WINDOW, RECOVERY = 0.5, 10, 30 -- frame-time check (s), median window (s), good time to step up (s)
local FAST, SLOW = 0.020, 0.030
local BUDGET, DARK_BUDGET, RANGE, HOLD = 6, 12, 110, 18 -- T1
local HEROES, HERO_HOLD = 2, 1.5 -- T2
local MINOR_RANGE = 18 -- T2 fallback: lamps this short never cast shadows on phones (the old MobilePerf rule)
local SHADOW_PERIOD = { 0.25, 0.5 } -- shadow re-check (s) on T1, T2

type Lamp = SpotLight | SurfaceLight | PointLight
type LampRecord = { authored: boolean, hero: boolean, on: boolean, lit: boolean, stable: boolean }
type Candidate = { light: Lamp, record: LampRecord, score: number }
type Cleanup = typeof(Scope.new())

local Controller = {}
Controller.__index = Controller

function Controller.new(player: Player)
	return setmetatable({
		Name = 'LightingTiersController',
		Dependencies = {},
		_player = player,
		_scope = nil :: Cleanup?,
		_tier = 1,
		_lamps = {} :: { [Lamp]: LampRecord },
		_env = nil :: Instance?,
		_blooms = {} :: { [BloomEffect]: boolean },
		_flashlight = nil :: SpotLight?,
		_inDuct = false,
		_moon = nil :: number?,
		_seamlessFloor = nil :: Instance?,
		_stablePending = false,
		_torchPending = false,
		_peerTorches = setmetatable({}, { __mode = 'k' }) :: { [SpotLight]: boolean }, -- true while in a duct
	}, Controller)
end

type Tiers = typeof(Controller.new(nil :: any))

function Controller.Init(self: Tiers)
	self._scope = Scope.new()
end

local function override(player: Player): number?
	if STUDIO then
		local forced = workspace:GetAttribute('BWForceTier')
		if forced == 1 or forced == 2 or forced == 3 then
			return forced
		end
	end
	local pref = player:GetAttribute('EHLightingPref')
	return if type(pref) == 'string' then PREFERENCES[pref] else nil
end

-- Keep actual Heartbeat samples in time order. The median is past a threshold
-- iff more than half the samples are past it, except for an exact even split.
-- Only that uncommon case needs the two sorted middle values.
local function frameBand(samples: { number }, count: number): (number, boolean, boolean, boolean)
	if count < 1 then -- (Dec 24 e5) no samples yet: a floor has only just finished loading
		return 0, false, false, false
	end
	local span, slow, fast = 0, 0, 0
	local first = count
	while first > 0 do
		local dt = samples[first]
		span += dt
		if dt > SLOW then
			slow += 1
		elseif dt < FAST then
			fast += 1
		end
		if span >= WINDOW then
			break
		end
		first -= 1
	end

	local size = count - math.max(1, first) + 1
	if size < count then
		table.move(samples, first, count, 1)
	end
	local half = size / 2
	if slow == half or fast == half then
		local sorted = table.move(samples, 1, size, 1, {})
		table.sort(sorted)
		local median = (sorted[half] + sorted[half + 1]) / 2
		return size, span >= WINDOW, median > SLOW, median < FAST
	end
	return size, span >= WINDOW, slow > half, fast > half
end

local function shadow(light: Light, on: boolean)
	if light.Shadows ~= on then
		light.Shadows = on
	end
end

local function lampPosition(light: Lamp): Vector3?
	local parent = light.Parent
	if parent and parent:IsA('Attachment') then
		return parent.WorldPosition
	elseif parent and parent:IsA('BasePart') then
		return parent.Position
	end
	return nil
end

-- In a blackout (a floor's BlackoutAt, power not back yet) only a handful of lamps are on, so they all keep shadows.
local function blackout(env: Instance?): boolean
	if env then
		for _, floor in env:GetChildren() do
			if floor:GetAttribute('BlackoutAt') and not floor:GetAttribute('PowerBackAt') then
				return true
			end
		end
	end
	return false
end

-- (Dec 21 f5opt2, Ryan: nothing may switch on or pop as you walk) On these floors a lamp only gains or loses its
-- shadow while you cannot see the light it throws (behind you, or behind a wall), or at the moment the lamp itself
-- comes on or goes off. A lamp in view keeps what it has. The nearest LIMIT lamps get shadows; lamps still in view
-- may hold theirs past that, up to CAP (then the furthest gives way).
local SEAMLESS: { [string]: boolean } = { Level5 = true }
local SEAMLESS_LIMIT = { 8, 2, 0 } -- by tier
local SEAMLESS_CAP = { 12, 3, 2 }
local SEAMLESS_REACH = { 140, 60, 0 }
local SIGHT = RaycastParams.new()
SIGHT.FilterType = Enum.RaycastFilterType.Include

-- (Dec 23 e5, Ryan: Floor 4 must be lit and shadowed from as far as you can see it) On these floors every lamp's shadow
-- is decided once, when the lamp arrives, and never by distance: T1 all lamps authored with a shadow, T2 only the few
-- tagged BWHeroShadow, T3 none. Measured on Ryan's PC: all 32 lit lamps cost the same as the nearest 12 (the engine
-- skips the ones that are not in view). A tier change is only applied to a lamp while its light is out of sight.
local STABLE: { [string]: boolean } = { Level4 = true, Level3 = true }

local function stableFloor(env: Instance?): Instance?
	if env then
		for _, floor in env:GetChildren() do
			local id = floor:GetAttribute('EncounterId')
			if type(id) == 'string' and STABLE[id] then
				return floor
			end
		end
	end
	return nil
end

local function onStableFloor(item: Instance): boolean
	local node = item.Parent
	while node and node ~= workspace do
		local id = node:GetAttribute('EncounterId')
		if type(id) == 'string' then
			return STABLE[id] == true
		end
		node = node.Parent
	end
	return false
end

local function stableWants(tier: number, record: LampRecord): boolean
	return tier == 1 or (tier == 2 and record.hero)
end

local function seamlessFloor(env: Instance?): Instance?
	if not env or env:FindFirstChild('SurfaceYard') then
		return nil
	end
	local found: Instance? = nil
	for _, floor in env:GetChildren() do
		local id = floor:GetAttribute('EncounterId')
		if type(id) == 'string' then
			if not SEAMLESS[id] then
				return nil
			end
			found = floor
		end
	end
	return found
end

-- Could any of this lamp's light be on screen? Unsure counts as yes.
local function inSight(camera: Camera, position: Vector3, range: number): boolean
	local view = camera.CFrame
	local away = position - view.Position
	local distance = away.Magnitude
	if distance <= range then
		return true
	end
	local tall = math.tan(math.rad(camera.FieldOfView) / 2)
	local wide = tall * camera.ViewportSize.X / math.max(1, camera.ViewportSize.Y)
	local half = math.atan(math.sqrt(tall * tall + wide * wide)) + 0.1
	local angle = math.acos(math.clamp(view.LookVector:Dot(away / distance), -1, 1))
	if angle - math.asin(math.min(1, range / distance)) > half then
		return false
	end
	local low = position - Vector3.new(0, 6, 0)
	local side = range * 0.6
	for _, point in
		{
			position - Vector3.new(0, 0.5, 0),
			low - Vector3.new(0, 5, 0),
			low + Vector3.new(side, 0, 0),
			low - Vector3.new(side, 0, 0),
			low + Vector3.new(0, 0, side),
			low - Vector3.new(0, 0, side),
		}
	do
		local hit = workspace:Raycast(view.Position, point - view.Position, SIGHT)
		if not hit or hit.Instance.Transparency > 0.05 then
			return true
		end
	end
	return false
end

local function seamlessPass(self: Tiers, floor: Instance, camera: Camera)
	local tier = self._tier
	local eye = camera.CFrame.Position
	local fresh = self._seamlessFloor ~= floor -- first look at this floor: the lift doors are still shut
	if fresh then
		self._seamlessFloor = floor
		local walls = floor:FindFirstChild('Architecture')
		SIGHT.FilterDescendantsInstances = if walls then { walls } else {}
	end
	local near: { Candidate } = {}
	for light, record in self._lamps do
		local position = if light.Enabled then lampPosition(light) else nil
		if position then
			local distance = (position - eye).Magnitude
			table.insert(near, { light = light, record = record, score = distance - (if record.on then HOLD else 0) })
		else
			record.on = false
			record.lit = false
			shadow(light, false)
		end
	end
	table.sort(near, function(a: Candidate, b: Candidate)
		return a.score < b.score
	end)
	local held = 0
	for i, candidate in near do
		local light, record = candidate.light, candidate.record
		local position = lampPosition(light)
		local wanted = i <= SEAMLESS_LIMIT[tier]
			and position ~= nil
			and (position - eye).Magnitude <= SEAMLESS_REACH[tier]
			and (tier == 1 or record.hero or light.Range > MINOR_RANGE)
		local on = wanted
		if wanted ~= record.on and not fresh and record.lit and position and inSight(camera, position, light.Range) then
			on = record.on
		end
		if on then
			held += 1
			on = held <= SEAMLESS_CAP[tier]
		end
		record.on = on
		record.lit = true
		shadow(light, on)
	end
end

-- Only has work to do after a tier change: each lamp takes its new state while nobody on this screen can see its light.
local function stablePass(self: Tiers, floor: Instance, camera: Camera)
	local tier = self._tier
	local ready = false
	local pending = false
	local shut = floor:GetAttribute('TaskActive') ~= true -- still riding down to it: nothing to see yet
	for light, record in self._lamps do
		if record.stable and record.on ~= stableWants(tier, record) then
			if not ready then
				ready = true
				-- no walls counted: only a lamp whose whole reach is off screen may change (peeking through
				-- doorways past a wall test was wrong 3 % of the time)
				SIGHT.FilterDescendantsInstances = {}
			end
			local position = lampPosition(light)
			if not shut and light.Enabled and position and inSight(camera, position, light.Range) then
				pending = true
			else
				record.on = not record.on
				shadow(light, record.on)
			end
		end
	end
	self._stablePending = pending
end

-- Runs every SHADOW_PERIOD and on a tier change, over the candidate lamps only.
local function shadowPass(self: Tiers)
	local tier = self._tier
	local camera = workspace.CurrentCamera
	local eye = if camera then camera.CFrame.Position else nil
	if not eye and tier < 3 then
		return
	end
	local seamless = seamlessFloor(self._env)
	if seamless and camera then
		seamlessPass(self, seamless, camera)
		return
	end
	self._seamlessFloor = nil
	local stable = stableFloor(self._env)
	if stable and camera then
		-- (the floor's EncounterId can arrive after its lamps, so membership is settled here as well as in addLamp)
		for light, record in self._lamps do
			if not record.stable and light:IsDescendantOf(stable) then
				record.stable = true
				record.on = stableWants(tier, record)
				shadow(light, record.on)
			end
		end
		stablePass(self, stable, camera)
	else
		self._stablePending = false
	end
	local hold = if tier == 1 then HOLD else HERO_HOLD
	local near: { Candidate } = {}
	-- The fallback is decided where the camera is: it applies unless a lit hero lamp reaches
	-- the camera, so heroes in one room never take the phone shadows away from the rest.
	local heroNear = false
	if tier == 2 and eye then
		for light, record in self._lamps do
			if record.hero and not record.stable and light.Enabled then
				local position = lampPosition(light)
				if position and (position - eye).Magnitude <= light.Range then
					heroNear = true
					break
				end
			end
		end
	end
	for light, record in self._lamps do
		if record.stable then
			continue
		end
		local eligible = tier == 2 and (record.hero or (not heroNear and record.authored and light.Range > MINOR_RANGE))
		local reach = if tier == 1 then (if stable then math.huge else RANGE) elseif eligible then light.Range else nil
		local position = if eye and reach and light.Enabled then lampPosition(light) else nil
		local distance = if eye and position then (position - eye).Magnitude else math.huge
		if reach and distance <= reach then
			table.insert(near, { light = light, record = record, score = distance - (if record.on then hold else 0) })
		else
			record.on = false
			shadow(light, false)
		end
	end
	table.sort(near, function(a: Candidate, b: Candidate)
		return a.score < b.score
	end)
	local limit = if tier == 2 then HEROES elseif blackout(self._env) then DARK_BUDGET else BUDGET
	for i, candidate in near do
		local on = i <= limit
		candidate.record.on = on
		shadow(candidate.light, on)
	end
end

-- (Dec 24 e5) The tier used to switch the torch's shadow off on T3, and a heavy moment (the blackout) is exactly what
-- drops a PC to T3: the torch went flat when the lamps turned red. One light is cheap; it no longer depends on speed.
local function torchWants(self: Tiers): boolean
	return not self._inDuct and (self._tier < 3 or Input.PreferredInput ~= Enum.PreferredInput.Touch)
end

-- A teammate's beam: passed here on its first lit frame and when their duct pose changes.
function Controller.SetPeerFlashlight(self: Tiers, light: SpotLight, inDuct: boolean)
	self._peerTorches[light] = inDuct
	shadow(light, self._tier == 1 and not inDuct)
end

-- EquipmentController builds a beam for every player with Shadows off. The
-- local beam is passed here, on its first frame and when the duct pose changes.
function Controller.SetFlashlight(self: Tiers, light: SpotLight, inDuct: boolean)
	self._flashlight = light
	self._inDuct = inDuct
	self._torchPending = false
	shadow(light, torchWants(self))
end

local function applyTier(self: Tiers, tier: number)
	if self._tier == tier then
		return
	end
	self._tier = tier
	MobilePerf.SetParticleScale(PARTICLE_SCALE[tier])
	shadowPass(self)
	for bloom, authored in self._blooms do
		bloom.Enabled = authored and tier < 3
	end
	local torch = self._flashlight
	if torch then
		-- (a phone's torch that is on changes only when it is next switched off)
		self._torchPending = torch.Enabled and torch.Shadows ~= torchWants(self)
		if not self._torchPending then
			shadow(torch, torchWants(self))
		end
	end
	for light, inDuct in self._peerTorches do
		shadow(light, tier == 1 and not inDuct)
	end
end

local warned: { [string]: boolean } = {}

-- A lamp authored without shadows and not tagged is never touched. A candidate starts
-- without its shadow; the next pass (a quarter second away on T1) hands them out.
-- BWHeroShadow is read once, when the lamp enters the environment.
local function addLamp(self: Tiers, light: Lamp): boolean
	local hero = light:GetAttribute('BWHeroShadow') == true
	if not (light.Shadows or hero) then
		return false
	end
	if STUDIO and light.Shadows and light:IsA('PointLight') then
		local name = light:GetFullName()
		if not warned[name] then
			warned[name] = true
			warn('[LightingTiers] Shadowed PointLight (use a SpotLight, R51 lighting spec): ' .. name)
		end
	end
	self._lamps[light] = { authored = light.Shadows, hero = hero, on = false, lit = false, stable = false }
	local record = self._lamps[light]
	if onStableFloor(light) then
		record.stable = true
		record.on = stableWants(self._tier, record)
	end
	shadow(light, record.on)
	return true
end

local function removeLamp(self: Tiers, light: Lamp)
	local record = self._lamps[light]
	if record then
		self._lamps[light] = nil
		shadow(light, record.authored)
	end
end

local function watchEnvironment(self: Tiers, env: Instance, scope: Cleanup)
	local tracked: { [Instance]: boolean } = {}
	local function add(item: Instance)
		if tracked[item] then
			return
		end
		if item:IsA('SpotLight') or item:IsA('SurfaceLight') or item:IsA('PointLight') then
			if not addLamp(self, item :: Lamp) then
				return
			end
		elseif item:IsA('ParticleEmitter') then
			MobilePerf.Track(item)
		else
			return
		end
		tracked[item] = true
	end

	local function restore(item: Instance)
		if item:IsA('ParticleEmitter') then
			MobilePerf.Untrack(item)
		else
			removeLamp(self, item :: Lamp)
		end
	end

	self._env = env
	scope:Add(function()
		for item in tracked do
			restore(item)
		end
		table.clear(tracked)
		if self._env == env then
			self._env = nil
		end
	end)
	scope:Add(env.DescendantAdded:Connect(add))
	scope:Add(env.DescendantRemoving:Connect(function(item: Instance)
		if tracked[item] then
			tracked[item] = nil
			restore(item)
		end
	end))
	for _, item in env:GetDescendants() do
		add(item)
	end
end

-- Runtime and its children can arrive after Bootstrap or be replaced as a unit.
local function watchChild(scope: Cleanup, parent: Instance, name: string, bind: (Instance, Cleanup) -> ())
	local current: Instance? = nil
	local childScope = Scope.new()
	local function refresh(child: Instance)
		if child.Name ~= name then
			return
		end
		local found = parent:FindFirstChild(name)
		if current == found then
			return
		end
		childScope:Destroy()
		current = found
		if found then
			childScope = Scope.new()
			bind(found, childScope)
		end
	end
	scope:Add(function()
		childScope:Destroy()
	end)
	scope:Add(parent.ChildAdded:Connect(refresh))
	scope:Add(parent.ChildRemoved:Connect(refresh))
	local existing = parent:FindFirstChild(name)
	if existing then
		refresh(existing)
	end
end

-- (Dec 21 f5opt) Floors with no way for moonlight to get in. While one is being played the moon is switched off on this
-- screen: nothing looks different (every bit of it was already in shadow), but the engine stops drawing the whole level a
-- second time for the moon's shadows - on Floor 5 that was about 1.3 million triangles a frame.
-- The value found when the floor starts is put back as soon as the floor ends.
local SEALED: { [string]: boolean } = { Level5 = true, Level4 = true } -- (Dec 23 e5) Level4: 3-4 million triangles a frame

local function moonPass(self: Tiers)
	local env = self._env
	local sealed = false
	if env and self._player:GetAttribute('EHContext') == 'ActiveFloor' and not env:FindFirstChild('SurfaceYard') then
		for _, floor in env:GetChildren() do
			local id = floor:GetAttribute('EncounterId')
			if type(id) == 'string' and SEALED[id] and floor:GetAttribute('TaskActive') == true then
				sealed = true
				break
			end
		end
	end
	if sealed then
		if Lighting.Brightness > 0 then
			self._moon = Lighting.Brightness
			Lighting.Brightness = 0
		end
	elseif self._moon then
		if Lighting.Brightness == 0 then
			Lighting.Brightness = self._moon
		end
		self._moon = nil
	end
end

function Controller.Start(self: Tiers)
	local scope = assert(self._scope)
	local samples: { number } = {}
	local count, elapsed, fastFor, shadowClock = 0, 0, 0, 0
	local base = 1
	local automatic = 1
	local forced: number? = nil
	local settling = false -- (Dec 23 e5) a stable floor is still loading in: its hitches must not lower the tier

	local function refresh()
		local preferred = if Input.PreferredInput == Enum.PreferredInput.Touch then 2 else 1
		local manual = override(self._player)
		if preferred ~= base or manual ~= forced then
			-- A keyboard/gamepad swap must not cancel a performance downgrade.
			if automatic == base then
				automatic = preferred
			else
				automatic = math.max(automatic, preferred)
			end
			base, forced = preferred, manual
			count, fastFor = 0, 0
		end
		applyTier(self, forced or automatic)
	end

	scope:Add(Input:GetPropertyChangedSignal('PreferredInput'):Connect(refresh))
	scope:Add(self._player:GetAttributeChangedSignal('EHLightingPref'):Connect(refresh))
	if STUDIO then
		scope:Add(workspace:GetAttributeChangedSignal('BWForceTier'):Connect(refresh))
	end
	refresh()

	-- The lift (BlackwaterAuthoring.Elevator) and the yard run inside DescentEnvironment (EnvironmentService).
	watchChild(scope, workspace, 'Runtime', function(runtime, runtimeScope)
		watchChild(runtimeScope, runtime, 'DescentEnvironment', function(env, envScope)
			watchEnvironment(self, env, envScope)
		end)
	end)

	-- Only RuntimeLighting's fixture bloom belongs to this budget. CineBloom
	-- and any other temporary post effects stay with their creators.
	watchChild(scope, Lighting, 'FixtureBloom', function(bloom, bloomScope)
		if bloom:IsA('BloomEffect') then
			local authored = bloom.Enabled
			self._blooms[bloom] = authored
			bloom.Enabled = authored and self._tier < 3
			bloomScope:Add(function()
				self._blooms[bloom] = nil
				bloom.Enabled = authored
			end)
		end
	end)

	scope:Add(RunService.Heartbeat:Connect(function(dt: number)
		if not forced and not settling then
			count += 1
			samples[count] = dt
		end
		shadowClock += dt
		local tier = self._tier
		if (tier < 3 or self._seamlessFloor or self._stablePending) and shadowClock >= (SHADOW_PERIOD[tier] or 0.5) then
			shadowClock = 0
			shadowPass(self)
		end
		elapsed += dt
		if elapsed < PERIOD then
			return
		end
		local interval = elapsed
		elapsed = 0
		moonPass(self)
		local stable = stableFloor(self._env)
		local loading = stable ~= nil and stable:GetAttribute('TaskActive') ~= true
		if loading and not settling then
			-- hitches while the game booted or the last ride loaded say nothing about this floor: judge it afresh
			automatic = base
			applyTier(self, forced or automatic)
		end
		settling = loading
		if settling then
			count, fastFor = 0, 0
		end
		local torch = self._flashlight
		if self._torchPending and torch and not torch.Enabled then
			self._torchPending = false
			shadow(torch, torchWants(self))
		end

		if not forced and not settling then
			local size, full, slow, fast = frameBand(samples, count)
			count = size
			fastFor = if fast and automatic > base then fastFor + interval else 0
			if full and slow and automatic < 3 then
				automatic += 1
			elseif fastFor >= RECOVERY then
				automatic -= 1
			end
			if automatic ~= self._tier then
				-- Measure the new load from scratch before taking another step.
				count, fastFor = 0, 0
				applyTier(self, automatic)
			end
		end
	end))
end

function Controller.Destroy(self: Tiers)
	if self._scope then
		self._scope:Destroy()
		self._scope = nil
	end
	if self._moon and Lighting.Brightness == 0 then
		Lighting.Brightness = self._moon
	end
	self._moon = nil
	self._flashlight = nil
	MobilePerf.SetParticleScale(1)
end

return table.freeze(Controller)
