--!nonstrict
-- SCARES THAT FIND YOU (R75; R76 Dec 27, Ryan: 'you can only use each type of scare MAXIMUM twice ... I need EVERYTHING to be a UNIQUE experience').
-- Installed into Utilities.F3Scenes. None belongs to a job: each is built round what you are doing this second. Each plays ONCE a run, and no
-- two share an ending. Only one of them goes for your face: Door. The rest are things you see, hear or nearly see.
--   Pass     somebody is running up behind you. He overtakes you and looks back
--   Peek     knuckles, a cheek and one eye round the side of something. Gone when you look at it
--   Beside   your hands are busy. A face comes in next to yours, looking at what you are doing. It looks at you, and goes back out
--   Ajar     a locker you could have hidden in opens an inch. He is in it. It shuts
--   Above    somebody runs over the ceiling. Dust comes down where his feet land. He stops over you
--   Bolt     a loose bolt rolls out of the dark and stops at your shoe
--   Steam    a joint lets go beside you. That is all
--   Door     after the lab: he has gone. You go for the door
-- (R77) the ones where he moves some other way than running are in Utilities.F3Moves, which borrows the helpers in M.K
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
	Noise.Scream(nil, 1.2) -- (R78)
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
	local function crossing(near, far, wide)
		local p = here()
		if not p then return nil end
		local d, v = going()
		if v < 6 or unit(cam().CFrame.LookVector):Dot(d) < .6 then return nil end
		local side = V(-d.Z, 0, d.X)
		for _ = 1, 2 do
			local mid = Gone.Clear(p + d * (near + math.random() * (far - near)) + side * (math.random() - .5) * 8, p.Y)
			local chest = mid and mid + V(0, 4.6, 0) -- (nothing between you and the place it happens)
			if mid and lookingAt(chest, .86) and sees(cam().CFrame.Position, chest) then
				local ends = Gone.Ends(mid, 25, 14, true, wide)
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
	M.K = { going = going, here = here, dirAt = dirAt, coin = coin, lane = lane, jolt = jolt, crossing = crossing }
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
		local passed, over, turnTo = nil, nil, 0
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
				-- he looks back at you over ONE shoulder. (R79, Ryan: 'runs past you, it glitches') with you straight behind him his head could not make up its
				-- mind which way round was shorter, and flicked from one shoulder to the other
				local f = flat(him.at.LookVector).Unit
				local to = flat(cam().CFrame.Position - at)
				local ang = math.atan2(f:Cross(to).Y, f:Dot(to))
				over = over or (ang >= 0 and 1 or -1)
				if ang * over < 0 then ang += 2 * math.pi * over end
				ang = math.min(math.abs(ang), math.rad(104)) * over
				turnTo = turnTo + (ang - turnTo) * (1 - math.exp(-DT * 11))
				local h = him:Head().Position
				him:Look(h + CFrame.Angles(0, turnTo, 0):VectorToWorldSpace(f) * 10 - V(0, 1, 0), 1, 110):Face({ grin = 1, stare = 1 }, 1)
				him.lamp.Brightness = 1.7 * math.clamp(1 - (far - 14) / 18, 0, 1)
			end
			Pulse.Near('scene', far, .3) Pulse.From(at, .3)
			return false
		end)
		if not ok then return false end
		return leave(c, him, 41)
	end
	------------------------------------------------------------------ PEEK
	local function corner()
		local p = here()
		if not p then return nil end
		local look = unit(cam().CFrame.LookVector)
		local eye = cam().CFrame.Position
		for _ = 1, 14 do
			local e = dirAt(look, (10 + math.random() * 26) * coin())
			local g = Gone.Clear(p + e * (7 + math.random() * 15), p.Y, true)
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
			him:Pose('S2'):Place(CFrame.lookAlong(g + r * (.15 + .95 * k), to) * CFrame.Angles(0, 0, math.rad(9 * k * (r:Dot(V(-to.Z, 0, to.X)) > 0 and -1 or 1)))):Look(cam().CFrame.Position, 1, 50, 8 * k):Face({ grin = 1, stare = 1 }, 1)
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
		c:gone(him, true)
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
			him:Look(at - dir * 4 + V(0, 5, 0), 1, 60):Face({ grin = 1, stare = 1 }, 1)
			him.light.CFrame = CFrame.new(jamb - dir * 1.6 + V(0, 5, 0) - side)
		end
		-- (R110, Ryan: 'I ran past it and looked back to see him just standing static ... messy with way too many things overlapping') he used to stand behind the wall with his
		-- hand through the frame for up to seven seconds, and there he was if you ran by. Now there is nobody to see until he comes: his nails tap on the frame, so that
		-- is where you look, and he always comes while the doorway is still in front of you
		wait_(1)
		Fear.Duck(6, .03) -- the room goes quiet as you come up to it
		local tap = .25
		local function gap() local r = root() return r and math.abs((r.Position - at).X) or 99 end
		local come = false
		if not c:wait(7, function(a)
			if a > tap then tap = a + .7 Fear.Cue('metal', { id = 'rbxassetid://9126003568', at = jamb + V(0, 4.3, 0), vol = .7, speed = 1.9, near = 10, life = .6, muffle = false, exact = true }) end
			wait_(1)
			local r = root()
			if r and (at - r.Position):Dot(dir) < 1 then return true end -- (you are through it: then it was nothing)
			if gap() > 15 or math.abs(r.Position.Z - at.Z) > 9 then return true end
			if gap() < 7.2 and lookingAt(at + V(0, 4.5, 0), .35) then come = true return true end
			return false
		end) then return false end
		if not come then c:gone(him, true) return false end -- (you changed your mind. So does he, this time)
		-- he swings round the frame on that hand and fills the doorway
		local from, r0, h0 = him:Keep(), him.at.Rotation, him.at.Position
		him:Show()
		pcall(function() require(script.Parent.HorrorFx).Arrive(stand, 'air', -dir) end)
		if not c:wait(.13, function(a)
			local u = smooth(a / .13)
			him:Run(.42):From(from, u):Place(r0:Lerp(CFrame.lookAlong(Vector3.zero, -dir), u) + h0:Lerp(stand, u)):Face({ roar = 1, stare = 1 }, u)
			him.lamp.Brightness = .7 + 1.4 * u
			c:lit(him)
			return false
		end) then return false end
		return c:face(him, 1.15, 'door')
	end
end
return M
