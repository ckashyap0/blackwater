--!nonstrict
-- MARTY ON FLOOR 2, drawn on this player's screen (R101; R102: every movement again, Ryan: 'fix any weird looking animations').
-- The server only says where he is (Floors.MartyF2).
--   Walk / Wait   upside down under the floor's water: a reflection with nobody standing over it
--   the passer-by after the first drain valve, somebody walks past under the full tank and turns his head
--   the shower    the chlorine room goes dark; the shower is running, and he stands in it with his back to you
--   the watcher   the tank fills; from the stairs you see him stand under the surface, looking up
--   Rise / Come   his head comes up out of the black water, nearer with every turn of the door's wheel; then he wades after you
-- HOW HE MOVES: he is never put anywhere, he goes there. One mover (go) follows the server's point, his heading is the way he
-- really moves and his legs turn by the studs he really covered, so his feet do not skate and corners are round. Every change of
-- pose starts from the pose he is in (pose), his head turns at a speed a neck has (look), and he comes and goes in a short fade.
-- His mouth stays shut on this floor except in the catch itself (Utilities.MartyCatch).
local Players = game:GetService("Players")
local Shared = game.ReplicatedStorage.Game.Shared
local Config = require(Shared.Config.Level2)
local Figure = require(Shared.Utilities.F3Figure)
local Fear = require(Shared.Utilities.FearPulse)
local Noise = require(Shared.Utilities.MartyNoise)
local Steps = require(Shared.Utilities.MartyRunSteps)
local player = Players.LocalPlayer
local M = {}
local DOWN, UP = Vector3.new(0, -1, 0), Vector3.new(0, 1, 0)
local MIRROR = 1.7 -- his soles under the floor: the floor's top (2.3) mirrored in the water (2.0)
local fig, lampPart, light, skin = nil, nil, nil, nil
local S = {}
local floorNow = nil

local function now()
	return workspace:GetServerTimeNow()
end
local function smooth(u)
	u = math.clamp(u, 0, 1)
	return u * u * (3 - 2 * u)
end
local function toward(a, b, rate, dt)
	return a + (b - a) * (1 - math.exp(-dt * rate))
end
local function flat(v)
	return Vector3.new(v.X, 0, v.Z)
end
local function myRoot()
	return player.Character and player.Character:FindFirstChild("HumanoidRootPart")
end
local function frame(at, up, look)
	look = (look - up * look:Dot(up)).Unit
	return CFrame.fromMatrix(at, look:Cross(up), up, -look)
end
local function get()
	if not fig then
		fig = Figure.New("S1")
		if not fig then
			return nil
		end
		skin = {}
		for _, d in fig.model:GetDescendants() do
			if d:IsA("BasePart") or d:IsA("Decal") then
				table.insert(skin, d)
			end
		end
		lampPart = Instance.new("Part")
		lampPart.Name = "MartyF2Light"
		lampPart.Size = Vector3.one * 0.2
		lampPart.Transparency = 1
		lampPart.Anchored = true
		lampPart.CanCollide = false
		lampPart.CanQuery = false
		lampPart.CanTouch = false
		light = Instance.new("PointLight")
		light.Color = Color3.fromRGB(176, 208, 204)
		light.Shadows = false
		light.Parent = lampPart
	end
	return fig
end
-- how much of him is there (0..1). A rig that has just arrived is drawn once in its rest pose, so the first frames stay unseen
local function alpha(k)
	S.frames = (S.frames or 0) + 1
	if S.frames < 5 then
		k = 0
	end
	if k ~= S.drawn or S.frames < 8 then
		S.drawn = k
		for _, d in skin do
			d.LocalTransparencyModifier = 1 - k
		end
	end
	light.Brightness = (S.bright or 0) * k
end
local function hide()
	if fig and fig.shown then
		fig:Show(false)
	end
	if lampPart then
		lampPart.Parent = nil
	end
	S.a, S.frames, S.drawn = 0, 0, nil
	S.p, S.dir, S.vel, S.y, S.kind, S.from, S.lk = nil, nil, nil, nil, nil, nil, nil
end
-- stand him in frame cf, a little light on his front so he can be read against the dark
local function show(cf, bright, range)
	S.cf = cf
	fig:Place(cf)
	S.bright = bright or 0.9
	light.Range = range or 11
	lampPart.CFrame = CFrame.new(cf.Position + cf.UpVector * 4.6 + cf.LookVector * 3.2)
	lampPart.Parent = workspace
	fig:Show(true)
