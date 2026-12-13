--!strict
-- LEVEL 2: THE CLEARWELL, client side (R49). Presentation only: the floor's own fog, grade and specular
-- (Config.Level2.Lighting) eased in while a Level 2 floor is loaded, and the station's values put back after.
-- Everything else on Floor 2 (beats, flood, black water, cuts) runs on the shared controllers.
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local Shared = game.ReplicatedStorage.Game.Shared
local Scope = require(Shared.Utilities.CleanupScope)
local Config = require(Shared.Config.Level2)

type Base = {
	FogStart: number,
	FogEnd: number,
	FogColor: Color3,
	Spec: number,
	Grade: ColorCorrectionEffect?,
	Contrast: number,
	Saturation: number,
	Tint: Color3,
}

local Controller = {}
Controller.__index = Controller

function Controller.new(player: Player)
	return setmetatable({
		Name = "ClearwellController",
		Dependencies = {},
		_player = player,
		_scope = nil :: any,
		_floor = nil :: Model?,
		_base = nil :: Base?,
		_k = 0,
		_warned = false,
	}, Controller)
end

function Controller:Init()
	self._scope = Scope.new()
end

local function findFloor(): Model?
	local rt = workspace:FindFirstChild("Runtime")
	local env = rt and rt:FindFirstChild("DescentEnvironment")
	if not env then
		return nil
	end
	for _, m in env:GetChildren() do
		if m:IsA("Model") and m:GetAttribute("EncounterId") == "Level2" then
			return m
		end
	end
	return nil
end

function Controller:_Floor(): Model?
	local f = self._floor
	if f and f.Parent and f:GetAttribute("EncounterId") == "Level2" then
		return f
	end
	self._floor = findFloor()
	return self._floor
end

function Controller:_Capture()
	local g = Lighting:FindFirstChild("BlackwaterGrade")
	local grade = if g and g:IsA("ColorCorrectionEffect") then g else nil
	self._base = {
		FogStart = Lighting.FogStart,
		FogEnd = Lighting.FogEnd,
		FogColor = Lighting.FogColor,
		Spec = Lighting.EnvironmentSpecularScale,
		Grade = grade,
		Contrast = grade and grade.Contrast or 0,
		Saturation = grade and grade.Saturation or 0,
		Tint = grade and grade.TintColor or Color3.new(1, 1, 1),
	}
end

function Controller:_Apply(k: number)
	local b: Base? = self._base
	if not b then
		return
	end
	local L = Config.Lighting
	Lighting.FogStart = b.FogStart + (L.FogStart - b.FogStart) * k
	Lighting.FogEnd = b.FogEnd + (L.FogEnd - b.FogEnd) * k
	Lighting.FogColor = b.FogColor:Lerp(L.FogColor, k)
	Lighting.EnvironmentSpecularScale = b.Spec + (L.EnvironmentSpecularScale - b.Spec) * k
	local g = b.Grade
	if g and g.Parent then
		g.Contrast = b.Contrast + (L.Grade.Contrast - b.Contrast) * k
		g.Saturation = b.Saturation + (L.Grade.Saturation - b.Saturation) * k
		g.TintColor = b.Tint:Lerp(L.Grade.TintColor, k)
	end
end

function Controller:_Step(dt: number)
	local on = self:_Floor() ~= nil
	if on and not self._base then
		self:_Capture()
	end
	if not self._base then
		return
	end
	local step = math.min(dt, 1 / 20) / math.max(Config.Lighting.Fade, 0.05)
	self._k = math.clamp(self._k + (if on then step else -step), 0, 1)
	local u = self._k * self._k * (3 - 2 * self._k)
	self:_Apply(u)
	if not on and self._k <= 0 then
		self._base = nil -- back to the station's own values, captured fresh next time
	end
end

function Controller:Start()
	if Shared.Parent and Shared.Parent:GetAttribute("PlaceRole") == "Lobby" then
		return
	end
	self._scope:Add(RunService.RenderStepped:Connect(function(dt)
		local ok, err = pcall(self._Step, self, dt)
		if not ok and not self._warned then
			self._warned = true
			warn("[ElevatorHorror] Level 2 client: " .. tostring(err))
		end
	end))
end

function Controller:Destroy()
	if self._base then
		self:_Apply(0)
		self._base = nil
	end
	if self._scope then
		self._scope:Destroy()
	end
end

return Controller
