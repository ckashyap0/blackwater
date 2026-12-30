--!nonstrict
-- MARTY ON FLOOR 2, drawn on this player's screen (R101). The server only says where he is (Floors.MartyF2).
--   Walk / Wait   upside down under the floor's water: a reflection with nobody standing over it
--   the passer-by after the first drain valve, somebody walks past under the full tank and turns his head
--   the shower    the chlorine room goes dark; the shower is running, and he stands in it with his back to you
--   the watcher   the tank fills; from the stairs you see him stand under the surface, looking up
--   Rise / Come   up the outside of the gallery, over the rail, and after you to the lift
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
local MIRROR = 1.7 -- his soles under the floor: the floor's top (2.3) mirrored in the pans (2.0)
local fig, lampPart, light = nil, nil, nil
local S = {}
local floorNow = nil

local function now()
	return workspace:GetServerTimeNow()
end
local function smooth(u)
	u = math.clamp(u, 0, 1)
	return u * u * (3 - 2 * u)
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
local function hide()
	if fig then
		fig:Show(false)
	end
	if lampPart then
		lampPart.Parent = nil
	end
	S.phase = S.phase or 0
	S.look = nil
end
-- stand him in frame cf, a little light on his front so he can be read against the dark
local function show(cf, bright, range)
	fig:Place(cf)
	light.Brightness = bright or 0.9
	light.Range = range or 11
	lampPart.CFrame = CFrame.new(cf.Position + cf.UpVector * 4.6 + cf.LookVector * 3.2)
	lampPart.Parent = workspace
	fig:Show(true)
end
local function walk(dt, v)
	local before = S.phase or 0
	S.phase = before + dt * v / math.max(Figure.GaitStride(v), 1)
	fig:Gait(S.phase, v)
	return Steps.Contact(before, S.phase)
end
local function turn(want, dt)
	local cur = S.look or want
	local k = 1 - math.exp(-dt * 7)
	local d = cur:Lerp(want, k)
	S.look = d.Magnitude > 0.05 and d.Unit or want
	return S.look
end
local function look(at, k, face)
	fig:Look(at, k, 62)
	fig:Face(face or { stare = 0.7, smirk = 0.8 }, 1)
end

local function leg(floor, off)
	local a, b = floor:GetAttribute("F2From"), floor:GetAttribute("F2To")
	if typeof(a) ~= "Vector3" or typeof(b) ~= "Vector3" then
		return nil
	end
	local dur = math.max(floor:GetAttribute("F2Dur") or 1, 0.05)
	local u = math.clamp((now() - (floor:GetAttribute("F2At") or 0)) / dur, 0, 1)
	return a:Lerp(b, u) + off, (b - a).Magnitude > 0.1 and (b - a).Unit or nil, (b - a).Magnitude / dur, u
end

-- the reflection on the tank floor
local function reflection(floor, off, eye, dt, waiting)
	local at, dir, v = leg(floor, off)
	if not at then
		return false
	end
	local p = Vector3.new(at.X, off.Y + MIRROR, at.Z)
	local root = myRoot()
	local d = root and Vector3.new(root.Position.X - p.X, 0, root.Position.Z - p.Z).Magnitude or 999
	local low = root and root.Position.Y - off.Y < 9
	if waiting or not dir then
		S.held = S.held or fig:Keep()
		S.still = math.min((S.still or 0) + dt * 2.2, 1)
		fig:Pose("S1")
		fig:From(S.held, smooth(S.still))
		local to = root and Vector3.new(root.Position.X - p.X, 0, root.Position.Z - p.Z) or Vector3.new(0, 0, 1)
		show(frame(p, DOWN, turn(to.Magnitude > 0.4 and to.Unit or S.look or Vector3.new(0, 0, 1), dt)), 1.1)
		look(eye, smooth(S.still))
	else
		S.held, S.still = nil, 0
		local step = walk(dt, v)
		show(frame(p, DOWN, turn(dir, dt)), 0.95)
		if d < 16 then
			look(eye, 0.55)
		end
		if step then
			Steps.Strike(Vector3.new(p.X, off.Y + 2, p.Z), Vector3.new(-dir.Z, 0, dir.X), S.phase, d, v)
		end
	end
	if low and d < 40 then
		Fear.Near("F2", math.max(8, d * 1.5), 0.3)
		if d < 9 and not S.met then
			S.met = true
			Fear.Kick(0.55)
			Noise.Play("Breath", p, 0.8)
		end
	end
	return true
