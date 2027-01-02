--!nonstrict
-- UNDER BLACK WATER (R102), this player's screen and ears. Client only; Controllers.ClearwellController calls Step.
--   EHAir on the player (1 .. 0, nil = full) is the server's word for the breath that is left (Floors.Level2Floor).
--   (R103, Ryan: 'make the vignette effect better') Black water creeps in from every side as it runs out: two ragged layers of it
--   (StarterGui.DrownView, authored; our own pictures) that turn slowly against each other and tighten with your heart. The colour
--   drains and the picture softens with it. Back in air it lets go and you gasp.
--   Under the surface the light stops a few studs away and the world goes dull. No flashes.
local Lighting = game:GetService("Lighting")
local SoundService = game:GetService("SoundService")
local Players = game:GetService("Players")
local Shared = game.ReplicatedStorage.Game.Shared
local FX = require(Shared.Utilities.SetPieceFX)
local Fear = require(Shared.Utilities.FearPulse)
local Noise = require(Shared.Utilities.MartyNoise)
local player = Players.LocalPlayer
local M = {}
local S = { shut = 0, under = 0 }
local function loop(id, speed)
	local s = Instance.new("Sound")
	s.Name = "DrownFx"
	s.SoundId = id
	s.PlaybackSpeed = speed
	s.Looped = true
	s.Volume = 0
	s.Parent = SoundService
	return s
end
local function gui()
	if not (S.gui and S.gui.Parent) then
		local pg = player:FindFirstChild("PlayerGui")
		S.gui = pg and pg:FindFirstChild("DrownView")
	end
	return S.gui
end
-- shut: 0 open .. 1 black
local function ink(shut, dt)
	local g = gui()
	if not g then
		return
	end
	local on = shut > 0.004
	if g.Enabled ~= on then
		g.Enabled = on
	end
	if not on then
		if S.grade then
			S.grade.Enabled, S.blur.Enabled = false, false
		end
		return
	end
	if not S.grade then
		S.grade = Instance.new("ColorCorrectionEffect")
		S.grade.Name = "DrownGrade"
		S.grade.Parent = Lighting
		S.blur = Instance.new("BlurEffect")
		S.blur.Name = "DrownBlur"
		S.blur.Parent = Lighting
	end
	S.grade.Enabled, S.blur.Enabled = true, true
	S.grade.Saturation = -0.75 * shut
	S.grade.Contrast = 0.12 * shut
	S.blur.Size = 9 * shut * shut
	local root = g.Root
	local view = root.AbsoluteSize
	local whole = math.sqrt(view.X ^ 2 + view.Y ^ 2)
	-- the heart: quick to tighten, slow to let go, never faster than 2.3 a second
	S.beat = ((S.beat or 0) + dt * (1.1 + 1.2 * shut)) % 1
	local squeeze = math.exp(-5 * S.beat) * (1 - math.exp(-40 * S.beat)) * shut
	S.turn = (S.turn or 0) + dt * (2 + 5 * shut)
	for _, layer in root:GetChildren() do
		if layer:IsA("Frame") then
			local lag = layer:GetAttribute("Lag") or 1 -- (one layer comes in ahead of the other)
			local k = math.clamp(shut * lag, 0, 1)
			local open = 2.7 * (1 - k) ^ 1.25
			local d = whole * math.max(open - 0.16 * squeeze, 0)
			layer.Size = UDim2.fromOffset(d * 1.12, d)
			layer.Rotation = (layer:GetAttribute("Turn") or 1) * S.turn
			layer.Visible = open < 2.68
		end
	end
	root.BackgroundTransparency = 1 - math.clamp((shut - 0.86) / 0.13, 0, 1) ^ 2
end
-- deep = how far the camera is under the surface (studs, negative = over it), black = is it the black water
function M.Step(dt, deep, black)
	local under = deep > 0.05
	S.under += ((under and 1 or 0) - S.under) * (1 - math.exp(-dt * 9))
	local air = player:GetAttribute("EHAir")
	local dead = (player:GetAttribute("EHLifeState") or "Alive") ~= "Alive"
	local want = type(air) == "number" and 1 - air or 0
	want = want ^ 0.8 * 0.9
	if type(air) == "number" and air <= 0.01 then
		want = 1
	end
	if dead then -- the death screen has the picture now
		want = 0
	end
	S.shut += (want - S.shut) * (1 - math.exp(-dt * (want > S.shut and 5 or 2.2)))
	if want == 0 and S.shut < 0.004 then
		S.shut = 0
	end
	ink(S.shut, dt)
	-- the first breath after a long one held
	if type(air) == "number" and air < 0.6 then
		S.held = true
	end
	if S.held and not under and not dead then
		S.held = false
		Noise.Play("Inhale", nil, 0.9)
	elseif dead then
		S.held = false
	end
	if S.under > 0.01 then
		if not S.fog then
			S.fog = true
			S.reverb = SoundService.AmbientReverb
			SoundService.AmbientReverb = Enum.ReverbType.UnderWater
			S.deep = S.deep or loop(FX.SoundId("Rumble"), 0.32)
			S.bubbles = S.bubbles or loop(FX.SoundId("Gurgle"), 0.8)
			S.deep:Play()
			S.bubbles:Play()
		end
		local k = S.under
		Lighting.FogStart += ((black and 0 or 2) - Lighting.FogStart) * k
		Lighting.FogEnd += ((black and 13 or 70) - Lighting.FogEnd) * k
		Lighting.FogColor = Lighting.FogColor:Lerp(black and Color3.fromRGB(3, 4, 4) or Color3.fromRGB(12, 28, 28), k)
		S.deep.Volume = 0.55 * k
		S.bubbles.Volume = 0.35 * k
	elseif S.fog then
		S.fog = false
		SoundService.AmbientReverb = S.reverb or Enum.ReverbType.NoReverb
		S.deep:Stop()
		S.bubbles:Stop()
	end
	if type(air) == "number" and not dead then
		Fear.Near("drown", 8 + 45 * air, 0.3)
	end
end
function M.Clear()
	S.shut = 0
	ink(0, 0)
	for _, n in { "grade", "blur" } do
		if S[n] then
			S[n]:Destroy()
			S[n] = nil
		end
	end
	if S.fog then
		S.fog = false
		SoundService.AmbientReverb = S.reverb or Enum.ReverbType.NoReverb
	end
	for _, n in { "deep", "bubbles" } do
		if S[n] then
			S[n]:Destroy()
			S[n] = nil
		end
	end
end
return M
