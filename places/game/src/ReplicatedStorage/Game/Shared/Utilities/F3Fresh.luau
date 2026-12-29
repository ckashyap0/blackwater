--!nonstrict
-- R79 (Dec 27, Ryan: 'MORE uniqueness in his scares, they all look like hard coded slop'). Nine that answer what YOU do. None of them is a clip that
-- runs past you: each one watches where you look, how you walk and when you stop. Each plays once a run. Installed into Utilities.F3Scenes.
--   Drum    a drum is behind you. It only moves while you are not looking at it. He is in it
--   Chair   an office chair rolls out of the dark, turning. He sits in it. All of him turns but his face
--   Torch   (R81) a hand closes on your torch and it is pulled out of yours. He holds it under his own chin. Then you may have it back
--   Echo    your own steps, and one more every time you stop. Turn round: he is there, caught in the middle of a step (R82)
--   Over    a face comes down upside down where your hands are busy. It waits until you look. Then it learns to smile. Then it goes back up
--   Plank   four fingers come round a corner. Then he hangs out sideways by them, further than anybody could, and smiles (R82)
--   Grip    a hand is round a corner. Only that (R83)
--   Under   he walks at you, and goes on walking, down a stair that is not there, into the concrete
--   Twin    a man down the hall does exactly what you do. You stop. He stops. Then he goes on without you
-- What makes a smile wrong (research note in tasks/): the eyes do not take part, it comes too late, it goes on too long, and it is for you only.
-- SAFETY: as F3Ahead. The camera is never moved, one dark at the most in each, no white flash, no wounds. Only quiet and middling sounds.
local RunService = game:GetService('RunService')
local Players = game:GetService('Players')
local U = script.Parent
local F = require(U.F3Figure)
local Fear = require(U.MartyFear)
local Pulse = require(U.FearPulse)
local Noise = require(U.MartyNoise)
local RunSteps = require(U.MartyRunSteps)
local Gone = require(U.F3Gone)
local GFX = require(U.MartyGlitchFx)
local player = Players.LocalPlayer
local V = Vector3.new
local UP = Vector3.yAxis
local M = {}
local smooth, smoother = F.Smooth, F.Smoother
local STEEL = 'rbxassetid://9126003568'
local BODY = { Outfit = true, Skin = true } -- (his head without the rest of him)

local function rotOf(look, up) return CFrame.lookAlong(Vector3.zero, look, up or UP) end
local function metal(at, vol, speed, near) Fear.Cue('metal', { id = STEEL, at = at, vol = vol, speed = speed, near = near or 12, life = 2.4, muffle = false, exact = true }) end
-- a thing of the floor, copied, with its own look
local function copy(c, name)
	local src = nil
	for _, d in c.floor:GetDescendants() do if d.Name == name and d:IsA('MeshPart') and d.Transparency < .5 then src = d break end end
	if not src then return nil end
	local q = src:Clone()
	for _, x in q:GetChildren() do if not x:IsA('SurfaceAppearance') then x:Destroy() end end
	q.Name = 'F3Fresh' .. name
	q.Anchored = true q.CanCollide = false q.CanQuery = false q.CanTouch = false q.LocalTransparencyModifier = 0
	table.insert(c.made, q)
	return q
end
local function onScreen(p, pad)
	local cam = workspace.CurrentCamera
	local v, s = cam:WorldToViewportPoint(p), cam.ViewportSize
	local m = s.X * (pad or .04)
	return v.Z > 0 and v.X > -m and v.X < s.X + m and v.Y > -m and v.Y < s.Y + m
end

-- (R82, Ryan: 'poof in and poof out the whole trash can') things go the way he does: flat black, pulled into one point, and shut. set(k) puts
-- them at k of their size, 1..0
local function ink(c, things, at, sec, set)
	local list = {}
	for _, x in things do
		local h = Instance.new('Highlight')
		h.FillColor = Color3.fromRGB(4, 4, 5) h.OutlineColor = h.FillColor h.FillTransparency = 1 h.OutlineTransparency = 1
		h.DepthMode = Enum.HighlightDepthMode.Occluded h.Adornee = x h.Parent = x
		table.insert(list, h) table.insert(c.made, h)
	end
	Fear.Cue('suck', { at = at, vol = .9, speed = 2, exact = true, near = 6, far = 70, life = .7, fadeAfter = .2, fadeTime = .1 })
	local t0 = os.clock()
	while true do
		if not c:ok() then return false end
		local a = os.clock() - t0
		local b = smooth(a / .07)
		for _, h in list do h.FillTransparency = 1 - b h.OutlineTransparency = 1 - b end
		if a >= sec then break end
		set(1 - math.clamp((a - .08) / (sec - .08), 0, 1) ^ 2.2)
		RunService.RenderStepped:Wait()
	end
	for _, x in things do x.Parent = nil end
	GFX.Puff(at, .62)
	Fear.Cue('whomp', { at = at, vol = 1.1, speed = .62, exact = true, near = 6, far = 80, life = .9, fadeAfter = .25, fadeTime = .2 })
	return true