end
-- a new kind of movement starts from the pose he is in
local function pose(kind, dt, seconds, apply)
	if S.kind ~= kind then
		S.from = S.kind and fig:Keep() or nil
		S.kind, S.fk = kind, 0
	end
	apply()
	if S.from then
		S.fk += dt / seconds
		if S.fk >= 1 then
			S.from = nil
		else
			fig:From(S.from, smooth(S.fk))
		end
	end
end
-- go to where he should be; returns where he is, the way he faces, and true on the frame a foot lands
local function go(want, dt, face)
	want = flat(want)
	local was = S.p or want
	local p = was:Lerp(want, 1 - math.exp(-dt * 5))
	S.p = p
	local moved = p - was
	S.vel = toward(S.vel or 0, moved.Magnitude / math.max(dt, 1e-3), 8, dt)
	local walking = S.vel > 0.9
	local dir = face or (S.vel > 0.6 and moved.Magnitude > 1e-4 and moved.Unit) or S.dir or Vector3.new(0, 0, 1)
	if S.dir then
		-- (a turn has a top speed, and never goes through his own back in one frame)
		local a = math.atan2(S.dir:Cross(dir).Y, S.dir:Dot(dir))
		local step = math.clamp(a * (1 - math.exp(-dt * 6)), -dt * 4.2, dt * 4.2)
		dir = CFrame.fromAxisAngle(UP, step):VectorToWorldSpace(S.dir).Unit
	end
	S.dir = dir
	local foot = false
	if walking then
		local before = S.phase or 0
		S.phase = before + moved.Magnitude / math.max(Figure.GaitStride(S.vel), 1)
		foot = Steps.Contact(before, S.phase)
		pose("walk", dt, 0.4, function()
			fig:Gait(S.phase, S.vel)
		end)
	else
		pose("stand", dt, 0.55, function()
			fig:Pose("S1")
		end)
	end
	return p, dir, foot
end
local function look(at, k, dt)
	S.lk = toward(S.lk or 0, k, 3.2, dt)
	if S.lk > 0.01 then
		fig:Look(at, S.lk, 62)
	end
	fig:Face({ stare = 0.7, smirk = 0.8 }, 1)
end
-- light and foam where his body goes through the surface (ClearwellController draws the foam at M.Wade)
M.Wade = nil

local function leg(floor, off)
	local a, b = floor:GetAttribute("F2From"), floor:GetAttribute("F2To")
	if typeof(a) ~= "Vector3" or typeof(b) ~= "Vector3" then
		return nil
	end
	local dur = math.max(floor:GetAttribute("F2Dur") or 1, 0.05)
	local u = math.clamp((now() - (floor:GetAttribute("F2At") or 0)) / dur, 0, 1)
	return a:Lerp(b, u) + off, u
end

-- the reflection on the tank floor
local function reflection(floor, off, eye, dt, waiting)
	local at = leg(floor, off)
	if not at then
		return false
	end
	local root = myRoot()
	local d = root and flat(root.Position - at).Magnitude or 999
	local face = nil
	if waiting and root and d > 0.6 then
		face = flat(root.Position - at).Unit
	end
	local p, dir, foot = go(at, dt, face)
	local feet = Vector3.new(p.X, off.Y + MIRROR, p.Z)
	show(frame(feet, DOWN, dir), 1.1)
	look(eye, waiting and 1 or d < 16 and 0.55 or 0, dt)
	if foot then
		Steps.Strike(Vector3.new(p.X, off.Y + 2, p.Z), Vector3.new(-dir.Z, 0, dir.X), S.phase, d, S.vel)
	end
	if root and root.Position.Y - off.Y < 9 and d < 40 then
		Fear.Near("F2", math.max(8, d * 1.5), 0.3)
		if d < 9 and not S.met then
			S.met = true
			Fear.Kick(0.55)
			Noise.Play("Breath", feet, 0.8)
		end
	end
	return true
end

