--!nonstrict
-- (Dec 27, Ryan: 'you're reusing spider Marty too much ... I want an ABSTRACT horror game ... he is running on his legs, comes out of
-- nowhere and goes all over your screen but doesn't kill you'). Two scenes, none of them on all fours, each used once a run.
-- Installed into Utilities.F3Scenes after F3MoreScenes (same scene class). Client only.
--   Runner   you climb a stair. He comes over the top of it at a sprint, is all over you for half a second, goes THROUGH you, and
--            you hear him run on down behind you
--   Hatch    (Ladder) down in the bypass, your back to the ladder. He comes down it fast, lets go and jumps at you; you blink, he is gone (R78)
-- What makes them work (vault Research 'Dec27 - Perfect Jumpscare (R74)'): you are busy or walking when it starts, it comes from where
-- you are not looking, the sound starts at full strength, the picture never stops moving, and it is over in under a second.
local Players = game:GetService('Players')
local RunService = game:GetService('RunService')
local U = script.Parent
local F = require(U.F3Figure)
local Fear = require(U.MartyFear)
local Pulse = require(U.FearPulse)
local Noise = require(U.MartyNoise)
local RunSteps = require(U.MartyRunSteps)
local Refs = require(U.FloorRefs)
local Mono = require(U.F3Mono)
local player = Players.LocalPlayer
local V = Vector3.new
local M = {}
local smooth, smoother = F.Smooth, F.Smoother
local STEEL = 'rbxassetid://9126003568'

