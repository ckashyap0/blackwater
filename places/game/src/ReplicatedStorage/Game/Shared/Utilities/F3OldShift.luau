--!nonstrict
-- (Dec 25, Ryan: 'at the start of Floor 3 Marty should not be there to talk to, it should be the scariest thing ever')
-- THE OLD SHIFT. The lift doors open on Floor 3 and the crew that worked here is standing in the dark hall: seven men, backs to you,
-- all the same man. Seven heads snap round. Black. They stand shoulder to shoulder at the tape. Black. One of them is in your face, and the
-- face is wrong. Black. Nobody was ever there, except for wet footprints: seven pairs, all pointing at you. Then the way in opens (server:
-- Config.Level3.Arrival.ShiftSeconds). (Dec 25, Ryan: 'the part where it fades out and he comes closer should be quick, not long, it's not
-- scary when you just stare at a normal dude': 8.6 s became 4.) Client only, on the lift's own clock, so the crew sees it together.
-- Three short darks in two seconds, no white flash, nobody is touched. Missing model = nothing.
local Lighting = game:GetService('Lighting')
local SoundService = game:GetService('SoundService')
local RunService = game:GetService('RunService')
local Shared = game.ReplicatedStorage.Game.Shared
local Config = require(Shared.Config.Level3)
local F = require(Shared.Utilities.F3Figure)
local Fear = require(Shared.Utilities.MartyFear)
local Pulse = require(Shared.Utilities.FearPulse)
local Scenes = require(Shared.Utilities.F3Scenes)
local M = {}
local V = Vector3.new
local FAR = { V(-21, 0, -63), V(-14, 0, -56), V(-7.5, 0, -66), V(0.8, 0, -58), V(8, 0, -65), V(14.5, 0, -55), V(21, 0, -62) }
local LINE_Z, GAP = -37.4, 3.3
local T = { Turn = .35, Dark1 = 1.15, Line = 1.5, Dark2 = 2.1, Face = 2.4, Dark3 = 2.95, Gone = 3.3, Done = 4 }
local FLOOR_Y = -280
local LIGHT = { 1.5, 1.1 } -- how strong: over the men standing far off, in front of the line

local function dark(t) -- 0 = the room as it is, 1 = black
	local function hill(a, b) return F.Smooth((t - a) / .14) * (1 - F.Smooth((t - b) / .16)) end
	return math.clamp(hill(T.Dark1, T.Line) + hill(T.Dark2, T.Face - .06) + F.Smooth((t - T.Dark3) / .1) * (1 - F.Smooth((t - T.Gone) / .6)), 0, 1)
end
function M.Play(floor, t0, alive)
	local off = F.Offset(floor)
	local men, prints = {}, {}
	local cc = Instance.new('ColorCorrectionEffect')
	cc.Name = 'F3OldShift' cc.Parent = Lighting
	-- (Dec 25, after the first playtest: the men were lost in the dark) one weak cold light over them, and one in front of the
	-- line, so all seven can be seen; they sink and come back with the picture
	local lamps = {}
	local function lamp(x, y, z, b, range, line)
		local p = Instance.new('Part')
		p.Name = 'OldShiftLight' p.Anchored = true p.CanCollide = false p.CanQuery = false p.CanTouch = false p.Transparency = 1 p.Size = V(.2, .2, .2)
		p.Position = V(x, FLOOR_Y + y, z) + off
		local l = Instance.new('PointLight')
		l.Color = Color3.fromRGB(196, 214, 222) l.Range = range l.Brightness = 0 l.Shadows = false l.Parent = p
		p.Parent = workspace
		table.insert(lamps, { l = l, p = p, b = b, line = line })
	end
	for _, x in { -18, 0, 18 } do lamp(x, 10.5, -54, LIGHT[1], 22, false) end
	for _, x in { -9, 0, 9 } do lamp(x, 7.5, -31, LIGHT[2], 15, true) end
	local hum
	local function clean() for _, e in lamps do e.p:Destroy() end for _, m in men do m:Destroy() end cc:Destroy() if hum then hum:Destroy() end end
	local function snd(key, vol, speed, at)
		local id = Config.Sounds[key]
		if not id then return nil end
		local a = Instance.new('Attachment')
		a.WorldPosition = at or V(0, 0, 0) a.Parent = workspace.Terrain
		local s = Instance.new('Sound')
		s.SoundId = id s.Volume = vol s.PlaybackSpeed = speed s.RollOffMaxDistance = 160 s.Parent = at and a or SoundService
		s:Play()
		game:GetService('Debris'):AddItem(s, 9) game:GetService('Debris'):AddItem(a, 9)
		return s
	end
	for i, p in FAR do
		local m = F.New('S1')
		if not m then clean() return false end
		m.home = CFrame.new(p + V(0, FLOOR_Y, 0) + off) * CFrame.Angles(0, math.rad(({ 3, -5, 2, 0, -3, 6, -2 })[i]), 0) -- LookVector -Z: away from the lift
		m:Place(m.home):Show()
		men[i] = m
		task.wait()
	end
	t0 = math.max(t0, workspace:GetServerTimeNow()) -- (a slow phone still sees all of it)
	hum = snd('drone', 0, .4) if hum then hum.Looped = true end
	local said, lined, gone, faced = {}, false, false, false
	while alive() do
		local t = workspace:GetServerTimeNow() - t0
		if t > T.Done then break end
		local k = dark(t)
		cc.Brightness = -.03 - .97 * k
		cc.TintColor = Color3.fromRGB(128, 134, 140) cc.Contrast = .16
		cc.Saturation = -.4
		for _, e in lamps do e.l.Brightness = ((e.line == lined or (faced and e.line)) and not gone) and e.b * (1 - k) or 0 end
		if hum then hum.Volume = .7 * F.Smooth(t / .5) * (1 - F.Smooth((t - T.Dark2) / .4)) end
		if t < T.Line - .15 then
			-- all together, and too far: the shoulders come a little, the head comes all the way round
			local u = F.Smoother((t - T.Turn) / .55)
			for i, m in men do m:Pose('S1'):Turn('UpperTorso', 'Y', 62 * u, F.ARMS):Turn('Head', 'Y', 104 * u):Turn('Head', 'X', -12 * u) end
			if t > T.Turn and not said.a then said.a = true Fear.Cue('crunch', { vol = 1.6, speed = .8, life = 1.6 }) Fear.Cue('groan', { at = V(0, FLOOR_Y + 5, -50) + off, vol = 2, speed = .75, near = 26, life = 3, muffle = false }) end
		elseif not gone then
			if not lined then
				lined = true
				for i, m in men do m:Pose('S1'):Turn('Head', 'X', -20):Place(CFrame.lookAlong(V((i - 4) * GAP, FLOOR_Y, LINE_Z) + off, V(0, 0, 1))) end
			end
			if not said.b then said.b = true Fear.Cue('metal', { vol = 1.8, speed = .7, life = 2 }) Pulse.Near('scene', 14, 1.5) end
			if t > T.Face - .12 then
				if not faced then
					faced = true
					for i, m in men do if i ~= 4 then m:Show(false) end end
					said.room = Scenes.Room()
					if said.room then Fear.Scare(nil, 1, 'behind') Fear.Cue('kill', { vol = .8, speed = .78, life = 1.6, fadeAfter = .6, fadeTime = .5, muffle = false }) else men[4]:Show(false) end
				end
				if said.room then Scenes.Pin(men[4], t - T.Face + .12, T.Dark3 - T.Face + .2) end
			end
		end
		if t > T.Dark3 + .11 and not gone then
			gone = true
			for _, m in men do m:Destroy() end
			snd('drip', .8, .7, V(4, FLOOR_Y, LINE_Z) + off)
			for i = 1, 7 do for s = -1, 1, 2 do
				local p = Instance.new('Part')
				p.Name = 'OldShiftPrint' p.Shape = Enum.PartType.Cylinder p.Anchored = true p.CanCollide = false p.CanQuery = false p.CanTouch = false p.CastShadow = false
				p.Material = Enum.Material.Glass p.Color = Color3.fromRGB(16, 18, 20) p.Reflectance = .08 p.Transparency = .3
				p.Size = V(.03, 1.05, .42)
				p.CFrame = CFrame.new(V((i - 4) * GAP + s * .42, FLOOR_Y + .03, LINE_Z) + off) * CFrame.Angles(0, math.rad(90 + s * 6), 0) * CFrame.Angles(0, 0, math.pi / 2)
				p.Parent = workspace
				table.insert(prints, p)
			end end
		end
		RunService.RenderStepped:Wait()
	end
	local e0 = os.clock()
	while os.clock() - e0 < .8 do local k = F.Smooth((os.clock() - e0) / .8) cc.TintColor = Color3.fromRGB(128, 134, 140):Lerp(Color3.new(1, 1, 1), k) cc.Contrast = .16 * (1 - k) cc.Saturation = -.4 * (1 - k) cc.Brightness = -.03 * (1 - k) RunService.RenderStepped:Wait() end
	clean()
	task.spawn(function()
		local s0 = os.clock()
		while os.clock() - s0 < 40 and alive() do
			local k = math.clamp((os.clock() - s0 - 14) / 24, 0, 1)
			for _, p in prints do p.Transparency = .3 + .7 * k end
			task.wait(.1)
		end
		for _, p in prints do p:Destroy() end
	end)
	return true
end
-- waits for the lift to open on this floor
function M.Start(getFloor, scope)
	local on, played = true, nil
	scope:Add(function() on = false end)
	task.spawn(function()
		while on do
			task.wait(.1)
			local floor = getFloor()
			if floor and not M.warm then M.warm = true pcall(F.Master) end
			if floor and floor ~= played and Config.Arrival.Marty == false then
				local rt = workspace:FindFirstChild('Runtime')
				local cabin = rt and rt:FindFirstChild('DoorState', true)
				if not cabin then for _, d in rt and rt:GetDescendants() or {} do if d:GetAttribute('DoorState') ~= nil then cabin = d break end end end
				local st = cabin and cabin:GetAttribute('DoorState')
				if st == 'Opening' or st == 'Open' then
					played = floor
					local t0 = (cabin:GetAttribute('DoorStartedAt') or workspace:GetServerTimeNow()) + (cabin:GetAttribute('DoorSeconds') or 2) * .8
					if workspace:GetServerTimeNow() - t0 < 2 and floor:GetAttribute('Stage') ~= 'Lift' then
						local ok, e = pcall(M.Play, floor, t0, function() return on and floor.Parent ~= nil end)
						if not ok then warn('[ElevatorHorror] old shift: ' .. tostring(e)) end
					end
				end
			end
		end
	end)
end
return M
