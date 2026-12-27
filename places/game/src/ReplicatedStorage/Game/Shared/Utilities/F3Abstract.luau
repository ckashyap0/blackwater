--!nonstrict
-- (Dec 27, Ryan: 'you're reusing spider Marty too much ... I want an ABSTRACT horror game ... he is running on his legs, comes out of
-- nowhere and goes all over your screen but doesn't kill you'). Two scenes, none of them on all fours, each used once a run.
-- Installed into Utilities.F3Scenes after F3MoreScenes (same scene class). Client only.
--   Runner   you climb a stair. He comes over the top of it at a sprint, is all over you for half a second, goes THROUGH you, and
--            you hear him run on down behind you
--   Hatch    (Ladder) down in the bypass, your back to the ladder. He is let down through the hatch upside down, stiff as a board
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
	-- (first take: only his head on an endless neck. It read as a loose head and broke up close.) All of him, upside down and straight
	-- as a nail, let down through the hatch until his face is level with yours, the right way up for nobody
	function X.Ladder(c)
		if not X.CanLadder(c) then return false end
		local l = Refs.Find(c.floor, 'HatchLadder')
		local x, z = l.Position.X, l.Position.Z - 2.6
		local top = l.Position.Y + 9.4
		local him = c:man('S1')
		if not him then return false end
		him.lamp.Range = 11 him.lamp.Brightness = 0
		local OVER = CFrame.Angles(0, 0, math.pi)
		local head
		local function hang(y, open, sway)
			head = V(x, y, z)
			local face = flat(cam().CFrame.Position - head).Unit
			him:Pose('S1'):PlaceHead(head, CFrame.lookAlong(Vector3.zero, face) * OVER * CFrame.Angles(0, 0, math.rad(sway or 0)))
			him:Face({ stare = 1, grin = 1 - open, roar = open }, 1)
			him.light.CFrame = CFrame.new(head + face * 2.4 + V(0, -1.2, 0))
		end
		hang(top, 0)
		Fear.Duck(9, .07)
		Fear.Cue('creak', { id = 'rbxassetid://9116799448', at = V(x, top, z), vol = 1.2, near = 14, life = 2, muffle = false }) -- the hatch
		if not c:wait(.7) then return false end
		him:Show()
		local seen, t0, last, crack = 0, os.clock(), os.clock(), 0
		while true do
			if not c:ok() then return false end
			local t = os.clock()
			local dt = t - last last = t
			local a = t - t0
			local u = smoother(a / 2.4)
			hang(top + (cam().CFrame.Position.Y - .2 - top) * u, 0, 1.6 * math.sin(a * 1.7))
			him.lamp.Brightness = 1.9 * smooth(a / .8)
			if a > crack and u < .97 then crack = a + .42 Noise.Play('Joints', head, .8 + .9 * u, .9 - .25 * u) end
			Pulse.Near('scene', 26 - 14 * u, .3) Pulse.From(head, .3)
			if lookingAt(head, .8) then seen += dt end
			if (seen > .22 and u > .72) or a > 7 then break end
			RunService.RenderStepped:Wait()
		end
		if seen <= .1 then -- you never turned round. A breath on your neck, and when you do turn the hatch is shut
			Noise.Play('Breath', cam().CFrame.Position - cam().CFrame.LookVector * 1.5, 2.6)
			if not c:wait(1.1) then return false end
			c:gone(him, true)
			return true
		end
		-- (R76) he does not come any closer. He puts his head on one side, and something takes him back up, all at once
		Pulse.Kick(.9)
		local y0, s0 = head.Y, os.clock()
		while os.clock() - s0 < 1.05 do
			if not c:ok() then return false end
			local a = os.clock() - s0
			hang(y0 + (top + 2 - y0) * smooth((a - .72) / .3) ^ 2, 0, 24 * smooth(a / .1))
			him.lamp.Brightness = 1.9 * (1 - smooth((a - .8) / .22))
			RunService.RenderStepped:Wait()
		end
		c:gone(him, true)
		Fear.Cue('metal', { id = STEEL, at = V(x, top, z), vol = 1, speed = .62, near = 13, life = 2, muffle = false, exact = true }) -- the hatch falls shut
		return c:wait(.6) or true
	end

end
return M