function M.Install(X, H)
	local root, flat, unit, cam, lookingAt, sees, ground, feetY = H.root, H.flat, H.unit, H.cam, H.lookingAt, H.sees, H.ground, H.feetY

	------------------------------------------------------------------ THE STAIR
	-- the two stairs (authored space): half width, z at the foot, z at the top, height at the foot and the top
	local STAIRS = {
		{ w = 9.6, z0 = -104, z1 = -80, y0 = -292.5, y1 = -280 },
		{ w = 2.9, z0 = -230.6, z1 = -249.6, y0 = -292.5, y1 = -280.75 },
	}
	local function stairY(s, z) return s.y0 + (s.y1 - s.y0) * math.clamp((z - s.z0) / (s.z1 - s.z0), 0, 1) end
	-- which stair you are on, if you are going up it, looking up it, with enough of it still above you
	local function climbing(c)
		local r = root()
		if not r then return nil end
		local p = r.Position - c.off
		for _, s in STAIRS do
			local k = (p.Z - s.z0) / (s.z1 - s.z0)
			if math.abs(p.X) < s.w and k > .12 and k < .62 and math.abs(p.Y - 3 - stairY(s, p.Z)) < 2.5 then
				local up = V(0, 0, math.sign(s.z1 - s.z0))
				if (M.Still or r.AssemblyLinearVelocity:Dot(up) > 4) and unit(cam().CFrame.LookVector):Dot(up) > .5 then return s, up end
			end
		end
		return nil
	end
	function X.CanRunner(c) return climbing(c) ~= nil end
	function X.Runner(c)
		local s, up = climbing(c)
		if not s then return false end
		local him = c:man('S1')
		if not him then return false end
		local x = math.clamp((root().Position - c.off).X, -s.w + 1.4, s.w - 1.4)
		local z = s.z1 + up.Z * 7
		local v, phase, last = 33, math.random(), os.clock()
		local side, passed = (root().Position - c.off).X > 0 and -1 or 1, false -- (the roomier side)
		local function at() return V(x, stairY(s, z), z) + c.off end
		him.lamp.Range = 15 him.lamp.Brightness = 2.3
		-- no warning but his feet: they are already running
		Fear.Duck(2.5, .05)
		for k = 0, 2 do RunSteps.Strike(at(), V(1, 0, 0), k / 2, 26 - 5 * k) if not c:wait(.15) then return false end end
		Pulse.Kick(.8)
		him:Show()
		last = os.clock()
		while true do
			if not c:ok() then return false end
			local t = os.clock()
			local dt = math.min(t - last, 1 / 20) last = t
			local d = flat(root().Position - at())
			-- (R76, Ryan: 'you can only use each type of scare maximum twice': the face-in-yours is the start's and the door's) he does not stop for
			-- you. He goes by, close enough that you feel the air, looking at you all the way, and on down behind you
			local along = d:Dot(up) -- (below 0: he is still above you)
			if along > 26 or (at() - c.off - V(x, stairY(s, s.z0), s.z0)):Dot(up) < -22 then break end
			z -= up.Z * v * dt
			local me = (root().Position - c.off).X
			local want = math.clamp(me + side * 1.9, -s.w + .9, s.w - .9)
			x += (want - x) * (1 - math.exp(-dt * 9))
			local b = phase
			phase += v * dt / F.RunStride
			if RunSteps.Contact(b, phase, 2) then RunSteps.Strike(at(), V(1, 0, 0), phase, d.Magnitude) end
			him:Run(phase):Place(CFrame.lookAlong(at(), -up) * CFrame.Angles(math.rad(-9), 0, 0)):Look(cam().CFrame.Position, 1, 100):Face({ stare = 1, grin = .6 }, 1)
			c:lit(him)
			if not passed and along > -1 then
				passed = true Pulse.Kick(1)
				Fear.Cue('whoosh', { at = him:Head().Position, vol = 1.1, speed = .95, near = 9, life = 1.2, muffle = false, attack = .12 })
			end
			if passed then him.lamp.Brightness = 2 * smooth(1 - along / 20) end
			RunService.RenderStepped:Wait()
		end
		c:gone(him)
		return true
	end

	------------------------------------------------------------------ THE HATCH
	-- (R78, Dec 27, Ryan: 'while players are underneath turning the wheel he quickly climbs down the ladder, climbing animation, jumps, and then
	-- you blink and then he's gone') hand under hand, fast, his back to you; half way down he lets go, turns in the air and comes at you. Your
	-- eyes shut. When they open there is only the ladder
	-- (R91, Ryan: 'visually look like he's grabbing it, very realistic') every hand and foot is on a REAL rung of the ladder mesh and stays shut round it while
	-- his body goes down past it: right hand with left foot, then left hand with right foot, two rungs at a time. foot0 / hand0 = where a new hold starts, over his feet
	local LADDER = { gap = 1.4, rung0 = .733, step = .9915, two = 1.983, foot0 = -.05, hand0 = 6.2, down = 5.2, let = 4.6 }
	-- off the ladder his hands are open again
	M.OpenHands = function(him)
		local skin = him.model:FindFirstChild('Skin')
		if him.open and skin then pcall(skin.ApplyMesh, skin, him.open) him.open:Destroy() him.open = nil end
	end
	M.LadderPose = function(him, x, z, f, s) -- f = the height of his feet, s = studs climbed so far
		local two, ground = LADDER.two, f + s - 13.5 -- (the foot of the ladder)
		if not him.fists then -- (both hands shut: MartyStages.GripHands.SkinFists)
			him.fists = true
			local kit = game.ReplicatedStorage:FindFirstChild('MartyStages') and game.ReplicatedStorage.MartyStages:FindFirstChild('GripHands')
			local shut, skin = kit and kit:FindFirstChild('SkinFists'), him.model:FindFirstChild('Skin')
			if shut and skin then him.open = skin:Clone() pcall(skin.ApplyMesh, skin, shut) end
		end
		-- his weight hangs from the arm that holds and drops a little with every change of hands
		local w = math.sin(s / two * math.pi * 2)
		local drop = .07 * math.sin(s / two * math.pi * 4)
		him:Pose('S1'):Place(CFrame.lookAlong(V(x + .1 * w, f + drop, z - LADDER.gap), V(0, 0, 1)) * CFrame.Angles(math.rad(-3), 0, 0))
		him:Turn('UpperTorso', 'Z', 5 * w):Turn('UpperTorso', 'Y', 5 * w)
		-- the rung a hold starts on: the real one nearest to `over` above his feet when this limb takes it
		local function hold(over, phase)
			local q = s / two + phase
			local i, u = math.floor(q), q % 1
			local go = smooth((u - .6) / .4) -- (held while he goes down past it, then two rungs down)
			local first = f + s + over + two * phase
			first = ground + LADDER.rung0 + LADDER.step * math.floor((first - ground - LADDER.rung0) / LADDER.step + .5)
			-- (never above the top of the ladder)
			return math.min(first - two * (i + go), ground + LADDER.rung0 + LADDER.step * 17.2), math.sin(go * math.pi), go
		end
		for _, k in { 1, -1 } do
			local side, leg = k == 1 and 'Right' or 'Left', k == 1 and 'Left' or 'Right'
			local phase = k == 1 and 0 or .5
			local sx = -k -- (R92) he faces the ladder (+Z), so his right is -X: before this his arms and legs crossed over
			-- the foot: the ball of it on the rung, the heel hanging, the knee out to the side
			local y, off = hold(LADDER.foot0, phase)
			local toe = math.rad(14 - 26 * off)
			local sole = CFrame.fromAxisAngle(V(1, 0, 0), -toe) * him:World(leg .. 'Foot').Rotation
			him:Leg(leg, V(x - .48 * sx, y + .34 + .1 * off, z - .47 - .36 * off), V(-.75 * sx, .1, .7), sole, 1)
			-- the hand: the rung lies in the shut fingers, the wrist hangs just under and behind it
			y, off = hold(LADDER.hand0, phase)
			local fingers, palm = V(0, .86, .5).Unit, V(0, -.5, .86).Unit
			him:Arm(side, V(x + .56 * sx, y, z - .5 * off) - fingers * .36 - palm * .12, V(.55 * sx, -1, -.45), fingers, 1, palm, .8)
		end
		return him
	end
	function X.Ladder(c)
		if not X.CanLadder(c) then return false end
		local l = Refs.Find(c.floor, 'HatchLadder')
		local x, z = l.Position.X, l.Position.Z
		local low = l.Position.Y - 6.5
		local top = low + 13.5
		local him = c:man('S1')
		if not him then return false end
		him.lamp.Range = 12 him.lamp.Brightness = 0
		local function rung(y, v) Fear.Cue('metal', { id = STEEL, at = V(x, y, z), vol = v, speed = 1.35 + .2 * math.random(), near = 13, life = .9, muffle = false, exact = true }) end
		Fear.Duck(6, .07)
		rung(top, .5)
		if not c:wait(.45) then return false end
		rung(top, .7)
		-- he waits for you to look round, but not for ever
		if not c:wait(4.5, function() return lookingAt(V(x, low + 8, z), .55) end) then return false end
		M.LadderPose(him, x, z, top, 0) him:Show()
		local s, last, held = 0, os.clock(), -1
		while top - s > low + LADDER.let do
			if not c:ok() then return false end
			local t = os.clock()
			s += LADDER.down * math.min(t - last, 1 / 20) last = t
			M.LadderPose(him, x, z, top - s, s)
			him:Look(cam().CFrame.Position, smooth((s - 5) / 3), 80):Face({ grin = 1, stare = 1 }, 1) -- (he looks over his shoulder)
			local h = him:Head().Position
			him.light.CFrame = CFrame.new(h + V(1.6, -.4, -3.2)) him.lamp.Brightness = 2 * smooth(s / 2)
			local n = math.floor(s / (LADDER.two / 2))
			if n ~= held then held = n rung(top - s + 5, .8) Noise.Limb(V(x, top - s, z), .5, n % 2 == 0) end
			Pulse.Near('scene', 18, .3)
			RunService.RenderStepped:Wait()
		end
		-- off the ladder
		M.OpenHands(him)
		local kept, r0, from = him:Keep(), him.at.Rotation, him.at.Position
		Noise.Play('Inhale', him:Head().Position, 1.5)
		Fear.Cue('whoosh', { at = him:Head().Position, vol = 1.3, speed = .9, near = 10, life = 1.2, muffle = false, attack = .06 })
		Pulse.Kick(1)
		local T, t0, shut = .46, os.clock(), false
		while true do
			if not c:ok() then return false end
			local a = os.clock() - t0
			local u = math.clamp(a / T, 0, 1)
			local eye = cam().CFrame.Position
			local d = unit(eye - from)
			-- (his face ends an arm's length from yours, and never past you)
			local goal = eye - d * 2.4
			local head = from + V(0, 5.6, 0)
			local at = head:Lerp(goal, u * u * .35 + u * .65) + V(0, 1.7 * math.sin(u * math.pi), 0)
			him:Pose('S3'):From(kept, smooth(a / .16))
			him:PlaceHead(at, r0:Lerp(CFrame.lookAlong(Vector3.zero, d) * CFrame.Angles(math.rad(-28 * u), 0, 0), smooth(a / .22)))
			for _, k in { 1, -1 } do
				him:Arm(k == 1 and 'Right' or 'Left', eye + CFrame.lookAlong(Vector3.zero, -d).RightVector * (-.9 * k) + V(0, -.2, 0) - d * (1.1 + 2.5 * (1 - u)), V(0, -1, 0), d, smooth((a - .1) / .16), V(0, -1, 0))
				local leg = k == 1 and 'Right' or 'Left'
				local tuck = 62 * math.sin(math.min(u * 1.25, 1) * math.pi / 2)
				him:Turn(leg .. 'UpperLeg', 'X', tuck * (k == 1 and 1 or .6)):Turn(leg .. 'LowerLeg', 'X', -tuck * 1.3)
			end
			him:Face({ roar = 1, stare = .6 }, smooth(a / .2))
			him.light.CFrame = CFrame.new(at + d * 2.2 + V(0, .8, 0)) him.lamp.Brightness = 2.2
			-- the blink: shut just before he is there
			c:shade(smooth((a - (T - .11)) / .1))
			if a >= T then break end
			RunService.RenderStepped:Wait()
		end
		c:gone(him, true)
		if not c:wait(.13) then return false end
		t0 = os.clock()
		while os.clock() - t0 < .26 do if not c:ok() then return false end c:shade(1 - smooth((os.clock() - t0) / .26)) RunService.RenderStepped:Wait() end
		c:shade(0)
		return c:wait(.8) or true
	end

end
return M
