--!strict
-- HOW ELSE HE MOVES (R77, Dec 27, Ryan: 'he shouldn't run all that ... honestly never have Marty stand still ... quick witted action is what
-- builds a horror game'). Installed into Utilities.F3Scenes after F3Ahead, whose helpers (Ahead.K) it borrows. Client only.
-- Each is one move, over in about a second, seen once a run, and each goes away its own way:
--   Slam    the lab. He hits the window from the outside, sideways, at full speed. There is no floor out there. He drops out of sight
--   Wrap    on all fours round the side of a bulk tank, up on the wall of it. The tank takes him away again
--   Plunge  (R85) on the rim of a filter bed that still has water in it. He looks at you, springs, and dives: up, over, hands first, in
--   Swing   the concourse. Hand over hand along the pipe under the ceiling, at you. He stops, hangs by one hand and reaches down (R82). Then over you
--   Flip    a length of the floor trench grate is thrown open in front of you. He looks up out of it, and pulls it shut
--   Spill   the cover of a crawl duct swings up. He pours out of it head first, down the wall and off along the floor
--   Lanes   the lamps dip three times: on the wall, on the ceiling, on the other wall. He never stops moving
--   Drift   round a corner on all fours, far too fast. He slides, one hand down, and is gone the other way
--   Barrel  a drum rolls out of the dark across your way. Nobody comes after it
--   Turn    you look back. He was right behind you, smiling. He goes straight up (R82: his mouth stays shut)
-- PLACES are authored space (the lift dock at 0,-280,-8); c.off carries them to this copy of the floor.
-- SAFETY: at most two darks a second, no white flash, the camera is never moved, no wounds. Everything that opens is put back.
local Players = game:GetService('Players')
local RunService = game:GetService('RunService')
local U = script.Parent :: any
local F = require(U.F3Figure) :: any
local Fear = require(U.MartyFear) :: any
local Pulse = require(U.FearPulse) :: any
local Noise = require(U.MartyNoise) :: any
local RunSteps = require(U.MartyRunSteps) :: any
local Gone = require(U.F3Gone) :: any
local Refs = require(U.FloorRefs) :: any
local V = Vector3.new
local UP = Vector3.yAxis
local M = {}
local smooth, smoother = F.Smooth, F.Smoother
local STEEL = 'rbxassetid://9126003568'

M.Tanks = { V(-36.6, -292.5, -125), V(-36.6, -292.5, -165), V(-36.6, -292.5, -205) }
M.TankRadius = 7
M.Pipe = { y = -265.3, z = -32.6, r = .31, x0 = -38, x1 = 45 } -- the concourse, the run with nothing hanging under it

local function rotOf(look: Vector3, up: Vector3): CFrame return CFrame.lookAlong(Vector3.zero, look, up) end

function M.Install(X: any, H: any, K: any)
	local root, flat, unit, cam, lookingAt, sees = H.root, H.flat, H.unit, H.cam, H.lookingAt, H.sees
	local going, here, dirAt, coin, jolt, crossing = K.going, K.here, K.dirAt, K.coin, K.jolt, K.crossing
	local function eye(): Vector3 return cam().CFrame.Position end
	-- your place in the authored floor
	local function mine(c: any): Vector3? local r = root() return r and r.Position - c.off or nil end
	local function inHall(q: Vector3): boolean return q.Y < -283 and q.Y > -291.5 and q.Z < -84 and q.Z > -266 end
	local function upstairs(q: Vector3): boolean return q.Y > -279.5 and q.Y < -271 and q.Z < -31 and q.Z > -79 end
	-- on all fours over any surface: up is out of it
	local function crawl(him: any, phase: number, at: Vector3, look: Vector3, up: Vector3) him:Cycle('C', phase):Place(rotOf(look, up) + at) end
	local function steps(b: number, phase: number, him: any, at: Vector3)
		if RunSteps.Contact(b, phase, 4) then RunSteps.Crawl(at, him.at.RightVector, phase, (eye() - at).Magnitude) end
	end
	-- runs fn(seconds since it began, dt) every frame for sec seconds; false = the scene was stopped; fn() true ends it early
	local function run(c: any, sec: number, fn: (number, number) -> any): boolean
		local t0, last = os.clock(), os.clock()
		while true do
			if not c:ok() then return false end
			local t = os.clock()
			local a, dt = t - t0, math.min(t - last, 1 / 20)
			last = t
			if a >= sec then fn(sec, dt) return true end
			if fn(a, dt) then return true end
			RunService.RenderStepped:Wait()
		end
	end
	local function metal(at: any, vol: number, speed: number, near: number?) Fear.Cue('metal', { id = STEEL, at = at, vol = vol, speed = speed, near = near or 12, life = 2.2, muffle = false, exact = true }) end
	-- a stand-in for a thing of the floor that is about to move; the real one is only not drawn for as long as that takes
	local function double(c: any, p: BasePart): BasePart
		local q = p:Clone()
		q.Anchored = true q.CanCollide = false q.CanQuery = false q.CanTouch = false
		q.Parent = workspace
		p.LocalTransparencyModifier = 1
		table.insert(c.made, q)
		local before = c.undo
		c.undo = function() if before then before() end p.LocalTransparencyModifier = 0 end
		return q
	end
	local function nobodyNear(p: Vector3, d: number): boolean
		for _, x in Players:GetPlayers() do local h = x.Character and x.Character:FindFirstChild('HumanoidRootPart') :: BasePart? if h and (h.Position - p).Magnitude < d then return false end end
		return true
	end

	------------------------------------------------------------------ SLAM
	local function pane(c: any): (Vector3?, number?)
		local q = mine(c)
		if not q or not upstairs(q) or q.X < 52 or q.X > 128 or q.Z < -75 then return nil end
		local cf = cam().CFrame
		local look = cf.LookVector
		if look.Z > -.35 then return nil end
		local k = (-80 + c.off.Z - cf.Position.Z) / look.Z
		local x = math.clamp((cf.Position + look * k).X - c.off.X, 74, 106)
		local at = V(x, -272.4, -80.1) + c.off
		if (at - cf.Position).Magnitude > 46 or not sees(cf.Position, at + V(0, 0, 1)) or not lookingAt(at, .84) then return nil end
		return at, x > q.X and 1 or -1
	end
	function X.CanSlam(c: any) c.found = { pane(c) } return c.found[1] ~= nil end
	function X.Slam(c: any)
		local at, s = table.unpack(c.found or { pane(c) })
		if not at then return false end
		local him = c:man('S1')
		if not him then return false end
		c.glass = true -- (he is on the far side of a window)
		him.lamp.Range = 7 him.lamp.Brightness = 0
		local IN = V(0, 0, 1)
		local from, hit = at + V(17 * s, 5, -19), at + V(0, 0, -.95)
		local tip = CFrame.Angles(0, 0, math.rad(-68 * s))
		local function put(head: Vector3, turn: number) him:PlaceHead(head, rotOf(IN, UP) * CFrame.Angles(0, turn, 0) * tip) end
		local function light(k: number) him.light.CFrame = CFrame.new(him:Head().Position + V(1.6 * s, .5, .8)) him.lamp.Brightness = k end
		him:Run(.3) put(from, 0) him:Show()
		if not run(c, .3, function(a)
			local u = a / .3
			him:Run(.3 + u * .5) put(from:Lerp(hit, u) + V(0, 2.2 * math.sin(u * math.pi), 0), .5 * s * (1 - u)) light(2.6 * u)
			him:Face({ grin = 1, stare = 1 }, 1)
			return false
		end) then return false end
		Fear.Cue('thump', { at = at, vol = 1.15, near = 16, life = 1.6, muffle = false })
		Fear.Cue('rattle', { at = at, vol = .8, speed = 1.35, near = 14, life = 1.4, muffle = false })
		jolt(1)
		-- flat on it. Both palms, one cheek; and he is already sliding
		local slid = 0
		local function flatOn(a: number, y: number)
			him:Pose('S2')
			put(hit + V(0, y, 0), 0)
			local cf = him.at
			for _, k in { -1, 1 } do
				local hand = him:Head().Position + cf.RightVector * (1.5 * k) + cf.UpVector * (k == 1 and .7 or -.9)
				him:Arm(k == 1 and 'Right' or 'Left', V(hand.X, hand.Y, at.Z - .22), cf.RightVector * k, (cf.UpVector + cf.RightVector * k * .4).Unit, smooth(a / .06), IN)
			end
			him:Look(eye(), .5 * smooth(a / .12), 42):Face({ stare = 1, grin = 1.2 }, 1)
			light(2.6)
		end
		if not run(c, .42, function(a, dt) slid += 2.6 * a * dt * 3 flatOn(a, -slid) return false end) then return false end
		-- and there is nothing under him
		local v = 0
		local kept = him:Keep()
		if not run(c, .75, function(a, dt)
			v += 70 * dt slid += v * dt
			him:Pose('D1'):From(kept, smooth(a / .15)) put(hit + V(0, -slid, -1.2 * a), 0) light(2.6 * (1 - smooth(a / .5)))
			return false
		end) then return false end
		c:gone(him, true)
		if not c:wait(.35) then return false end
		RunSteps.Strike(at + V(0, -18, -4), V(1, 0, 0), 0, 34)
		return c:wait(.8) or true
	end

	------------------------------------------------------------------ WRAP
	local function tank(c: any): Vector3?
		local q = mine(c)
		if not q or not inHall(q) then return nil end
		local best, bd = nil, 40
		for _, t in M.Tanks do
			local p = t + c.off
			local d = flat(p - eye())
			if d.Magnitude > 15 and d.Magnitude < bd and unit(cam().CFrame.LookVector):Dot(d.Unit) > .87 then
				local face = p - d.Unit * (M.TankRadius + .6) + V(0, 7, 0)
				if sees(eye(), face) then best, bd = p, d.Magnitude end
			end
		end
		return best
	end
	function X.CanWrap(c: any) c.found = tank(c) return c.found ~= nil end
	function X.Wrap(c: any)
		local p = c.found or tank(c)
		if not p then return false end
		local him = c:man('C1')
		if not him then return false end
		him.lamp.Range = 13 him.lamp.Brightness = 2
		local s = coin()
		local to = flat(eye() - p)
		local mid = math.atan2(to.Z, to.X)
		local arc, T, R = math.rad(118), 1.45, M.TankRadius -- (R79: he starts behind it and he goes on round it until it hides all of him)
		local phase, was, shown = 0, nil, false
		for k = 0, 2 do RunSteps.Crawl(p - to.Unit * R + V(0, 6, 0), UP, k * .25, 22) if not c:wait(.1) then return false end end
		-- (R83) half way round, in the middle of your light, he stops dead. Only his head goes on turning, until it has found you
		local clk, held, drive = 0, 0, 1
		if not run(c, T * 1.7 + 1.6, function(a, dt)
			local stop = clk / T > .47 and held < .95
			if stop then held += dt end
			drive += ((stop and 0 or 1) - drive) * (1 - math.exp(-dt * (stop and 16 or 9)))
			clk += dt * drive * (held >= .95 and 1.35 or 1)
			local still = smooth(held / .3) * (1 - smooth((clk / T - .52) / .1))
			local u = clk / T
			local w = mid + s * arc * (2 * u - 1)
			-- (behind it as you stand NOW: you may have walked round it a little)
			local mine = flat(eye() - p)
			if u > .6 and math.cos(w - math.atan2(mine.Z, mine.X)) < -.4 then return true end
			local n = V(math.cos(w), 0, math.sin(w))
			local at = p + n * R + V(0, 4.5 + 5 * smoother(u) + .5 * math.sin(u * 9), 0)
			-- (the way he is going, worked out, not measured: measured it shook)
			local look = (V(-n.Z * s, 0, n.X * s) * (R * 2 * arc) + UP * (30 * (u * (1 - u)) ^ 2 * 5 + 4.5 * math.cos(u * 9))).Unit
			local b = phase
			if was then phase += (at - was).Magnitude / (F.Stride or 2.65) / 1.5 end
			was = at
			crawl(him, phase, at, look, n)
			him:Look(eye(), 1, 75, 40 * still):Face({ stare = 1, grin = .5 + .7 * still }, 1)
			if still > .3 and not c.found2 then c.found2 = true jolt(1) Noise.Play('Joints', him:Head().Position, .8) end
			if not shown then shown = true him:Show() end
			c:lit(him) steps(b, phase, him, at)
			Pulse.Near('scene', 16, .3) Pulse.From(at, .3)
			if u > .3 and not c.kicked then c.kicked = true jolt(.7) end
			return false
		end) then return false end
		c:gone(him, true) -- (behind the tank: gone, with nothing to see of it)
		return true
	end

	------------------------------------------------------------------ PLUNGE
	-- (R79, Ryan: 'make the splash better') as water does it: a crown thrown outward, a moment later the column that shoots up out of the
	-- hole he made, a fine mist that hangs, a sheet of foam that runs out over the surface, and then the drops coming down
	local function splash(p: Vector3, at: Attachment)
		local T = require(U.Parent.Config.FX).Textures
		local function burst(n: number, tex: string, size: { number }, clear: number, life: NumberRange, speed: NumberRange, spread: number, fall: number, squash: number?, shade: number?)
			local e = Instance.new('ParticleEmitter')
			e.Texture = tex e.Rate = 0 e.LightInfluence = 1
			e.Color = ColorSequence.new(Color3.fromRGB(54, 57, 47):Lerp(Color3.fromRGB(176, 184, 166), shade or 0)) -- (R110, Ryan: 'blackwater coming out instead of just normal water') shade = how much of it catches the light
			e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, size[1]), NumberSequenceKeypoint.new(1, size[2]) })
			e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, clear), NumberSequenceKeypoint.new(.55, clear + (1 - clear) * .4), NumberSequenceKeypoint.new(1, 1) })
			e.Lifetime = life e.Speed = speed e.SpreadAngle = Vector2.new(spread, spread)
			if squash then e.Squash = NumberSequence.new(squash) e.Orientation = Enum.ParticleOrientation.VelocityParallel else e.Rotation = NumberRange.new(0, 360) e.RotSpeed = NumberRange.new(-60, 60) end
			e.EmissionDirection = Enum.NormalId.Top e.Acceleration = V(0, fall, 0) e.Parent = at
			e:Emit(n)
		end
		-- (R110) thick, oily and dark. Sheets of it are thrown outward first, they tear into ropes, the ropes into drops; a few of them catch a lamp
		burst(70, T.Spray, { .9, 3.2 }, 0, NumberRange.new(.7, 1.2), NumberRange.new(14, 25), 50, -44) -- the crown
		burst(46, T.Spray, { .5, 1.3 }, 0, NumberRange.new(.7, 1.2), NumberRange.new(17, 28), 48, -46, 2.2) -- the ropes
		burst(70, T.Spray, { .16, .34 }, 0, NumberRange.new(.7, 1.3), NumberRange.new(16, 34), 64, -48, 1.2) -- the drops off the ends of them
		burst(26, T.Spray, { .2, .5 }, .15, NumberRange.new(.6, 1), NumberRange.new(16, 30), 56, -46, 1.8, 1) -- wet light on a few
		-- rings, one after another, as heavy as the water is
		for i = 0, 2 do task.delay(.1 + i * .28, function()
			local r = Instance.new('Part') r.Name = 'F3SceneFoam' r.Anchored = true r.CanCollide = false r.CanQuery = false r.CanTouch = false r.Transparency = 1 r.CastShadow = false
			r.Size = V(2, .05, 2) r.CFrame = CFrame.new(p + V(0, .05 + .01 * i, 0)) * CFrame.Angles(0, i * 2, 0)
			local d = Instance.new('Decal') d.Face = Enum.NormalId.Top d.Texture = T.Foam d.Color3 = Color3.fromRGB(54, 58, 50) d.Transparency = .3 + .15 * i d.Parent = r r.Parent = workspace
			local TS = game:GetService('TweenService')
			TS:Create(r, TweenInfo.new(2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = V(11 + 3 * i, .05, 11 + 3 * i) }):Play()
			TS:Create(d, TweenInfo.new(2), { Transparency = 1 }):Play()
			game:GetService('Debris'):AddItem(r, 2.2)
		end) end
		local sheet = Instance.new('Part')
		sheet.Name = 'F3SceneFoam' sheet.Anchored = true sheet.CanCollide = false sheet.CanQuery = false sheet.CanTouch = false sheet.Transparency = 1 sheet.CastShadow = false
		sheet.Size = V(3, .05, 3) sheet.CFrame = CFrame.new(p + V(0, .04, 0)) * CFrame.Angles(0, math.random() * 6, 0)
		local foam = Instance.new('Decal')
		foam.Face = Enum.NormalId.Top foam.Texture = T.Foam foam.Color3 = Color3.fromRGB(46, 50, 42) foam.Transparency = .1 foam.Parent = sheet
		sheet.Parent = workspace
		local TS = game:GetService('TweenService')
		TS:Create(sheet, TweenInfo.new(2.6, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { Size = V(15, .05, 15) }):Play()
		TS:Create(foam, TweenInfo.new(2.6, Enum.EasingStyle.Sine, Enum.EasingDirection.In), { Transparency = 1 }):Play()
		game:GetService('Debris'):AddItem(sheet, 3)
		task.delay(.13, function()
			if not at.Parent then return end
			burst(76, T.Spray, { .8, 2 }, 0, NumberRange.new(.7, 1.2), NumberRange.new(8, 31), 7, -46) -- the column
			burst(10, T.Spray, { .3, .6 }, .2, NumberRange.new(.7, 1.1), NumberRange.new(14, 30), 9, -46, 1.6, 1)
			burst(12, T.Mist, { 2, 6 }, .78, NumberRange.new(1.2, 2), NumberRange.new(2, 6), 40, -2, nil, .35)
		end)
		task.delay(.85, function() if at.Parent then Fear.Cue('drops', { id = 'rbxassetid://9117644077', at = at, vol = .7, speed = 1.7, startAt = .9, near = 13, life = 1.8, muffle = false, exact = true }) end end)
	end
	local waters: any = setmetatable({}, { __mode = 'k' })
	-- (R85, Ryan: 'make it look like he's diving into it') a rim of a bed that still has water in it, where he can stand and be seen: where his feet
	-- are, the way he goes, and where his hands meet the water
	local REACH = 8.2
	local function bed(c: any): any
		local q = mine(c)
		if not q or not inHall(q) then return nil end
		if not waters[c.floor] then waters[c.floor] = {} for i = 1, 6 do waters[c.floor][i] = Refs.Find(c.floor, 'BedWater' .. i) end end
		local look, best, bestAt = unit(cam().CFrame.LookVector), 0, nil
		Gone.Refresh()
		for i = 1, 6 do
			local w = c.floor:GetAttribute('Bed' .. i .. 'ShutAt') == nil and waters[c.floor][i] or nil
			if w and w.Transparency < .9 then
				local top = w.Position.Y + w.Size.Y / 2
				for _, side in { { w.CFrame.RightVector, w.Size.X, w.CFrame.LookVector, w.Size.Z }, { -w.CFrame.RightVector, w.Size.X, w.CFrame.LookVector, w.Size.Z },
					{ w.CFrame.LookVector, w.Size.Z, w.CFrame.RightVector, w.Size.X }, { -w.CFrame.LookVector, w.Size.Z, w.CFrame.RightVector, w.Size.X } } do
					local dir, long, across, wide = side[1], side[2], side[3], side[4]
					if long > REACH + 4 then
						for k = -2, 2 do
							local edge = V(w.Position.X, top, w.Position.Z) - dir * (long / 2 + .45) + across * (k * math.max(0, wide / 2 - 2.5) / 2)
							local h = H.ray(edge + V(0, 7, 0), V(0, -9, 0))
							local far = flat(edge + dir * 4 - eye())
							if h and h.Position.Y >= top - .3 and h.Position.Y < top + 5 and far.Magnitude > 11 and far.Magnitude < 40 then
								local rim = h.Position
								local ahead = unit(far):Dot(look)
								-- best straight across your view, well inside the picture
								local score = ahead > .8 and ahead + .6 * (1 - math.abs(unit(far):Dot(dir))) - far.Magnitude * .008 or 0
								if score > best and sees(eye(), rim + V(0, 3.4, 0)) and sees(eye(), rim + dir * REACH + V(0, 2 - (rim.Y - top), 0)) and H.ray(rim + V(0, 1, 0), V(0, 11, 0)) == nil then
									best = score bestAt = { rim = rim, dir = dir, at = V(rim.X, top, rim.Z) + dir * REACH }
								end
							end
						end
					end
				end
			end
		end
		return bestAt
	end
	function X.CanPlunge(c: any) c.found = bed(c) return c.found ~= nil end
	function X.Plunge(c: any)
		local g = c.found or bed(c)
		if not g then return false end
		local him = c:man('S1')
		if not him then return false end
		him.lamp.Range = 15 him.lamp.Brightness = 2
		local dir, rim, at = g.dir, g.rim, g.at
		local stand = rotOf(dir, UP)
		local right = stand.RightVector
		local G, UPV = 46, 15.5
		-- how he stands: bend 0 upright .. 1 folded to spring. His feet do not move
		local function ground(bend: number, rise: number, turn: number, back: number)
			him:Pose('S1')
			him:Turn('LowerTorso', 'X', -26 * bend):Turn('UpperTorso', 'X', -26 * bend)
			for _, n in { 'Left', 'Right' } do him:Turn(n .. 'UpperLeg', 'X', 84 * bend):Turn(n .. 'LowerLeg', 'X', -98 * bend):Turn(n .. 'Foot', 'X', 34 * bend - 42 * rise) end
			him:Place(stand + rim)
			local toe = (him:World('LeftFoot').Position + him:World('RightFoot').Position) / 2
			local want = rim + V(0, c.ankle or .35, 0)
			if not c.ankle then c.ankle = toe.Y - rim.Y want = V(rim.X, toe.Y, rim.Z) end
			him:Place(stand + rim + (want - toe) + V(0, .45 * rise, 0) + dir * (.5 * rise))
			if back ~= 0 then
				for _, k in { -1, 1 } do
					local n = k == 1 and 'Right' or 'Left'
					local sh = him:World(n .. 'UpperArm').Position
					local down, behind, over = -UP * 2.4, -dir * 2.1 - UP * 1.2, dir * 1.6 + UP * 2.3
					him:Arm(n, sh + (back < 0 and down:Lerp(behind, -back) or down:Lerp(over, back)) + right * (.15 * k), right * k - dir * .3, nil, smooth(math.abs(back) * 3))
				end
			end
			if turn > 0 then him:Look(eye(), turn, 82) end
		end
		local function light(k: number, p: Vector3?)
			local h = p or him:Head().Position
			him.light.CFrame = CFrame.new(h + unit(eye() - h) * 3.4 + V(0, 1, 0)) him.lamp.Brightness = 2.2 * k
		end
		ground(0, 0, 0, 0) light(1) him:Show()
		-- he is standing on the edge with his back straight, looking at the water. Then at you
		local seen = 0
		if not run(c, 9, function(_, dt) -- (R110, Ryan: 'he stared at me for too long') a glance, and he goes
			ground(0, 0, 0, 0) him:Face({ stare = 1 }, 1) light(1)
			if lookingAt(him:Head().Position, .9) and sees(eye(), him:Head().Position) then seen += dt end
			return seen > .18
		end) then return false end
		if seen <= .1 then c:gone(him) return true end
		Noise.Play('Joints', him:Head().Position, .9)
		if not run(c, .5, function(a)
			ground(0, 0, smoother(a / .28), 0) him:Face({ stare = 1, grin = 1.1 * smooth((a - .15) / .3) }, 1) light(1)
			return false
		end) then return false end
		jolt(.6)
		-- down, arms back, and up through his toes
		if not run(c, .42, function(a) local u = smoother(a / .4) ground(u, 0, 1 - u, -u) him:Face({ stare = 1, grin = 1.1 }, 1) light(1) return false end) then return false end
		if not run(c, .17, function(a) local u = math.clamp(a / .17, 0, 1) u = u * u ground(1 - u, u, 0, -1 + 2 * u) light(1) return false end) then return false end
		RunSteps.Strike(rim, right, 0, (eye() - rim).Magnitude, 14)
		Fear.Cue('whoosh', { at = rim + V(0, 4, 0), vol = .7, speed = 1.2, near = 12, life = 1, muffle = false, exact = true })
		-- in the air. The middle of him goes along a thrown stone's curve; the rest turns about it: up, over, and down in one line from his fingers to his toes
		local from = him:Keep()
		local head0 = him:Head().Position
		local mid0 = head0 - UP * 2.3
		local entry = at + UP * 4.6 -- (the middle of him as his hands go in: he comes down steeply, not dead straight)
		local T = (UPV + math.sqrt(UPV * UPV + 2 * G * math.max(.1, mid0.Y - entry.Y))) / G
		local vel = V(0, 0, 0) + (flat(entry - mid0) - dir * 1.1) / T
		local TILT = 163
		local ripple: any = nil
		local function shape(mid: Vector3, deg: number, pike: number, line: number)
			local r = math.rad(deg)
			local up = UP * math.cos(r) + dir * math.sin(r)
			local face = dir * math.cos(r) - UP * math.sin(r)
			him:Pose('S1')
			him:Turn('LowerTorso', 'X', -30 * pike + 3 * line):Turn('UpperTorso', 'X', -30 * pike + 5 * line)
			for _, n in { 'Left', 'Right' } do him:Turn(n .. 'UpperLeg', 'X', 78 * pike - 4 * line):Turn(n .. 'LowerLeg', 'X', -8 * pike):Turn(n .. 'Foot', 'X', -52 * line) end
			if line < 1 then him:From(from, line) end
			him:PlaceHead(mid + up * 2.3, rotOf(face, up))
			for _, k in { -1, 1 } do
				local n = k == 1 and 'Right' or 'Left'
				local sh = him:World(n .. 'UpperArm').Position
				him:Arm(n, sh + him.at.UpVector * 2.9 + him.at.LookVector * (1.4 * pike) - him.at.RightVector * (.42 * k * line), him.at.RightVector * k, him.at.UpVector, 1, him.at.LookVector)
			end
			him:Face({ stare = 1, grin = 1 }, 1)
		end
		local mid, deg = mid0, 0
		if not run(c, T + .6, function(a)
			local u = a / T
			if u <= 1 then
				mid = mid0 + vel * a + UP * (UPV * a - G * a * a / 2)
				deg = TILT * smooth(u * .96 + .02)
				shape(mid, deg, math.sin(math.pi * math.clamp((u - .08) / .72, 0, 1)) ^ 2, smooth(a / .12))
				light(1)
				return false
			end
			if not ripple then
				-- hands, head, shoulders: the hole is made where he goes in, and the water is thrown the way he was going
				ripple = Instance.new('Attachment')
				local tip = him:Head().Position
				at = V(tip.X, at.Y, tip.Z)
				ripple.WorldCFrame = CFrame.new(at + V(0, .1, 0)) * CFrame.fromAxisAngle(UP:Cross(dir).Unit, math.rad(13)) ripple.Parent = workspace.Terrain
				game:GetService('Debris'):AddItem(ripple, 7)
				Fear.Cue('water', { id = 'rbxassetid://9117644077', at = ripple, vol = 3, startAt = .3, near = 20, life = 3.4, muffle = false, exact = true })
				Fear.Cue('water', { id = 'rbxassetid://9117644077', at = ripple, vol = 2.2, speed = .62, startAt = .3, near = 20, life = 4, muffle = false, exact = true }) -- (the weight of him)
				Fear.Cue('whomp', { at = ripple, vol = 1.5, speed = .55, near = 18, life = 1.4, muffle = false, exact = true })
				pcall(require(U.HorrorFx).Shake, .25, .4)
				splash(at, ripple)
				jolt(.9)
			end
			-- through the surface along his own line, the water slowing him
			local b = a - T
			local up = him.at.UpVector
			local down = math.sqrt(UPV * UPV + 2 * G * math.max(.1, mid0.Y - entry.Y))
			shape(mid + up * down * (1 - math.exp(-b * 2.2)) / 2.2, TILT, 0, 1)
			light(1.6, at + V(0, 5, 0))
			return him:World('LeftFoot').Position.Y < at.Y - .6 and him:World('RightFoot').Position.Y < at.Y - .6
		end) then return false end
		him:Show(false)
		-- his light stays on what he left behind
		if not run(c, 1.5, function(a) light(1.6 * (1 - smooth((a - .35) / .9)), at + V(0, 5, 0)) return false end) then return false end
		c:gone(him, true)
		-- and nothing comes up
		return c:wait(2) or true
	end

	------------------------------------------------------------------ SWING
	local function pipe(c: any): (any, number?)
		local q = mine(c)
		if not q or not upstairs(q) or math.abs(q.X) > 40 then return nil end
		local d = going()
		if math.abs(d.X) < .75 or unit(cam().CFrame.LookVector):Dot(d) < .84 then return nil end
		local s = -math.sign(d.X) -- (he comes the other way, over your head and behind you)
		local p = M.Pipe
		local x0 = q.X - s * 31
		if x0 < p.x0 or x0 > p.x1 or q.X + s * 10 < p.x0 or q.X + s * 10 > p.x1 then return nil end
		if math.abs(q.Z - p.z) < 5 or not sees(eye(), V(x0 + s * 6, p.y - 4, p.z) + c.off) then return nil end
		return p, s
	end
	function X.CanSwing(c: any) c.found = { pipe(c) } return c.found[1] ~= nil end
	function X.Swing(c: any)
		local p, s = table.unpack(c.found or { pipe(c) })
		if not p then return false end
		local q = mine(c)
		if not q then return false end
		local him = c:man('S1')
		if not him then return false end
		him.lamp.Range = 12 him.lamp.Brightness = 0
		local x0, step, T = q.X - s * 31, 3.7, .235
		local dir = V(s, 0, 0)
		local L = 7.9
		local last, holds = -1, math.min(11, math.floor((s > 0 and p.x1 - x0 or x0 - p.x0) / 3.7))
		local shown = false
		local function hold(k: number): Vector3 return V(x0 + s * step * k, p.y + p.r * .6, p.z) + c.off end
		-- (R82, Ryan: 'I love the pipe climb') short of you he stops. He hangs there by one hand, and the other comes down for you
		local clk, held, w, HOLD = 0, 0, 0, 1.35
		local PK = math.clamp(holds - 4, 2, 6)
		if not run(c, T * holds + HOLD + 1, function(a, dt)
			local stop = held < HOLD and clk / T >= PK + .5
			if stop then
				if held == 0 then jolt(1) Fear.Duck(1.4, .05) Noise.Play('Joints', hold(PK) - UP * 2, .8) end
				held += dt
			else clk += dt * (held > 0 and 1.3 or 1) end
			w += ((stop and 1 or 0) - w) * (1 - math.exp(-dt * (stop and 8 or 16)))
			if clk >= T * holds then return true end
			if held >= HOLD and not c.asked then c.asked = true if c:hot(.45) then c.rushed = true return true end end -- (or he does not go over you at all)
			local k = math.floor(clk / T)
			local u = clk / T - k
			if k ~= last then
				last = k
				metal(hold(k), .34, 1.25 + .1 * (k % 2), 9) Noise.Limb(hold(k), .5, true) Noise.Play('Pipe', hold(k), .9)
			end
			-- (R83, Ryan: 'fix un-smooth movement') he used to swing from one hand to the next like a clock hand that is put back at every tick: the
			-- whole of him jumped three studs. Now his weight goes along the pipe without a break, sinks between the hands and comes up to each new
			-- hold, his legs swing after it, and his shoulders turn so that the arm that is reaching is the one in front
			local tau = 2 * math.pi * u
			local th = math.rad(11) * math.sin(tau - .7) * (1 - w) + w * math.rad(5) * math.sin(held * 4.6) * math.exp(-held * .8)
			local up = (UP * math.cos(th) - dir * math.sin(th)).Unit
			local on, free = k % 2 == 0 and 'Right' or 'Left', k % 2 == 0 and 'Left' or 'Right'
			local turn = math.rad(44) * math.cos(math.pi * u) * (on == 'Right' and 1 or -1) * (1 - w)
			local look = CFrame.fromAxisAngle(up, turn):VectorToWorldSpace((dir * math.cos(th) + UP * math.sin(th)).Unit)
			local mid = hold(k) + dir * (step * (u - .5)) + UP * (.24 * (1 + math.cos(tau)) - .1)
			him:Run(.2 + (k + u) * .5):Blend('S1', .55 + .4 * w):Place(rotOf(look, up) + (mid - UP * .3 - up * (L - .3)))
			him:Arm(on, hold(k), -dir, UP, 1, -dir)
			local chest = him:World(free .. 'UpperArm').Position
			local down = chest + unit(flat(eye() - chest)) * 2.1 - UP * 1.7
			local at = (hold(k - 1):Lerp(hold(k + 1), smoother(u)) - UP * (1.7 * math.sin(u * math.pi))):Lerp(down, w)
			him:Arm(free, at, (-dir):Lerp(-UP, w * .6).Unit, UP:Lerp((eye() - chest).Unit, w).Unit, 1, (-dir):Lerp(-UP, w * .9).Unit)
			him:Look(eye(), 1, 85, 40 * w):Face({ stare = 1, grin = .7 + .5 * w }, 1)
			if not shown then shown = true him:Show() end
			c:lit(him)
			Pulse.Near('scene', 14, .3) Pulse.From(him.at.Position, .3)
			him.lamp.Brightness = 2 * smooth(a / .35) -- (he was up there in the dark already)
			if k == 2 and not c.kicked then c.kicked = true jolt(.7) end
			return false
		end) then return false end
		if c.rushed then return c:rush(him) end
		c:gone(him, nil, 'crawl') -- (behind you by now; if you turned with him, he lets go and is off along the floor)
		return true
	end

	------------------------------------------------------------------ FLIP
	local function grates(c: any): { BasePart }
		local list = {}
		for _, d in c.floor:GetDescendants() do if d.Name == 'BW5_TrenchGrateR' and d:IsA('BasePart') then table.insert(list, d) end end
		return list
	end
	local cache: any = setmetatable({}, { __mode = 'k' })
	local function trench(c: any): BasePart?
		local q = mine(c)
		if not q or not upstairs(q) or math.abs(q.X) > 48 then return nil end
		cache[c.floor] = cache[c.floor] or grates(c)
		for _, g in cache[c.floor] do
			local d = flat(g.Position - eye())
			if d.Magnitude > 8 and d.Magnitude < 19 and math.abs(d.X) > 5 and unit(cam().CFrame.LookVector):Dot(d.Unit) > .8 and nobodyNear(g.Position, 6.5) and sees(eye(), g.Position + V(0, .6, 0)) then return g end
		end
		return nil
	end
	function X.CanFlip(c: any) c.found = trench(c) return c.found ~= nil end
	function X.Flip(c: any)
		local g = c.found or trench(c)
		if not g then return false end
		local him = c:man('S2')
		if not him then return false end
		him.lamp.Range = 8 him.lamp.Brightness = 0
		local side = V(math.sign(eye().X - g.Position.X), 0, 0) -- toward you; the hinge is on the far side
		local lid = double(c, g)
		local pit = Instance.new('Part')
		pit.Name = 'F3Pit' pit.Anchored = true pit.CanCollide = false pit.CanQuery = false pit.CanTouch = false pit.CastShadow = false
		pit.Material = Enum.Material.Neon pit.Color = Color3.new(0, 0, 0) pit.Size = V(2.1, .02, 7.7)
		pit.CFrame = CFrame.new(g.Position.X, g.Position.Y - .055, g.Position.Z) pit.Parent = workspace
		table.insert(c.made, pit)
		local hinge = CFrame.new(g.Position - side * 1.2)
		local axis = UP:Cross(side)
		local rel = hinge:Inverse() * g.CFrame
		local function open(deg: number) lid.CFrame = hinge * CFrame.fromAxisAngle(axis, -math.rad(deg)) * rel end
		local z = math.clamp(eye().Z, g.Position.Z - 2, g.Position.Z + 2)
		local base = V(g.Position.X - side.X * .15, g.Position.Y, z)
		local function put(k: number, look: number, tilt: number)
			him:Pose('S2'):Place(rotOf(side, UP) + (base + V(0, -9.2 + 4.1 * k, 0)))
			for _, h in { -1, 1 } do
				him:Arm(h == 1 and 'Right' or 'Left', base + side * 1.02 + V(0, .1 - 2.4 * (1 - k), 0) + him.at.RightVector * (1.15 * h), (him.at.RightVector * h - UP * .3).Unit, side, 1, -UP)
			end
			him:Look(eye(), look, 60, tilt):Face({ stare = 1, grin = .4 }, 1)
			him.light.CFrame = CFrame.new(him:Head().Position + side * 1.8 + V(0, 1.5, 0))
		end
		put(0, 0, 0) him:Show()
		if not c:wait(.12) then return false end
		metal(g.Position, 1.05, .85, 13) jolt(1)
		local s = coin()
		if not run(c, .13, function(a) local u = 1 - (1 - a / .13) ^ 2 open(74 * u) put(smooth(a / .13), 0, 0) him.lamp.Brightness = 1.7 * u return false end) then return false end
		-- one look: past you, then you
		if not run(c, .55, function(a)
			open(74 - 7 * math.sin(math.min(a / .3, 1) * math.pi))
			put(1 + .03 * math.sin(a * 40) * (1 - a), smooth((a - .1) / .08), 26 * s * smooth((a - .26) / .06))
			Pulse.Near('scene', 10, .3)
			return false
		end) then return false end
		if not run(c, .15, function(a) local u = a / .15 open(70 * (1 - u * u)) put(1 - smooth(u * 1.15), 1, 26 * s) him.lamp.Brightness = 1.7 * (1 - u) return false end) then return false end
		open(0)
		metal(g.Position, .9, .62, 12)
		c:gone(him, true)
		run(c, .3, function(a) open(3 * math.abs(math.sin(a / .3 * math.pi)) * (1 - a / .3)) return false end)
		return c:wait(.6) or true
	end

	------------------------------------------------------------------ SPILL
	local function duct(c: any): BasePart?
		local r = root()
		if not r then return nil end
		cache.vents = cache.vents or setmetatable({}, { __mode = 'k' })
		local list = cache.vents[c.floor]
		if not list then
			list = {}
			for _, d in c.floor:GetDescendants() do if d.Name == 'R53_F3VentCover' and d:IsA('BasePart') then table.insert(list, d) end end
			cache.vents[c.floor] = list
		end
		for _, g in list do
			local n = g.CFrame.LookVector
			local d = g.Position - eye()
			if d.Magnitude > 9 and d.Magnitude < 27 and lookingAt(g.Position, .72) and n:Dot(-d.Unit) > .25 and g.LocalTransparencyModifier == 0 and sees(eye(), g.Position + n * .8) then
				local h = H.ray(g.Position + n * 3, V(0, -14, 0))
				if h and h.Distance > 4 and h.Distance < 10 and Gone.Clear(h.Position + n * 1.5, h.Position.Y) and nobodyNear(h.Position, 7) then return g end
			end
		end
		return nil
	end
	function X.CanSpill(c: any) c.found = duct(c) return c.found ~= nil end
	function X.Spill(c: any)
		local g = c.found or duct(c)
		if not g then return false end
		local him = c:man('C1')
		if not him then return false end
		him.lamp.Range = 11 him.lamp.Brightness = 0
		local n = g.CFrame.LookVector
		local lid = double(c, g)
		local top = g.CFrame * CFrame.new(0, g.Size.Y / 2, 0)
		local rel = top:Inverse() * g.CFrame
		local function open(deg: number) lid.CFrame = top * CFrame.Angles(math.rad(deg), 0, 0) * rel end
		local ground = H.ray(g.Position + n * 3, V(0, -14, 0))
		if not ground then return false end
		local lipY, floorY = g.Position.Y - g.Size.Y / 2 + .25, ground.Position.Y
		local wall = g.Position - n * .1
		-- his way: out of the mouth, over the lip, down the wall, onto the floor and away from it
		local pts = {
			{ V(wall.X, lipY, wall.Z) - n * 6, n, UP }, { V(wall.X, lipY, wall.Z) + n * .35, n, UP },
			{ V(wall.X, lipY - 1.4, wall.Z) + n * .55, -UP, n }, { V(wall.X, floorY + 2.2, wall.Z) + n * .55, -UP, n },
			{ V(wall.X, floorY, wall.Z) + n * 2.4, n, UP }, { V(wall.X, floorY, wall.Z) + n * 6, n, UP },
		}
		local at, phase = 0, 0
		local len = {}
		local total = 0
		for i = 2, #pts do len[i] = ((pts[i] :: any)[1] - (pts[i - 1] :: any)[1]).Magnitude total += len[i] end
		local function put(x: number)
			for i = 2, #pts do
				if x <= len[i] or i == #pts then
					local A, B = pts[i - 1] :: any, pts[i] :: any
					local u = math.clamp(x / len[i], 0, 1)
					crawl(him, phase, A[1]:Lerp(B[1], u), V(0, 0, 0), UP)
					him:Place(rotOf(A[2], A[3]):Lerp(rotOf(B[2], B[3]), smooth(u)) + A[1]:Lerp(B[1], u))
					return
				end
				x -= len[i]
			end
		end
		-- it knocks once from the inside, and then it is open
		Noise.Duct(g.Position, .7, 1.1)
		if not c:wait(.45) then return false end
		him:Cycle('C', 0) put(0) him:Show()
		metal(g.Position, 1, .95, 13) jolt(.9)
		local swing = 0
		local ok = run(c, 1.6, function(a, dt)
			swing = a < .1 and 104 * (a / .1) or 96 + 10 * math.exp(-(a - .1) * 3) * math.cos((a - .1) * 13)
			open(swing)
			local d = 19 * dt
			at += d
			local b = phase phase += d / (F.Stride or 2.65) / 1.4
			put(at)
			him:Look(eye(), smooth((at - 6) / 3) * .8, 70):Face({ stare = 1, roar = .3 }, 1)
			him.lamp.Brightness = 1.8 * smooth((at - 4) / 3)
			c:lit(him) if at > 6 then steps(b, phase, him, him.at.Position) end
			Pulse.Near('scene', 14, .3)
			return at >= total
		end)
		if not ok then return false end
		c:gone(him, nil, 'crawl')
		-- it falls shut behind him
		if not run(c, .5, function(a) open(98 * (1 - (a / .5) ^ 2)) return false end) then return false end
		metal(g.Position, .5, .8, 11)
		return c:wait(.3) or true
	end

	------------------------------------------------------------------ LANES
	-- place i of three (left or right wall, the ceiling or the floor, the other wall), as things stand this moment: always inside your picture
	local function lanePlace(i: number, s: number): any
		local p = here()
		if not p then return nil end
		local d = unit(cam().CFrame.LookVector)
		local side = V(-d.Z, 0, d.X)
		for _, far in ({ { 27, 23, 31 }, { 25, 29, 21 }, { 21, 24, 18 } })[i] do
			local mid = p + d * far + V(0, 6, 0)
			if sees(eye(), mid) then
				if i == 2 then
					local h = H.ray(mid, V(0, 14, 0))
					if h and h.Normal.Y < -.9 and h.Instance.Transparency < .5 and lookingAt(h.Position - V(0, 1.5, 0), .88) then return { at = h.Position, up = h.Normal, d = d } end
					local g = Gone.Clear(p + d * far, p.Y, true, 4.4)
					if g then return { at = g, up = UP, d = d } end
				else
					local w = side * (i == 1 and s or -s)
					local h = H.ray(mid, w * 26)
					if h and h.Normal:Dot(-w) > .85 and h.Instance.Transparency < .5 and h.Instance.Size.Y > 5 and lookingAt(h.Position + h.Normal * 1.4, i == 1 and .79 or .84) and sees(eye(), h.Position + h.Normal * 1.4) then return { at = h.Position, up = h.Normal, d = d } end
				end
			end
		end
		return nil
	end
	function X.CanLanes(c: any)
		for _, s in { 1, -1 } do if lanePlace(1, s) and lanePlace(2, s) then c.found = s return true end end
		return false
	end
	function X.Lanes(c: any)
		if not c.found and not X.CanLanes(c) then return false end
		local s = c.found
		local him = c:man('C1')
		if not him then return false end
		him.lamp.Range = 12 him.lamp.Brightness = 1.9
		local now: any, phase, last = nil, 0, os.clock()
		-- he moves in the light and in the dark: his own clock, not the scene's
		local conn = RunService.RenderStepped:Connect(function()
			local t = os.clock() local dt = math.min(t - last, 1 / 20) last = t
			if not now then return end
			local b = phase
			now.gone += 15 * dt phase += 15 * dt / (F.Stride or 2.65) / 1.5
			local along = -now.d
			along = (along - now.up * along:Dot(now.up)).Unit
			local at = now.at + along * now.gone
			crawl(him, phase, at, along, now.up)
			him:Look(eye(), 1, 80):Face({ stare = 1, grin = .6 }, 1)
			c:lit(him) steps(b, phase, him, at)
		end)
		c.undo = function() conn:Disconnect() end
		for i = 1, 3 do
			local got = false
			if not c:dip(.97, function()
				local e = lanePlace(i, s) or lanePlace(2, s)
				if e then e.gone = 0 now = e got = true him:Show() else now = nil him:Show(false) end
			end, .14) then return false end
			if not got then return i > 1 end
			jolt(.35 + .2 * i) Pulse.Near('scene', 30 - 7 * i, .6)
			if not c:wait(.26) then return false end
		end
		if not c:dip(1, function() now = nil c:gone(him, true) end, .3) then return false end
		return c:wait(.9) or true
	end

	------------------------------------------------------------------ DRIFT
	function X.CanDrift(c: any) c.found = { crossing(12, 23, 4.4) } return c.found[1] ~= nil end
	function X.Drift(c: any)
		local a, b, mid = table.unpack(c.found or { crossing(12, 23, 4.4) })
		if not a then return false end
		local him = c:man('C1')
		if not him then return false end
		him.lamp.Range = 12 him.lamp.Brightness = 1.8
		local d1, d2 = unit(mid - a), unit(b - mid)
		local phase, at, v = 0, a, 31
		local D = flat(mid - a).Magnitude
		local slide = math.min(6.5, D * .55)
		local turn = d1:Cross(d2).Y >= 0 and 1 or -1
		crawl(him, 0, at, d1, UP) him:Show()
		if not run(c, 2, function(_, dt)
			at += d1 * v * dt
			local was = phase phase += v * dt / (F.Stride or 2.65) / 1.7
			crawl(him, phase, at, d1, UP) him:Look(eye(), .7, 70)
			c:lit(him) steps(was, phase, him, at)
			return flat(mid - at).Magnitude < slide or (at - a):Dot(d1) > D
		end) then return false end
		-- his hands go out from under him: sideways, one arm down, the other out
		Noise.Palm(at, 1) jolt(.8)
		local kept, s0 = him:Keep(), at
		local T = slide * 2 / v
		if not run(c, T, function(t)
			local u = t / T
			at = s0 + d1 * slide * (1 - (1 - u) ^ 2)
			local yaw = CFrame.fromAxisAngle(UP, math.rad(66) * turn * smooth(u * 1.3))
			local look = yaw:VectorToWorldSpace(d1)
			local lean = CFrame.Angles(0, 0, math.rad(24) * turn * math.sin(math.min(u * 1.15, 1) * math.pi))
			him:Cycle('C', phase):From(kept, 1):Place(rotOf(look, UP) * lean + at)
			local down = turn > 0 and 'Right' or 'Left'
			local hand = at + d1 * 2.3 + look * 1.6 + V(0, .16, 0)
			him:Arm(down, hand, -d1, (look + d1).Unit, smooth(u * 5) * (1 - smooth((u - .8) / .2)), -UP)
			him:Look(eye(), 1, 80):Face({ stare = 1, roar = .3 }, 1)
			c:lit(him)
			return false
		end) then return false end
		-- and away, before you know which way he was going
		local from, back = him:Keep(), him.at.Rotation
		v = 8
		local E = flat(b - at).Magnitude
		local e = unit(b - at)
		local gone = 0
		if not run(c, 2, function(t, dt)
			v += (33 - v) * (1 - math.exp(-dt * 10))
			gone += v * dt at += e * v * dt
			local was = phase phase += v * dt / (F.Stride or 2.65) / 1.7
			him:Cycle('C', phase):From(from, smooth(t / .12)):Place(back:Lerp(rotOf(e, UP), smooth(t / .14)) + at)
			c:lit(him) steps(was, phase, him, at)
			return gone >= E
		end) then return false end
		c:gone(him, nil, 'crawl')
		return true
	end

	------------------------------------------------------------------ BARREL
	function X.CanBarrel(c: any)
		local a, b, mid = crossing(12, 22)
		if not a then return false end
		-- the whole of its way has to be open floor
		local d = unit(mid - a)
		local want, clear = flat(mid - a).Magnitude + math.min(5, flat(b - mid).Magnitude * .5), 0
		for s = 1.5, want, 1.5 do if Gone.Clear(a + d * s, a.Y, true) then clear = s else break end end
		if clear < 8 or not lookingAt(a + d * clear * .8 + V(0, 1, 0), .9) or not sees(eye(), a + d * clear * .8 + V(0, 1, 0)) then return false end
		c.found = { a, d, clear }
		return true
	end
	function X.Barrel(c: any)
		if not c.found and not X.CanBarrel(c) then return false end
		local a, d, L = table.unpack(c.found)
		if cache.drum == nil then cache.drum = c.floor:FindFirstChild('BW5_OilDrum', true) or false end
		local src = cache.drum
		if not src or not src:IsA('BasePart') then return false end
		local q = src:Clone() :: BasePart
		q:ClearAllChildren()
		for _, x in src:GetChildren() do if x:IsA('SurfaceAppearance') then x:Clone().Parent = q end end
		q.Name = 'F3RollingDrum' q.Anchored = true q.CanCollide = false q.CanQuery = false q.CanTouch = false
		local R = math.max(q.Size.X, q.Size.Z) / 2
		local ax = UP:Cross(d) -- it rolls about this
		local lie = CFrame.fromMatrix(Vector3.zero, d, ax) -- its long side along the axle
		local function put(x: number, wob: number) q.CFrame = CFrame.new(a + d * x + V(0, R, 0)) * CFrame.fromAxisAngle(UP, wob) * CFrame.fromAxisAngle(ax, x / R) * lie end
		put(0, 0) q.Parent = workspace
		-- just enough light on it to know what it is
		local lp = Instance.new('Part')
		lp.Name = 'F3SceneLight' lp.Anchored = true lp.CanCollide = false lp.CanQuery = false lp.CanTouch = false lp.Transparency = 1 lp.Size = V(.1, .1, .1)
		local lamp = Instance.new('PointLight')
		lamp.Color = Color3.fromRGB(196, 204, 200) lamp.Range = 10 lamp.Brightness = 0 lamp.Shadows = false lamp.Parent = lp
		lp.Parent = workspace
		table.insert(c.made, lp)
		local function shine(k: number) lp.CFrame = CFrame.new(q.Position + unit(eye() - q.Position) * 3 + V(0, 2.4, 0)) lamp.Brightness = 1.2 * k end
		local tick, T = 0, L / 8.5
		-- somebody gave it a push
		Noise.Limb(a + V(0, 2, 0), .9, true)
		local ok = run(c, T, function(t)
			local u = t / T
			local x = L * (1 - (1 - u) ^ 1.9)
			put(x, .22 * u * u) shine(smooth(t / .4))
			if x - tick > R * 2.05 then tick = x metal(q.Position, .2 + .22 * (1 - u), .55 + .12 * math.random(), 13) end
			return false
		end)
		if ok then
			jolt(.5)
			run(c, .9, function(t) put(L - .18 * math.sin(t * 7) * math.exp(-t * 3.4), .22) shine(1 - smooth(t / .9)) return false end)
		end
		-- it stays where it is until you have turned your back on it for good
		task.spawn(function()
			local t0 = os.clock()
			repeat task.wait(1) until not c.floor.Parent or (os.clock() - t0 > 25 and (Gone.Hidden(q.Position - V(0, R, 0)) or Gone.Aside(q.Position)) and (eye() - q.Position).Magnitude > 25)
			q:Destroy()
		end)
		return ok
	end

	------------------------------------------------------------------ TURN
	local function overShoulder(c: any): Vector3?
		local q = mine(c)
		local p = here()
		if not q or not p or not inHall(q) then return nil end
		local look = unit(cam().CFrame.LookVector)
		for _, far in { 6.5, 8, 10 } do for _, deg in { 0, 14, -14 } do
			local g = Gone.Clear(p + dirAt(look, deg) * far, p.Y, true)
			if g and sees(eye(), g + V(0, 4, 0)) and H.ray(g + V(0, 3, 0), V(0, 34, 0)) == nil then return g end
		end end
		return nil
	end
	function X.CanTurn(c: any) c.found = overShoulder(c) return c.found ~= nil end
	function X.Turn(c: any)
		local g = c.found or overShoulder(c)
		local r = root()
		if not g or not r then return false end
		local him = c:man('S2')
		if not him then return false end
		him.lamp.Range = 11 him.lamp.Brightness = 1.9
		local to = unit(r.Position - g)
		-- caught with one hand already out, his weight still coming forward
		him:Run(.3) him:Place(rotOf(to, UP) * CFrame.Angles(math.rad(-9), 0, 0) + g)
		him:Look(eye(), 1, 60):Arm('Right', him:World('RightUpperArm').Position + to * 3 + V(0, .3, 0), UP, to, 1, -UP):Face({ stare = 1, grin = 1 }, 1):Show()
		c:lit(him) jolt(1)
		Fear.Duck(1.6, .04)
		-- (R82, Ryan: 'I don't like that he opens his mouth when he's behind, just have him smile') he does not make a sound. The hand comes down,
		-- his head goes over, and the smile goes on getting wider
		local at0, kept0 = him.at, him:Keep()
		if not run(c, .85, function(a)
			local u = smoother((a - .15) / .6)
			him:Pose('S2'):From(kept0, u):Place(at0:Lerp(rotOf(to, UP) + g + to * .4, u)):Look(eye(), 1, 60, 20 * u):Face({ stare = 1, grin = 1 + .25 * u }, 1)
			c:lit(him) Pulse.Near('scene', 6, .3)
			return false
		end) then return false end
		local from = him:Keep()
		if not run(c, .2, function(a) him:Pose('Compress'):From(from, smooth(a / .16)):Place(rotOf(to, UP) + g + to * (.4 + .2 * smooth(a / .2))):Look(eye(), 1, 70):Face({ stare = 1, grin = 1.2 }, 1) c:lit(him) return false end) then return false end
		-- and straight up
		if c:hot(.4) then return c:rush(him) end
		local kept, y, v = him:Keep(), 0, 5
		Fear.Cue('whoosh', { at = g + V(0, 8, 0), vol = .9, speed = 1.05, near = 9, life = 1.2, muffle = false, attack = .06 })
		if not run(c, .75, function(a, dt)
			v = math.min(62, v + 330 * dt) y += v * dt -- (his legs throw him: it starts from nothing)
			him:Pose('D1'):From(kept, smooth(a / .22)):Place(rotOf(to, UP) + g + to * .6 + V(0, y, 0))
			for _, k in { -1, 1 } do him:Arm(k == 1 and 'Right' or 'Left', him:World('Head').Position + V(0, 2.6, 0) + him.at.RightVector * (.5 * k), him.at.RightVector * k, UP, smooth(a / .26), him.at.LookVector) end
			him:Look(eye(), 1, 80):Face({ stare = 1, grin = 1.2 }, 1)
			c:lit(him) him.lamp.Brightness = 1.9 * (1 - smooth((y - 8) / 18))
			return y > 33
		end) then return false end
		c:gone(him, true)
		if not c:wait(.25) then return false end
		Noise.Duct(g + V(0, 36, 0), .8, 1)
		return c:wait(.8) or true
	end
end
return M