end
M.Tuck = 5 -- (degrees each arm is turned in towards the body)
M.Crown = 1.08 -- (from the bone in his neck to the top of his hair)
function M.Install(X, H, K)
	local root, flat, unit, cam, lookingAt, sees = H.root, H.flat, H.unit, H.cam, H.lookingAt, H.sees
	local here, coin, jolt, crossing, dirAt = K.here, K.coin, K.jolt, K.crossing, K.dirAt
	local function eye() return cam().CFrame.Position end
	-- fn(a, dt) every frame for sec seconds. false = the scene was stopped; fn() true ends it early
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
	local function speed() local r = root() return r and flat(r.AssemblyLinearVelocity).Magnitude or 0 end

	------------------------------------------------------------------ DRUM
	local function backSpot()
		local p = here()
		if not p then return nil end
		local d = unit(cam().CFrame.LookVector)
		for _, far in { 17, 21, 13 } do for _, deg in { 180, 160, -160, 140, -140 } do
			local g = Gone.Clear(p + dirAt(d, deg) * far, p.Y, true)
			if g and not onScreen(g + V(0, 1.5, 0), .1) then return g end
		end end
		return nil
	end
	function X.CanDrum(c) c.found = backSpot() return c.found ~= nil end
	function X.Drum(c)
		local at = c.found or backSpot()
		if not at then return false end
		local q = copy(c, 'BW5_OilDrum')
		if not q then return false end
		local tall, R = q.Size.Y, math.max(q.Size.X, q.Size.Z) / 2
		local yaw = math.random() * 6
		local function stand(p, lean) q.CFrame = CFrame.new(p + V(0, tall / 2, 0)) * CFrame.Angles(0, yaw, 0) * CFrame.Angles(math.rad(lean or 0), 0, 0) end
		stand(at) q.Parent = workspace
		GFX.Puff(at + V(0, tall / 2, 0), .7) Fear.Cue('whomp', { at = at, vol = .8, speed = .62, exact = true, near = 8, far = 70, life = .9, fadeAfter = .25, fadeTime = .2 }) -- (behind you, something has just arrived)
		local function top() return at + V(0, tall, 0) end
		local function seen() return onScreen(top(), 0) and sees(eye(), top() + V(0, .2, 0)) end
		local moves, unseen, looked = 0, 0, 0
		local step = nil
		local ok = run(c, 21, function(_, dt)
			local me = flat(eye())
			local gap = flat(at) - me
			local s = seen()
			if s and lookingAt(top(), .9) then looked += dt else looked = 0 end
			if step then
				-- it does not stop because you turned round. It stops because it is where it wants to be, and it is quick
				step.a += dt
				local u = math.min(1, step.a / step.T)
				at = step.from:Lerp(step.to, smooth(u)) yaw += dt * step.spin
				stand(at, 5 * math.sin(u * math.pi * 3) * (1 - u))
				if u >= 1 or s then step = nil stand(at) end
			elseif not s then
				unseen += dt
				if unseen > .55 + moves * .15 and gap.Magnitude > 6.5 then
					unseen = 0
					local want = at - gap.Unit * math.min(4.6, gap.Magnitude - 5.6)
					local g = Gone.Clear(want, at.Y, false)
					if g then
						moves += 1
						step = { from = at, to = g, a = 0, T = .7, spin = 1.6 * coin() }
						Noise.Drag(top(), 1.15, .8) metal(at, .55, .55, 11)
					end
				end
			else unseen = 0 end
			Pulse.Near('scene', gap.Magnitude * 1.6, .3)
			return moves >= 1 and looked > .45 and gap.Magnitude < 13 or moves >= 2 and looked > .7
		end)
		if not ok then return false end
		if looked <= 0 then return true end -- (you never looked back at it. It is not there when you do)
		-- the lid comes up by the width of a hand
		local him = c:man('S1')
		if not him then return false end
		him.lamp.Range = 7 him.lamp.Brightness = 0 him.noLive = true -- (the lid lies on his head)
		local lid = Instance.new('Part')
		lid.Shape = Enum.PartType.Cylinder lid.Size = V(.13, R * 1.9, R * 1.9) lid.Color = Color3.fromRGB(38, 46, 58) lid.Material = Enum.Material.CorrodedMetal
		lid.Anchored = true lid.CanCollide = false lid.CanQuery = false lid.CanTouch = false
		table.insert(c.made, lid)
		for _, d in him.model:GetDescendants() do if d:IsA('BasePart') and BODY[d.Name] then d.Transparency = 1 end end
		local to = unit(flat(eye() - at))
		-- (R82, Ryan: 'above his head, not colliding') the lid lies on the top of his head and goes where his head goes, over it and never in it
		local UPTO = M.Crown + .08 -- (only his head and the top of his neck are ever over the rim)
		-- and under the lid there is a hole, not a second lid: nothing but black, and him coming up out of it
		local hole = Instance.new('Part')
		hole.Shape = Enum.PartType.Cylinder hole.Size = V(.12, R * 1.84, R * 1.84) hole.Color = Color3.new() hole.Material = Enum.Material.SmoothPlastic
		hole.Anchored = true hole.CanCollide = false hole.CanQuery = false hole.CanTouch = false hole.CastShadow = false
		hole.CFrame = CFrame.new(top() - V(0, .03, 0)) * CFrame.Angles(0, 0, math.pi / 2)
		table.insert(c.made, hole)
		local function rise(k, tilt)
			local head = top() + V(0, -M.Crown - .06 + UPTO * k, 0)
			him:Pose('S1'):PlaceHead(head, rotOf(to)):Look(eye(), 1, 60, tilt)
			local h = him:Head()
			local up = UP:Lerp(h.UpVector.Y > .3 and h.UpVector or UP, math.min(1, k * 1.2)).Unit
			local r = to:Cross(up).Unit
			lid.CFrame = CFrame.fromMatrix(h.Position + up * (M.Crown + .07), r, up) * CFrame.Angles(0, 0, math.pi / 2)
			him.light.CFrame = CFrame.new(head + to * 2.1 + V(0, .1, 0)) him.lamp.Brightness = .6 * smooth(k * 1.4)
		end
		rise(0, 0) lid.Parent = workspace hole.Parent = workspace him:Show()
		metal(top(), .5, 1.25, 11)
		-- first only his eyes, over the edge. They stay there. Then the rest of the face, and it is smiling already
		if not run(c, .6, function(a) rise(.5 * smoother(a / .6), 0) him:Face({ stare = 1, grin = 1 }, 1) return false end) then return false end
		if not run(c, .55, function() rise(.5, 0) him:Face({ stare = 1, grin = 1 }, 1) return false end) then return false end
		jolt(.8)
		if not run(c, 1.15, function(a) rise(.5 + .5 * smoother(a / .3), 13 * smooth((a - .3) / .6)) him:Face({ stare = 1, grin = 1 + .2 * smooth((a - .3) / .6) }, 1) return false end) then return false end
		if not run(c, .1, function(a) rise(1 - a / .1, 13 * (1 - a / .1)) return false end) then return false end
		c:gone(him, true) hole.Parent = nil
		metal(top(), 1.1, .8, 14) jolt(.5)
		-- it is only a drum again. For as long as it takes to think that
		if not c:wait(.42) then return false end
		local size, lsize, mid = q.Size, lid.Size, at + V(0, tall / 2, 0)
		local qr, lr, lo = q.CFrame.Rotation, lid.CFrame.Rotation, lid.Position - mid
		if not ink(c, { q, lid }, mid, .34, function(k)
			k = math.max(k, .03)
			q.Size = size * k q.CFrame = qr + mid
			lid.Size = lsize * k lid.CFrame = lr + (mid + lo * k)
		end) then return false end
		jolt(.7)
		return c:wait(.3) or true
	end

	------------------------------------------------------------------ CHAIR
	function X.CanChair(c) c.found = { crossing(13, 23) } return c.found[1] ~= nil end
	function X.Chair(c)
		local a, b, mid = table.unpack(c.found or { crossing(13, 23) })
		if not a then return false end
		local q = copy(c, 'BW5_SwivelChair')
		local him = q and c:man('S1')
		if not him then return false end
		him.lamp.Range = 11 him.lamp.Brightness = 1.7
		-- (R82, Ryan: 'I love the chair one, use that as well') the second time in a run it comes empty. It turns once, and then it is not
		M.Chairs = (M.Chairs or 0) + 1
		local empty = M.Chairs % 2 == 0
		local held, held0 = 0, nil
		local pts = { a, mid, b }
		local L1, L2 = flat(mid - a).Magnitude, flat(b - mid).Magnitude
		local spin, w = math.random() * 6, 5.2 * coin()
		local x, v = 0, 15
		local function put()
			local p = x < L1 and pts[1]:Lerp(pts[2], x / L1) or pts[2]:Lerp(pts[3], math.min(1, (x - L1) / L2))
			local cf = CFrame.new(p) * CFrame.Angles(0, spin, 0)
			q.CFrame = cf * CFrame.new(0, q.Size.Y / 2, 0) * CFrame.Angles(0, M.ChairTurn, 0)
			him:Pose('S1')
			for _, s in { 'Left', 'Right' } do him:Turn(s .. 'UpperLeg', 'X', 82):Turn(s .. 'LowerLeg', 'X', -80) end
			him:Place(cf * CFrame.new(0, M.Seat, .25))
			for _, s in { -1, 1 } do him:Arm(s == 1 and 'Right' or 'Left', cf * V(.62 * s, M.Seat + 3.55, -1.35), cf.RightVector * s, cf.LookVector, 1, -UP) end
			him:Look(eye(), 1, 176, 24 * smooth((held - .2) / .5)):Face({ stare = 1, grin = 1 + .25 * smooth((held - .15) / .5) }, 1)
			c:lit(him)
		end
		put() q.Parent = workspace
		if not empty then him:Show() end
		metal(a, .35, 1.7, 11)
		local turned = 0
		local ok = run(c, 10, function(_, dt)
			-- it slows down where you can see it best, and then something pulls it away
			local near = 1 - math.clamp(math.abs(x - L1) / 7, 0, 1)
			v += ((held > 0 and 27 or 15 - 9.5 * smooth(near)) - v) * (1 - math.exp(-dt * 5))
			if empty and x > L1 * .5 and not c.sat then
				c.sat = true
				task.spawn(function() c:dip(.97, function() if c:ok() then him:Show() c.jolted = true jolt(1) end end, .3) end)
			end
			if x >= L1 and held < 1.05 and (him.shown or not empty) then
				-- (R82) and there it stops dead, facing you. Nothing moves but the smile
				if held == 0 then metal(q.Position, .6, 1.1, 12) end
				held += dt v = 0
				local t = unit(flat(eye() - q.Position))
				local d = (math.atan2(-t.X, -t.Z) - spin + math.pi) % (2 * math.pi) - math.pi
				-- (R83: it turns to you on its own weight and rocks once; it used to snap round)
				held0 = held0 or w
				held0 += (math.clamp(d * 9, -10, 10) - held0) * (1 - math.exp(-dt * 11))
				spin += held0 * dt
				if held >= 1.05 then
					if c:hot(.45) then c.rushed = true return true end
					v = 2 metal(q.Position, .7, 1.7, 12)
				end
				put() Pulse.Near('scene', 8, .3)
				if not c.kicked then c.kicked = true jolt(.9) end
				return false
			end
			x += v * dt
			spin += w * dt turned += math.abs(w) * dt
			if turned > math.pi then turned -= math.pi metal(q.Position, .28, 1.5 + math.random() * .3, 11) end
			put()
			Pulse.Near('scene', flat(eye() - q.Position).Magnitude, .3)
			if near > .5 and not c.kicked then c.kicked = true jolt(.8) end
			return x >= L1 + L2
		end)
		if not ok then return false end
		if c.rushed then return c:rush(him, function() q.Parent = nil end) end
		if not Gone.Unseen(him) then
			-- (R85) the dark takes him, and the chair is still there. It stays
			local i = table.find(c.made, q)
			if i then table.remove(c.made, i) end
			game:GetService('Debris'):AddItem(q, 60)
			c:gone(him)
			return c:wait(1.2) or true
		end
		c:gone(him, true)
		return true
	end
	M.Seat, M.ChairTurn = -1.45, 0

	-- (R82, Ryan: 'the tape rewind needs to go') Rewind is gone
	------------------------------------------------------------------ TORCH
	local Hold = require(U.F3TorchHold)
	-- where he can stand with it: just in front of you, a little to the right
	local function torchSpot()
		local p = here()
		if not p then return nil end
		local d = unit(flat(cam().CFrame.LookVector))
		local r = V(-d.Z, 0, d.X)
		for _, q in { V(3.7, .5, 0), V(3.6, 1.1, 0), V(4.3, .4, 0), V(4.4, 1.3, 0) } do
			local g = Gone.Clear(p + d * q.X + r * q.Y, p.Y, true)
			if g and sees(eye(), g + V(0, 5.4, 0)) then return g, d end
		end
		return nil
	end
	function X.CanTorch(c)
		if player:GetAttribute('EHFlashlightOn') ~= true or not Hold.Frame or not Hold.Make then return false end
		if player:GetAttribute('EHActiveInteraction') or player:GetAttribute('EHCarriedItem') then return false end
		local cf = cam().CFrame
		if math.abs(cf.LookVector.Y) > .4 or H.ray(cf.Position, cf.RightVector * 3) then return false end
		c.found = { torchSpot() }
		return c.found[1] ~= nil
	end
	M.Grip = V(1.42, -.79, -1.6) -- where the barrel of your torch is, seen from your eyes
	-- (R81, Ryan: 'make him actually grab your flashlight, it's just like an overlay') it is a real thing in a real hand now: he takes hold of it,
	-- pulls twice, and has it. The beam goes where he turns it. Your own view is never moved, and the light never goes out
	function X.Torch(c)
		if not (c.found and c.found[1]) then c.found = { torchSpot() } end
		local g, d = c.found[1], c.found[2]
		if not g or not Hold.Frame or not Hold.Make then return false end
		local him = c:man('S1')
		if not him then return false end
		him.lamp.Range = 5 him.lamp.Brightness = 0
		Fear.Duck(6, .06)
		if not c:wait(.9) then return false end
		Noise.Play('Breath', cam().CFrame * V(1.4, .3, .8), .7, .85)
		if not c:wait(.55) then return false end
		local cf0 = cam().CFrame
		if not Hold.Frame or player:GetAttribute('EHFlashlightOn') ~= true then return false end
		-- the hand and the torch are one thing once he has it: both kept in the torch's own space
		local tool = Hold.Make()
		tool.Name = 'F3TakenTorch'
		for _, x in tool:GetDescendants() do if x:IsA('BasePart') then x.LocalTransparencyModifier = 0 x.CanQuery = false x.CanCollide = false x.CanTouch = false end end
		table.insert(c.made, tool)
		local base = Hold.Frame
		local grip = base:PointToObjectSpace(cf0 * M.Grip)
		local fingers = base:VectorToObjectSpace((-cf0.RightVector + cf0.UpVector * .35).Unit)
		local palm = base:VectorToObjectSpace(-cf0.UpVector)
		local aim = base:VectorToObjectSpace(cf0.LookVector)
		c.undo = function() Hold:Release() end
		local function lit() return player:GetAttribute('EHFlashlightOn') == true end
		-- t = where the torch is; its beam goes out along its own nose
		local function torch(t, k)
			tool:PivotTo(t)
			local out = t:VectorToWorldSpace(aim)
			Hold.On = true Hold.K = k
			Hold.Beam = CFrame.lookAlong(t.Position + out * .75, out, math.abs(out.Y) > .95 and V(0, 0, 1) or UP)
		end
		-- back 0..1 = the torch lies in his palm, not at his wrist (turning the palm to you as well wrung his wrist: it stays as it took hold)
		local function handOn(t, pole, k, back)
			back = back or 0
			him:Arm('Left', t * grip - UP * (.22 * back) - t:VectorToWorldSpace(fingers) * (.3 * back), pole, t:VectorToWorldSpace(fingers), k, t:VectorToWorldSpace(palm))
		end
		local function beside() return cam().CFrame * CFrame.new(2.75, -5.6, .55) end
		-- 1. the hand comes in from the side, low, and shuts
		local shown = false
		if not run(c, .5, function(a)
			local cf, t = cam().CFrame, Hold.Frame or base
			local k = smoother(a / .42)
			him:Pose('S1'):Place(beside())
			him:Arm('Left', t * grip + cf.RightVector * (1.9 * (1 - k)) - cf.UpVector * (1.2 * (1 - k)) + cf.LookVector * (-.5 * (1 - k)), cf.RightVector - cf.UpVector * .4, t:VectorToWorldSpace(fingers), 1, t:VectorToWorldSpace(palm))
			him.light.CFrame = CFrame.new(cf * V(.4, -.2, -1.1)) him.lamp.Brightness = .6 * k
			if not shown then shown = true him:Show() end
			return not lit()
		end) or not lit() then return false end
		-- 2. he pulls. You do not let go. He pulls again
		jolt(.8) Noise.Play('Joints', cam().CFrame * V(1, -.6, -1.4), .7)
		tool.Parent = workspace
		local last = base
		if not run(c, .62, function(a)
			local cf = cam().CFrame
			local rel = CFrame.new(cf0:PointToObjectSpace(base.Position)) * cf0:ToObjectSpace(base).Rotation
			local p1, p2 = math.sin(math.pi * math.clamp(a / .24, 0, 1)), smoother((a - .3) / .32)
			local out = .22 * p1 + .5 * p2
			last = cf * CFrame.new(out, .1 * out, .25 * out) * rel * CFrame.Angles(math.rad(10 * p1 + 12 * p2), math.rad(-16 * p1 - 38 * p2), math.rad(-8 * p1 - 14 * p2))
			torch(last, smooth(a / .12))
			him:Pose('S1'):Place(beside() * CFrame.new(.18 * p1 + .3 * p2, 0, .2 * p2)) handOn(last, cf.RightVector - cf.UpVector * .4, 1)
			him.light.CFrame = CFrame.new(cf * V(.4, -.2, -1.1))
			return false
		end) then return false end
		metal(last.Position, .35, 1.5, 6)
		-- 3. and it is his. Round in front of you with it, the light going everywhere on the way, and up under his own chin
		local from, kept = him.at, him:Keep()
		local tFrom = last
		local yaw0 = math.atan2(-from.LookVector.X, -from.LookVector.Z)
		local r = V(-d.Z, 0, d.X)
		local p0 = V(from.Position.X, g.Y, from.Position.Z)
		local chin = nil
		local lean = 0 -- (studs towards you, from the hips)
		local function body(u, tilt)
			local to = unit(flat(eye() - g))
			local yaw1 = math.atan2(-to.X, -to.Z)
			local dy = (yaw1 - yaw0) % (2 * math.pi) -- (always the way round that turns him towards you)
			if dy > math.pi * 1.4 then dy -= 2 * math.pi end
			local at = p0:Lerp(g, u) + r * (1.3 * math.sin(math.pi * u))
			him:Gait(u * .62, 5):Blend('S1', math.max(smooth(1 - u * 5), smooth((u - .7) / .3))):From(kept, smooth(u / .3))
			-- (he stoops to you: his face is level with yours, not up behind the writing at the top of the screen)
			him:Turn('UpperTorso', 'X', (-15 - 33 * lean) * u)
			him:Place(CFrame.new(at) * CFrame.Angles(0, yaw0 + dy * u, 0)):Look(eye(), smooth(u * 1.6), 60, tilt)
			local h = him:Head().Position
			-- its nose up at his face from just below and in front of it
			local up = (UP * 1.25 - to * .55).Unit
			local side = up:Cross(to).Unit
			local pos = h + to * 1.02 - UP * 1.12
			local want = CFrame.fromMatrix(Vector3.zero, side, side:Cross(-up).Unit * -1, -up)
			local rot = want * CFrame.lookAlong(Vector3.zero, aim):Inverse()
			chin = CFrame.new(pos) * rot.Rotation
			return to
		end
		if not run(c, .55, function(a)
			local u = smoother(a / .55)
			local to = body(u, 0)
			last = tFrom:Lerp(chin, u)
			torch(last, 1) Hold.Dim = 1 - .45 * u
			handOn(last, (to:Cross(UP) * -1 - UP).Unit, 1, smooth(u * 1.4 - .4))
			him.lamp.Brightness = .6 * (1 - u) him:Face({ stare = 1 }, u)
			return false
		end) then return false end
		jolt(1)
		-- 4. he looks at you over it. Nothing else in the hall has any light on it
		local gone = false
		local near = false
		if not run(c, 2.05, function(a)
			-- (and at the end, all at once, he is a good deal nearer)
			lean = smoother((a - 1.38) / .13)
			if lean > 0 and not near then near = true jolt(1.1) Noise.Play('Inhale', him:Head().Position, 1) end
			local to = body(1, 17 * smooth((a - .5) / .8) - 9 * lean)
			last = chin * CFrame.new(0, .02 * math.sin(a * 2.2), 0)
			torch(last, 1) handOn(last, (to:Cross(UP) * -1 - UP).Unit, 1, 1)
			him:Face({ stare = 1, grin = smooth((a - .65) / .6) * (1 + .25 * lean) }, 1)
			Pulse.Near('scene', 6, .3)
			gone = flat(eye() - g).Magnitude > 9
			return gone or not lit()
		end) then return false end
		-- 5. it is put back in your hand, and by the time the light is yours again he is running
		local tEnd = last
		c:gone(him, nil, 'run')
		if not run(c, .3, function(a)
			local u = smoother(a / .3)
			torch(tEnd:Lerp(Hold.Frame or tEnd, u), 1 - smooth((a - .12) / .18)) Hold.Dim = .55 + .45 * u
			return false
		end) then return false end
		tool.Parent = nil
		Hold:Release()
		return c:wait(.5) or true
	end

	------------------------------------------------------------------ ECHO
	function X.CanEcho() return speed() > 7 and here() ~= nil and unit(cam().CFrame.LookVector):Dot(unit(flat(root().AssemblyLinearVelocity))) > .6 end
	function X.Echo(c)
		local back, walked, n, stops, stood = 9.5, 0, 0, 0, 0
		local last = root().Position
		local dir = unit(flat(root().AssemblyLinearVelocity))
		local function step(d) n += 1 local p = root().Position - V(0, 3, 0) - dir * d RunSteps.Strike(p, V(-dir.Z, 0, dir.X), n * .5, d * .6) return p end
		Fear.Duck(4, .3)
		local at = nil
		local ok = run(c, 17, function(_, dt)
			local r = root()
			local go = flat(r.Position - last) last = r.Position
			if go.Magnitude > 6 then return false end
			walked += go.Magnitude
			if go.Magnitude / dt > 5 then
				dir = unit(dir:Lerp(go.Unit, .1), dir) stood = 0 c.echoed = nil
				if walked > 3.1 then walked = 0 back = math.max(4.2, back - .22) at = step(back) end
			else
				stood += dt
				-- you have stopped. He has not, quite
				if not c.echoed and stood > .34 and n > 3 then c.echoed = true stops += 1 back = math.max(3, back - 1.6) at = step(back) jolt(.35 + .2 * stops) end
			end
			-- you turn round
			if at and n > 5 and unit(cam().CFrame.LookVector):Dot(-dir) > -.1 then c.turned = true return true end
			return stops >= 5
		end)
		if not ok then return false end
		if n < 4 then return true end
		-- (R82, Ryan: 'improve his footstep thing') somebody WAS there: he is standing in the middle of a step, one foot off the floor, like a child
		-- who has been caught. He does not breathe. The smile is the only thing that goes on
		local feet = root().Position - V(0, 3, 0)
		local g = nil
		if c.turned then for _, d in { 8.5, 10, 7, 12 } do for _, deg in { 0, 12, -12 } do g = g or Gone.Clear(feet + dirAt(-dir, deg) * d, feet.Y, true) end end end
		local him = g and c:man('S1')
		if him then
			him.lamp.Range = 12 him.lamp.Brightness = 1.5
			local to = unit(flat(eye() - g))
			local function put(tilt, grin)
				him:Gait(.19, 5):Place(CFrame.lookAlong(g, to)):Look(eye(), 1, 60, tilt):Face({ stare = 1, grin = grin }, 1)
				c:lit(him)
			end
			put(0, .5) him:Show()
			local seen, first = 0, nil
			if not run(c, 5, function(a, dt)
				if lookingAt(him:Head().Position, .86) then
					if not first then first = a jolt(1) Fear.Duck(2.4, .03) end
					seen += dt
				end
				put(22 * smoother((seen - .5) / 1.1), .5 + .75 * smoother((seen - .4) / 1.1))
				Pulse.Near('scene', 8, .3)
				return seen > 1.9 or flat(eye() - g).Magnitude < 4.5
			end) then return false end
			if first and c:hot(.4) then return c:rush(him) end
			if first and not Gone.Unseen(him) then
				-- gone, between one moment and the next. And then one more step. Behind you
				local fx = GFX.Vanish(him, { len = .32 })
				if not run(c, .36, function(_, dt) return fx:Step(math.max(dt, 1e-3)) end) then fx:Finish() return false end
				fx:Finish()
			end
			c:gone(him, true)
			if not c:wait(first and .75 or .2) then return false end
			local look, me = unit(cam().CFrame.LookVector), root().Position - V(0, 3, 0)
			local r = V(-look.Z, 0, look.X)
			RunSteps.Strike(me - look * 5, r, 0, 2)
			if not c:wait(.5) then return false end
			RunSteps.Strike(me - look * 2.6, r, .5, 1)
			jolt(.8)
			if not c:wait(.25) then return false end
			Noise.Play('Breath', cam().CFrame * V(.7, 0, 1), .9, .8)
			return c:wait(.8) or true
		end
		-- no room for him there, or you never turned: his breath, on your neck, and five steps as fast as they can be taken, going away
		Noise.Play('Breath', cam().CFrame * V(-.6, 0, 1.1), .9, .8)
		if not c:wait(.55) then return false end
		jolt(.8)
		local p, d = root().Position - V(0, 3, 0) - dir * back, c.turned and -dir or (V(-dir.Z, 0, dir.X) * coin())
		for i = 1, 6 do
			RunSteps.Strike(p + d * i * 5, V(-d.Z, 0, d.X), i * .5, 6 + i * 7)
			if not c:wait(.135) then return false end
		end
		return true
	end

	------------------------------------------------------------------ OVER
	local function overSpot()
		local e, p = eye(), here()
		if not p then return nil end
		local d = unit(cam().CFrame.LookVector)
		for _, far in { 3.1, 3.8, 2.7, 4.6 } do for _, deg in { 0, 22, -22, 38, -38 } do
			local to = dirAt(d, deg)
			local at = V(e.X, e.Y + .15, e.Z) + to * far
			if not H.ray(e, to * (far + .7)) and not H.ray(at - V(0, .6, 0), V(0, 9.5, 0)) and not H.ray(at + V(.7, 0, 0), V(0, 8, 0)) and not H.ray(at - V(.7, 0, 0), V(0, 8, 0)) then return at end
		end end
		return nil
	end
	function X.CanOver(c)
		if speed() > 3 then return false end
		c.found = overSpot()
		return c.found ~= nil
	end
	function X.Over(c)
		local at = c.found or overSpot()
		if not at then return false end
		local him = c:man('S1')
		if not him then return false end
		him.lamp.Range = 6 him.lamp.Brightness = 0
		local to = unit(flat(eye() - at))
		local sway = math.random() * 6
		local y, near = 6.4, 0
		local function put(t, look)
			local p = at + to * near + V(0, y, 0) + V(-to.Z, 0, to.X) * (.07 * math.sin(t * 1.3 + sway))
			him:Pose('S1')
			-- (R83, Ryan: 'don't have his arms out, also fix his shoulders') both arms straight down his sides, both shoulders level: he hangs there as
			-- stiff as something in a cupboard. (S1 stands a little crooked, and upside down that was all you saw)
			for _, n in { 'UpperTorso', 'LowerTorso', 'LeftUpperArm', 'LeftLowerArm', 'LeftHand', 'RightUpperArm', 'RightLowerArm', 'RightHand' } do local b = him.bones[n] if b then b.Transform = CFrame.identity end end
			him:Turn('LeftUpperArm', 'Z', M.Tuck):Turn('RightUpperArm', 'Z', -M.Tuck)
			him:PlaceHead(p, rotOf(to, -UP) * CFrame.Angles(0, 0, math.rad(2.5 * math.sin(t * 1.3 + sway))))
			him:Look(eye(), look, 55)
			him.light.CFrame = CFrame.new(p + to * 1.5 + V(-to.Z, 0, to.X) * 1.1 + V(0, -1.2, 0)) -- (from under him and to one side: half of the face stays dark)
		end
		put(0, 0) him:Show()
		-- nothing is said about it. A little dust, one breath, and he takes his time
		Noise.Play('Breath', at + V(0, 2, 0), .8, .8)
		local seen, t0 = 0, os.clock()
		if not run(c, 6.5, function(a, dt)
			y = 6.4 * (1 - smoother(a / 2)) put(a, smooth((a - .7) / 1))
			him:Face({ stare = 1 }, 1)
			him.lamp.Brightness = .8 * smooth((a - .5) / 1.1)
			if a > 1.2 and lookingAt(him:Head().Position, .9) then seen += dt end
			Pulse.Near('scene', 11, .3)
			return seen > .5 or flat(eye() - at).Magnitude > 9
		end) then return false end
		if seen > .3 then
			jolt(1)
			-- the smile starts after you have seen him, not before. It is slow, and it does not stop where a smile stops
			if not run(c, 2.3, function(a)
				-- (and he comes a hand's breadth nearer with it. His mouth stays shut: R82)
				near = .75 * smoother(a / 2.2)
				put(os.clock() - t0, 1) him:Face({ stare = 1, grin = 1.25 * smoother(a / 1.7) }, 1)
				return flat(eye() - at).Magnitude > 9
			end) then return false end
		end
		if seen > .3 and c:hot(.35) then return c:rush(him) end
		Noise.Play('Joints', him:Head().Position, .8)
		local g = seen > .3 and 1.25 or 0
		if not run(c, .34, function(a) y = 8.5 * (a / .34) ^ 2 put(os.clock() - t0, 1) him:Face({ stare = 1, grin = g }, 1) him.lamp.Brightness = .8 * (1 - smooth(a / .28)) return false end) then return false end
		c:gone(him, true)
		return c:wait(.4) or true
	end

	------------------------------------------------------------------ TWIN
	local function twinSpot()
		local p = here()
		if not p then return nil end
		local d = unit(cam().CFrame.LookVector)
		local r = V(-d.Z, 0, d.X)
		for _, far in { 27, 23, 31 } do for _, deg in { 0, 9, -9 } do
			local g = Gone.Clear(p + dirAt(d, deg) * far, p.Y, true)
			if g and sees(eye(), g + V(0, 5, 0)) and Gone.Clear(g + r * 4, p.Y, true) and Gone.Clear(g - r * 4, p.Y, true) then return g, p end
		end end
		return nil
	end
	function X.CanTwin(c)
		if speed() < 5 then return false end
		c.found = { twinSpot() }
		return c.found[1] ~= nil
	end
	function X.Twin(c)
		local g, p = table.unpack(c.found or { twinSpot() })
		if not g then return false end
		local him = c:man('S1')
		if not him then return false end
		him.lamp.Range = 13 him.lamp.Brightness = 1.7
		local n = unit(flat(p - g)) -- (from him to you: a mirror stands half way)
		local halfway = (p + g) / 2
		local at, phase, v, moved, still = g, 0, 0, 0, 0
		local wave = nil
		local function mirrored()
			local me = flat(root().Position) + V(0, g.Y, 0)
			local o = me - halfway
			return halfway + o - n * (2 * o:Dot(n))
		end
		local function put(dt)
			local want = mirrored()
			local go = flat(want - at)
			if go.Magnitude > .02 then
				local s = math.min(go.Magnitude, 30 * dt)
				local nxt = at + go.Unit * s
				if Gone.Clear(nxt, g.Y, true) then
					at = nxt moved += s
					v += (s / math.max(dt, 1e-3) - v) * (1 - math.exp(-dt * 10))
					local before = phase
					phase += s / F.GaitStride(math.max(v, 3))
					if RunSteps.Contact(before, phase, 2) then RunSteps.Strike(at, V(-n.Z, 0, n.X), phase, flat(eye() - at).Magnitude) end
				else v *= .8 end
			else v += -v * (1 - math.exp(-dt * 12)) end
			local k = smooth(v / 5)
			him:Gait(phase, math.max(v, 3)):Blend('S1', 1 - k)
			him:Place(CFrame.lookAlong(at, unit(flat(eye() - at)))):Look(eye(), 1, 60)
			c:lit(him)
		end
		-- one dark, and then he has been there all the time
		put(1 / 60)
		if not c:dip(.97, function() put(1 / 60) him:Show() end, .3) then return false end
		jolt(.6)
		local last = root().Position
		if not run(c, 13, function(_, dt)
			put(dt) him:Face({ stare = 1 }, 1)
			local r = root()
			local sp = flat(r.Position - last).Magnitude / math.max(dt, 1e-3) last = r.Position
			still = sp < 1.5 and still + dt or 0
			Pulse.Near('scene', flat(eye() - at).Magnitude, .3)
			return moved > 3 and still > .8 or flat(eye() - at).Magnitude < 13 or flat(eye() - at).Magnitude > 62
		end) then return false end
		-- (R81, Ryan: 'remove the hand wave thing, it's not good') you have stopped, and so has he. Then he takes a step by himself. Then another,
		-- and his head goes over a little further with each one. You are not doing that
		local kept = him:Keep()
		if not run(c, .75, function(a) him:Pose('S1'):From(kept, smooth(a / .3)):Place(CFrame.lookAlong(at, unit(flat(eye() - at)))):Look(eye(), 1, 60) him:Face({ stare = 1 }, 1) c:lit(him) return false end) then return false end
		Noise.Play('Joints', at + V(0, 6, 0), .6)
		kept = him:Keep()
		phase = 0 v = 0
		local walked, tilt = 0, 0
		local near = 15
		if not run(c, 5.5, function(a, dt)
			local to = flat(eye() - at)
			v += (5.6 - v) * (1 - math.exp(-dt * 3.2))
			local nxt = at + unit(to) * v * dt
			if to.Magnitude < near or walked > 15 or not Gone.Clear(nxt, g.Y, true) then return true end
			at = nxt walked += v * dt
			local before = phase
			phase += v * dt / F.GaitStride(5.6)
			if RunSteps.Contact(before, phase, 2) then RunSteps.Strike(at, V(-n.Z, 0, n.X), phase, to.Magnitude) end
			tilt += (24 * smooth(walked / 12) - tilt) * (1 - math.exp(-dt * 5))
			him:Gait(phase, 5.6):From(kept, smooth(a / .4)):Place(CFrame.lookAlong(at, unit(to))):Look(eye(), 1, 60, tilt)
			him:Face({ stare = 1, grin = smooth((walked - 4) / 7) }, 1) c:lit(him)
			Pulse.Near('scene', to.Magnitude, .3)
			return false
		end) then return false end
		-- he stops with his weight on one foot. Either that was all, or it was not
		kept = him:Keep()
		local function hold(a) him:From(kept, 0):Place(CFrame.lookAlong(at, unit(flat(eye() - at)))):Look(eye(), .4, 60, 4) him:Face({ stare = 1, grin = 1 }, 1) c:lit(him) end
		jolt(.9)
		if math.random() < .6 and c:real(him, hold) then return true end
		if c:hot(.5) then return c:rush(him) end
		if not run(c, .25, function(a) him:From(kept, 0) c:lit(him) return false end) then return false end
		c:gone(him) -- (and he is off)
		return c:wait(.3) or true
	end
	------------------------------------------------------------------ PLANK
	-- (R82, Ryan: 'when he's sideways it's a good idea but it's like he's floating, make it realistic') he hangs by his hands now. Both of them are
	-- round a real edge, his feet are on the floor behind it, and he leans out from there, low and much too far
	-- the edge of whatever hides g, at height h on the side `o` of it: the place his fingers go
	local function lip(g, o, h)
		local y = V(0, h, 0)
		if sees(eye(), g + y) or not sees(eye(), g + o * 3.4 + y) then return nil end
		local a, b = 0, 3.4
		for _ = 1, 8 do local m = (a + b) / 2 if sees(eye(), g + o * m + y) then b = m else a = m end end
		local d = g + o * a + y - eye()
		local hit = H.ray(eye(), d)
		return hit and hit.Instance.Anchored and hit.Position or nil, hit and hit.Normal
	end
	local LOW, HIGH = 2.5, 4.3
	local function edge()
		local p = here()
		if not p then return nil end
		local look = unit(cam().CFrame.LookVector)
		for _ = 1, 24 do
			local e = dirAt(look, (3 + math.random() * 30) * coin())
			local g = Gone.Clear(p + e * (8 + math.random() * 14), p.Y, true)
			if g and Gone.Hidden(g, true) then
				local r = V(-e.Z, 0, e.X)
				for _, s in { 1, -1 } do
					local o = r * s
					local P = lip(g, o, LOW)
					local Q, n = lip(g, o, HIGH)
					-- one straight edge, not two things that happen to line up; and he is close behind it
					if P and Q and n and math.abs(n.Y) < .2 and flat(P - Q).Magnitude < .45 then
						local E = flat(P + Q) / 2
						local to = unit(flat(eye()) - E)
						if unit(n):Dot(to) < .3 then continue end -- (R83: a flat face turned towards you, or you never see his fingers on it)
						for _, back in { 1.1, 1.6, 2.2, 3 } do
							local f = Gone.Clear(E - to * back - o * 1.25, p.Y, true)
							if f and Gone.Hidden(f, true) and not sees(eye(), f - o * 1.6 + V(0, 3, 0)) and Gone.Clear(E - to * .6 + o * 2.2, p.Y, true) and sees(eye(), E - to * .8 + o * 2.8 + V(0, 3 + p.Y, 0)) then
								return f, o, P, Q, unit(n)
							end
						end
					end
				end
			end
		end
		return nil
	end
	-- (R83, Ryan: 'have one of his hands look like it's gripping the wall') his hands have no joints in the fingers, so there is a second body mesh
	-- with one hand shut round an edge (MartyStages.GripHands, art/r83/grip_hands.py). Four fingers on the face you see, the thumb behind the corner
	local function shut(him, side)
		local kit = game.ReplicatedStorage:FindFirstChild('MartyStages') and game.ReplicatedStorage.MartyStages:FindFirstChild('GripHands')
		local t, old = kit and kit:FindFirstChild('SkinGrip' .. side:sub(1, 1)), him.model:FindFirstChild('Skin')
		-- (the mesh goes onto the part he has: a part put in its place is not joined to his bones, and its arms stay where they were)
		if t and old then pcall(old.ApplyMesh, old, t) end
	end
	-- him behind the edge, and the one function that poses all of it
	local function hanger(c)
		local g, o, P, Q, n = table.unpack(c.found or { edge() })
		if not g then return nil end
		local him = c:man('S1')
		if not him then return nil end
		him.lamp.Range = 8 him.lamp.Brightness = 0
		local to = unit(flat(eye()) - flat(P + Q) / 2)
		o = unit(o - to * o:Dot(to)) -- straight out from the edge, as you see it
		local right = V(-to.Z, 0, to.X) -- (his right hand: he faces you)
		local near = o:Dot(right) > 0 and 'Right' or 'Left' -- the arm on the side he leans to takes the low hold
		local far = near == 'Right' and 'Left' or 'Right'
		shut(him, far)
		local into = unit(-o + n * o:Dot(n)) -- along the face, away from the corner: the way his fingers lie
		-- the wrist, so that the corner lies in the crook between his fingers and his thumb
		local GRIP, FLAT = Q - into * .47 + n * .19, P - into * .42 + n * .1
		local wait_ = flat(P + Q) / 2 - to * 1.2 - o * .8
		wait_ = V(wait_.X, g.Y, wait_.Z)
		local roll = nil
		-- k = how far he has leaned out, hi/lo = the two hands on the edge 0..1, up = how far his head has gone over
		local function put(k, hi, lo, up, grin)
			local th = math.rad(-4 + 58 * k)
			local axis = (UP * math.cos(th) + o * math.sin(th)).Unit
			-- while he waits he is close behind the corner, side on, the arm that holds it nearest to you; he turns to you and steps out to where he hangs from as he comes
			him:Pose('S1'):Place(rotOf(to:Lerp(o, 1 - smooth(k * 1.7)).Unit, axis) + wait_:Lerp(g, smooth(k * 1.6)) + to * (.35 * k) - UP * (2.7 * math.clamp(1 - k * 1.6, 0, 1))) -- (down behind it until he comes: most of these walls are lower than he is)
			-- his knees give a little and one leg goes back to hold him: a plank does not have weight, a man has
			him:Turn(near .. 'UpperLeg', 'X', 30 * k):Turn(near .. 'LowerLeg', 'X', -52 * k):Turn(far .. 'UpperLeg', 'X', 8 * k):Turn(far .. 'LowerLeg', 'X', -14 * k)
			him:Turn('UpperTorso', 'X', -10 * k)
			local pole = (V(0, -.7, 0) + o * .5 + to * .4).Unit
			-- his hand never comes up short of the edge: if his arm is not long enough from here, it is he who comes nearer
			local S, E, W = him:World(far .. 'UpperArm').Position, him:World(far .. 'LowerArm').Position, him:World(far .. 'Hand').Position
			local long = (E - S).Magnitude + (W - E).Magnitude
			for _ = 1, 3 do
				local d = GRIP - him:World(far .. 'UpperArm').Position
				local over = d.Magnitude - long * .95
				if over > 0 and k > .02 then him:Place(him.at + flat(d).Unit * math.min(over * d.Magnitude / math.max(flat(d).Magnitude, .5), 1.6) * smooth(k * 2.5)) end
			end
			-- a hand comes round from behind the corner, open towards you, and shuts on the face of it
			local function hold(side, at, u, k1)
				local from = at - n * .95 - into * .1
				local bow = -into * (.3 * math.sin(math.pi * u))
				him:Arm(side, from:Lerp(at, u) + bow, pole, (n * (1 - u) * 1.3 + into * u - UP * .12).Unit, k1, (-n * u + into * (1 - u)).Unit)
			end
			if hi > 0 then hold(far, GRIP, hi, smooth(hi * 5)) end
			-- (the other one is kept behind him until he comes)
			if k < .25 then
				local sh = him:World(near .. 'UpperArm').Position
				him:Arm(near, sh - UP * 1.5 - to * .9 - o * .7, -to, -UP, 1 - smooth(k * 5))
			end
			if lo > 0 then
				-- the low hand has to let go when he is that far out. It comes for you instead
				local free = smooth((k - .3) / .45)
				if free < 1 then hold(near, FLAT, lo, smooth(lo * 1.2) * (1 - free)) end
				if free > 0 then
					local sh = him:World(near .. 'UpperArm').Position
					him:Arm(near, sh + unit(eye() - sh) * 2.2 - UP * .55 + o * .2, (pole - UP).Unit, (eye() - sh).Unit, free, -UP)
				end
			end
			if not roll then
				local kept = him:Keep()
				him:Look(eye(), 1, 60, 60) local a = him:Head().UpVector:Dot(o)
				him:From(kept, 0):Look(eye(), 1, 60, -60) roll = him:Head().UpVector:Dot(o) > a and -1 or 1
				him:From(kept, 0)
			end
			-- (his head goes further over than the rest of him, not back up)
			him:Look(eye(), 1, 60, 48 * roll * up):Face({ stare = 1, grin = grin }, 1)
			-- while only his hand is out, the light is on the hand
			local h = him:Head().Position:Lerp(GRIP, 1 - smooth(k * 3))
			him.light.CFrame = CFrame.new(h + to * 2.2 + V(0, 1.2, 0)) him.lamp.Brightness = 1.1 * smooth(k * 1.6) + .55 * hi * (1 - smooth(k * 1.6))
		end
		return him, put, P, Q, GRIP
	end
	function X.CanPlank(c) c.found = { edge() } return c.found[1] ~= nil end
	function X.Plank(c)
		local him, put, P, Q, GRIP = hanger(c)
		if not him then return false end
		put(0, 0, 0, 0, 0) him:Show()
		-- 1. a hand comes round the edge and shuts on it. Nothing else, for a while
		if not run(c, .4, function(a) put(0, smoother(a / .36), 0, 0, 0) return false end) then return false end
		Noise.Palm(Q, .9) metal(Q, .12, 1.7, 7)
		if not c:wait(.7) then return false end
		-- (it takes a better hold)
		Noise.Play('Joints', Q, .55) Noise.Play('Breath', Q, .8, .8)
		if not run(c, .6, function(a) put(0, 1 - .16 * math.sin(math.pi * math.clamp(a / .3, 0, 1)), 0, 0, 0) return false end) then return false end
		-- 2. he lets himself out on them, slowly, until his arm is straight; his weight swings once and settles
		local seen = 0
		if not run(c, 6, function(a, dt)
			local k = smoother(a / 1.25)
			if a > 1.05 then k += .035 * math.sin((a - 1.05) * 7) * math.exp(-(a - 1.05) * 3) end
			put(k, 1, smooth(k * 4), 0, 0)
			if a > .7 and lookingAt(him:Head().Position, .92) then seen += dt end
			Pulse.Near('scene', 13, .3)
			return seen > .5 and a > 1.7
		end) then return false end
		local up, grin = 0, 0
		if seen > .3 then
			jolt(.9) Noise.Play('Joints', him:Head().Position, 1)
			-- 3. his head goes on over, by itself, and he smiles at you
			if not run(c, 1.5, function(a) up = smoother(a / .8) grin = 1.2 * smoother((a - .2) / .8) put(1, 1, 1, up, grin) return false end) then return false end
		end
		if seen > .3 and c:hot(.45) then return c:rush(him) end
		-- 4. back in, all at once. The hand is still there, holding on, for longer than you would like
		Fear.Cue('whoosh', { at = Q, vol = .8, speed = 1.1, near = 9, life = 1, muffle = false, attack = .04 })
		if not run(c, .19, function(a) put(1 - smooth(a / .19), 1, 1 - smooth(a / .12), up, grin) return false end) then return false end
		if not c:wait(1.1) then return false end
		if not run(c, .55, function(a) put(0, 1 - smoother(a / .5), 0, up, grin) return false end) then return false end
		c:gone(him, true)
		return c:wait(.4) or true
	end

	------------------------------------------------------------------ GRIP
	-- (R83) only the hand. It is on the corner already when you see it, and there is somebody it belongs to. It goes when you have looked at it for
	-- a moment, or come closer; and nothing comes after it. Next time, something might
	function X.CanGrip(c) return X.CanPlank(c) and flat(eye() - c.found[4]).Magnitude > 7.5 end
	function X.Grip(c)
		local him, put, _, Q, GRIP = hanger(c)
		if not him then return false end
		put(0, 0, 0, 0, 0) him:Show()
		if not run(c, .7, function(a) put(0, smoother(a / .66), 0, 0, 0) return false end) then return false end
		Noise.Palm(Q, .45)
		local seen = 0
		if not run(c, 9, function(_, dt)
			if lookingAt(GRIP, .93) then seen += dt end
			Pulse.Near('scene', 20, .3)
			return seen > 1.3 or flat(eye() - Q).Magnitude < 5.5
		end) then return false end
		-- the grip gets tighter first: you hear it. Then it is drawn back, slowly, as if you were the one who ought to be careful
		if seen > .3 then jolt(.55) Noise.Play('Joints', Q, .7) if not c:wait(.55) then return false end end
		Noise.Drag(Q, .5, 1.2)
		if not run(c, .9, function(a) put(0, 1 - smoother(a / .85), 0, 0, 0) return false end) then return false end
		c:gone(him, true)
		return seen > .3
	end

	------------------------------------------------------------------ UNDER
	local function walkway()
		local p = here()
		if not p then return nil end
		local d = unit(cam().CFrame.LookVector)
		for _, deg in { 0, 8, -8, 15, -15 } do
			local e = dirAt(d, deg)
			local ok = true
			for s = 8, 28, 2.6 do if not Gone.Clear(p + e * s, p.Y, true) then ok = false break end end
			if ok and sees(eye(), p + e * 28 + V(0, 5, 0)) and sees(eye(), p + e * 10 + V(0, .6, 0)) then return p + e * 28, -e end
		end
		return nil
	end
	function X.CanUnder(c) c.found = { walkway() } return c.found[1] ~= nil end
	function X.Under(c)
		local g, d = table.unpack(c.found or { walkway() })
		if not g then return false end
		local him = c:man('S1')
		if not him then return false end
		him.lamp.Range = 13 him.lamp.Brightness = 1.6
		local x, phase, down = 0, 0, 0
		local v = 6.4
		local STEP = F.GaitStride(v) / 2
		local function put(face)
			him:Gait(phase, v):Place(CFrame.lookAlong(g + d * x - V(0, down, 0), d)):Look(eye(), 1, 55):Face(face or { stare = 1 }, 1)
			c:lit(him)
		end
		put()
		if not c:dip(.97, function() put() him:Show() end, .3) then return false end
		jolt(.6)
		-- he comes at you at an ordinary walk. Two steps on the floor. Then he goes on down a stair that is not there
		if not run(c, 9, function(_, dt)
			local before = phase
			x += v * dt phase += v * dt / F.GaitStride(v)
			local n = x / STEP - 2
			local want = n > 0 and (math.floor(n) + smooth((n % 1) / .75)) * 1.05 or 0
			down += (want - down) * (1 - math.exp(-dt * 22))
			if RunSteps.Contact(before, phase, 2) then
				local far = flat(eye() - him.at.Position).Magnitude
				RunSteps.Strike(g + d * x, V(-d.Z, 0, d.X), phase, far + math.max(0, n) * 5) -- (each one sounds from further below)
				if n > 0 and not c.kicked then c.kicked = true jolt(.9) end
			end
			put({ stare = 1, grin = smooth((n - 1) / 3) })
			Pulse.Near('scene', flat(eye() - him.at.Position).Magnitude, .3)
			return down > 5.55
		end) then return false end
		-- his eyes are level with the floor. He stops there and has one more look at you
		local kept, d0 = him:Keep(), down
		if not run(c, 1.1, function(a) him:From(kept, 0) down = d0 + .35 * smooth(a / .4) him:Place(CFrame.lookAlong(g + d * x - V(0, down, 0), d)):Look(eye(), 1, 55):Face({ stare = 1, grin = 1 }, 1) c:lit(him) return false end) then return false end
		d0 = down
		if not run(c, .55, function(a) down = d0 + 2 * smoother(a / .55) him:Place(CFrame.lookAlong(g + d * x - V(0, down, 0), d)) him.lamp.Brightness = 1.6 * (1 - smooth(a / .5)) return false end) then return false end
		c:gone(him, true)
		return c:wait(.4) or true
	end
end
return M
