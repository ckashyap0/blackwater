--!nonstrict
-- SCARES THAT FIND YOU (Dec 27 R75, Ryan: 'as soon as I'm done with a task I'm outta there and I can't see the scare ... it seems too
-- staged ... make it natural where the player genuinely doesn't know what is coming'). Installed into Utilities.F3Scenes.
-- None of these belongs to a place or a job. Each is built round what YOU are doing this second: where you are running, whether you
-- just looked over your shoulder, whether your hands are busy. If the spot is wrong it simply does not happen, and something else does.
--   Cross    you run. He sprints across in front of you, from behind one thing to behind another
--   Lunge    you run. He comes out of the side of your view, straight at you
--   Pass     somebody is running up behind you. He overtakes you, close enough to feel, and runs on
--   Turn     you look back. He was right there. He bolts, or he does not
--   Nearer   the lights stutter. Each time they are back he is nearer
--   Beside   your hands are busy. A face comes in next to yours, looking at what you are doing. Then at you
--   Echo     your own footsteps, and one pair too many. Stop, and they take two more
--   Steam    a joint lets go beside you. That is all. (So that a bang is never a promise)
-- SAFETY: at most two darks a second, no white flash, the camera is never moved, no wounds. Everything ends in seconds.
local Players = game:GetService('Players')
local RunService = game:GetService('RunService')
local U = script.Parent
local F = require(U.F3Figure)
local Fear = require(U.MartyFear)
local Pulse = require(U.FearPulse)
local Noise = require(U.MartyNoise)
local RunSteps = require(U.MartyRunSteps)
local Mono = require(U.F3Mono)
local Gone = require(U.F3Gone)
local player = Players.LocalPlayer
local V = Vector3.new
local M = {}
local smooth = F.Smooth
M.Again = { Cross = true, Lunge = true, Pass = true, Turn = true, Nearer = true, Beside = true, Echo = true, Steam = true } -- (may come back in the same run)

-- ALL OVER YOU: in from wherever he is in a tenth of a second, both hands round your eyes, his head never still. false = it was stopped
function M.Maul(c, him, sec, id)
	local cam = workspace.CurrentCamera
	Fear.Scare(nil, 1.3, id)
	Pulse.Kick(1)
	Mono.Face(sec + .1)
	him:Show()
	him.lamp.Enabled = true him.lamp.Range = 6 him.lamp.Brightness = 2.1
	local t0, side, phase = os.clock(), math.random() < .5 and -1 or 1, math.random()
	local seed = math.random() * 99
	while true do
		if not c:ok() then Mono.Off(.2) return false end
		local a = os.clock() - t0
		if a > sec then break end
		local u = a / sec
		local cf = cam.CFrame
		local look, right, up = cf.LookVector, cf.RightVector * side, cf.UpVector
		local into = 1 - (1 - math.clamp(a / .1, 0, 1)) ^ 3
		local d = 4.2 - 2.55 * into - .75 * smooth(u)
		-- it shudders: three speeds on top of each other, so there is no beat in it
		local k = .1 + .1 * u
		local jx = math.noise(a * 27, seed) * k * 2 + .34 * math.sin(a * 13) * (1 - .5 * u)
		local jy = math.noise(a * 31, seed + 5) * k * 2 - .08
		him:Run(phase + u):PlaceHead(cf.Position + look * d + right * jx + up * jy, CFrame.lookAlong(Vector3.zero, -look, up) * CFrame.Angles(0, 0, math.rad(27 * math.sin(a * 11 + seed) + 16 * math.noise(a * 24, seed + 9))))
		him:Face({ roar = 1, stare = .6 }, smooth(a / .05))
		for _, s in { -1, 1 } do
			local on = smooth((a - (s == side and .05 or .17)) / .08)
			local claw = math.sin(a * 17 + s) * .07
			him:Arm(s == 1 and 'Left' or 'Right', cf.Position + look * (1.12 - .35 * u) + cf.RightVector * (s * (.66 - .16 * u)) + up * (.24 * s * side + claw), -up + cf.RightVector * s, up * .8 - look * .5, on, -look)
		end
		him.light.CFrame = CFrame.new(cf.Position + look * .35 + V(0, .45, 0))
		Mono.Set(1, .02 + .95 * smooth((u - .9) / .1))
		RunService.RenderStepped:Wait()
	end
	Mono.Off(.5)
	return true