end

-- somebody walks past in the full tank
local function passer(floor, off, eye, dt, level)
	local t0 = math.min(floor:GetAttribute("DrainAAt") or math.huge, floor:GetAttribute("DrainBAt") or math.huge)
	if t0 == math.huge or S.passDone then
		return false
	end
	local t = now() - t0 - 1.2
	local root = myRoot()
	if t < 0 or not root then
		return false
	end
	if t > 9 or level - off.Y < 10 or root.Position.Y - off.Y < 19 then
		S.passDone = true
		return false
	end
	S.passX = S.passX or math.clamp(root.Position.X - off.X, -124, 124)
	S.side = S.side or (S.passX > 0 and -1 or 1)
	-- 0-3.4 s he walks up to you, stands 2.4 s with his face turned up, and goes on
	local x, stand = 0, false
	if t < 3.4 then
		x = -17 + 17 * t / 3.4
	elseif t < 5.8 then
		stand = true
	else
		x = 17 * (t - 5.8) / 3.2
	end
	local p = Vector3.new(off.X + S.passX + x * S.side, level - 0.35, off.Z - 67.5)
	local dir = Vector3.new(S.side, 0, 0)
	if stand then
		S.held = S.held or fig:Keep()
		fig:Pose("S1")
		fig:From(S.held, smooth((t - 3.4) / 0.5))
		show(frame(p, DOWN, turn(Vector3.new(0, 0, 1), dt)), 1.5, 13)
		look(eye, smooth((t - 3.7) / 0.6))
		if not S.passHit then
			S.passHit = true
			Fear.Kick(0.6)
			Noise.Play("Inhale", root.Position + Vector3.new(0, 1.5, 3), 0.7)
		end
	else
		S.held = nil
		local step = walk(dt, 5.2)
		show(frame(p, DOWN, turn(dir, dt)), 1.4, 13)
		if step then
			Steps.Strike(Vector3.new(p.X, off.Y + 20, off.Z - 57), Vector3.new(0, 0, 1), S.phase, 26, 5)
		end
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
	local spot = S.spot or floor:FindFirstChild("ShowerSpot", true)
	S.spot = spot
	local root = myRoot()
	if not spot or not root or t > Config.ChlorDark - 0.5 then
		S.showerDone = t > 1
		return false
	end
	if t < 1.6 then
		return false
	end
	local d = (root.Position - spot.Position).Magnitude
	if d < 6.5 then -- you came right up to him: only the water is there
		S.showerDone = true
		Noise.Play("Gone", spot.Position + Vector3.new(0, 4, 0), 0.9)
		Fear.Kick(0.8)
		return false
	end
	fig:Pose("S1")
	show(frame(spot.Position - Vector3.new(0, 0.1, 0), UP, Vector3.new(0, 0, 1)), 0.55, 8)
	fig:Turn("Head", "X", -22)
	if t > 5.6 then -- his head comes round, and only his head
		look(eye, smooth((t - 5.6) / 1.6) * 0.9)
	end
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
	local x = math.clamp(root.Position.X - off.X, -132, 134) + 5
	S.watch = S.watch or Vector3.new(off.X + x, 0, off.Z - 68)
	local p = Vector3.new(S.watch.X, level - 0.35, S.watch.Z)
	local to = Vector3.new(eye.X - p.X, 0, eye.Z - p.Z)
	fig:Pose("S1")
	show(frame(p, DOWN, to.Magnitude > 1 and to.Unit or Vector3.new(0, 0, 1)), 1.3, 13)
	look(eye, 1)
	return true
end

