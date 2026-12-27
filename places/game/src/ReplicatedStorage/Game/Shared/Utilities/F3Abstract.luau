--!nonstrict
-- (Dec 27, Ryan: 'you're reusing spider Marty too much ... I want an ABSTRACT horror game ... he is running on his legs, comes out of
-- nowhere and goes all over your screen but doesn't kill you'). Three scenes, none of them on all fours, each used once a run.
-- Installed into Utilities.F3Scenes after F3MoreScenes (same scene class). Client only.
--   Runner   you climb a stair. He comes over the top of it at a sprint, is all over you for half a second, goes THROUGH you, and
--            you hear him run on down behind you
--   Hatch    (Ladder) down in the bypass, your back to the ladder. He is let down through the hatch upside down, stiff as a board
--   Hole     a man-shaped piece of nothing. Your torch does not land on it. Then it opens its eyes, and then it is everywhere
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
		local function at() return V(x, stairY(s, z), z) + c.off end
		him.lamp.Range = 15 him.lamp.Brightness = 2.3
		-- no warning but his feet: they are already running
		Fear.Duck(2.5, .05)
		for k = 0, 1 do RunSteps.Strike(at(), V(1, 0, 0), k / 2, 8) if not c:wait(.13) then return false end end
		Pulse.Kick(.8)
		him:Show()
		last = os.clock()
		while true do
			if not c:ok() then return false end
			local t = os.clock()
			local dt = math.min(t - last, 1 / 20) last = t
			local d = flat(root().Position - at())
			if d.Magnitude < 3.6 then break end
			z -= up.Z * v * dt
			x += ((root().Position - c.off).X - x) * (1 - math.exp(-dt * 9))
			local b = phase
			phase += v * dt / F.RunStride
			if RunSteps.Contact(b, phase, 2) then RunSteps.Strike(at(), V(1, 0, 0), phase, math.min(d.Magnitude, 14)) end
			-- leaning down the stair, his face already on you
			him:Run(phase):Place(CFrame.lookAlong(at(), d.Unit) * CFrame.Angles(math.rad(-9), 0, 0)):Look(cam().CFrame.Position, 1, 60):Face({ roar = .7, stare = 1 }, 1)
			c:lit(him)
			Mono.Set(smooth((26 - d.Magnitude) / 12), .02)
			RunService.RenderStepped:Wait()
		end
		-- ALL OVER YOU: his face and both hands go round your eyes in one unbroken movement, nearer all the time
		Fear.Scare(nil, 1, 'approach') Pulse.Kick(1) Mono.Face(.72)
		local t0, side = os.clock(), math.random() < .5 and -1 or 1
		local LEN = .52
		while true do
			if not c:ok() then return false end
			local a = os.clock() - t0
			if a > LEN then break end
			local u = a / LEN
			local cf = cam().CFrame
			local look, right = cf.LookVector, cf.RightVector * side
			local w = u * math.pi * 2.5
			local d = 1.9 - .95 * smooth(u)
			local p = cf.Position + look * d + right * (.72 * math.sin(w) * (1 - .4 * u)) + cf.UpVector * (.38 * math.cos(w * 1.2) - .1)
			him:Run(phase + u * .5):PlaceHead(p, CFrame.lookAlong(Vector3.zero, -look, cf.UpVector) * CFrame.Angles(0, 0, math.rad(34 * math.sin(w + .6) * side)))
			him:Face({ roar = 1, stare = .5 }, smooth(a / .06))
			for _, k in { -1, 1 } do
				local h = w + k * 1.4
				him:Arm(k == 1 and 'Right' or 'Left', cf.Position + look * (1.05 - .3 * u) - cf.RightVector * (k * .62 * math.abs(math.cos(h))) + cf.UpVector * (.42 * math.sin(h)), -cf.UpVector - cf.RightVector * k, cf.UpVector * .8 + look * -.6, smooth(a / .09), cf.RightVector * k)
			end
			him.light.CFrame = CFrame.new(cf.Position + look * .35 + V(0, .5, 0)) him.lamp.Range = 6 him.lamp.Brightness = 2
			Mono.Set(1, .04 + .9 * smooth((u - .88) / .12))
			RunService.RenderStepped:Wait()
		end
		-- and through you. Black for a blink; his feet go on down behind you; he thinks it is funny
		c:gone(him)
		Mono.Set(1, 1)
		Fear.Cue('whoosh', { at = cam().CFrame.Position - cam().CFrame.LookVector * 3, vol = 2, speed = 1.1, near = 10, life = 1.4, muffle = false })
		z = (root().Position - c.off).Z
		local n, nextAt = 0, os.clock()
		local t1, off_ = os.clock(), false
		local stop
		while os.clock() - t1 < 1.8 do
			if not c:ok() then break end
			local t = os.clock() - t1
			if t < .16 then Mono.Set(1, 1) elseif not off_ then off_ = true Mono.Off(.45) end
			if os.clock() >= nextAt and n < 8 then
				n += 1 nextAt = os.clock() + .145
				z -= up.Z * 4.8
				RunSteps.Strike(at(), V(1, 0, 0), n / 2, 10 + 5 * n)
			end
			if t > .75 and not stop then stop = Noise.Laugh(at() + V(0, 4, 0), .7, .95) end
			RunService.RenderStepped:Wait()
		end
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
			c:gone(him)
			return true
		end
		-- and he lets go of the hatch
		Fear.Scare(nil, 1, 'sweep') Pulse.Kick(1) Mono.Face(.75)
		local from, s0 = head, os.clock()
		while os.clock() - s0 < .5 do
			if not c:ok() then return false end
			local a = os.clock() - s0
			local cf = cam().CFrame
			local k = 1 - (1 - math.min(a / .13, 1)) ^ 3
			local near = cf.Position + cf.LookVector * (1.75 - .8 * smooth(a / .5)) + cf.UpVector * .1
			him:Pose('S1'):PlaceHead(from:Lerp(near, k), CFrame.lookAlong(Vector3.zero, -cf.LookVector, cf.UpVector) * OVER * CFrame.Angles(0, 0, math.rad(16 * math.sin(a * 13))))
			him:Face({ roar = 1, stare = .5 }, smooth(a / .07))
			for _, h in { -1, 1 } do
				him:Arm(h == 1 and 'Right' or 'Left', cf.Position + cf.LookVector * (1 - .35 * smooth(a / .4)) + cf.RightVector * (h * .55) - cf.UpVector * .25, cf.UpVector + cf.RightVector * h, -cf.UpVector * .8 - cf.LookVector * .6, smooth((a - .05) / .1), cf.RightVector * -h)
			end
			him.light.CFrame = CFrame.new(cf.Position + cf.LookVector * .35 + V(0, .5, 0)) him.lamp.Range = 6 him.lamp.Brightness = 2
			Mono.Set(smooth(a / .06), .03 + .95 * smooth((a - .42) / .07))
			RunService.RenderStepped:Wait()
		end
		c:gone(him)
		local s1 = os.clock()
		while os.clock() - s1 < .15 do if not c:ok() then break end Mono.Set(1, 1) RunService.RenderStepped:Wait() end
		Mono.Off(.5)
		Fear.Cue('metal', { id = STEEL, at = V(x, top, z), vol = 2, speed = .62, near = 16, life = 2, muffle = false, exact = true }) -- the hatch falls shut
		return c:wait(.6) or true
	end

	------------------------------------------------------------------ THE HOLE
	local function spot()
		local r, y = root(), feetY()
		if not (r and y) then return nil end
		local look = unit(cam().CFrame.LookVector)
		for _, d in { 17, 14, 20, 12 } do
			for _, turn in { 62, -62, 80, -80, 100, -100, 130, -130 } do -- (beside you, out of sight: you find it, it does not appear)
				local dir = CFrame.Angles(0, math.rad(turn), 0):VectorToWorldSpace(look)
				local g = ground(r.Position + dir * d, y)
				if g and sees(cam().CFrame.Position, g + V(0, 5, 0)) and sees(cam().CFrame.Position, g + V(0, 1.5, 0)) then return g end
			end
		end
		return nil
	end
	function X.CanHole() return spot() ~= nil end
	function X.Hole(c)
		local g = spot()
		if not g then return false end
		local him = c:man('S1')
		if not him then return false end
		him.lamp.Brightness = 0
		-- everything that is him is taken away; what is left is the shape
		for _, p in him.model:GetDescendants() do
			if p:IsA('SurfaceAppearance') or p:IsA('Decal') then p:Destroy()
			elseif p:IsA('BasePart') then
				if p:IsA('MeshPart') then p.TextureID = '' end
				p.Material = Enum.Material.Neon p.Color = Color3.new(0, 0, 0) p.CastShadow = false
			end
		end
		-- a weak light on the wall behind it, so there is something for it to be missing from
		local back = him.light
		local eyes = {}
		for _, k in { -1, 1 } do
			local e = Instance.new('Part')
			e.Name = 'F3HoleEye' e.Shape = Enum.PartType.Ball e.Anchored = true e.CanCollide = false e.CanQuery = false e.CanTouch = false e.CastShadow = false
			e.Material = Enum.Material.Neon e.Color = Color3.fromRGB(236, 240, 240) e.Size = V(.085, .085, .085) e.Transparency = 1 e.Parent = workspace
			table.insert(c.made, e) eyes[k] = e
		end
		local function put(p, s)
			local face = unit(cam().CFrame.Position - p)
			him:Pose('S1'):Place(CFrame.lookAlong(p, face))
			back.CFrame = CFrame.new(p - face * 2.6 + V(0, 5, 0))
			local h = him:Head()
			local to = unit(cam().CFrame.Position - h.Position)
			local rt = V(-to.Z, 0, to.X)
			for k, e in eyes do e.CFrame = CFrame.new(h.Position + V(0, .3, 0) + to * .62 + rt * (.15 * k)) end
			if s then for _, e in eyes do e.Transparency = 1 - s end end
		end
		put(g, 0)
		him.lamp.Range = 10 him.lamp.Brightness = 1.1
		him:Show()
		local rate = Fear.Duck(20, .12)
		local seen, t0, last, open = 0, os.clock(), os.clock(), nil
		while true do
			if not c:ok() then return false end
			local t = os.clock()
			local dt = t - last last = t
			local on = lookingAt(g + V(0, 4.5, 0), .9)
			if on then seen += dt end
			-- its eyes open when you have looked long enough to wonder
			if seen > .7 and not open then open = t Noise.Play('Clicks', g + V(0, 5, 0), .6) end
			put(g, open and smooth((t - open) / .12) or 0)
			if open and t - open > .55 then break end
			if t - t0 > 14 or (root().Position - g).Magnitude < 6 and not open then if seen < .1 then return c:wait(.1) and false end open = open or t end
			RunService.RenderStepped:Wait()
		end
		-- it does not run. There is just more and more of it, until there is nothing else
		Fear.Scare(nil, .9, 'neck') Pulse.Kick(1) Mono.Face(1.1)
		local s0 = os.clock()
		local LEN = .42
		while os.clock() - s0 < LEN do
			if not c:ok() then return false end
			local u = (os.clock() - s0) / LEN
			local e = u * u
			local eye = cam().CFrame.Position
			local to = flat(eye - g)
			put(g + to * e * .985 + V(0, (eye.Y - 5.3 - g.Y) * e, 0), 1)
			Mono.Set(smooth(u * 3), .02 + .98 * smooth((u - .9) / .1))
			RunService.RenderStepped:Wait()
		end
		c:gone(him)
		for _, e in eyes do e.Transparency = 1 end
		-- inside it: black, and something breathing at one ear
		Noise.Play('Breath', cam().CFrame.Position + cam().CFrame.RightVector * 1.2, 2.2)
		local s1 = os.clock()
		while os.clock() - s1 < .5 do if not c:ok() then break end Mono.Set(1, 1) RunService.RenderStepped:Wait() end
		Mono.Off(.5)
		return c:wait(.6) or true
	end
end
return M
