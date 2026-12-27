--!nonstrict
-- (Dec 27, Ryan: 'choose the best things ... VERY SCARY ... for the ladder he can scare you when you go turn the pump on') THE NEW
-- FLOOR 3 SCENES. Installed into Utilities.F3Scenes (same scene class: c:ok, c:wait, c:man, c:lit, c:dip, c:gone, c:face). Client only.
-- One idea each, one ending each. Only the ladder ends in his face:
--   Valve    somebody walks up behind you, one step for every moment you turn. Stop turning and he stops. Turn round: only wet prints
--   Shower   he stands under a running safety shower with his back to you. The water stops. His head comes all the way round
--   Pool     wet hands take the rim over the wheel you just turned, and his eyes come up between them
--   Ladder   down in the bypass: he comes down the ladder head first while your back is turned
--   Friend   (two or more) he stands right behind your friend. Only you see him. His hand comes up to his mouth
--   Locker   you are hiding. There is a second breath in there with you
-- (R69, Ryan: 'having him just stare at you for a long time isn't scary, we need his quick witted actions') the moment you have
-- seen him he DOES something, inside half a second, and it is over. Nobody stands and stares.
-- His hands are always ON things (F3Figure:Arm). He moves in short bursts and stops dead; his head goes over in two ticks.
local Players = game:GetService('Players')
local RunService = game:GetService('RunService')
local U = script.Parent
local FX = require(U.Parent.Config.FX)
local F = require(U.F3Figure)
local Fear = require(U.MartyFear)
local Pulse = require(U.FearPulse)
local Noise = require(U.MartyNoise)
local RunSteps = require(U.MartyRunSteps)
local Refs = require(U.FloorRefs)
local player = Players.LocalPlayer
local V = Vector3.new
local M = {}
local STEEL = 'rbxassetid://9126003568'
M.PrintR, M.PrintL = 'rbxassetid://121440940361805', 'rbxassetid://103272734155408'
local function sat(u) return math.clamp(u, 0, 1) end
-- his head goes over like a dog's that has heard something: a tick, a hold, a tick
local function ticks(t, deg) return deg * (.55 * F.Smooth(t / .12) + .45 * F.Smooth((t - .75) / .12)) end

function M.Install(X, H)
	local root, flat, unit, cam, lookingAt, sees, ground, feetY, ray = H.root, H.flat, H.unit, H.cam, H.lookingAt, H.sees, H.ground, H.feetY, H.ray

	-- one bare wet footprint: a heel, a ball and the damp between them. Dries by itself
	local function print_(p, dir, side, life)
		local h = ray(p + V(0, 2, 0), V(0, -5, 0))
		if not h or h.Normal.Y < .95 then return end
		local b = Instance.new('Part')
		b.Name = 'F3WetPrint' b.Anchored = true b.CanCollide = false b.CanQuery = false b.CanTouch = false b.CastShadow = false b.Transparency = 1 b.Size = V(1.25, .02, 1.25)
		b.CFrame = CFrame.lookAlong(h.Position + V(-dir.Z, 0, dir.X) * .34 * side, dir) * CFrame.Angles(0, math.rad(180 - 7 * side), 0)
		local d = Instance.new('Decal')
		d.Face = Enum.NormalId.Top d.Texture = side > 0 and M.PrintR or M.PrintL d.Transparency = .12 d.Parent = b -- (our own drawing, vault Assets/Textures/BW_WetFootprint)
		b.Parent = workspace
		task.delay(life or 14, function()
			local t0 = os.clock()
			while os.clock() - t0 < 5 do d.Transparency = .12 + .88 * (os.clock() - t0) / 5 task.wait(.1) end
			b:Destroy()
		end)
		return b
	end
	M.Print = print_
	local function wetStep(p, dir, side, vol)
		print_(p, dir, side)
		local a = Instance.new('Attachment') a.Name = 'F3WetStep' a.Parent = workspace.Terrain a.WorldPosition = p
		game:GetService('Debris'):AddItem(a, 2)
		Noise.Palm(a, vol, .8)
		Noise.Step(a, vol * .55, .84)
	end

	------------------------------------------------------------------ THE VALVE: he walks only while you turn
	function X.Valve(c, id)
		local r = root()
		if not r then return false end
		local fy = feetY()
		local back = -unit(cam().CFrame.LookVector)
		local dir
		for _, turn in { 0, 18, -18, 36, -36, 55, -55 } do
			local d = CFrame.Angles(0, math.rad(turn), 0):VectorToWorldSpace(back)
			if not ray(r.Position, d * 15) and ground(r.Position + d * 9, fy) and ground(r.Position + d * 4, fy) then dir = d break end
		end
		if not dir then return false end
		local home = flat(r.Position) + V(0, fy, 0)
		local left, side, moved, still = 14, 1, 0, 0
		local last = os.clock()
		local function working() local w = player:GetAttribute('EHActiveInteraction') return type(w) == 'string' and (id == nil or w == id) end
		if M.Test then working = function() return os.clock() - c.t0 < 7 end end
		Fear.Duck(9, .1)
		while true do
			if not c:ok() then return false end
			local t = os.clock() local dt = math.min(t - last, .1) last = t
			local on = working()
			if on then moved += dt still = 0 else still += dt end
			-- a step for every .62 s of work, shorter as he gets close
			if on and moved > .62 and left > 2.6 then
				moved = 0 left -= left > 6 and 2.6 or 1.5 side = -side
				wetStep(home + dir * left, -dir, side, .34 + .5 * (1 - left / 14))
				Pulse.Near('scene', math.max(left, 8), .8)
			end
			Pulse.From(home + dir * left, .4)
			-- you turned to look: nobody. The prints stop where he stood
			if lookingAt(home + dir * left + V(0, 3, 0), .6) and t - c.t0 > .8 and left < 14 then
				Fear.Cue('drip', { at = home + dir * left, vol = 1.4, near = 9, life = 1.5, muffle = false })
				return c:wait(1.4) or true
			end
			if left <= 2.6 and not c.close then
				c.close = t
				Noise.Play('Breath', home + dir * 1.4 + V(0, 4.6, 0), 2.2, .85) -- on the back of your neck
				Pulse.Near('scene', 8, 2)
			end
			if c.close and t - c.close > 4 then return true end
			if still > 5 or t - c.t0 > 26 then return left < 12 end
			RunService.RenderStepped:Wait()
		end
	end

	------------------------------------------------------------------ THE SHOWER: water falling on somebody
	local function drops(parent, rate, size, life, speed, spread, accel, tex)
		local e = Instance.new('ParticleEmitter')
		e.Texture = tex or FX.Textures.Spray
		e.Rate = rate e.Lifetime = NumberRange.new(life * .8, life) e.Speed = NumberRange.new(speed * .85, speed * 1.1) e.SpreadAngle = Vector2.new(spread, spread)
		e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, size), NumberSequenceKeypoint.new(1, size * 1.5) })
		e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, .35), NumberSequenceKeypoint.new(.7, .5), NumberSequenceKeypoint.new(1, 1) })
		e.Color = ColorSequence.new(Color3.fromRGB(176, 196, 202)) e.LightInfluence = 1 e.LightEmission = .15
		e.Acceleration = accel or V(0, -34, 0) e.Rotation = NumberRange.new(0, 360) e.EmissionDirection = Enum.NormalId.Top e.Parent = parent
		return e
	end
	function X.FindShower(c, d)
		local r = root()
		if not r then return nil end
		if not c.floor or not r then return nil end
		H.showers[c.floor] = H.showers[c.floor] or (function() local t = {} for _, x in c.floor:GetDescendants() do if x.Name == 'F3SafetyShower' and x:IsA('Model') then table.insert(t, x) end end return t end)()
		for _, m in H.showers[c.floor] do
			local p = m:GetPivot().Position + V(0, 5, 0)
			local far = (p - r.Position).Magnitude
			if far > 9 and far < (d or 34) and lookingAt(p, .5) and sees(cam().CFrame.Position, p + unit(r.Position - p) * 1.6) then return m end
		end
		return nil
	end
	function X.CanShower(c) return X.FindShower(c) ~= nil end
	function X.Shower(c)
		local m = X.FindShower(c, 60)
		if not m then return false end
		local cf, size = m:GetBoundingBox()
		local foot = m:GetPivot().Position
		local out = unit(root().Position - foot)
		local look = flat(m:GetPivot().LookVector)
		if math.abs(look:Dot(out)) > .2 then out = look * math.sign(look:Dot(out)) end
		local top = foot + V(0, size.Y - .55, 0) + out * .95
		local fy = foot.Y
		local stand = V(top.X, fy, top.Z)
		local him = c:man('S1')
		if not him then return false end
		him.lamp.Range = 13 him.lamp.Brightness = 0
		local function part(p, s)
			local b = Instance.new('Part') b.Name = 'F3SceneWater' b.Anchored = true b.CanCollide = false b.CanQuery = false b.CanTouch = false b.Transparency = 1 b.Size = s b.CFrame = CFrame.new(p) b.Parent = workspace
			table.insert(c.made, b) return b
		end
		local water = {}
		local function flow(...) local e = drops(...) table.insert(water, e) return e end
		-- his back to you, his head down, water running off him; then his head comes round, further than a head goes
		local function put(turn, bow)
			him:Pose('S2'):Turn('UpperTorso', 'X', -13 * bow):Turn('UpperTorso', 'Y', turn * .16):Turn('Head', 'X', -24 * bow):Turn('Head', 'Y', turn):Place(CFrame.lookAlong(stand, -out))
			local h = him:Head().Position
			him.light.CFrame = CFrame.new(h + out * 3.2 + V(-out.Z, 0, out.X) * 1.6 + V(0, .4, 0))
		end
		put(0, 1)
		Fear.Duck(10, .12)
		Fear.Cue('creak', { id = 'rbxassetid://9113374356', at = top, vol = 1.4, startAt = 2, near = 14, life = 1.6, muffle = false }) -- the chain is pulled
		if not c:wait(.5) then return false end
		local rain = Fear.Cue('water', { id = 'rbxassetid://9120607899', at = top - V(0, 2, 0), vol = 6, speed = 1.2, startAt = .8, near = 13, life = 12, muffle = false, exact = true })
		if not c:dip(.5, function()
			him:Show()
			for _, x in { -.22, 0, .22 } do for _, z in { -.2, .2 } do
				local e = flow(part(top + V(x, 0, z), V(.12, .05, .12)), 34, .05, .16, 19, 2) e.EmissionDirection = Enum.NormalId.Bottom e.Squash = NumberSequence.new(2.6) e.Orientation = Enum.ParticleOrientation.VelocityParallel
			end end
			local h = him:World('Head').Position
			flow(part(h + V(0, .85, 0), V(.5, .05, .5)), 60, .1, .32, 3.2, 75)
			for _, n in { 'LeftUpperArm', 'RightUpperArm' } do flow(part(him:World(n).Position + V(0, .2, 0), V(.4, .05, .4)), 40, .09, .34, 2.6, 75) end
			for _, n in { 'LeftHand', 'RightHand' } do flow(part(him:World(n).Position - V(0, .45, 0), V(.12, .05, .12)), 22, .05, .5, .4, 6) end
			flow(part(stand + V(0, .08, 0), V(1.7, .05, 1.7)), 70, .1, .22, 4.5, 60)
			local m = flow(part(stand + V(0, 3, 0), V(1.4, 5, 1.4)), 5, 1.6, 1.6, .5, 40, V(0, .4, 0), FX.Textures.Mist) m.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(.3, .86), NumberSequenceKeypoint.new(1, 1) })
			him.lamp.Brightness = 1.6
		end) then return false end
		local seen, last, off, turned = 0, os.clock(), nil, nil
		if not c:wait(12, function()
			local t = os.clock() local dt = t - last last = t
			local on = lookingAt(top - V(0, 2.5, 0), .84)
			if on then seen += dt end
			Pulse.Near('scene', 24, .3) Pulse.From(stand, .3)
			if seen > .4 and not off then -- you have seen him. The water stops by itself
				off = t
				for _, e in water do e.Enabled = false end
				if rain then Fear.FadeOut(rain, .12) end
				Fear.Cue('metal', { id = STEEL, at = top, vol = .8, speed = 1.5, near = 13, life = 1, muffle = false, exact = true })
				for k = 0, 4 do task.delay(.5 + k * .62, function() if not c.dead then Fear.Cue('drip', { at = stand, vol = 1.5, near = 13, life = 1.2, muffle = false }) end end) end
			end
			local a = off and t - off - .55 or -1
			if a > 0 and not turned then turned = t Noise.Play('Joints', top - V(0, 1.6, 0), 1.7) task.delay(.32, function() if not c.dead then Noise.Play('Joints', top - V(0, 1.6, 0), 2, .8) end end) end
			-- his shoulder, a stop, and all the way
			local turn = a > 0 and (62 * F.Smooth(a / .12) + 84 * F.Smooth((a - .34) / .14)) or 0
			put(turn, 1 - .75 * F.Smooth(a / .5))
			him:Face({ stare = 1, grin = F.Smooth((a - .4) / .12) }, F.Smooth(a / .12))
			return a > .72
		end) then return false end
		if not turned then return true end
		Pulse.Kick(.9)
		-- the lamps drop for a blink and he is off the plate. What you hear, and what the floor shows, runs at you and stops
		if not c:dip(.95, function() c:gone(him, true) end, .18) then return false end
		local p, side = stand, 1
		local face = unit(root().Position - stand)
		local n = math.clamp(math.floor(((flat(root().Position) - flat(stand)).Magnitude - 3) / 2.4), 1, 5)
		for k = 1, n do p = p + face * 2.4 side = -side wetStep(p, face, side, .55 + .12 * k) if not c:wait(.13) then return false end end
		wetStep(p + face * 1.2, face, -side, 1)
		return c:wait(1.2) or true
	end

	------------------------------------------------------------------ THE POOL: two hands, then his eyes
	function X.Pool(c, i)
		local w, st = Refs.Find(c.floor, 'BedWater' .. i), Refs.Find(c.floor, 'BedStand' .. i)
		if not (w and st and root()) then return false end
		local out = V(math.sign(st.Position.X - w.Position.X), 0, 0)
		local along = V(0, 0, 1)
		-- the rim over your head, a step to the side of the wheel
		local z = math.clamp(root().Position.Z, w.Position.Z - w.Size.Z / 2 + 3, w.Position.Z + w.Size.Z / 2 - 3)
		local rim
		for _, dz in { 0, 1.6, -1.6, 3 } do
			for x = 0, 5, .25 do
				local h = ray(V(st.Position.X, w.Position.Y + 6, z + dz) - out * x, V(0, -6, 0))
				if h and h.Position.Y > w.Position.Y + .6 and h.Instance.Name == 'Coping' then rim = V(h.Position.X, h.Position.Y, z + dz) break end
			end
			if rim then break end
		end
		if not rim then return false end
		local inside = rim - out * 2.1 -- where he stands in the water, behind the wall
		local him = c:man('S1')
		if not him then return false end
		him.lamp.Range = 9 him.lamp.Brightness = 0
		Fear.Duck(9, .08)
		for k = 0, 3 do Fear.Cue('drip', { at = inside + V(0, -1, 0), vol = 1.7, near = 14, life = 1.4, muffle = false }) if not c:wait(.42 - .06 * k) then return false end end
		Fear.Cue('water', { at = inside, vol = 2, speed = .62, near = 14, life = 4, muffle = false })
		local hands = { Left = 0, Right = 0 }
		local seen, t0, last, tilt0, down = 0, os.clock(), os.clock(), nil, nil
		him:Show()
		local slap = {}
		while true do
			if not c:ok() then return false end
			local t = os.clock() local dt = t - last last = t
			local a = t - t0
			-- a hand, the other hand, then slowly the head between them, only as far as his eyes
			local up = F.Smoother((a - 1.05) / .7)
			local sink = down and F.Smooth((t - down) / .3) or 0
			local grip = down and 1 - F.Smooth((t - down - .16) / .16) or 1 -- (the hands go last)
			local feet = inside + V(0, -7.55 + 1.66 * up - 3.2 * sink, 0)
			him:Pose('S1'):Turn('UpperTorso', 'X', -7):Turn('Head', 'X', -9 * up + 12 * sink):Turn('Head', 'Z', tilt0 and 24 * F.Smooth((t - tilt0) / .1) * (1 - sink) or 0)
			local lunge = tilt0 and F.Smooth((t - tilt0) / .12) * (1 - sink) or 0
			him:Place(CFrame.lookAlong(feet + out * .7 * lunge + V(0, 1.1 * lunge, 0), out))
			local face = unit(cam().CFrame.Position - rim)
			for name, s in { Left = -1, Right = 1 } do
				local start = name == 'Left' and 0 or .62
				local k = F.Smooth((a - start) / .16)
				if a > start + .13 and not slap[name] then
					slap[name] = true
					local h = Instance.new('Attachment') h.Parent = workspace.Terrain h.WorldPosition = rim game:GetService('Debris'):AddItem(h, 2)
					Noise.Palm(h, 1.1, .78) Pulse.Kick(.55)
				end
				local on = rim + along * (s * out.X * 1.15) + V(0, .3 + .7 * (1 - k), 0) - out * (.12 + .5 * (1 - k))
				-- the grab: his near hand comes off the rim and at you, over the wheel, and is gone again
				if name == 'Right' and tilt0 then local g = F.Smooth((t - tilt0) / .11) * (1 - sink) on = on:Lerp(rim + out * 1.9 + along * (s * out.X * .5) + V(0, 1.05, 0), g) end
				him:Arm(name, on:Lerp(on - out * 1.4 - V(0, 1.6, 0), 1 - grip * k), (V(0, .3, 0) - out * .6 + along * (s * out.X * .9)).Unit, (out + V(0, -.5, 0)).Unit, 1, V(0, -1, 0) - out * .4)
			end
			him:Look(cam().CFrame.Position, up * (1 - sink), 35)
			local head = him:Head().Position
			him.light.CFrame = CFrame.new(rim + face * 2.6 + V(0, 1.6, 0))
			him.lamp.Brightness = 1.5 * F.Smooth(a / .5) * (1 - .9 * sink)
			him:Face(tilt0 and { roar = 1 } or { stare = 1 }, up)
			Pulse.Near('scene', 12, .3) Pulse.From(rim, .3)
			if up > .7 and not down then
				if lookingAt(head, .8) then seen += dt end
				if seen > .16 and not tilt0 then tilt0 = t Noise.Play('Hiss', head, 1.9) Pulse.Kick(1) end
				if (tilt0 and t - tilt0 > .42) or a > 5 then down = t Fear.Cue('water', { id = 'rbxassetid://9117644077', at = inside, vol = 4, startAt = .3, near = 12, life = 3, muffle = false, exact = true }) end
			end
			if down and t - down > .5 then break end
			RunService.RenderStepped:Wait()
		end
		c:gone(him)
		return c:wait(.8) or true
	end

	------------------------------------------------------------------ THE LADDER: head first, while your back is turned
	-- only once the key is down there with you: then the wheel is next, and your back is to the ladder
	local function hasKey(floor)
		local stand = Refs.Find(floor, 'BypassStand')
		return player:GetAttribute('EHCarriedKind') == 'BypassKey' or (stand ~= nil and stand:GetAttribute('EHInstalledItem') ~= nil and (floor:GetAttribute('WheelTurns') or 0) < 2)
	end
	function X.CanLadder(c)
		local r = root()
		local l = Refs.Find(c.floor, 'HatchLadder')
		return r ~= nil and l ~= nil and r.Position.Y < l.Position.Y + 1 and r.Position.Y > l.Position.Y - 9 and (r.Position - l.Position).Magnitude < 40 and (r.Position - l.Position).Magnitude > 13
			and (M.Test or hasKey(c.floor))
	end
	function X.Ladder(c)
		if not X.CanLadder(c) then return false end
		local l = Refs.Find(c.floor, 'HatchLadder')
		local out = V(0, 0, -1) -- off the wall, into the room
		local plane = l.Position.Z - .28 -- the front of the rungs
		local x, y0, yEnd = l.Position.X, l.Position.Y + 9.5, l.Position.Y + 1.1 -- his hips, from the hatch down to where his head is level with you
		local him = c:man('K1')
		if not him then return false end
		him.lamp.Range = 14 him.lamp.Brightness = 0
		local down = V(0, -1, 0)
		local rot = CFrame.fromMatrix(Vector3.zero, down:Cross(out), out)
		local RUNG = 1.1
		local function pose(y, reach, tilt, open)
			-- on all fours down the rungs; hands on real rungs below him, his face turned up out of the wall to look at you
			him:Pose('Land'):Place(rot + V(x, y, plane) + out * .35):Look(cam().CFrame.Position, reach, 96, tilt)
			local step = math.floor(y / RUNG) * RUNG
			for name, s in { Left = -1, Right = 1 } do
				local ry = step - 2.6 - ((s == 1) == (math.floor(y / RUNG) % 2 == 0) and RUNG or 0)
				him:Arm(name, V(x + s * .62, ry, plane) + out * .12, (out * .8 + V(s * .6, 0, 0)).Unit, (V(0, -1, 0) - out * .25).Unit, reach, -out)
			end
			him:Face({ grin = 1, stare = .5, roar = open }, 1)
			local h = him:Head().Position
			him.light.CFrame = CFrame.new(h + unit(cam().CFrame.Position - h) * 3 + V(0, .6, 0))
		end
		local function rung(y, vol) Fear.Cue('metal', { id = STEEL, at = V(x, y, plane), vol = vol, speed = 1.35 + .1 * math.random(), near = 13, far = 90, life = 1.1, muffle = false, exact = true }) end
		Fear.Duck(12, .08)
		-- one rung, up at the hatch. A long wait. Then the next
		rung(y0 + 1, .5)
		if not c:wait(.9) then return false end
		him:Show()
		local y, seen, last, freeze = y0, 0, os.clock(), nil
		local n, nextAt = 0, 0
		local from, to, at = y0, y0, os.clock()
		while true do
			if not c:ok() then return false end
			local t = os.clock() local dt = t - last last = t
			local u = F.Smooth((t - at) / .17)
			y = from + (to - from) * u
			if t >= nextAt and u >= 1 and not freeze then
				if y <= yEnd + .05 then freeze = t
				else
					n += 1 from = y to = math.max(yEnd, y - RUNG) at = t
					nextAt = t + ({ .7, .55, .42, .36, .3, .26, .23, .2 })[math.min(n, 8)] -- slow, then he doesn't bother being quiet
					rung(to - 2, .55 + .09 * n)
				end
			end
			pose(y, 1, freeze and ticks(t - freeze, 28) or 0, 0)
			him.lamp.Brightness = 1.7 * F.Smooth((t - c.t0 - .9) / 1.2)
			Pulse.Near('scene', math.max(30 - 2.4 * n, 11), .3) Pulse.From(V(x, y, plane), .3)
			local watching = lookingAt(him:Head().Position, .72)
			if watching then seen += dt end
			if freeze and seen > .3 and t - freeze > .22 then break end
			-- you never looked: he is there, he breathes, and when you do look the ladder is empty
			if freeze and t - freeze > 3 then
				Noise.Play('Breath', him:Head().Position, 2.4) if not c:wait(1.2) then return false end
				return c:dip(.8, function() c:gone(him, true) end)
			end
			RunService.RenderStepped:Wait()
		end
		-- he lets go of the wall
		local h0 = him.at
		Noise.Play('Hiss', him:Head().Position, 1.8)
		local t0 = os.clock()
		while os.clock() - t0 < .24 do
			if not c:ok() then return false end
			local u = ((os.clock() - t0) / .24) ^ 2
			local eye = cam().CFrame.Position
			local want = CFrame.lookAlong(eye - V(0, 5.6, 0) + unit(h0.Position - eye) * 3.4, unit(eye - h0.Position))
			him:Mix('Compress', 'Reach', u):Place(h0:Lerp(want, u)):Look(eye, 1, 96):Face({ roar = 1 }, u)
			c:lit(him)
			RunService.RenderStepped:Wait()
		end
		return c:face(him, .55, 'sweep')
	end

	------------------------------------------------------------------ BEHIND YOUR FRIEND: only you see him
	local function friend(c)
		local r = root()
		if not r then return nil end
		local list = M.Others and M.Others() or {}
		if not M.Others then for _, p in Players:GetPlayers() do if p ~= player and p.Character and not p:GetAttribute('EHHiding') and not p:GetAttribute('EHInVent') and (p:GetAttribute('EHLifeState') or 'Alive') == 'Alive' then table.insert(list, p.Character) end end end
		for _, ch in list do
			local q = ch:FindFirstChild('HumanoidRootPart')
			if q then
				local d = (q.Position - r.Position).Magnitude
				if d > 13 and d < 38 and lookingAt(q.Position, .8) and q.AssemblyLinearVelocity.Magnitude < 3 and sees(cam().CFrame.Position, q.Position + V(0, 1.4, 0)) then
					local away = unit(q.Position - r.Position)
					local side = V(-away.Z, 0, away.X)
					for _, s in { .55, -.55, .9, -.9 } do
						local g = ground(q.Position + away * 1.9 + side * s, q.Position.Y - 3)
						if g and sees(cam().CFrame.Position, g + V(0, 6.2, 0)) then return q, g end
					end
				end
			end
		end
		return nil
	end
	function X.CanFriend(c) return friend(c) ~= nil end
	function X.Friend(c)
		local q, g = friend(c)
		if not q then return false end
		local him = c:man('S1')
		if not him then return false end
		him.lamp.Range = 9 him.lamp.Brightness = 1.2
		local start = q.Position
		local function pose(hush, tilt)
			local face = unit(cam().CFrame.Position - g)
			him:Pose('S2'):Turn('UpperTorso', 'X', -10):Place(CFrame.lookAlong(g, face)):Look(cam().CFrame.Position, 1, 40, tilt)
			if hush > 0 then
				local h = him:Head()
				him:Arm('Right', h.Position + face * .74 + V(0, -.2, 0) + V(face.Z, 0, -face.X) * -.06, (V(0, -1, 0) + V(-face.Z, 0, face.X) * .5).Unit, V(0, 1, 0), hush, -face)
			end
			c:lit(him)
		end
		Fear.Duck(6, .08) -- everything goes quiet: that is all the warning there is
		if not c:wait(.5) then return false end
		if not c:dip(.45, function() him:Show() pose(0, 0) end) then return false end
		local seen, last, up = 0, os.clock(), nil
		c:wait(7, function()
			local t = os.clock() local dt = t - last last = t
			local on = lookingAt(g + V(0, 5, 0), .8)
			if on then seen += dt end
			if seen > .3 and not up then up = t Noise.Play('Clicks', nil, .7) end
			pose(up and F.Smooth((t - up) / .2) or 0, up and -16 * F.Smooth((t - up - .3) / .08) or 0)
			Pulse.Near('scene', 20, .3)
			-- your friend walked off, you looked away, or he has made his point
			return (q.Position - start).Magnitude > 2.5 or (seen > .4 and not on) or (up and t - up > .95)
		end)
		if c.dead then return false end
		-- he ducks down behind them, quick, and that is all
		local t0 = os.clock()
		while os.clock() - t0 < .16 do
			if not c:ok() then return false end
			local u = (os.clock() - t0) / .16
			him:Mix('S2', 'U1', u):Place(CFrame.lookAlong(g + unit(g - cam().CFrame.Position) * .8 * u, unit(cam().CFrame.Position - g)))
			RunService.RenderStepped:Wait()
		end
		return c:dip(.6, function() c:gone(him, true) end, .12)
	end

	------------------------------------------------------------------ THE LOCKER: a second breath
	function X.Locker(c)
		c.hide = true
		local id = player:GetAttribute('EHHiding')
		local function ear(kind, side, vol, speed)
			local cf = cam().CFrame
			Noise.Play(kind, cf.Position + cf.RightVector * side - cf.LookVector * .5, vol, speed)
		end
		Fear.Duck(14, .06)
		-- yours: slow, in front of you
		for k = 1, 2 do ear('Breath', 0, .55, 1.12) if not c:wait(2.3) then return false end end
		-- and one that does not fit between them. It is lower, and it is beside you
		ear('Breath', 1.1, 1.1, .74)
		if not c:wait(1.1) then return false end
		ear('Breath', 0, .55, 1.12)
		if not c:wait(1.5) then return false end
		ear('Breath', 1, 1.5, .7) Pulse.Kick(.5)
		if not c:wait(2.6) then return false end
		-- you both hold it
		if not c:wait(1) then return false end
		ear('Joints', 1, .9, .9) -- something in there with you turns its head
		if not c:wait(.45) then return false end
		ear('Inhale', .6, 1.7, .86) Pulse.Kick(.9)
		c:wait(12, function() return player:GetAttribute('EHHiding') ~= id end)
		return true
	end
end
return M
