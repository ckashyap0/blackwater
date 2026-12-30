--!nonstrict
-- THE MACHINES OF FLOOR 2 THAT MOVE (R105): the winch and what hangs on it, the pumps' wheels. Client only; the server's attributes are the truth
-- (ClogStep, TugAt, ClogAt, Pump1At..). ClearwellController runs it.
local Shared = game.ReplicatedStorage.Game.Shared
local Config = require(Shared.Config.Level2)
local Refs = require(Shared.Utilities.FloorRefs)
local FX = require(Shared.Utilities.SetPieceFX)
local M = {}
M.__index = M
local LOW, HIGH = -4, 3.9 -- the clog's middle over the tank floor's 0: out of sight, and all the way up
function M.New(floor, off)
	local self = setmetatable({ floor = floor, off = off, y = LOW, v = 0, turn = 0, wheels = {} }, M)
	local w, c = Refs.Find(floor, "Winch"), Refs.Find(floor, "Clog")
	if w and c then
		self.winch, self.winch0, self.clog, self.clog0 = w, w:GetPivot(), c, c:GetPivot()
		local r = Instance.new("Part")
		r.Name = "WinchRope"
		r.Shape = Enum.PartType.Cylinder
		r.Color, r.Material = Color3.fromHex("9c8c68"), Enum.Material.Fabric
		r.Anchored, r.CanCollide, r.CanQuery, r.CanTouch, r.CastShadow = true, false, false, false, false
		r.Parent = workspace
		self.rope = r
	end
	for i = 1, Config.Pumps do
		local f = Refs.Find(floor, "Flywheel" .. i)
		if f then
			self.wheels[i] = { m = f, base = f:GetPivot(), a = 0, w = 0 }
		end
	end
	return self
end
local function sound(id, at, vol, speed)
	local a = Instance.new("Attachment")
	a.Parent = workspace.Terrain
	a.WorldPosition = at
	local s = Instance.new("Sound")
	s.SoundId, s.Volume, s.PlaybackSpeed, s.RollOffMinDistance, s.RollOffMaxDistance = id, vol, speed, 10, 110
	s.Parent = a
	s:Play()
	game:GetService("Debris"):AddItem(a, 4)
end
function M:Step(dt)
	local floor, t = self.floor, workspace:GetServerTimeNow()
	if self.winch then
		local step = floor:GetAttribute("ClogStep") or 0
		local tug = floor:GetAttribute("TugAt")
		local want = LOW + (HIGH - LOW) * step / Config.WinchTurns
		local rate = 2.4
		if tug and t - tug < 1.6 then
			want, rate = LOW - 1.5, 16 -- it is dragged down, all at once
		end
		-- a load on a rope: it follows, it does not jump
		local gap = want - self.y
		local target = math.clamp(gap * 3, -rate * 1.6, rate)
		self.v += (target - self.v) * (1 - math.exp(-dt * (rate > 5 and 22 or 7)))
		self.y += self.v * dt
		self.turn += self.v * dt / 0.36
		if math.abs(self.v) > 0.01 or not self.placed then
			self.placed = true
			self.winch:PivotTo(self.winch0 * CFrame.Angles(self.turn, 0, 0))
			local sway = math.sin(os.clock() * 1.7) * 0.05 * math.clamp((self.y + 1) / 3, 0, 1)
			self.clog:PivotTo(CFrame.new(self.clog0.X, self.off.Y + self.y, self.clog0.Z) * CFrame.Angles(sway, self.y * 0.35, sway * 0.7) * self.clog0.Rotation)
			local top, low = self.off.Y + 6.45, self.off.Y + self.y + 2.1
			self.rope.Size = Vector3.new(math.max(top - low, 0.05), 0.12, 0.12)
			self.rope.CFrame = CFrame.new(self.clog0.X, (top + low) / 2, self.clog0.Z) * CFrame.Angles(0, 0, math.pi / 2)
		end
		local above = self.y > 0.9
		if above ~= self.above then
			if self.above ~= nil then
				sound(Config.Sounds.splash, Vector3.new(self.clog0.X, self.off.Y + 2, self.clog0.Z), 0.8, 1.2)
			end
			self.above = above
			if above then
				self.drip = FX.Burst(self.clog:FindFirstChild("Silt"), "Drip", nil, { Rate = 34 })
			elseif self.drip then
				self.drip()
				self.drip = nil
			end
		end
	end
	for i, e in self.wheels do
		local at = floor:GetAttribute("Pump" .. i .. "At")
		local hush = floor:GetAttribute("HushAt")
		local on = at and t > at and not (hush and t > hush and t < hush + 4.7)
		e.w += ((on and 17 or 0) - e.w) * (1 - math.exp(-dt * (on and 0.9 or 5)))
		if e.w > 0.02 then
			e.a = (e.a + e.w * dt) % (math.pi * 2)
			e.m:PivotTo(e.base * CFrame.Angles(0, 0, e.a))
		end
	end
end
function M:Destroy()
	if self.rope then
		self.rope:Destroy()
	end
	if self.drip then
		self.drip()
	end
end
return M
