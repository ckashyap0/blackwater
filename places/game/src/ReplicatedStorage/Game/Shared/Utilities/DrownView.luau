--!nonstrict
-- UNDER BLACK WATER (R102), this player's screen and ears. Client only; Controllers.ClearwellController calls Step.
--   EHAir on the player (1 .. 0, nil = full) is the server's word for the breath that is left (Floors.Level2Floor).
--   The screen closes in on you from all sides as it runs out (StarterGui.DrownView, authored) and opens again in air.
--   Under the surface the light stops a few studs away and the world goes dull. No flashes.
local Lighting = game:GetService("Lighting")
local SoundService = game:GetService("SoundService")
local Players = game:GetService("Players")
local Shared = game.ReplicatedStorage.Game.Shared
local FX = require(Shared.Utilities.SetPieceFX)
local Fear = require(Shared.Utilities.FearPulse)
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
local function iris(shut)
	local g = gui()
	if not g then
		return
	end
	g.Enabled = shut > 0.004
	if not g.Enabled then
		return
	end
	local root = g.Root
	local view = root.AbsoluteSize
	local whole = math.sqrt(view.X ^ 2 + view.Y ^ 2)
	local breath = 1 + 0.025 * math.sin(os.clock() * 2.1)
	for _, ring in root:GetChildren() do
		if ring:IsA("Frame") then
			local d = math.max(whole * (1 - shut) * (ring:GetAttribute("Scale") or 1) * breath, 0)
			ring.Size = UDim2.fromOffset(d, d * 0.86)
			ring.UIStroke.Thickness = whole
		end
	end
	root.BackgroundTransparency = 1 - math.clamp((shut - 0.9) / 0.1, 0, 1)
end
-- deep = how far the camera is under the surface (studs, negative = over it), black = is it the black water
function M.Step(dt, deep, black)
	local under = deep > 0.05
	S.under += ((under and 1 or 0) - S.under) * (1 - math.exp(-dt * 9))
	local air = player:GetAttribute("EHAir")
	local dead = (player:GetAttribute("EHLifeState") or "Alive") ~= "Alive"
	local want = type(air) == "number" and 1 - air or 0
	want = want ^ 0.85 * 0.94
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
	iris(S.shut)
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
	iris(0)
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
