--!nonstrict
-- R85 (Dec 28, Ryan: 'some of these ideas suck, come up with new ideas ... when I say scarier I mean improve the animations and the vibe').
-- Three slow ones. Nobody runs, nothing jumps out. Each is one picture that is wrong, and it waits for you to understand it.
--   Back      a man stands with his back to you and hums. You look at him long enough, and he stops. Then his head comes round. Only his head
--   Rail      somebody is folded over the rail of the upper walkway like washing. Then he lifts his head. Then he lets go
--   Window    (R86) the bypass wheel. While you hold it, he walks past behind the glass in front of you. On the last turn he is at it
--   Shoulder  you stand still. Somebody is breathing in your ear. He is not looking at you. He is looking at what you are looking at
-- Each plays once a run. SAFETY: as F3Ahead: the camera is never moved (but for the tiny knock of each blow in Window, which Ryan asked for), one dark at the most, no white flash, no wounds.
local RunService = game:GetService('RunService')
local U = script.Parent
local F = require(U.F3Figure)
local Fear = require(U.MartyFear)
local Pulse = require(U.FearPulse)
local Noise = require(U.MartyNoise)
local RunSteps = require(U.MartyRunSteps)
local Gone = require(U.F3Gone)
local SetFX = require(U.SetPieceFX)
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
		if not run(c, 30, function(_, dt)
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
		-- (R86) it used to need you to face the walkway and him to be just out of the picture at the same time: that hardly ever happened. The hall is dark
		-- by then, so anywhere outside the beam of your torch will do; his light comes up slowly, and it calls you if you are turned away
		local look = cam().CFrame.LookVector
		for _ = 1, 8 do
			local x = q.X + (math.random() - .5) * 64
			if math.abs(x) > 9 and math.abs(x) < 136 then
				local p = V(x, -278.6, RAIL_Z + 1) + off
				if (not onScreen(p, .02) or look:Dot((p - eye()).Unit) < .9) and sees(eye(), p) then return V(x, DECK, RAIL_Z) + off end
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
		him.lamp.Range = 13 him.lamp.Brightness = 0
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
			if tip == 0 then him.lamp.Brightness = 1.5 * smooth((t - .4) / 2.2) end
			local h = him:Head().Position
			him.light.CFrame = CFrame.new(h + unit(eye() - h) * 2.4 + V(.9, .2, 0))
		end
		put() him:Show()
		if not run(c, .5, function() put() return false end) then return false end
		Fear.Cue('metal', { id = 'rbxassetid://9126003568', at = pivot, vol = .8, speed = .62, near = 16, life = 2.4, muffle = false, exact = true }) -- (the rail takes a weight)
		local seen = 0
		if not run(c, 26, function(_, dt)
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

	------------------------------------------------------------------ WINDOW
	-- (R86, Ryan: 'while turning the bypass wheel, through the window, have him go while the player is holding it down') three panes in the wall you
	-- face (Level3.R86.ChamberView: glass at z -156.5, his feet at y -305.5). Your hands are full. He has all the time there is
	local GLASS, FEET = -156.5, -305.5
	local WHEEL = 'BW3BypassWheel'
	local function holding() return game:GetService('Players').LocalPlayer:GetAttribute('EHActiveInteraction') == WHEEL end
	local function anybody() for _, p in game:GetService('Players'):GetPlayers() do if p:GetAttribute('EHActiveInteraction') == WHEEL then return true end end return false end
	function X.CanWindow(c)
		local r = root()
		if not r then return false end
		local q = r.Position - c.off
		return math.abs(q.X) < 11 and q.Z < -138 and q.Z > -155.5 and q.Y < -297
	end
	function X.Window(c)
		if not X.CanWindow(c) then return false end
		local him = c:man('S1')
		if not him then return false end
		c.glass = true him.noLive = true
		him.lamp.Range = 9 him.lamp.Brightness = 0
		-- (his light is on your side of the pane, so it is his face that has it)
		local function light(k)
			local h = him:Head().Position
			him.light.CFrame = CFrame.new(h.X + .9, h.Y + .8, math.max(GLASS + c.off.Z + 1.1, h.Z + 2.2)) him.lamp.Brightness = .7 * k
		end
		local s = coin()
		local dir = V(s, 0, 0)
		local phase, x, v = 0, -11.6 * s, 9
		local z = GLASS - 2.6
		Fear.Duck(6, .25)
		local function walk(dt)
			-- quick up to the glass, slow behind it: he wants you to have a good look
			local want = math.abs(x) < 7.5 and 6.6 or 10
			v += (want - v) * (1 - math.exp(-dt * 5))
			x += s * v * dt
			local was = phase
			phase += v * dt / F.GaitStride(v)
			him:Gait(phase, v):Place(CFrame.lookAlong(V(x, FEET, z) + c.off, dir))
			him:Look(eye(), 1, 88):Face({ stare = 1, grin = 1.05 }, 1)
			if math.floor(phase * 2) ~= math.floor(was * 2) then Noise.Gait(him.at.Position, .75, .95, true, v, false) end
			light(smooth((10 - math.abs(x)) / 1.8))
		end
		local function open() return c.floor:GetAttribute('BypassOpenAt') ~= nil end
		-- (late, with the wheel already done: he does not stroll past first)
		if not open() then
			walk(0) him:Show()
			if not run(c, 5, function(_, dt) walk(dt) Pulse.Near('scene', 20, .3) return x * s > 11 end) then return false end
		end
		him.lamp.Brightness = 0
		-- nobody. You go back to your wheel; the last turn of it, he is at the glass
		him:Show(false)
		-- (R87) he always comes back: on the last turn, or when the wheel is done, or after a few seconds with nobody at it. A moment is left for you to be
		-- facing the glass, never more than that
		if not run(c, 9, function(a) return a > .5 and (open() or anybody() and (c.floor:GetAttribute('WheelTurns') or 0) >= 2) end) then return false end
		if not X.CanWindow(c) then return true end
		if not run(c, 2.5, function() return lookingAt(V(0, FEET + 6, GLASS) + c.off, .45) end) then return false end
		-- (R86, Ryan: 'clear and direct ... have his eyes glowing and have him banging, screaming on it. The point is to be SCARY')
		-- (Ryan, watching it: 'he shouldn't teleport but run back quickly ... make an animation for that') He comes round the corner at the back of the
		-- dark, flat out, and hits the pane with both hands. Half a second of nothing but his eyes. Then he screams and beats on it, and it shakes.
		-- One last blow with both, he throws himself off it, runs, looks back at you once, and is round the corner
		local Rig = require(U.MartyRig)
		local glow = { model = him.model, bones = him.bones, axes = him.a.axes } -- (his eyes: MartyRig.Halo)
		-- two hard points and hardly any spill, or his face goes white and he could be anybody
		local function shine(k)
			pcall(Rig.Halo, glow, k)
			for _, e in glow.halo or {} do e.gui.Size = UDim2.fromScale(.235, .235) e.gui.Brightness = 2.6 e.part.Size = Vector3.one * .075 end
		end
		local PANE = GLASS - .4
		local view, panes = nil, {}
		for _, d in c.floor:GetDescendants() do if d.Name == 'ChamberView' then view = d break end end
		if view then for _, d in view:GetChildren() do if (d.Name == 'ViewGlass' or d.Name == 'BW5_BoothWindowR') and math.abs(d.Position.X - c.off.X) < 1 then table.insert(panes, { d, d.CFrame }) end end end
		local shakeAt, power = -9, 0
		local SHAKE = 34
		c.undo = function() for _, e in panes do e[1].CFrame = e[2] end end
		local t0 = os.clock()
		local hands = { [-1] = 1, [1] = 1 } -- 1 = on the glass, 0 = drawn back behind his ear
		local roar, lit, eyes, push, roll = 0, 0, 1.4, 0, 0
		local function blow(k)
			shakeAt = os.clock() power = k
			Noise.Play('Slam', V(0, FEET + 6, GLASS) + c.off, 1.5 + .7 * k, .92 + .16 * math.random())
			Pulse.Kick(.5 + .5 * k)
			-- (Ryan: 'a tad bit of camera shake every time he hits, with a range') a third of a degree at the wheel, nothing past SHAKE studs
			local still = game:GetService('Players').LocalPlayer:GetAttribute('EHReduceMotion') == true
			pcall(function() still = still or game:GetService('GuiService').ReducedMotionEnabled end)
			local d = (eye() - (V(0, FEET + 6, GLASS) + c.off)).Magnitude
			if not still and d < SHAKE then SetFX.Shake(.95 * k * (1 - d / SHAKE), .3) end
		end
		-- the way in and out: straight back from the glass, then round the end of a wall. s = studs from the glass
		local STANDS = GLASS - 1.75
		local STRAIGHT, BEND = 21, 11.5
		local WAY = STRAIGHT + BEND
		local function way(s: number)
			if s <= STRAIGHT then return V(0, FEET, STANDS - s), V(0, 0, -1) end
			local u = math.clamp((s - STRAIGHT) / BEND, 0, 1)
			local a, b, e = V(0, FEET, STANDS - STRAIGHT), V(.4, FEET, STANDS - STRAIGHT - 6.6), V(8.5, FEET, STANDS - STRAIGHT - 7)
			return a:Lerp(b, u):Lerp(b:Lerp(e, u), u), unit((b - a):Lerp(e - b, u))
		end
		local legs = 0
		local function sprint(s, back, dt, v)
			local was = legs
			legs += v * dt / F.RunStride
			local at, d = way(s)
			him:Run(legs)
			if math.floor(legs * 2) ~= math.floor(was * 2) then Noise.Gait(at + c.off, 1.1, 1, true, 30, false) Pulse.Near('scene', 8, .3) end
			return CFrame.lookAlong(at + c.off, back and d or -d)
		end
		local function lamp(k)
			local h = him:Head().Position
			him.light.CFrame = CFrame.new(h + V(.3, -1.2, 2.4)) him.lamp.Range = 9 him.lamp.Brightness = k
		end
		do -- (his body with both hands shut: MartyStages.GripHands.SkinFists, art/r86/fists.py)
			local kit = game.ReplicatedStorage:FindFirstChild('MartyStages') and game.ReplicatedStorage.MartyStages:FindFirstChild('GripHands')
			local shut, skin = kit and kit:FindFirstChild('SkinFists'), him.model:FindFirstChild('Skin')
			if shut and skin then pcall(skin.ApplyMesh, skin, shut) end
		end
		-- one arm, worked from its joints and not from where the fist is (a fist right over its own shoulder leaves the elbow free to flip out sideways):
		-- the upper arm hangs forward and hardly moves, the forearm swings over from the elbow. h: 0 drawn back, 1 on the glass; w: how much of it
		local UPPER, FORE = 1.05, 1.05
		-- (not unit(): that one lies flat, it drops the height)
		local wild = { [-1] = { x = 0, y = 0, big = .5 }, [1] = { x = 0, y = 0, big = .5 } } -- where this blow lands and how far back it was drawn (0..1)
		local function hammer(k, h, w)
			local q = wild[k]
			local side = k == 1 and 'Right' or 'Left'
			local sh = him:World(side .. 'UpperArm').Position
			local d = V((-.9 + q.x) * k, FEET + 5.72 + q.y, GLASS - .32) + c.off - sh
			local len = math.clamp(d.Magnitude, .3, 2.05)
			local n, down = d.Unit, V(-.12 * k, -1, .1)
			local bend = (down - n * down:Dot(n)).Unit
			local onE = n * (len / 2) + bend * math.sqrt(math.max(0, UPPER * UPPER - len * len / 4))
			local onF = n * len - onE
			local e = V(-.14 * k, -.62 + .34 * q.big, .87).Unit:Lerp(onE.Unit, h).Unit
			local f = V(.03 * k, .94, -.22 - .3 * q.big).Unit:Lerp(onF.Unit, h).Unit
			him:Arm(side, sh + e * UPPER + f * FORE, e, (f + V(0, 0, -.18 * (1 - h))).Unit, w, V(.35 * k, 0, 1))
		end
		-- the eyes first, at the far end, and then all of him
		do
			local s, v = WAY - 1, 0
			local T = nil
			if not run(c, 2.2, function(a, dt)
				if a > .12 then v = math.min(41, v + 150 * dt) end
				s = math.max(0, s - v * dt)
				him:Place(sprint(s, false, dt, v)):Look(eye(), smooth(a / .3), 75):Face({ stare = 1, roar = .35 * smooth((12 - s) / 12) }, 1)
				lamp(.5) shine(1.4)
				if not him.shown then him:Show() end
				-- the last strides: both hands come up for the pane
				local up = smooth((7 - s) / 6)
				if up > 0 then for _, k in { -1, 1 } do hammer(k, 0, up) end end
				return s <= 0
			end) then return false end
		end
		local ran = him:Keep()
		local put0 = os.clock()
		local swayAt, sway = os.clock(), { lean = { x = .4, v = 0 }, turn = { x = 0, v = 0 } }
		local function put()
			local t = os.clock()
			-- his weight follows his hands a beat late and never jumps (two springs with no bounce in them)
			local dt = math.min(t - swayAt, 1 / 20) swayAt = t
			for _, q in sway do
				local goal = q == sway.lean and push or roll
				q.v += ((goal - q.x) * 260 - q.v * 30) * dt q.x += q.v * dt
			end
			local push, roll = sway.lean.x, sway.turn.x
			him:Pose('S1'):Turn('LowerTorso', 'X', -4 - 3 * push):Turn('UpperTorso', 'X', -3 - 14 * push):Turn('UpperTorso', 'Y', 12 * roll):Turn('UpperTorso', 'Z', roll * 3.5)
			him:Place(CFrame.lookAlong(V(0, FEET, STANDS - .1 + .36 * push) + c.off, V(0, 0, 1)))
			for _, k in { -1, 1 } do
				local h = hands[k]
				-- (Ryan: 'the hands still look weird, research real people banging on glass') What people do: the hand is shut, it lands on the soft edge under the
				-- little finger, never on the palm; the wrist stays in line with the forearm; the elbow stays low and the forearm swings from it like a
				-- hammer, back beside the ear and down in front of the face; and the whole of him goes in behind it
				-- his fists land out in front of his chest, clear of his face on both sides, the elbows under them. h: 0 up beside his ear, 1 on the glass.
				-- The elbow leads: it comes forward first, and the fist whips over after it
				-- (Ryan: 'too rigid ... the part where the arm connects to the body shifts, it should be natural and smooth') the elbow hardly travels: it
				-- hangs in front of his ribs and never comes up past the shoulder, so the shoulder stays where a shoulder is. The forearm does the work
				hammer(k, h, 1)
			end
			him:From(ran, smooth((t - put0) / .09))
			-- screaming, his head is never still
			local j = roar * 6
			local since = t - shakeAt
			local whip = since < 1 and power * roar * math.exp(-since * 9) * math.sin(math.min(since, .5) * 22) or 0
			him:Look(eye(), 1, 60, 8 * (1 - roar) + roll * 6 * roar + j * math.noise(t * 11, 3)):Turn('Head', 'X', -9 * whip)
			him:Face({ stare = 1, grin = .5 * (1 - roar), roar = roar }, 1)
			local h = him:Head().Position
			-- (low and weak, from under his chin: your own torch does the rest, and the eyes stay the brightest thing in it)
			him.light.CFrame = CFrame.new(h.X + .3, h.Y - 1.7, GLASS + c.off.Z + .9) him.lamp.Range = 5 him.lamp.Brightness = .1 * lit
			shine(eyes)
			local q = power * math.exp(-(t - shakeAt) * 9)
			for i, e in panes do e[1].CFrame = e[2] * CFrame.new(.05 * q * math.sin(t * 71 + i), .035 * q * math.sin(t * 83), .06 * q * math.cos(t * 77)) end
		end
		put() blow(1.2) jolt(1)
		Fear.Duck(1, .02)
		if not run(c, .55, function(a) lit = smooth(a / .06) put() return false end) then return false end
		Noise.Scream(V(0, FEET + 6.6, GLASS + .5) + c.off, .8)
		c.loud = true
		-- three with both, then one after the other as fast as he can, then everything he has
		local BEATS = { [-1] = { .42, .86, 1.3, 1.62, 2.12, 2.75 }, [1] = { .42, .86, 1.3, 1.87, 2.37, 2.75 } }
		local LAST = 2.75
		-- how far one fist is along: 1 = on the glass. It is never still: it comes off the glass, slows at the top of its swing and is already on its way
		-- down again. late: his two hands never land on quite the same instant
		local function fist(list, a, late)
			a -= late
			local was, to = -.12, nil
			for _, b in list do if b > a then to = b break end was = b end
			if not to then return 1 end
			local u = math.clamp((a - was - .05) / (to - was - .05), 0, 1)
			local top = .7
			if u < top then return .5 + .5 * math.cos(math.pi * u / top) end
			return ((u - top) / (1 - top)) ^ 2.1
		end
		local hit, again = {}, false
		local nextOf = {}
		if not run(c, LAST, function(a, dt)
			roar = 1.05 * smooth(a / .12)
			if a > 1.45 and not again then again = true Noise.Scream(V(0, FEET + 6.6, GLASS + .5) + c.off, .8) end
			local near_, side = 9, 0
			for _, k in { -1, 1 } do
				hands[k] = fist(BEATS[k], a, k == 1 and .022 or 0)
				-- (the next one is chosen at the top of the swing, so nothing jumps: it slides there on the way down)
				local n, prev = nil, 0
				for _, b in BEATS[k] do if b > a then n = b break end prev = b end
				if n and nextOf[k] ~= n then nextOf[k] = n wild[k].to = { (math.random() - .5) * .3, (math.random() - .4) * .4, math.clamp((n - prev - .2) / .4, 0, 1) } end
				local q, e = wild[k], 1 - math.exp(-dt * 14)
				if q.to and hands[k] < .9 then q.x += (q.to[1] - q.x) * e q.y += (q.to[2] - q.y) * e q.big += (q.to[3] - q.big) * e end
				for _, b in BEATS[k] do
					if a >= b and not hit[b] and b < LAST then hit[b] = true blow(BEATS[-k][table.find(BEATS[k], b)] == b and 1 or .7) end
					if a >= b and a - b < near_ then near_ = a - b side = BEATS[-k][table.find(BEATS[k], b)] == b and 0 or k end
				end
			end
			push = .15 + .85 * math.max(hands[-1], hands[1])
			roll = hands[1] - hands[-1]
			put() Pulse.Near('scene', 5, .3)
			return false
		end) then return false end
		for _, k in { -1, 1 } do hands[k] = 1 end
		roll = 0
		blow(1.3) jolt(1)
		if not run(c, .42, function(a) roar = 1.05 * (1 - smooth((a - .1) / .25)) push = 1 put() return false end) then return false end
		-- he throws himself off it and runs. Over his shoulder, once, the eyes
		local kept, from = him:Keep(), him.at
		blow(.55)
		do
			local s, v = 0, 9
			if not run(c, 2.4, function(a, dt)
				v = math.min(40, v + 95 * dt)
				s = math.min(WAY, s + v * dt)
				local to = sprint(s, true, dt, v)
				local u = smooth(a / .24)
				him:From(kept, smooth(a / .16)):Place(CFrame.new(to.Position) * from.Rotation:Lerp(to.Rotation * CFrame.Angles(0, .001, 0), u))
				him:Look(eye(), smooth(a / .1) * (1 - smooth((s - 13) / 6)), 85):Face({ stare = 1 }, 1)
				lamp(.42 * (1 - smooth((s - 20) / 8))) shine(1.4)
				return s >= WAY
			end) then return false end
		end
		him.lamp.Brightness = 0
		c:gone(him, true)
		return c:wait(.6) or true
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
