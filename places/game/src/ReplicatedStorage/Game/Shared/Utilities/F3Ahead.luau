--!nonstrict
-- SCARES THAT FIND YOU (R75; R76 Dec 27, Ryan: 'you can only use each type of scare MAXIMUM twice ... I need EVERYTHING to be a UNIQUE experience').
-- Installed into Utilities.F3Scenes. None belongs to a job: each is built round what you are doing this second. Each plays ONCE a run, and no
-- two share an ending. Only one of them goes for your face: Door. The rest are things you see, hear or nearly see.
--   Cross    you run. He sprints across in front of you, from behind one thing to behind another
--   Pass     somebody is running up behind you. He overtakes you and looks back
--   Turn     you look over your shoulder. He was right there. He bolts
--   Tilt     he runs out in front of you, stops dead, puts his head on one side, and goes back
--   Nearer   the lamps stutter. Each time he is nearer. The last time there is nobody
--   Walkoff  far down the hall a man stands with his back to you. When you have seen him he walks away
--   Peek     knuckles, a cheek and one eye round the side of something. Gone when you look at it
--   Edge     he keeps to the rim of your torch light, whichever way you turn it
--   Beside   your hands are busy. A face comes in next to yours, looking at what you are doing. It looks at you, and goes back out
--   Ajar     a locker you could have hidden in opens an inch. He is in it. It shuts
--   Above    somebody runs over the ceiling. Dust comes down where his feet land. He stops over you
--   Bolt     a loose bolt rolls out of the dark and stops at your shoe
--   Steam    a joint lets go beside you. That is all
--   Door     after the lab: he has gone. You go for the door
-- SOUND (R76, Ryan: 'the sounds shouldn't just all of a sudden be hella loud except when he screams and grabs you'): everything here is at the
-- level of a real thing at that distance and comes in on a slope. Only Maul is allowed to be sudden.
-- SAFETY: at most two darks a second, no white flash, the camera is never moved, no wounds.
local Players = game:GetService('Players')
local RunService = game:GetService('RunService')
local CollectionService = game:GetService('CollectionService')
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
local smooth, smoother = F.Smooth, F.Smoother
local STEEL = 'rbxassetid://9126003568'
local DT = 1 / 60 -- (looks are counted in real time, whatever the frame rate)
RunService.RenderStepped:Connect(function(dt) DT = math.min(dt, .1) end)
-- the doorways between the upstairs rooms (authored): x of the wall, z of the middle, half width
M.Doors = { { 50, -51, 3.5 }, { 130, -51, 3.5 }, { -50, -51, 3.5 }, { -130, -51, 3.5 } }

-- ALL OVER YOU: from wherever he is and however he stands, in one unbroken move, both hands round your eyes, his head never still.
-- false = it was stopped
function M.Maul(c, him, sec, id)
	local cam = workspace.CurrentCamera
	Fear.Scare(nil, 1.3, id)
	Pulse.Kick(1)
	Mono.Face(sec + .1)
	him:Show()
	him.lamp.Enabled = true
	local from, head0 = him:Keep(), him:Head().Position
	local rot0 = him.at.Rotation
	local t0, side, phase = os.clock(), math.random() < .5 and -1 or 1, math.random()
	local seed = math.random() * 99
	while true do
		if not c:ok() then Mono.Off(.2) return false end
		local a = os.clock() - t0
		if a > sec then break end
		local u = a / sec
		local cf = cam.CFrame
		local look, right, up = cf.LookVector, cf.RightVector * side, cf.UpVector
		local into = 1 - (1 - math.clamp(a / .13, 0, 1)) ^ 3
		local d = 1.65 - .75 * smooth(u)
		-- it shudders: three speeds on top of each other, so there is no beat in it
		local k = (.1 + .1 * u) * into
		local jx = math.noise(a * 27, seed) * k * 2 + .34 * math.sin(a * 13) * (1 - .5 * u) * into
		local jy = math.noise(a * 31, seed + 5) * k * 2 - .08
		local rot = CFrame.lookAlong(Vector3.zero, -look, up) * CFrame.Angles(0, 0, math.rad((27 * math.sin(a * 11 + seed) + 16 * math.noise(a * 24, seed + 9)) * into))
		him:Run(phase + u):From(from, into)
		him:PlaceHead(head0:Lerp(cf.Position + look * d + right * jx + up * jy, into), rot0:Lerp(rot, into))
		him:Face({ roar = 1, stare = .6 }, smooth(a / .07))
		for _, s in { -1, 1 } do
			local on = smooth((a - (s == side and .06 or .17)) / .1)
			local claw = math.sin(a * 17 + s) * .07
			him:Arm(s == 1 and 'Left' or 'Right', cf.Position + look * (1.12 - .35 * u) + cf.RightVector * (s * (.66 - .16 * u)) + up * (.24 * s * side + claw), -up + cf.RightVector * s, up * .8 - look * .5, on, -look)
		end
		him.lamp.Range = 6 him.lamp.Brightness = 2.1
		him.light.CFrame = CFrame.new(him:Head().Position:Lerp(cf.Position + look * .35 + V(0, .45, 0), into))
		Mono.Set(smooth(a / .1), .02 + .95 * smooth((u - .9) / .1))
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
	local function coin() return math.random() < .5 and -1 or 1 end
	-- he can run the whole line
	local function lane(a, b)
		local d = b - a
		for s = 0, d.Magnitude, 2.6 do if not Gone.Clear(a + d.Unit * s, a.Y, true) then return false end end
		return true
	end
	-- the jolt of seeing him: your own heart, nothing else
	local function jolt(k) Pulse.Kick(k) end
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
			if RunSteps.Contact(b, phase, 2) then RunSteps.Strike(at, V(-d.Unit.Z, 0, d.Unit.X), phase, far) end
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
	-- a point in front of you, and two places round it he can come out of and go into
	local function crossing(near, far)
		local p = here()
		if not p then return nil end
		local d, v = going()
		if v < 6 or unit(cam().CFrame.LookVector):Dot(d) < .6 then return nil end
		local side = V(-d.Z, 0, d.X)
		for _ = 1, 2 do
			local mid = Gone.Clear(p + d * (near + math.random() * (far - near)) + side * (math.random() - .5) * 8, p.Y)
			local chest = mid and mid + V(0, 4.6, 0) -- (nothing between you and the place it happens)
			if mid and lookingAt(chest, .86) and sees(cam().CFrame.Position, chest) then
				local ends = Gone.Ends(mid, 25, 14, true)
				local a, b, w = nil, nil, -.1
				for i, x in ends do for j = 1, i - 1 do
					local y = ends[j]
					local k = x.dir:Dot(y.dir)
					if k < w then a, b, w = x.p, y.p, k end
				end end
				if a then if coin() > 0 then a, b = b, a end return a, b, mid, p end
				if ends[1] then return nil, nil, mid, p, ends[1].p end
			end
		end
		return nil
	end
	------------------------------------------------------------------ CROSS
	function X.CanCross(c) c.found = { crossing(14, 32) } return c.found[1] ~= nil end
	function X.Cross(c)
		local a, b, mid = table.unpack(c.found or { crossing(14, 32) })
		if not a then return false end
		local him = c:man('S1')
		if not him then return false end
		him.lamp.Range = 12 him.lamp.Brightness = 1.7
		him:Place(CFrame.lookAlong(a, unit(mid - a))):Show()
		local seen, turned = false, false
		return sprint(c, him, a, function() if not turned and flat(him.at.Position - mid).Magnitude < 1.2 then turned = true end return turned and b or mid end, 37, function(at, far)
			him:Look(cam().CFrame.Position, 1, 80):Face({ stare = 1 }, 1)
			if not seen and sees(cam().CFrame.Position, at + V(0, 4.6, 0)) then seen = true jolt(.75) end
			Pulse.Near('scene', math.min(far, 16), .3)
			return false
		end) and leave(c, him, 37)
	end
	------------------------------------------------------------------ TILT
	local function tiltSpot() local a, _, mid, _, one = crossing(13, 19) a = a or one if a and lane(a, mid) then return a, mid end return nil end
	function X.CanTilt(c) c.found = { tiltSpot() } return c.found[1] ~= nil end
	function X.Tilt(c)
		local a, mid = table.unpack(c.found or { tiltSpot() })
		if not a then return false end
		local him = c:man('S1')
		if not him then return false end
		him.lamp.Range = 11 him.lamp.Brightness = 1.8
		him:Place(CFrame.lookAlong(a, unit(mid - a))):Show()
		if not sprint(c, him, a, mid, 33, function() him:Look(cam().CFrame.Position, .5, 80) return false end) then return false end
		-- one foot still up. He has forgotten it
		jolt(.8)
		local from, r0, t0, ticked = him:Keep(), him.at.Rotation, os.clock(), 0
		if not c:wait(1.25, function(a_)
			local to = unit(cam().CFrame.Position - mid)
			him:Run(.42):From(from, smooth(a_ / .13)):Place(r0:Lerp(CFrame.lookAlong(Vector3.zero, to), smooth(a_ / .2)) + mid)
			local deg = 21 * smooth((a_ - .32) / .07) + 23 * smooth((a_ - .72) / .06)
			if a_ > .32 and ticked == 0 or a_ > .72 and ticked == 1 then ticked += 1 Noise.Play('Joints', him:Head().Position, .7) end
			him:Look(cam().CFrame.Position, 1, 70, deg):Face({ stare = 1 }, 1)
			c:lit(him) Pulse.Near('scene', 14, .3)
			return false
		end) then return false end
		return sprint(c, him, mid, a, 36) and leave(c, him, 36)
	end
	------------------------------------------------------------------ PASS
	local function behindYou()
		local p = here()
		if not p then return nil end
		local d, v = going()
		if v < 8 or unit(cam().CFrame.LookVector):Dot(d) < .7 then return nil end
		local r = V(-d.Z, 0, d.X)
		local o = 2.5 * coin()
		for _, s in { o, -o } do
			local a = p - d * 15 + r * s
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
		him.lamp.Range = 11 him.lamp.Brightness = 1.7
		him:Place(CFrame.lookAlong(a, d)):Show()
		Fear.Duck(3, .15)
		local passed = nil
		local ok = sprint(c, him, a, function()
			local r = root()
			if not r then return a end
			if passed then return passed end
			-- he keeps to his side of you until he is past
			local me = flat(r.Position) + V(0, a.Y, 0)
			if (him.at.Position - me):Dot(d) > 1.5 then
				passed = Gone.Path(him.at.Position, c.floor, 30)
				if not passed then local e = 4 while e < 40 and Gone.Clear(him.at.Position + d * e, a.Y) do e += 2 end passed = him.at.Position + d * (e - 2) end
				jolt(.9)
				Noise.Play('Breath', him:Head().Position, 1.1, 1.15)
				return passed
			end
			return me + off + d * 9
		end, 41, function(at, far)
			if passed then
				him:Look(cam().CFrame.Position, smooth((far - 5) / 5), 118):Face({ grin = 1, stare = 1 }, 1) -- he looks back at you over his shoulder
				him.lamp.Brightness = 1.7 * math.clamp(1 - (far - 14) / 18, 0, 1)
			end
			Pulse.Near('scene', far, .3) Pulse.From(at, .3)
			return false
		end)
		if not ok then return false end
		return leave(c, him, 41)
	end
	------------------------------------------------------------------ TURN
	local function backThere()
		local p = here()
		if not p then return nil end
		local look = unit(cam().CFrame.LookVector)
		for _, far in { 8, 10, 7 } do for _, deg in { 0, 14, -14 } do
			local d = dirAt(look, deg)
			local g = Gone.Clear(p + d * far, p.Y, true)
			if g and lane(p + d * 3.4, g) and Gone.Path(g, nil, 27) then return g end
		end end
		return nil
	end
	function X.CanTurn(c) c.found = backThere() return c.found ~= nil end
	function X.Turn(c)
		local g = c.found or backThere()
		if not g then return false end
		local him = c:man('S2')
		if not him then return false end
		him.lamp.Range = 11 him.lamp.Brightness = 1.8
		-- caught in the middle of a step, one hand already out
		local to = unit(root().Position - g)
		him:Run(.3):Place(CFrame.lookAlong(g, to) * CFrame.Angles(math.rad(-9), 0, 0)):Look(cam().CFrame.Position, 1, 60)
		him:Arm('Right', him:World('RightUpperArm').Position + to * 3 + V(0, .3, 0), V(0, 1, 0), to, 1, V(0, -1, 0)):Face({ stare = 1 }, 1):Show()
		c:lit(him)
		jolt(1)
		Noise.Play('Inhale', g + V(0, 5, 0), .9)
		if not c:wait(.42, function() c:lit(him) return false end) then return false end
		return leave(c, him, 40)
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
			if lane(p + e * 6, p + e * 30) and not Gone.Hidden(p + e * 30, true) then return e, p end
		end
		return nil
	end
	function X.CanNearer(c) c.found = { row() } return c.found[1] ~= nil end
	function X.Nearer(c)
		local e, p = table.unpack(c.found or { row() })
		if not e then return false end
		local him = c:man('S1')
		if not him then return false end
		him.lamp.Range = 11 him.lamp.Brightness = 1.7
		local poses, tilt = { 'S1', 'S2', 'S3' }, { 0, 24, -31 }
		for i, far in { 27, 16, 8 } do
			local h_ = here()
			if not h_ then return false end
			local at = h_ + e * far
			if not Gone.Clear(at, p.Y) then return c:vanish(him) end
			if not c:dip(.97, function()
				him:Pose(poses[i]):Place(CFrame.lookAlong(at, unit(h_ - at))):Look(cam().CFrame.Position, i > 1 and 1 or 0, 60, tilt[i]):Face({ grin = 1, stare = 1 }, (i - 1) / 2)
				him:Show() c:lit(him)
			end, .16) then return false end
			jolt(.35 + .2 * i)
			Pulse.Near('scene', far, .8)
			if not c:wait(({ .7, .45, .3 })[i] + math.random() * .3) then return false end
		end
		-- the last one: you brace for it, and there is nobody
		if not c:dip(1, function() c:gone(him) end, .3) then return false end
		if not c:wait(.9) then return false end
		Noise.Play('Breath', cam().CFrame.Position - cam().CFrame.LookVector * 2.2, 1.1, .9)
		return c:wait(1.4) or true
	end
	------------------------------------------------------------------ WALKOFF
	local function farOff()
		local p = here()
		if not p then return nil end
		local look = unit(cam().CFrame.LookVector)
		for _ = 1, 3 do
			local e = dirAt(look, (math.random() - .5) * 44)
			local g = Gone.Clear(p + e * (25 + math.random() * 14), p.Y, true)
			if g and not Gone.Hidden(g, true) then
				for _, deg in { 0, 30, -30, 60, -60 } do
					local w = dirAt(e, deg)
					local far = 0
					for s = 3, 18, 3 do if Gone.Clear(g + w * s, p.Y, true) then far = s else break end end
					if far >= 12 then return g, w, far end
				end
			end
		end
		return nil
	end
	function X.CanWalkoff(c) c.found = { farOff() } return c.found[1] ~= nil end
	function X.Walkoff(c)
		local g, w, far = table.unpack(c.found or { farOff() })
		if not g then return false end
		local him = c:man('S1')
		if not him then return false end
		him.lamp.Range = 9 him.lamp.Brightness = 0
		him:Place(CFrame.lookAlong(g, w)):Show()
		local function put(p, bright)
			local h = him:Head().Position
			him.light.CFrame = CFrame.new(h + unit(cam().CFrame.Position - h) * 2.6 + V(0, 1.6, 0))
			him.lamp.Brightness = bright
		end
		-- he was always there. It is only that your eyes have found him
		local seen = 0
		if not c:wait(9, function(a)
			him:Pose('S1'):Turn('Head', 'X', -14)
			put(g, 1.15 * smooth(a / 1.8))
			if a > 1 and lookingAt(g + V(0, 4, 0), .93) then seen += DT end
			return seen > .8
		end) then return false end
		if seen <= .1 then him.lamp.Brightness = 0 return c:wait(.5) or true end
		jolt(.5)
		-- one look over the shoulder, no hurry, and he goes on with his round
		local s = coin()
		if not c:wait(1.5, function(a) him:Pose('S1'):Turn('Head', 'X', -14 * (1 - smooth(a / .7))):Turn('Head', 'Y', 72 * s * smooth(a / .7) * (1 - smooth((a - 1.1) / .4))) put(g, 1.15) return false end) then return false end
		local at, phase, last, gone, v = g, 0, os.clock(), 0, 0
		while gone < far do
			if not c:ok() then return false end
			local t = os.clock() local dt = math.min(t - last, 1 / 20) last = t
			v += (5.6 - v) * (1 - math.exp(-dt * 3))
			local b = phase
			phase += v * dt / (F.RunStride * .52)
			gone += v * dt at += w * v * dt
			him:Run(phase):Blend('S1', .52):Place(CFrame.lookAlong(at, w))
			put(at, 1.15 * (1 - smooth(gone / (far - 2))))
			if RunSteps.Contact(b, phase, 2) then RunSteps.Strike(at, V(-w.Z, 0, w.X), phase, (cam().CFrame.Position - at).Magnitude + 20) end
			RunService.RenderStepped:Wait()
		end
		c:gone(him)
		return true
	end
	------------------------------------------------------------------ PEEK
	local function corner()
		local p = here()
		if not p then return nil end
		local look = unit(cam().CFrame.LookVector)
		local eye = cam().CFrame.Position
		for _ = 1, 8 do
			local e = dirAt(look, (12 + math.random() * 26) * coin())
			local g = Gone.Clear(p + e * (9 + math.random() * 12), p.Y, true)
			if g and Gone.Hidden(g, true) then
				local r = V(-e.Z, 0, e.X)
				for _, s in { 1, -1 } do
					if sees(eye, g + r * s * 1.9 + V(0, 5.2, 0)) and not sees(eye, g + r * s * .7 + V(0, 5.2, 0)) and Gone.Clear(g + r * s * 1.2, p.Y, true) then return g, r * s, e end
				end
			end
		end
		return nil
	end
	function X.CanPeek(c) c.found = { corner() } return c.found[1] ~= nil end
	function X.Peek(c)
		local g, r, e = table.unpack(c.found or { corner() })
		if not g then return false end
		local him = c:man('S1')
		if not him then return false end
		him.lamp.Range = 7 him.lamp.Brightness = 0
		local function put(k)
			local to = unit(cam().CFrame.Position - g)
			him:Pose('S2'):Place(CFrame.lookAlong(g + r * (.15 + .95 * k), to) * CFrame.Angles(0, 0, math.rad(9 * k * (r:Dot(V(-to.Z, 0, to.X)) > 0 and -1 or 1)))):Look(cam().CFrame.Position, 1, 50, 8 * k):Face({ stare = 1 }, 1)
			local h = him:Head().Position
			him.light.CFrame = CFrame.new(h + to * 1.8 + r * .8 + V(0, .5, 0))
		end
		put(0) him:Show()
		local seen, t0 = 0, os.clock()
		if not c:wait(7, function(a)
			put(smoother(a / 1.5)) him.lamp.Brightness = 1.25 * smooth(a / 1.4)
			if a > 1.1 and lookingAt(him:Head().Position, .955) then seen += DT end
			return seen > .22
		end) then return false end
		jolt(seen > .2 and .7 or .2)
		-- quicker than you can be sure of
		if not c:wait(.2, function(a) put(1 - smooth(a / .17)) return false end) then return false end
		RunSteps.Strike(g + e, r, 0, 16)
		c:gone(him)
		return c:wait(.5) or true
	end
	------------------------------------------------------------------ EDGE
	local function rim()
		local p = here()
		if not p or player:GetAttribute('EHFlashlightOn') ~= true then return nil end
		local look = unit(cam().CFrame.LookVector)
		local s = coin()
		for _, k in { s, -s } do
			local g = Gone.Clear(p + dirAt(look, 46 * k) * 15, p.Y, true)
			local h = Gone.Clear(p + dirAt(look, 70 * k) * 15, p.Y, true)
			if g and h and lane(h, g) and not Gone.Hidden(g, true) then return h, k end
		end
		return nil
	end
	function X.CanEdge(c) c.found = { rim() } return c.found[1] ~= nil end
	function X.Edge(c)
		local g, k = table.unpack(c.found or { rim() })
		if not g then return false end
		local him = c:man('S1')
		if not him then return false end
		him.lamp.Range = 8 him.lamp.Brightness = .75
		local at, y, phase, face, last, stuck = g, g.Y, 0, nil, os.clock(), 0
		him:Place(CFrame.lookAlong(at, unit(root().Position - at))):Show()
		local still = 0
		local ok = c:wait(6.5, function()
			local t = os.clock() local dt = math.min(t - last, 1 / 20) last = t
			local p = here()
			if not p then return true end
			local want = p + dirAt(unit(cam().CFrame.LookVector), 39 * k) * 15
			local d = flat(want - at)
			local sp = math.clamp((d.Magnitude - .8) * 5, 0, 19)
			local to = unit(cam().CFrame.Position - at)
			if sp > .4 then
				local nxt = at + d.Unit * math.min(sp * dt, d.Magnitude)
				if not Gone.Clear(nxt + d.Unit * 1.2, y, true) then stuck += dt if stuck > .25 then return true end else
					stuck = 0 at = nxt
					local b = phase phase += sp * dt / F.RunStride
					if RunSteps.Contact(b, phase, 2) then RunSteps.Strike(at, to, phase, 34) end
				end
			end
			still += (math.clamp(sp / 9, 0, 1) - still) * (1 - math.exp(-dt * 9))
			local f = unit(to:Lerp(sp > .4 and d.Unit or to, still), to)
			face = unit(face and face:Lerp(f, 1 - math.exp(-dt * 10)) or f, f)
			him:Run(phase):Blend('S2', 1 - still):Place(CFrame.lookAlong(at, face)):Look(cam().CFrame.Position, 1, 95):Face({ stare = 1, grin = .4 }, 1)
			c:lit(him)
			Pulse.Near('scene', 18, .3) Pulse.From(at, .3)
			return false
		end)
		if not ok then return false end
		return leave(c, him, 34)
	end
	------------------------------------------------------------------ BESIDE
	local function working() return player:GetAttribute('EHActiveInteraction') ~= nil end
	function X.CanBeside()
		if not (H.test() or working()) then return false end
		local cf = cam().CFrame
		local r = -cf.RightVector -- (always the side your torch is not on: nothing of yours has to disappear for him)
		return not H.ray(cf.Position, r * 3) and not H.ray(cf.Position + r * 1.6, cf.LookVector * 1.4)
	end
	function X.Beside(c)
		if not X.CanBeside() then return false end
		local s = -1
		local him = c:man('S1')
		if not him then return false end
		him.lamp.Range = 5 him.lamp.Brightness = 0
		Fear.Duck(6, .1)
		-- one breath, on that side. Not loud
		Noise.Play('Breath', cam().CFrame * V(1.6 * s, 0, .4), 1, .9)
		if not c:wait(.6) then return false end
		local t0, snap, out = os.clock(), nil, nil
		local hold = 1.3 + math.random() * .8
		local shown = false
		while true do
			if not c:ok() then return false end
			local t = os.clock()
			local a = t - t0
			local cf = cam().CFrame
			-- cheek to cheek, looking at your hands; then only his eyes and then his head come round. Then he is pulled back out
			local x = 3 - 1.7 * smoother(a / 1.1) + (out and 2.2 * smoother((t - out) / .7) or 0)
			local k = snap and smoother((t - snap) / .5) or 0
			local dir = (cf.LookVector + cf.RightVector * -s * .28).Unit
			local rot = CFrame.lookAlong(Vector3.zero, dir, cf.UpVector):Lerp(CFrame.lookAlong(Vector3.zero, -(cf.LookVector * .9 + cf.RightVector * s * x).Unit, cf.UpVector), k * .8)
			him:Pose('S1'):PlaceHead(cf.Position + cf.LookVector * 1.5 + cf.RightVector * s * x + cf.UpVector * (-.12 + .02 * math.sin(a * 2.2)), rot * CFrame.Angles(0, 0, math.rad(5 * s)))
			him:Look(cf.Position, k, 60)
			him:Face({ stare = 1, grin = snap and smooth((t - snap - .5) / .5) or 0 }, 1)
			him.lamp.Brightness = 1.2 * smooth(a / .8) * (out and 1 - smooth((t - out) / .6) or 1)
			him.light.CFrame = CFrame.new(cf.Position + cf.LookVector * .7 + cf.UpVector * .5)
			if not shown then shown = true him:Show() end
			Pulse.Near('scene', 12, .3)
			if not snap and a > hold then snap = t jolt(1) Noise.Play('Joints', him:Head().Position, .7) end
			if snap and not out and t - snap > 1.35 then out = t end
			if out and t - out > .75 then break end
			RunService.RenderStepped:Wait()
		end
		c:gone(him)
		return true
	end
	------------------------------------------------------------------ AJAR
	local function locker(c)
		local r = root()
		if not r then return nil end
		for _, m in CollectionService:GetTagged('BWHideSpot') do
			if m:GetAttribute('HideSpot') == 'Closet' and m:IsDescendantOf(workspace) then
				local seat, door = m:FindFirstChild('HideSeat', true), m:FindFirstChild('HideDoor', true)
				if seat and door then
					local d = door.Position - cam().CFrame.Position
					if d.Magnitude > 7 and d.Magnitude < 21 and lookingAt(door.Position, .8) and -d.Unit:Dot(seat.CFrame.LookVector) > .5 and sees(cam().CFrame.Position, door.Position + seat.CFrame.LookVector * .6) then
						local taken = false
						for _, p in Players:GetPlayers() do if p:GetAttribute('EHHiding') == m:GetAttribute('HideId') then taken = true end end
						local leaves = {}
						for _, x in m:GetDescendants() do if x:IsA('BasePart') and type(x:GetAttribute('Leaf')) == 'number' and x:GetAttribute('Leaf') ~= 0 then table.insert(leaves, x) end end
						if not taken and #leaves == 2 then return m, seat, leaves end
					end
				end
			end
		end
		return nil
	end
	function X.CanAjar(c) c.found = { locker(c) } return c.found[1] ~= nil end
	function X.Ajar(c)
		local m, seat, leaves = table.unpack(c.found or { locker(c) })
		if not m then return false end
		local him = c:man('S1')
		if not him then return false end
		him.lamp.Range = 4 him.lamp.Brightness = 0
		local rest = {}
		for _, x in leaves do
			local r = x:GetAttribute('LeafRest')
			if typeof(r) ~= 'CFrame' then r = x:GetPivot() x:SetAttribute('LeafRest', r) end
			rest[x] = r
		end
		local one = leaves[math.random(1, 2)]
		local function open(k) if one.Parent then one:PivotTo(rest[one] * CFrame.Angles(0, math.rad(k) * one:GetAttribute('Leaf'), 0)) end end
		c.undo = function() open(0) end
		local foot = V(seat.Position.X, seat.Position.Y - seat.Size.Y / 2, seat.Position.Z)
		local out = seat.CFrame.LookVector
		-- toward the leaf that opens, so it is his eye in the gap
		local gap = flat(one.Position - seat.Position)
		gap -= out * gap:Dot(out)
		him:Pose('S1'):Place(CFrame.lookAlong(foot + gap * .35 - out * .15 - V(0, .4, 0), out)):Show()
		Fear.Cue('creak', { id = 'rbxassetid://9116799448', at = one.Position, vol = .55, speed = 1.5, near = 9, life = 2, muffle = false, attack = .3 })
		local seen = 0
		if not c:wait(6, function(a)
			open(30 * smoother(a / 1.6))
			him:Look(cam().CFrame.Position, 1, 60):Face({ stare = 1, grin = .5 }, 1)
			him.lamp.Brightness = 1.3 * smooth((a - .5) / 1)
			him.light.CFrame = CFrame.new(him:Head().Position + out * .9 + V(0, .3, 0))
			if a > 1 and lookingAt(one.Position, .93) then seen += DT end
			local r = root()
			return seen > .4 or (r.Position - one.Position).Magnitude < 5
		end) then open(0) return false end
		jolt(.8)
		if not c:wait(.17, function(a) open(30 * (1 - smooth(a / .15))) him.lamp.Brightness = 1.3 * (1 - smooth(a / .15)) return false end) then open(0) return false end
		open(0)
		Fear.Cue('clunk', { at = one.Position, vol = .8, speed = 1.3, near = 11, life = 1.6, muffle = false })
		c:gone(him)
		return c:wait(.8) or true
	end
	------------------------------------------------------------------ ABOVE
	local function ceiling()
		local p, r = here()
		if not p then return nil end
		local h = H.ray(r.Position, V(0, 24, 0))
		if not h then return nil end
		local y = h.Position.Y
		local d = going()
		for _, deg in { 0, 25, -25, 50, -50 } do
			local e = dirAt(d, deg)
			local good = true
			for s = -16, 6, 5.5 do local q = H.ray(r.Position + e * s, V(0, 24, 0)) if not q or math.abs(q.Position.Y - y) > 2.5 then good = false break end end
			if good then return e, y end
		end
		return nil
	end
	function X.CanAbove(c) c.found = { ceiling() } return c.found[1] ~= nil end
	function X.Above(c)
		local e, y = table.unpack(c.found or { ceiling() })
		if not e then return false end
		local tex = require(U.Parent.Config.FX).Textures
		local function land(p, k)
			local a = Instance.new('Attachment') a.WorldPosition = p a.Parent = workspace.Terrain
			game:GetService('Debris'):AddItem(a, 5)
			local x = Instance.new('ParticleEmitter')
			x.Texture = tex.Mist x.Rate = 0 x.LightInfluence = 1 x.Color = ColorSequence.new(Color3.fromRGB(132, 128, 118))
			x.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, .25), NumberSequenceKeypoint.new(1, 1.7) })
			x.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, .55), NumberSequenceKeypoint.new(.5, .8), NumberSequenceKeypoint.new(1, 1) })
			x.Lifetime = NumberRange.new(1.4, 2.4) x.Speed = NumberRange.new(.5, 2) x.SpreadAngle = Vector2.new(60, 60) x.EmissionDirection = Enum.NormalId.Bottom x.Acceleration = V(0, -3.2, 0) x.Drag = 1 x.Parent = a
			x:Emit(math.floor(3 + 6 * k))
			Noise.Duct(p, .3 + .45 * k, 1.15)
		end
		Fear.Duck(5, .2)
		local s, n = -19, 0
		while s < 1 do
			local r = root()
			if not r then return false end
			local p = r.Position + e * s
			land(V(p.X, y - .2, p.Z), math.clamp(1 + s / 22, .1, 1))
			Pulse.Near('scene', math.abs(s) + 14, .4)
			s += 2.9 n += 1
			if not c:wait(.17 + .02 * math.random()) then return false end
		end
		-- he has stopped. Right over you. You both listen
		if not c:wait(1.9) then return false end
		local r = root()
		if r then Noise.Play('Joints', V(r.Position.X, y, r.Position.Z), .5) end
		return c:wait(1.2) or true
	end
	------------------------------------------------------------------ BOLT
	local function roll()
		local p = here()
		if not p then return nil end
		local look = unit(cam().CFrame.LookVector)
		for _, deg in { 22, -22, 38, -38 } do
			local e = dirAt(look, deg * coin())
			local a, b = p + e * 15, p + e * 3.4
			if Gone.Clear(b, p.Y, true) and lane(b, a) then return a, b end
		end
		return nil
	end
	function X.CanBolt(c) c.found = { roll() } return c.found[1] ~= nil end
	function X.Bolt(c)
		local a, b = table.unpack(c.found or { roll() })
		if not a then return false end
		local function piece(size, mat)
			local p = Instance.new('Part')
			p.Name = 'F3LooseBolt' p.Shape = Enum.PartType.Cylinder p.Size = size p.Anchored = true p.CanCollide = false p.CanQuery = false p.CanTouch = false
			p.Material = Enum.Material.Metal p.MaterialVariant = mat p.Color = Color3.fromRGB(150, 146, 138) p.Parent = workspace
			return p
		end
		local shank, headP = piece(V(.42, .15, .15), 'BW5_P_Galv'), piece(V(.13, .3, .3), 'BW5_P_DarkSteel')
		local d = flat(b - a)
		local e, L = d.Unit, d.Magnitude
		local axis = CFrame.fromMatrix(Vector3.zero, V(-e.Z, 0, e.X), V(0, 1, 0))
		local tick, gone = 0, 0
		local T = 2.7
		local ok = c:wait(T, function(t)
			local u = 1 - (1 - math.clamp(t / T, 0, 1)) ^ 2.1 -- it runs down, it does not brake
			local at = a + e * L * u + V(0, .15, 0)
			local spin = CFrame.fromAxisAngle(V(0, 0, 1), 0) * CFrame.Angles(L * u / .15, 0, 0)
			local cf = CFrame.new(at) * axis * CFrame.Angles(0, .35 * u, 0) * spin
			shank.CFrame = cf headP.CFrame = cf * CFrame.new(.26, 0, 0)
			if L * u - tick > .62 then tick = L * u Fear.Cue('metal', { id = STEEL, at = at, vol = .16 + .2 * u, speed = 2.5 + .3 * math.random(), near = 7, life = .5, muffle = false, exact = true }) end
			return false
		end)
		task.delay(40, function() shank:Destroy() headP:Destroy() end)
		if ok then jolt(.35) end
		return ok
	end
	------------------------------------------------------------------ STEAM (a false one)
	function X.CanSteam(c)
		local p, r = here()
		if not p then return false end
		local d = going()
		local s = coin()
		for _, deg in { 40 * s, -40 * s, 65 * s, -65 * s, 90 * s, -90 * s } do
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
		game:GetService('Debris'):AddItem(a, 9)
		-- it ticks, it whistles, and then it goes
		for k = 1, 3 do Fear.Cue('metal', { id = STEEL, at = a, vol = .2 + .08 * k, speed = 1.7, near = 9, life = .6, muffle = false, exact = true }) if not c:wait(.42 - .09 * k) then return false end end
		Fear.Cue('elec', { id = 'rbxassetid://9119380766', at = a, vol = 1.5, speed = 1.1, near = 11, life = 3, attack = .35, muffle = false })
		require(U.SetPieceFX).Burst(a, 'Steam', 1.1)
		jolt(.5)
		return c:wait(2.6) or true
	end
	------------------------------------------------------------------ DOOR (Ryan: 'when the player goes to exit from the door have him reappear and scare the person GREATLY')
	-- F3Scenes arms it when he has left the lab. The doorway you are walking at, 5 to 11 studs off
	local function doorway(c)
		local p = here()
		if not p then return nil end
		local q = p - c.off
		if math.abs(q.Y + 280) > 2 then return nil end
		local look = unit(cam().CFrame.LookVector)
		for _, d in M.Doors do
			local dx = d[1] - q.X
			local dir = V(math.sign(dx), 0, 0)
			if math.abs(dx) > 5 and math.abs(dx) < 12 and math.abs(q.Z - d[2]) < 5.5 and look:Dot(dir) > .75 then
				local at = V(d[1], -280, d[2]) + c.off
				for _, s in { 1, -1 } do
					local side = V(0, 0, s)
					if Gone.Clear(at + dir * 2.1 + side * (d[3] + 2), p.Y, true) and Gone.Clear(at + dir * 2.1, p.Y, true) then return at, dir, side, d[3] end
				end
			end
		end
		return nil
	end
	function X.CanDoor(c) c.found = { doorway(c) } return c.found[1] ~= nil end
	function X.Door(c)
		local at, dir, side, w = table.unpack(c.found or { doorway(c) })
		if not at then return false end
		local him = c:man('S2')
		if not him then return false end
		him.lamp.Range = 9 him.lamp.Brightness = 0
		local hid, stand = at + dir * 2.1 + side * (w + 1.7), at + dir * 1.5
		local jamb = at + side * (w - .1) - dir * .62
		local function wait_(k) -- flat against the wall on the far side, four fingers already round the frame
			him:Pose('S2'):Place(CFrame.lookAlong(hid, unit(-side - dir * .3)))
			him:Arm('Left', jamb + V(0, 4.3, 0), (V(0, -1, 0) + dir).Unit, (-dir - side * .3).Unit, k, side)
			him:Look(at - dir * 4 + V(0, 5, 0), 1, 60):Face({ stare = 1 }, 1)
			him.light.CFrame = CFrame.new(jamb - dir * 1.6 + V(0, 5, 0) - side)
		end
		wait_(1) him:Show()
		Fear.Duck(6, .03) -- the room goes quiet as you come up to it
		local function gap() local r = root() return r and math.abs((r.Position - at).X) or 99 end
		local come = false
		if not c:wait(7, function(a)
			wait_(1) him.lamp.Brightness = .7 * smooth(a / .6)
			local r = root()
			if gap() > 15 or math.abs(r.Position.Z - at.Z) > 9 then return true end
			if gap() < 5.4 and lookingAt(at + V(0, 4.5, 0), .55) then come = true return true end
			return false
		end) then return false end
		if not come then return leave(c, him, 30) and false end -- (you changed your mind. So does he, this time)
		-- he swings round the frame on that hand and fills the doorway
		local from, r0, h0 = him:Keep(), him.at.Rotation, him.at.Position
		if not c:wait(.13, function(a)
			local u = smooth(a / .13)
			him:Run(.42):From(from, u):Place(r0:Lerp(CFrame.lookAlong(Vector3.zero, -dir), u) + h0:Lerp(stand, u)):Face({ roar = 1, stare = 1 }, u)
			him.lamp.Brightness = .7 + 1.4 * u
			c:lit(him)
			return false
		end) then return false end
		return c:face(him, .85, 'door')
	end
end
return M