end

function M.Install(X, H)
	local root, flat, unit, cam, lookingAt, sees, feetY = H.root, H.flat, H.unit, H.cam, H.lookingAt, H.sees, H.feetY
	local FACE = { roar = .7, stare = 1 }
	local function going() -- where you are heading, and how fast
		local r = root()
		local v = r and flat(r.AssemblyLinearVelocity) or Vector3.zero
		if v.Magnitude > 5 then return v.Unit, v.Magnitude end
		return unit(cam().CFrame.LookVector), 0
	end
	local function here() Gone.Refresh() local r, y = root(), feetY() if not (r and y) then return nil end return flat(r.Position) + V(0, y, 0), r end
	local function dirAt(d, deg) return CFrame.Angles(0, math.rad(deg), 0):VectorToWorldSpace(d) end
	-- he can run the whole line
	local function lane(a, b)
		local d = b - a
		for s = 0, d.Magnitude, 2.6 do if not Gone.Clear(a + d.Unit * s, a.Y, true) then return false end end
		return true
	end
	-- run him along a line of points while `each` says so
	local function sprint(c, him, from, to, speed, each)
		local at, phase, last, face = from, math.random(), os.clock(), nil
		while true do
			if not c:ok() then return false end
			local t = os.clock() local dt = math.min(t - last, 1 / 20) last = t
			local goal = typeof(to) == 'function' and to() or to
			local d = flat(goal - at)
			if d.Magnitude < .6 then return true end
			local go = math.min(speed * dt, d.Magnitude)
			at += d.Unit * go
			local b = phase
			phase += go / F.RunStride
			local far = (cam().CFrame.Position - at).Magnitude
			face = unit(face and face:Lerp(d.Unit, 1 - math.exp(-dt * 13)) or d, d.Unit) -- (he leans into a turn, he never snaps round)
			him:Run(phase):Place(CFrame.lookAlong(at, face) * CFrame.Angles(math.rad(-8), 0, 0))
			if RunSteps.Contact(b, phase, 2) then RunSteps.Strike(at, V(-d.Unit.Z, 0, d.Unit.X), phase, math.min(far, 16)) end
			c:lit(him)
			if each and each(at, far, d.Magnitude, dt) then return true end
			RunService.RenderStepped:Wait()
		end
	end
	-- out of sight for good: he keeps running until you cannot see him, wherever you look by then
	local function leave(c, him, speed)
		if not Gone.Hidden(him.at.Position) and not Gone.Go(him, c.floor, speed, function() return c:ok() end) then return false end
		c:gone(him)
		return true
	end
	------------------------------------------------------------------ CROSS
	local function crossing()
		local p = here()
		if not p then return nil end
		local d, v = going()
		if v < 6 or unit(cam().CFrame.LookVector):Dot(d) < .6 then return nil end
		-- the hall and the rooms are never square to you, so he needs no straight line: out from behind one thing, through a point in front of
		-- you, in behind another, as far apart as they can be
		local side = V(-d.Z, 0, d.X)
		for _ = 1, 2 do
			local mid = Gone.Clear(p + d * (13 + math.random() * 20) + side * (math.random() - .5) * 10, p.Y)
			if mid and not Gone.Hidden(mid, true) then
				local ends = Gone.Ends(mid, 25, 14, true)
				local a, b, w = nil, nil, -.1
				for i, x in ends do for j = 1, i - 1 do
					local y = ends[j]
					local k = x.dir:Dot(y.dir)
					if k < w then a, b, w = x.p, y.p, k end
				end end
				if a then if math.random() < .5 then a, b = b, a end return a, b, mid end
			end
		end
		return nil
	end
	function X.CanCross(c) c.found = { crossing() } return c.found[1] ~= nil end
	function X.Cross(c)
		local a, b, mid = table.unpack(c.found or { crossing() })
		if not a then return false end
		local him = c:man('S1')
		if not him then return false end
		him.lamp.Range = 16 him.lamp.Brightness = 2.4
		him:Place(CFrame.lookAlong(a, unit(b - a))):Show()
		local hit = false
		local turned = false
		return sprint(c, him, a, function() if him.at and not turned and flat(him.at.Position - mid).Magnitude < 1.2 then turned = true end return turned and b or mid end, 37, function(at, far)
			him:Look(cam().CFrame.Position, 1, 80):Face(FACE, 1)
			if not hit and (sees(cam().CFrame.Position, at + V(0, 4.6, 0)) or (at - mid).Magnitude < 3) then hit = true Fear.Scare(at + V(0, 4, 0), 1.1, 'peek') end
			Pulse.Near('scene', math.min(far, 14), .3)
			return false
		end) and leave(c, him, 37)
	end
	------------------------------------------------------------------ LUNGE
	local function ambush()
		local p = here()
		if not p then return nil end
		local look = unit(cam().CFrame.LookVector)
		local s = math.random() < .5 and -1 or 1
		for _, deg in { 62 * s, -62 * s, 80 * s, -80 * s, 48 * s, -48 * s } do
			local d = dirAt(look, deg)
			for _, far in { 20, 16, 13 } do
				local g = Gone.Clear(p + d * far, p.Y)
				if g and lane(g, p + d * 4) and not Gone.Hidden(g, true) then return g end
			end
		end
		return nil
	end
	function X.CanLunge(c) local cf = cam().CFrame if H.ray(cf.Position, unit(cf.LookVector) * 4) then return false end c.found = ambush() return c.found ~= nil end
	function X.Lunge(c)
		local a = c.found or ambush()
		if not a then return false end
		local him = c:man('S1')
		if not him then return false end
		him.lamp.Range = 16 him.lamp.Brightness = 2.6
		him:Place(CFrame.lookAlong(a, unit(root().Position - a))):Show()
		Noise.Play('Hiss', a + V(0, 4, 0), 2)
		local t0 = os.clock()
		-- (faster than you, whichever way you are going)
		local ok = sprint(c, him, a, function() local r = root() return r and flat(r.Position) + V(0, a.Y, 0) or a end, 44, function(_, _, left)
			him:Look(cam().CFrame.Position, 1, 70):Face(FACE, 1)
			Pulse.Near('scene', left, .3)
			return left < 4.6 or os.clock() - t0 > 1.6
		end)
		if not ok then return false end
		return c:face(him, .62, 'approach')
	end
	------------------------------------------------------------------ PASS
	local function behindYou()
		local p = here()
		if not p then return nil end
		local d, v = going()
		if v < 8 or unit(cam().CFrame.LookVector):Dot(d) < .7 then return nil end
		local r = V(-d.Z, 0, d.X)
		for _, s in math.random() < .5 and { 2.5, -2.5 } or { -2.5, 2.5 } do
			local a = p - d * 14 + r * s
			if lane(a, p + d * 9 + r * s) then return a, d, r * s end
		end
		return nil
	end
	function X.CanPass(c) c.found = { behindYou() } return c.found[1] ~= nil end
	function X.Pass(c)
		local a, d, off = table.unpack(c.found or { behindYou() })
		if not a then return false end
		local him = c:man('S1')
		if not him then return false end
		him.lamp.Range = 13 him.lamp.Brightness = 2
		him:Place(CFrame.lookAlong(a, d)):Show()
		Fear.Duck(3, .06)
		local passed = nil
		local ok = sprint(c, him, a, function()
			local r = root()
			if not r then return a end
			if passed then return passed end
			-- he keeps to his side of you until he is past
			local me = flat(r.Position) + V(0, a.Y, 0)
			local ahead = (him.at.Position - me):Dot(d)
			if ahead > 1.5 then
				passed = Gone.Path(him.at.Position, c.floor, 30)
				if not passed then local e = 4 while e < 40 and Gone.Clear(him.at.Position + d * e, a.Y) do e += 2 end passed = him.at.Position + d * (e - 2) end
				local w = him:Head().Position
				Fear.Scare(w, 1.15, 'neck')
				Fear.Cue('whoosh', { at = w, vol = 2.4, speed = 1.15, near = 10, life = 1.2, muffle = false })
				return passed
			end
			return me + off + d * 9
		end, 41, function(at, far)
			if passed then
				-- he looks back at you over his shoulder. He is smiling
				him:Look(cam().CFrame.Position, smooth((far - 5) / 5), 118):Face({ grin = 1, stare = 1 }, 1)
				him.lamp.Brightness = 2 * math.clamp(1 - (far - 14) / 18, 0, 1)
			end
			Pulse.Near('scene', far, .3) Pulse.From(at, .3)
			return false
		end)
		if not ok then return false end
		if (him.at.Position - root().Position).Magnitude > 34 then c:gone(him) return true end
		return leave(c, him, 41)
	end
	------------------------------------------------------------------ TURN
	local function backThere()
		local p = here()
		if not p then return nil end
		local look = unit(cam().CFrame.LookVector)
		for _, far in { 8, 10, 7 } do for _, deg in { 0, 14, -14 } do
			local d = dirAt(look, deg)
			local g = Gone.Clear(p + d * far, p.Y)
			if g and lane(p + d * 3.4, g) then return g end
		end end
		return nil
	end
	function X.CanTurn(c) c.found = backThere() return c.found ~= nil end
	function X.Turn(c)
		local g = c.found or backThere()
		if not g then return false end
		local him = c:man('S2')
		if not him then return false end
		him.lamp.Range = 13 him.lamp.Brightness = 2.4
		-- caught in the middle of a step, one hand already out
		local to = unit(root().Position - g)
		him:Run(.3):Place(CFrame.lookAlong(g, to) * CFrame.Angles(math.rad(-9), 0, 0)):Look(cam().CFrame.Position, 1, 60)
		him:Arm('Right', him:World('RightUpperArm').Position + to * 3 + V(0, .3, 0), V(0, 1, 0), to, 1, V(0, -1, 0)):Face(FACE, 1):Show()
		c:lit(him)
		Fear.Scare(g + V(0, 4, 0), 1.2, 'behind')
		local bolt = math.random() < .55
		if not c:wait(.2 + math.random() * .22, function() c:lit(him) return false end) then return false end
		if not bolt then return c:face(him, .6, 'behind') end
		return leave(c, him, 41)
	end
	------------------------------------------------------------------ NEARER
	local function row()
		local p = here()
		if not p then return nil end
		local d, v = going()
		local look = unit(cam().CFrame.LookVector)
		if v > 0 and look:Dot(d) < .6 then return nil end
		for _, deg in { 0, 12, -12, 24, -24 } do
			local e = dirAt(look, deg)
			if lane(p + e * 6, p + e * 30) then if not Gone.Hidden(p + e * 30, true) then return e, p end end
		end
		return nil
	end
	function X.CanNearer(c) c.found = { row() } return c.found[1] ~= nil end
	function X.Nearer(c)
		local e, p = table.unpack(c.found or { row() })
		if not e then return false end
		local him = c:man('S1')
		if not him then return false end
		him.lamp.Range = 15 him.lamp.Brightness = 2.2
		local poses = { 'S1', 'S2', 'S3' }
		for i, far in { 27, 15, 6.5 } do
			local here_ = here()
			if not here_ then return false end
			local at = here_ + e * far
			if not Gone.Clear(at, p.Y) then return c:vanish(him) end
			if not c:dip(.96, function()
				him:Pose(poses[i]):Turn('Head', 'Z', ({ 0, 24, -31 })[i]):Place(CFrame.lookAlong(at, unit(here_ - at))):Look(cam().CFrame.Position, i > 1 and 1 or 0, 60, ({ 0, 24, -31 })[i]):Face({ grin = 1, stare = 1 }, (i - 1) / 2)
				him:Show() c:lit(him)
				Noise.Play(i == 1 and 'Joints' or 'Inhale', at + V(0, 4, 0), 1 + .4 * i)
			end, .14) then return false end
			Pulse.Near('scene', far, .6)
			-- (never twice the same wait)
			if not c:wait(({ .55, .3, .06 })[i] + math.random() * .3) then return false end
		end
		return c:face(him, .62, 'strobe')
	end
	------------------------------------------------------------------ BESIDE
	local function working() return player:GetAttribute('EHActiveInteraction') ~= nil end
	function X.CanBeside(c)
		if not (H.test() or working()) then return false end
		local cf = cam().CFrame
		for _, s in math.random() < .5 and { 1, -1 } or { -1, 1 } do
			local r = cf.RightVector * s
			if not H.ray(cf.Position, r * 3) and not H.ray(cf.Position + r * 1.6, cf.LookVector * 1.4) then c.side = s return true end
		end
		return false
	end
	function X.Beside(c)
		if not c.side and not X.CanBeside(c) then return false end
		local s = c.side
		local him = c:man('S1')
		if not him then return false end
		him.lamp.Range = 5 him.lamp.Brightness = 1.3
		Fear.Duck(5, .05)
		-- one breath, on that side. Not loud
		Noise.Play('Breath', cam().CFrame * V(1.6 * s, 0, .4), 1.5, .9)
		if not c:wait(.5) then return false end
		him:Show()
		local t0, snap = os.clock(), nil
		local hold = 1 + math.random() * .9
		while true do
			if not c:ok() then return false end
			Mono.Face(.15)
			local a = os.clock() - t0
			local cf = cam().CFrame
			-- cheek to cheek, looking at your hands; then the head comes round
			local x = 2.7 - 1.42 * F.Smoother(a / .85)
			local k = snap and smooth((os.clock() - snap) / .09) or 0
			local dir = (cf.LookVector + cf.RightVector * -s * .28).Unit
			local rot = CFrame.lookAlong(Vector3.zero, dir, cf.UpVector):Lerp(CFrame.lookAlong(Vector3.zero, -(cf.LookVector * 1.5 + cf.RightVector * s * x).Unit, cf.UpVector), k)
			him:Pose('S1'):PlaceHead(cf.Position + cf.LookVector * (1.5 + .1 * k) + cf.RightVector * s * x * (1 - .25 * k) + cf.UpVector * (-.12 + .02 * math.sin(a * 2.2)), rot * CFrame.Angles(0, 0, math.rad(5 * s)))
			him:Face({ stare = 1, grin = k }, 1)
			him.light.CFrame = CFrame.new(cf.Position + cf.LookVector * .7 + cf.UpVector * .5)
			Pulse.Near('scene', 10, .3)
			if not snap and a > hold then snap = os.clock() Noise.Play('Joints', him:Head().Position, 1.8) end
			if snap and os.clock() - snap > .24 then break end
			RunService.RenderStepped:Wait()
		end
		return c:face(him, .58, 'neck')
	end
	------------------------------------------------------------------ ECHO (nothing to see, unless you look)
	function X.CanEcho() local _, v = going() return v > 9 end
	function X.Echo(c)
		local left, side, nextAt, more = 7 + math.random() * 5, 1, os.clock(), 2
		local t0 = os.clock()
		Fear.Duck(left, .3)
		while os.clock() - t0 < left do
			if not c:ok() then return false end
			local p = here()
			if not p then return false end
			local d, v = going()
			if os.clock() >= nextAt then
				local close = 13 - 7 * (os.clock() - t0) / left
				if v < 5 then more -= 1 if more < 0 then break end end
				side = -side
				RunSteps.Strike(p - d * close, V(-d.Z, 0, d.X), side > 0 and 0 or .5, 9)
				nextAt = os.clock() + (v < 5 and .5 or math.clamp(5.4 / v, .24, .5))
			end
			Pulse.Near('scene', 26, .3)
			-- you looked: this is the one time he has to be there
			if lookingAt(p - d * 8 + V(0, 3, 0), .72) and X.CanTurn(c) then return X.Turn(c) end
			RunService.RenderStepped:Wait()
		end
		return true
	end
	------------------------------------------------------------------ STEAM (a false one)
	function X.CanSteam(c)
		local p, r = here()
		if not p then return false end
		local d = going()
		local s = math.random() < .5 and -1 or 1
		for _, deg in { 40 * s, -40 * s, 65 * s, -65 * s, 20 * s, 90 * s, -90 * s } do
			local h = H.ray(r.Position + V(0, 1.4, 0), dirAt(d, deg) * 20)
			if h and h.Distance > 3 and h.Instance.Transparency < .5 then c.found = h return true end
		end
		return false
	end
	function X.Steam(c)
		if not c.found and not X.CanSteam(c) then return false end
		local h = c.found
		local a = Instance.new('Attachment')
		a.Parent = workspace.Terrain
		a.WorldCFrame = CFrame.lookAlong(h.Position + h.Normal * .1, h.Normal) * CFrame.Angles(math.rad(-90), 0, 0)
		table.insert(c.made, a)
		local FX = require(U.SetPieceFX)
		FX.Burst(a, 'Steam', .9)
		FX.Sound('rbxassetid://9119380766', a, 2.6, 1.15, 2.4)
		FX.Sound('rbxassetid://9114533169', a, 1.6, .8, 2)
		Pulse.Kick(.6)
		return c:wait(2.6) or true
	end
end
return M
