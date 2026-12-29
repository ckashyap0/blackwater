--!nonstrict
-- R85 (Dec 28, Ryan: 'some of these ideas suck, come up with new ideas ... when I say scarier I mean improve the animations and the vibe').
-- Three slow ones. Nobody runs, nothing jumps out. Each is one picture that is wrong, and it waits for you to understand it.
--   Back      a man stands with his back to you and hums. You look at him long enough, and he stops. Then his head comes round. Only his head
--   Rail      somebody is folded over the rail of the upper walkway like washing. Then he lifts his head. Then he lets go
--   Shoulder  you stand still. Somebody is breathing in your ear. He is not looking at you. He is looking at what you are looking at
-- Each plays once a run. SAFETY: as F3Ahead: the camera is never moved, one dark at the most, no white flash, no wounds.
local RunService = game:GetService('RunService')
local U = script.Parent
local F = require(U.F3Figure)
local Fear = require(U.MartyFear)
local Pulse = require(U.FearPulse)
local Noise = require(U.MartyNoise)
local RunSteps = require(U.MartyRunSteps)
local Gone = require(U.F3Gone)
local V = Vector3.new
local UP = Vector3.yAxis
local M = {}
local smooth, smoother = F.Smooth, F.Smoother
function M.Install(X, H, K)
	local root, flat, unit, cam, lookingAt, sees = H.root, H.flat, H.unit, H.cam, H.lookingAt, H.sees
	local here, coin, jolt, dirAt = K.here, K.coin, K.jolt, K.dirAt
	local function eye() return cam().CFrame.Position end
	local function speed() local r = root() return r and flat(r.AssemblyLinearVelocity).Magnitude or 0 end
	local function run(c, sec, fn)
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
	local function onScreen(p, pad)
		local v, s = cam():WorldToViewportPoint(p), cam().ViewportSize
		local m = s.X * (pad or .05)
		return v.Z > 0 and v.X > -m and v.X < s.X + m and v.Y > -m and v.Y < s.Y + m
	end

	------------------------------------------------------------------ BACK
	-- a place you are not looking at now, that you could see from here
	local function backSpot()
		local p = here()
		if not p then return nil end
		local d = unit(cam().CFrame.LookVector)
		for _ = 1, 4 do
			local g = Gone.Clear(p + dirAt(d, (58 + math.random() * 45) * coin()) * (14 + math.random() * 9), p.Y, true)
			if g and not onScreen(g + V(0, 3, 0), .08) and sees(eye(), g + V(0, 5, 0)) then return g end
		end
		return nil
	end
	function X.CanBack(c) c.found = { backSpot() } return c.found[1] ~= nil end
	function X.Back(c)
		local g = c.found and c.found[1] or backSpot()
		if not g then return false end
		local him = c:man('S1')
		if not him then return false end
		him.noLive = true
		him.lamp.Range = 12 him.lamp.Brightness = 1.1
		local away = unit(flat(g - eye()))
		local back = CFrame.lookAlong(g, away)
		local side = coin()
		local turn, tilt, grin, sway = 0, 0, 0, 1
		local t0 = os.clock()
		local function put()
			local t = os.clock() - t0
			him:Pose('S1')
			-- (he rocks a little on his feet to the tune, and his head hangs)
			him:Turn('UpperTorso', 'Z', 2.4 * sway * math.sin(t * 1.5)):Turn('Head', 'X', -16 * (1 - turn))
			-- his chest gives up a third of the way round, his neck does the rest
			him:Turn('UpperTorso', 'Y', side * 52 * turn)
			him:Place(back * CFrame.Angles(0, 0, math.rad(1.2 * sway * math.sin(t * 1.5))))
			if turn > 0 then
				him:Turn('Head', 'Y', side * 118 * math.min(1, turn * 1.05))
				him:Look(eye(), smooth((turn - .72) / .28), 45, side * tilt)
			end
			him:Face({ stare = 1, grin = grin }, smooth(turn * 1.5))
			-- the light is over his shoulder until his face comes into it
			local h = him:Head().Position
			local to = unit(flat(eye() - h))
			him.light.CFrame = CFrame.new(h + to * (2.2 + .4 * turn) + V(-to.Z, 0, to.X) * side * 1.3 + V(0, .7, 0))
		end
		put() him:Show()
		Noise.Play('Hum', him:Head().Position, 2.2)
		local seen, humAt = 0, os.clock()
		if not run(c, 17, function(_, dt)
			put()
			if os.clock() - humAt > 7.4 then humAt = os.clock() Noise.Play('Hum', him:Head().Position, 2.2) end
			if lookingAt(him:Head().Position, .9) and sees(eye(), him:Head().Position) then seen += dt end
			local d = flat(eye() - g).Magnitude
			if d < 7 then seen += 2 * dt end
			return seen > 2.1 or d > 45
		end) then return false end
		if seen <= .3 then c:gone(him, Gone.Unseen(him)) return true end
		-- the tune stops in the middle of a note. So does everything else
		Fear.Duck(5, .04)
		if not run(c, 1.25, function(a) sway = 1 - smooth(a / .2) put() return false end) then return false end
		-- round, in three goes. Each stops as if that were as far as a neck can turn
		local from = 0
		for i, to in { .34, .68, 1 } do
			Noise.Play('Joints', him:Head().Position, .9 + .3 * i, 1.08 - .1 * i)
			local base = from
			if not run(c, .34, function(a) turn = base + (to - base) * smoother(a / .3) put() return false end) then return false end
			from = to
			if i == 3 then jolt(1) end
			if not run(c, i == 3 and .55 or .32 + .16 * i, function() put() return false end) then return false end
		end
		-- he has found you. He is so pleased
		if not run(c, 2.1, function(a) grin = 1.2 * smoother(a / 1.5) tilt = 20 * smoother((a - .4) / 1.4) put() Pulse.Near('scene', 10, .3) return false end) then return false end
		if c:hot(.3) then return c:rush(him) end
		c:gone(him)
		if not c:wait(2.4) then return false end
		Noise.Play('Hum', cam().CFrame * V(coin() * 5, 0, 7), 1.1) -- (it goes on from where it stopped. Behind you)
		return c:wait(1.5) or true
	end

	------------------------------------------------------------------ RAIL
	-- the rail of the upper walkway over the hall (authored: rail at z -250.2, top at -277, deck at -280.8, hall floor at -292.5)
	local RAIL_Z, DECK = -250.2, -280.8
	local function railSpot(off)
		local r = root()
		if not r then return nil end
		local q = r.Position - off
		if q.Y > -286 or q.Z > -200 or q.Z < -243 or math.abs(q.X) > 132 then return nil end
		local d = unit(cam().CFrame.LookVector)
		if d.Z > -.25 then return nil end -- (that way is the walkway)
		for _ = 1, 4 do
			local x = q.X + d.X * 14 + (math.random() - .5) * 22
			if math.abs(x) > 9 and math.abs(x) < 136 then
				local p = V(x, -278.6, RAIL_Z + 1) + off
				if not onScreen(p, .02) and sees(eye(), p) then return V(x, DECK, RAIL_Z) + off end
			end
		end
		return nil
	end
	function X.CanRail(c) c.found = { railSpot(c.off) } return c.found[1] ~= nil end
	M.Hang = { back = -.55, bend = 128, sink = .5 } -- where he stands behind it, how far he is folded over it
	function X.Rail(c)
		local at = c.found and c.found[1] or railSpot(c.off)
		if not at then return false end
		local him = c:man('S1')
		if not him then return false end
		him.noLive = true
		him.lamp.Range = 13 him.lamp.Brightness = 1.5
		local OUT = V(0, 0, 1) -- (towards the hall)
		local t0, lift, grin, tip, drop, sway = os.clock(), 0, 0, 0, 0, 1
		local pivot = at + V(0, 3.8, 0)
		local function put()
			local t = os.clock() - t0
			him:Pose('S1')
			for _, s in { 'Left', 'Right' } do him:Turn(s .. 'UpperLeg', 'X', 6):Turn(s .. 'LowerLeg', 'X', -10) end
			him:Turn('LowerTorso', 'X', -38):Turn('UpperTorso', 'X', -(M.Hang.bend - 38) + 3 * sway * math.sin(t * 1.15))
			local stand = CFrame.lookAlong(at + OUT * M.Hang.back + V(0, M.Hang.sink, 0), OUT)
			-- over the rail: the whole of him turns about the bar, and then there is nothing under him
			local over = CFrame.new(pivot + V(0, -drop, 0) + OUT * (.25 * tip)) * CFrame.Angles(math.rad(95 * tip), 0, 0) * CFrame.new(-pivot)
			him:Place(over * stand)
			for _, s in { -1, 1 } do
				local n = s == 1 and 'Left' or 'Right'
				local sh = him:World(n .. 'UpperArm').Position
				him:Arm(n, sh - UP * (3 - .4 * tip) + V(s * .06, 0, .1 * sway * math.sin(t * 1.15 + .5)), OUT + V(s, 0, 0), -UP, 1)
			end
			if lift > 0 then him:Look(eye(), lift, 115, 14 * smooth((lift - .6) / .4)) end
			him:Face({ stare = 1, grin = grin }, lift)
			local h = him:Head().Position
			him.light.CFrame = CFrame.new(h + unit(eye() - h) * 2.4 + V(.9, .2, 0))
		end
		put() him:Show()
		if not run(c, .5, function() put() return false end) then return false end
		Fear.Cue('metal', { id = 'rbxassetid://9126003568', at = pivot, vol = .8, speed = .62, near = 16, life = 2.4, muffle = false, exact = true }) -- (the rail takes a weight)
		local seen = 0
		if not run(c, 14, function(_, dt)
			put()
			local h = him:Head().Position
			if lookingAt(h, .93) and sees(eye(), h) then seen += dt end
			return seen > 1.3 or flat(eye() - at).Magnitude > 75
		end) then return false end
		if seen <= .3 then c:gone(him, Gone.Unseen(him)) return true end
		Fear.Duck(4.5, .04)
		if not run(c, .7, function(a) sway = 1 - smooth(a / .25) put() return false end) then return false end
		Noise.Play('Joints', him:Head().Position, 1.6, .9)
		if not run(c, .95, function(a) lift = smoother(a / .8) put() if a > .5 and not c.kicked then c.kicked = true jolt(1) end return false end) then return false end
		if not run(c, 1.5, function(a) grin = 1.2 * smoother(a / 1.2) put() Pulse.Near('scene', 14, .3) return false end) then return false end
		-- and he lets go. You wait for the sound of it
		local sank = false
		if not run(c, 1.05, function(a)
			tip = smoother(a / .5) drop = 45 * math.max(0, a - .36) ^ 2
			if a > .5 and not sank then sank = true Gone.Shroud(him) him.lamp.Brightness = 0 end
			put()
			return drop > 9.5
		end) then return false end
		c:gone(him, true)
		if not c:wait(2.1) then return false end
		-- it comes from behind you, and it is only a step
		local look, me = unit(cam().CFrame.LookVector), root().Position - V(0, 3, 0)
		RunSteps.Strike(me - look * 9, V(-look.Z, 0, look.X), 0, 6, 5)
		return c:wait(1.2) or true
	end

	------------------------------------------------------------------ SHOULDER
	local function shoulderSpot()
		local p = here()
		if not p then return nil end
		local d = unit(cam().CFrame.LookVector)
		local r = V(-d.Z, 0, d.X)
		local s = coin()
		for _, side in { s, -s } do
			local g = Gone.Clear(p + r * side * 1.9 - d * 1.75, p.Y, true)
			if g and sees(eye(), g + V(0, 5, 0)) then return g, d, side end
		end
		return nil
	end
	function X.CanShoulder(c)
		if speed() > 1.5 or math.abs(cam().CFrame.LookVector.Y) > .5 then return false end
		c.found = { shoulderSpot() }
		return c.found[1] ~= nil
	end
	function X.Shoulder(c)
		if not (c.found and c.found[1]) then c.found = { shoulderSpot() } end
		local g, d, side = c.found[1], c.found[2], c.found[3]
		if not g then return false end
		local him = c:man('S1')
		if not him then return false end
		him.lamp.Range = 6 him.lamp.Brightness = 0
		local home = eye()
		local head = V(g.X, home.Y + .05, g.Z)
		local far = home + d * 40
		local t0, on, tilt, grin = os.clock(), 0, 0, 0
		local function put()
			local t = os.clock() - t0
			him:Pose('S1'):Turn('UpperTorso', 'X', -14)
			him:PlaceHead(head + V(0, .02 * math.sin(t * 1.7), 0), CFrame.lookAlong(Vector3.zero, d))
			him:Look(far:Lerp(eye(), on), 1, 95, side * tilt)
			him:Face({ stare = 1, grin = grin }, 1)
			local h = him:Head().Position
			local to = unit(eye() - h)
			him.light.CFrame = CFrame.new(h + to * 1.1 + d * 1.2 + V(0, .5, 0))
		end
		put()
		Fear.Duck(9, .8)
		-- breath, close, a little slower than yours. And in the light of your torch you can see it
		local function breathe()
			local cf = CFrame.lookAlong(eye(), cam().CFrame.LookVector)
			Noise.Play('Breath', head + d * .4, 1.5, .8)
			pcall(function() Gone.Mist((cf * CFrame.new(side * .75, -.28, -.5)).Position, d) end)
		end
		local nextB, breaths = .9, 0
		local turned = false
		if not run(c, 11, function(a)
			if a > nextB and breaths < 4 then breaths += 1 nextB = a + 2.35 breathe() end
			if not him.shown and a > .8 and not onScreen(head, .12) then him:Show() end
			put()
			if him.shown and onScreen(head, -.12) then turned = true return true end
			return flat(eye() - home).Magnitude > 5
		end) then return false end
		if not turned then
			-- you walked, or you did not dare. He lets you
			c:gone(him, Gone.Unseen(him))
			return true
		end
		-- the side of a face, as near as your own shoulder. It is not interested in you at all
		jolt(1)
		Fear.Duck(4, .02)
		if not run(c, .3, function(a) him.lamp.Brightness = .85 * smooth(a / .3) put() return false end) then return false end
		if not run(c, 1.15, function() put() Pulse.Near('scene', 7, .3) return flat(eye() - head).Magnitude > 9 end) then return false end
		Noise.Play('Joints', head, .8, .9)
		if not run(c, 1.5, function(a) on = smoother(a / 1.3) grin = 1.15 * smoother((a - .6) / .9) tilt = 15 * smoother((a - .7) / .8) put() Pulse.Near('scene', 6, .3) return flat(eye() - head).Magnitude > 9 end) then return false end
		if not run(c, .7, function() put() return flat(eye() - head).Magnitude > 9 end) then return false end
		if flat(eye() - head).Magnitude < 6 then
			if c:hot(.4) then return c:rush(him) end
			-- the light goes, for as long as a blink. You are standing by yourself
			if not c:dip(1, function() c:gone(him, true) end, .9) then return false end
			return c:wait(.4) or true
		end
		c:gone(him)
		return c:wait(.6) or true
	end
end
return M