-- somebody walks past in the full tank
local IN, STAND, OUT = 4.4, 2.6, 4.4
local function passer(floor, off, eye, dt, level)
	local t0 = math.min(floor:GetAttribute("DrainAAt") or math.huge, floor:GetAttribute("DrainBAt") or math.huge)
	if t0 == math.huge or S.passDone then
		return false
	end
	local t = now() - t0 - 0.8
	local root = myRoot()
	if t < 0 or not root then
		return false
	end
	if t > IN + STAND + OUT or level - off.Y < 9 or root.Position.Y - off.Y < 19 then
		S.passDone = true
		return false
	end
	S.passX = S.passX or math.clamp(root.Position.X - off.X, -124, 124)
	S.side = S.side or (S.passX > 0 and -1 or 1)
	local stand = t >= IN and t < IN + STAND
	local x = t < IN and -18 * (1 - t / IN) or stand and 0 or 18 * (t - IN - STAND) / OUT
	local p, dir, foot = go(Vector3.new(off.X + S.passX + x * S.side, 0, off.Z - 67.5), dt, stand and Vector3.new(0, 0, 1) or nil)
	show(frame(Vector3.new(p.X, level - 0.35, p.Z), DOWN, dir), 1.6, 14)
	look(eye, stand and 1 or 0, dt)
	if stand and t > IN + 0.7 and not S.passHit then
		S.passHit = true
		Fear.Kick(0.6)
		Noise.Play("Inhale", root.Position + Vector3.new(0, 1.5, 3), 0.7)
	elseif foot then
		Steps.Strike(Vector3.new(p.X, off.Y + 20, off.Z - 57), Vector3.new(0, 0, 1), S.phase, 26, S.vel)
	end
	return true
end

-- the shower in the dark
local function shower(floor, off, eye, dt)
	local at = floor:GetAttribute("ChlorDarkAt")
	if not at or S.showerDone then
		return false
	end
	local t = now() - at
	S.spot = S.spot or floor:FindFirstChild("ShowerSpot", true)
	local root = myRoot()
	if not S.spot or not root or t > Config.ChlorDark - 0.6 then
		S.showerDone = t > 1
		return false
	end
	if t < 1.4 then
		return false
	end
	local d = (root.Position - S.spot.Position).Magnitude
	if d < 6.5 then -- you came right up to him: only the water is there
		S.showerDone = true
		Noise.Play("Gone", S.spot.Position + Vector3.new(0, 4, 0), 0.9)
		Fear.Kick(0.8)
		return false
	end
	pose("shower", dt, 0.4, function()
		fig:Pose("S1")
	end)
	show(frame(S.spot.Position - Vector3.new(0, 0.1, 0), UP, Vector3.new(0, 0, 1)), 0.55, 8)
	-- his head hangs, and rises as it comes round. Only his head
	local up = smooth((t - 5.2) / 1.5)
	fig:Turn("Head", "X", -20 * (1 - up))
	look(eye, t > 5.4 and 0.9 or 0, dt)
	Fear.Near("F2shower", math.max(12, d), 0.3)
	return true
end

-- under the rising water, looking up
local function watcher(floor, off, eye, dt, level)
	local root = myRoot()
	if not root or not floor:GetAttribute("RefillAt") then
		return false
	end
	local feet = root.Position.Y - 3
	if feet < level + 0.5 or level - off.Y < 9 then
		return false
	end
	S.watch = S.watch or Vector3.new(off.X + math.clamp(root.Position.X - off.X, -132, 134) + 5, 0, off.Z - 68)
	local p, dir = go(S.watch, dt, flat(eye - S.watch).Unit)
	show(frame(Vector3.new(p.X, level - 0.35, p.Z), DOWN, dir), 1.4, 13)
	look(eye, 1, dt)
	return true
end

-- up out of the black: first the top of his head, then his eyes, then his shoulders
local function rise(floor, off, eye, dt, level)
	local t = now() - (floor:GetAttribute("F2RiseAt") or now())
	S.near = toward(S.near or 0, floor:GetAttribute("F2Near") or 0, 1.1, dt)
	local root = myRoot()
	local x = root and math.clamp(root.Position.X - off.X, -16, 16) * 0.7 or 0
	S.rx = toward(S.rx or x, x, 0.5, dt)
	local at = Vector3.new(off.X + S.rx, 0, off.Z - 77 + 11 * S.near)
	local p, dir = go(at, dt, flat(eye - at).Unit)
	-- (he does not swim: he glides, upright, and the water closes round him)
	pose("wade", dt, 0.4, function()
		fig:Pose("S1")
	end)
	local up = smooth(t / 3)
	S.y = level - 8.2 + 2.2 * up + 2 * S.near + 0.07 * math.sin(os.clock() * 1.3)
	show(frame(Vector3.new(p.X, S.y, p.Z), UP, dir), 1.6, 12)
	lampPart.CFrame = CFrame.new(p.X, level + 1.6, p.Z) + dir * 4.5 -- (over the water, on his face)
	look(eye, 1, dt)
	if not S.out and t > 1.2 then
		S.out = true
		Noise.Play("Gurgle", Vector3.new(p.X, level, p.Z), 1)
		Fear.Kick(0.7)
	end
	M.Wade = Vector3.new(p.X, level, p.Z)
	Fear.Near("F2", 46 - 26 * S.near, 0.4)
	return true
