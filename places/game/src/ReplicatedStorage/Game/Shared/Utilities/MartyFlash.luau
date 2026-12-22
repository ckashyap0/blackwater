--!nonstrict
-- (Nov 16) The Level 5 -> Level 4 ride. The doors shut, the lift goes down smoothly and you can move about as normal.
-- A few seconds in, with no build-up, a sudden scare noise hits and Marty is THERE for half a second: standing in
-- his normal pose in the corner of the cabin to the right of where you are looking, eyes glowing, glitching in and
-- straight back out (Config.MartyGlitch, keyed in Blender). Then he is gone and nothing else happens: the ride
-- carries on to Level 4. Your camera and controls are never touched.
-- One copy of him, on your screen only (each screen runs its own; nothing is replicated).
-- AtmosphereController calls M.Step() every frame; it plays once per ride whose cabin has TravelFromFloor == 5
-- (set by ElevatorService:_Seal).
local RunService = game:GetService('RunService')
local Players = game:GetService('Players')
local SoundService = game:GetService('SoundService')
local Rig = require(script.Parent.MartyRig)

-- (R48) REALISM: the flash reads as a failure of the picture, not a game effect. He is simply standing there (one held
-- human frame of the glitch data), staring straight at you with dim wet eyes and one tiny lip-corner twitch; he
-- arrives on a 2-frame exposure dip and leaves on one dropped black frame. One stinger and a low metal hit, no
-- screech. false = the Nov 16 glitch exactly as before.
-- (Dec 20 f5fix, Ryan: 'when he appears there's no effect on him') back to the Nov 16 lift glitch (glitch frames, eye
-- glow, stinger + crackle) that was approved; the R48 'realism' still-frame path stays below, unused.
local REALISM = false
local REAL = {Frame = 9, Eyes = .35, HeadClamp = math.rad(18), Dip = -.12, DipFrames = 2, Twitch = {.15, .35}, TwitchW = .18,
	TwitchFrames = 2, Crackle = .3}