-- up over the edge of the gallery
local CLIMB = Config.Rise.Up * 0.72
local function rise(floor, off, eye, dt, level)
	local t = now() - (floor:GetAttribute("F2At") or 0)
	if t < 0 or t > Config.Rise.Up + 1 then
		return false
	end
	local wallZ = off.Z - 63.1
	local top = off.Y + 22.6
	local bottom = level - 5
	local x = off.X
	if t < CLIMB then
		local u = t / CLIMB
		u = u < 0.45 and u * 0.62 or 0.279 + (u - 0.45) / 0.55 * 0.721 -- slow out of the water, then quick
		local y = bottom + (top - bottom) * u
		local moved = y - (S.y or y)
		S.y = y
		S.phase = (S.phase or 0) + moved / math.max(Figure.Stride or 4, 1)
		fig:Cycle("C", S.phase)
		show(frame(Vector3.new(x, y, wallZ), Vector3.new(0, 0, -1), UP), 1.6, 14)
		look(eye, smooth((u - 0.3) / 0.3))
		if not S.out and y > level + 1 then
			S.out = true
			Noise.Play("Gurgle", Vector3.new(x, y, wallZ), 1)
		end
		if not S.hit and y > off.Y + 17 then
			S.hit = true
			Noise.Hit(Vector3.new(x, y, wallZ), 1)
			Fear.Kick(1)
		end
	else
		local u = smooth((t - CLIMB) / (Config.Rise.Up - CLIMB))
		S.held = S.held or fig:Keep()
		fig:Pose("S1")
		fig:From(S.held, u)
		local a = frame(Vector3.new(x, top, wallZ), Vector3.new(0, 0, -1), UP)
		local b = frame(Vector3.new(x, off.Y + 20, off.Z - 57), UP, Vector3.new(0, 0, 1))
		local cf = a:Lerp(b, u) + Vector3.new(0, 2.4 * math.sin(u * math.pi), 0)
		show(cf, 1.6, 14)
		look(eye, 1)
	end
	Fear.Near("F2", 14, 0.4)
	return true
end
local function come(floor, off, eye, dt)
	local at, dir, v, u = leg(floor, off)
	if not at then
		return false
	end
	local p = Vector3.new(at.X, off.Y + 20, at.Z)
	S.held = nil
	local root = myRoot()
	local d = root and (root.Position - p).Magnitude or 99
	if u >= 1 or not dir then
		fig:Pose("S1")
		show(frame(p, UP, Vector3.new(0, 0, 1)), 0.8, 12)
	else
		local step = walk(dt, v)
		show(frame(p, UP, turn(dir, dt)), 0.8, 12)
		if step then
			Steps.Strike(p, Vector3.new(1, 0, 0), S.phase, d, v)
		end
	end
	look(eye, 0.9)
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
	hide()
	if fig then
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
	if not get() then
		return
	end
	local eye = workspace.CurrentCamera.CFrame.Position
	local mode = floor:GetAttribute("F2Mode")
	local stage = floor:GetAttribute("Stage")
	if mode ~= S.mode then
		S.mode = mode
		S.held = nil
	end
	local on = false
	if player:GetAttribute("EHMartyKillAt") ~= nil or player:GetAttribute("EHCinematic") then
		on = false
	elseif mode == "Rise" then
		on = rise(floor, off, eye, dt, level)
	elseif mode == "Come" then
		on = come(floor, off, eye, dt)
	elseif stage == "Drain" or stage == "Pillars" and level - off.Y > 9 then
		on = passer(floor, off, eye, dt, level)
	elseif stage == "Climb" or stage == "Outlet" then
		on = watcher(floor, off, eye, dt, level)
	else
		local root = myRoot()
		local inRoom = root and root.Position.X - off.X > 152.5
		if inRoom then
			on = shower(floor, off, eye, dt)
		elseif mode == "Walk" or mode == "Wait" then
			on = reflection(floor, off, eye, dt, mode == "Wait")
		end
	end
	if not on then
		hide()
	end
end
-- where he is while he walks to the lift (the lamps die as he reaches them)
function M.ComeZ(floor, off)
	local mode = floor:GetAttribute("F2Mode")
	if mode == "Come" then
		local at = leg(floor, off)
		return at and at.Z - off.Z or nil
	end
	return nil
end
return M