end
local function come(floor, off, eye, dt, level)
	local at = leg(floor, off)
	if not at then
		return false
	end
	local root = myRoot()
	local p, dir, foot = go(at, dt)
	S.y = toward(S.y or off.Y + 20, off.Y + 20, 2.6, dt)
	show(frame(Vector3.new(p.X, S.y, p.Z), UP, dir), 1.1, 12)
	look(eye, 0.9, dt)
	if not S.hit then
		S.hit = true
		Noise.Hit(Vector3.new(p.X, S.y + 5, p.Z), 1)
		Fear.Kick(1)
	end
	local d = root and (root.Position - p - Vector3.new(0, S.y, 0)).Magnitude or 99
	if foot then
		Steps.Strike(Vector3.new(p.X, S.y, p.Z), Vector3.new(-dir.Z, 0, dir.X), S.phase, d, S.vel)
	end
	if p.Z - off.Z < -52 then
		M.Wade = Vector3.new(p.X, level, p.Z)
	end
	Fear.Near("F2", d, 0.3)
	return true
end

local function catch(floor, off)
	local k = player:GetAttribute("EHMartyKillAt")
	if type(k) ~= "number" or k == S.kill or floor:GetAttribute("F2KillUserId") ~= player.UserId or now() - k > 2 then
		return
	end
	S.kill = k
	local root = myRoot()
	if not root then
		return
	end
	local cam = workspace.CurrentCamera
	local back = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
	back = back.Magnitude > 0.1 and back.Unit or Vector3.new(0, 0, 1)
	local feet = root.Position - Vector3.new(0, 3, 0) - back * 3.3 -- behind you: he was never in front
	local ok, on = pcall(function()
		return require(Shared.Utilities.MartyCatch).Play(k, CFrame.lookAlong(feet, back))
	end)
	if not (ok and on == true) then
		if not ok then
			warn("[F2 catch] " .. tostring(on))
		end
		local okD, err = pcall(function()
			require(Shared.Utilities.MartyDeathCut).Play(k, floor)
		end)
		if not okD then
			warn("[F2 catch] " .. tostring(err))
		end
	end
end

function M.Reset()
	if fig then
		hide()
		fig:Destroy()
		fig = nil
	end
	if lampPart then
		lampPart:Destroy()
		lampPart = nil
	end
	table.clear(S)
	floorNow = nil
end
-- off = where this copy of the floor stands compared with its in-game coordinates; level = the water's height in the world
function M.Step(floor, off, level, dt)
	if floor ~= floorNow then
		M.Reset()
		floorNow = floor
	end
	catch(floor, off)
	M.Wade = nil
	if not get() then
		return
	end
	local eye = workspace.CurrentCamera.CFrame.Position
	local mode = floor:GetAttribute("F2Mode")
	local stage = floor:GetAttribute("Stage")
	local root = myRoot()
	local scene, run = nil, nil
	if player:GetAttribute("EHMartyKillAt") ~= nil or player:GetAttribute("EHCinematic") then
		hide()
		return
	elseif mode == "Rise" then
		scene, run = "end", rise
	elseif mode == "Come" then
		scene, run = "end", come
	elseif stage == "Drain" or stage == "Pillars" and level - off.Y > 8 then
		scene, run = "pass", passer
	elseif stage == "Climb" or stage == "Outlet" then
		scene, run = "watch", watcher
	elseif root and root.Position.X - off.X > 152.5 then
		scene, run = "shower", shower
	elseif mode == "Walk" or mode == "Wait" then
		scene = "mirror"
		run = function(f, o, e, d)
			return reflection(f, o, e, d, mode == "Wait")
		end
	end
	if scene ~= S.scene then -- another place: he is not carried across the tank
		if S.scene ~= nil then
			hide()
		end
		S.scene = scene
	end
	local on = run ~= nil and run(floor, off, eye, dt, level)
	S.a = math.clamp((S.a or 0) + (on and dt / 0.45 or -dt / 0.3), 0, 1)
	if on then
		alpha(smooth(S.a))
	elseif S.a > 0 and fig.shown then
		alpha(smooth(S.a)) -- (gone in a third of a second, in the pose he had)
	else
		hide()
	end
end
-- where he is while he walks to the lift (the lamps die as he reaches them)
function M.ComeZ(floor, off)
	if floor:GetAttribute("F2Mode") == "Come" then
		local at = leg(floor, off)
		return at and at.Z - off.Z or nil
	end
	return nil
end
return M