local M = {}
M.FROM_FLOOR = 5
M.AT = 3.2          -- seconds into the ride
M.SHOW = .5         -- how long he is there (the glitch animation's length)
M.BEATS = {hush = .6, there = .72, dark = .5, back = .55} -- seconds: the hush, him, the dark with his eyes, the light back
M.SCREEN_X = .42    -- where he stands across your view (0 = middle, 1 = right edge of the view)
local Floor5Audio = require(script.Parent.Floor5ScareAudio)
local CRACKLE = 'rbxassetid://9116279339'   -- electrical crackle under the glitch

local played = {}
local active = nil
local sets, order, fps

local function sound(id, vol, speed, life)
	local s = Instance.new('Sound'); s.SoundId = id; s.Volume = vol; s.PlaybackSpeed = speed or 1; s.Parent = SoundService; s:Play()
	task.delay(life or 5, function() s:Destroy() end)
	return s
end

local function cabinNow()
	local r = workspace:FindFirstChild('Runtime'); local e = r and r:FindFirstChild('DescentEnvironment')
	return e and e:FindFirstChild('Elevator')
end

-- his spot: the cabin corner nearest to the right-hand side of your view (so you catch him in the corner of your eye)
local function spot(cabin, cam, head)
	local floor = cabin:FindFirstChild('Floor', true)
	if not (floor and floor:IsA('BasePart')) then return nil end
	local top = floor.Position.Y + floor.Size.Y / 2
	local hx, hz = floor.Size.X / 2 - 1.7, floor.Size.Z / 2 - 1.6
	local best, bestScore
	for _, c in {{1, 1}, {1, -1}, {-1, 1}, {-1, -1}, {1, 0}, {-1, 0}, {0, 1}, {0, -1}} do
		local p = floor.CFrame:PointToWorldSpace(Vector3.new(c[1] * hx, 0, c[2] * hz))
		p = Vector3.new(p.X, top, p.Z)
		local v = cam.CFrame:PointToObjectSpace(p + Vector3.new(0, 4, 0))
		local fwd = -v.Z
		local score
		if fwd > 2 then score = -math.abs(v.X / fwd - M.SCREEN_X) else score = -10 + fwd * .1 end
		if Vector3.new(p.X - head.X, 0, p.Z - head.Z).Magnitude < 3 then score -= 5 end -- never on top of you
		if not bestScore or score > bestScore then best, bestScore = p, score end
	end
	return best
end

local function finish(a)
	if a.conn then a.conn:Disconnect() end
	if a.cc then pcall(function() a.cc:Destroy() end) end
	if a.model and a.model.Parent then a.model:Destroy() end
	active = nil
end

-- (R48) a local exposure change on this screen only (CurrentCamera children never replicate)
local function exposure(cam)
	local cc = Instance.new('ColorCorrectionEffect')
	cc.Name = 'MartyFlashExposure'; cc.Brightness = 0; cc.Enabled = true; cc.Parent = cam
	return cc
end

local function playReal(a, cam)
	local G = 'G' .. (order[REAL.Frame] or order[1])
	pcall(Rig.Set, a, G)
	for _, d in a.model:GetDescendants() do if d:IsA('BasePart') then d.CastShadow = false end end
	local parts = {}
	for _, d in a.model:GetDescendants() do if d:IsA('BasePart') and d.Name ~= 'RootPart' then table.insert(parts, d) end end
	local hb = a.bones and a.bones.Head
	local base = hb and hb.Transform
	local face = Rig.HasFace(a)
	local fwd = a.feet and (a.feet.LookVector * Vector3.new(1, 0, 1))
	if fwd and fwd.Magnitude > .01 then fwd = fwd.Unit else fwd = nil end
	local cc = exposure(cam)
	a.cc = cc
	a.model.Parent = cam -- (local only)
	a.t0 = os.clock()
	active = a
	pcall(Rig.Eyes, a, REAL.Eyes)
	Floor5Audio.Play("Lift")
	local c = sound(CRACKLE, .3, 1.1, REAL.Crackle + .2); pcall(function() c.TimePosition = math.random() * 3 end)
	task.delay(REAL.Crackle, function() if c.Parent then c:Stop() end end)
	local twitchAt = REAL.Twitch[1] + math.random() * (REAL.Twitch[2] - REAL.Twitch[1])
	local frames, twitchLeft, gone = 0, nil, false
	a.conn = RunService.RenderStepped:Connect(function()
		if active ~= a then return end
		frames += 1
		local t = os.clock() - a.t0
		if gone then finish(a); return end
		if t >= M.SHOW then
			-- the picture drops one frame to black, and when it comes back he is not there
			gone = true
			for _, part in parts do part.LocalTransparencyModifier = 1 end
			if cc.Parent then cc.Brightness = -1; cc.Contrast = 0 end
			return
		end
		-- he arrives on a short exposure dip, like the lens catching up
		if cc.Parent then cc.Brightness = frames <= REAL.DipFrames and REAL.Dip or 0 end
		-- his head finds your eyes (clamped, so the neck never looks broken)
		if hb and base and fwd then
			hb.Transform = base
			local h = hb.TransformedWorldCFrame
			local d = cam.CFrame.Position - h.Position
			local dh = d * Vector3.new(1, 0, 1)
			if dh.Magnitude > .05 then
				local yaw = math.clamp(math.atan2(fwd:Cross(dh.Unit).Y, fwd:Dot(dh.Unit)), -REAL.HeadClamp, REAL.HeadClamp)
				local pitch = math.clamp(math.atan2(d.Y, dh.Magnitude), -REAL.HeadClamp, REAL.HeadClamp)
				local want = CFrame.new(h.Position) * CFrame.fromAxisAngle(Vector3.yAxis, yaw)
					* CFrame.fromAxisAngle(fwd:Cross(Vector3.yAxis), pitch) * (h - h.Position)
				local par = hb.Parent
				local pw = par:IsA('Bone') and par.TransformedWorldCFrame or par.CFrame
				hb.Transform = (pw * hb.CFrame):Inverse() * want
			end
		end
		-- a stare, and once, too fast to be sure of, one corner of his mouth
		if face then
			if not twitchLeft and t >= twitchAt then twitchLeft = REAL.TwitchFrames end
			local w = {stare = 1}
			if twitchLeft and twitchLeft > 0 then w.smirk = REAL.TwitchW; twitchLeft -= 1 end
			pcall(Rig.FaceMix, a, w)
		end
	end)
end

function M.Showing() return active ~= nil end

function M.Step()
	if active or not RunService:IsClient() then return end
	local cabin = cabinNow(); if not cabin then return end
	local started = cabin:GetAttribute('TravelStartedAt')
	if type(started) ~= 'number' or cabin:GetAttribute('TravelFromFloor') ~= M.FROM_FLOOR or played[started] then return end
	local e = workspace:GetServerTimeNow() - started
	if e < M.AT then return end
	played[started] = true
	if e > M.AT + .6 then return end -- joined late: never half way
	M.Play(cabin)
end

function M.Play(cabin)
	if active then return end
	local cam = workspace.CurrentCamera
	local char = Players.LocalPlayer.Character
	local head = char and char:FindFirstChild('Head')
	if not (cam and head) then return end
	local centre = cabin:FindFirstChild('CabinCentre', true)
	if centre and centre:IsA('BasePart') then
		local d = head.Position - centre.Position
		if Vector2.new(d.X, d.Z).Magnitude > 9 or math.abs(d.Y) > 9 then return end -- not in the cabin
	end
	local p = spot(cabin, cam, head.Position); if not p then return end
	local feet = CFrame.lookAt(p, Vector3.new(head.Position.X, p.Y, head.Position.Z))
	if not sets then sets, order, fps = Rig.GlitchSets() end
	local a = Rig.Build(feet, sets); if not a then return end
	if REALISM then playReal(a, cam); return end
	-- (Dec 22, Ryan: 'like poof him in and out... very very very scary') THE LIFT, in four beats, on this screen only:
	--   hush    the plant and the lift's hum fall away and the lamps sink; two eyes are already open in the dark corner
	--   there   the light comes back and he is standing under them: the hit, his glitch, his jaw drops, he leans at you
	--   dark    the light goes with him in it. Only the eyes are left, and they come closer
	--   gone    the eyes go out, a breath of air, the lamps come back on an empty corner
	-- The light goes down and up twice in about 2.4 s (under 3 a second); the eyes never blink.
	local H = M.BEATS
	Rig.Set(a, 'G' .. order[1])
	local parts = {}
	for _, d in a.model:GetDescendants() do if d:IsA('BasePart') then d.CastShadow = false; if d.Name ~= 'RootPart' then table.insert(parts, d) end end end
	local shown = nil
	local function body(on) if shown == on then return end; shown = on; for _, q in parts do q.LocalTransparencyModifier = on and 0 or 1 end end
	body(false)
	a.model.Parent = cam -- (local only)
	a.t0 = os.clock()
	active = a
	a.cc = exposure(cam)
	pcall(function() require(script.Parent.MartyFear).Duck(H.hush + H.there + H.dark, .05) end)
	Floor5Audio.Play("LiftHush")
	local toward = (Vector3.new(head.Position.X, p.Y, head.Position.Z) - p)
	local room = math.max(0, toward.Magnitude - 2.6) -- never on top of you
	toward = toward.Magnitude > .01 and toward.Unit or Vector3.zero
	local base = a.model:GetPivot()
	local hit, crackle, left, lastF = false, nil, false, -1
	a.conn = RunService.RenderStepped:Connect(function()
		if active ~= a then return end
		local t = os.clock() - a.t0
		local cc = a.cc
		if t < H.hush then
			local u = t / H.hush
			local s = u * u * (3 - 2 * u)
			cc.Brightness = -.34 * s; cc.Contrast = .12 * s; cc.Saturation = -.5 * s
			Rig.Halo(a, math.clamp((u - .45) / .3, 0, 1) * .8)
			return
		end
		t -= H.hush
		if t < H.there then
			if not hit then
				hit = true; body(true)
				Floor5Audio.Play("Lift")
				crackle = sound(CRACKLE, .24, 1.1, 1.2); pcall(function() crackle.TimePosition = math.random() * .12 end)
				cc.Brightness = .02; cc.Contrast = .16; cc.Saturation = -.25
			end
			-- his glitch in, a held stare while the jaw drops, then the glitch's last frames carry him out
			local f
			if t < .22 then f = math.floor(t * fps) elseif t < H.there - .12 then f = 14 else f = 22 + math.floor((t - (H.there - .12)) * fps) end
			f = math.clamp(f, 0, #order - 1)
			local lean = math.clamp((t - .2) / (H.there - .3), 0, 1); lean = lean * lean
			a.model:PivotTo(base + toward * math.min(room, 1.5) * lean)
			if f ~= lastF then lastF = f; Rig.Set(a, 'G' .. order[f + 1]) end
			pcall(Rig.Face, a, math.clamp((t - .1) / .32, 0, 1) * 1.05)
			Rig.Eyes(a, 1); Rig.Halo(a, 1.2)
			return
		end
		t -= H.there
		if t < H.dark then
			if not left then
				left = true; body(false)
				Floor5Audio.Play("LiftOut")
				if crackle and crackle.Parent then crackle:Stop() end
				Rig.Eyes(a, 0)
			end
			local u = t / H.dark
			cc.Brightness = -.42; cc.Contrast = .12; cc.Saturation = -.6
			a.model:PivotTo(base + toward * math.min(room, 1.5 + 1.6 * u))
			Rig.Halo(a, u < .72 and 1.3 or 1.3 * (1 - (u - .72) / .28))
			return
		end
		t -= H.dark
		local u = math.clamp(t / H.back, 0, 1); local s = u * u * (3 - 2 * u)
		Rig.Halo(a, 0)
		cc.Brightness = -.42 * (1 - s); cc.Contrast = .12 * (1 - s); cc.Saturation = -.6 * (1 - s)
		if u >= 1 then finish(a) end
	end)
end
return M
