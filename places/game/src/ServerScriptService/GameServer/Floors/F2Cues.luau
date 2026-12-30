--!strict
-- WHEN EACH SET PIECE OF FLOOR 2 PLAYS (R104, from Ryan's own list). Every one of them once a run, for the whole crew, and only when somebody
-- stands where it can be seen. The pictures are Utilities.F2Scares; the ban on two at once is Floors.MartyF2 (Scare, Busy).
--   Ring     he drops down the gallery wall, snatches a life ring and goes over the rail with it
--   Hop      between the two drains he leaps from pillar to pillar beside the gallery, keeping up with you
--   Cork     round and round a pillar, down to the floor, and away between the others
--   Shadow   a light behind him: his shadow, the size of the wall, runs over the arches
--   Arches   he throws himself from arch to arch along the end wall, and over your head
--   Under    you jog over the open grating; he is under it, in time with you
--   Lamps    he comes along the wall at you, over the lamps, and each one bursts
--   Wheel    your hands are on the outlet wheel: he comes across the water straight at you, up to the rail
local M = {}
M.__index = M
local function rootOf(p: any): BasePart?
	local c = p.Character
	return c and c:FindFirstChild("HumanoidRootPart")
end
local Cues = {} :: { [string]: { stages: { [string]: boolean }, seconds: number, test: (any, Vector3, Vector3, Vector3) -> Vector3? } }
Cues.Ring = {
	stages = { Drain = true },
	seconds = 3.2,
	test = function(_, q, v)
		if q.Y < 19 or math.abs(q.X) > 60 or math.abs(v.X) < 2 then
			return nil
		end
		local s = v.X > 0 and 1 or -1
		local gap = 46 * s - q.X
		return gap * s > 13 and gap * s < 28 and Vector3.new(46 * s, 0, 0) or nil
	end,
}
Cues.Hop = {
	stages = { Drain = true },
	seconds = 5,
	test = function(floor, q, v)
		local at = floor.Model:GetAttribute("DrainAAt") or floor.Model:GetAttribute("DrainBAt")
		if not at or workspace:GetServerTimeNow() - at < 8.6 or q.Y < 19 or math.abs(q.X) > 78 or math.abs(v.X) < 2 then
			return nil
		end
		return Vector3.new(q.X, v.X > 0 and 1 or -1, 0)
	end,
}
Cues.Cork = {
	stages = { Pillars = true },
	seconds = 5,
	test = function(floor, q, v, look)
		if q.Y > 8 or q.Z > -80 or v.Magnitude < 2 or floor._marty.below < 6 then
			return nil
		end
		local best, score = nil :: Vector3?, 0.86
		for x = -132, 132, 24 do
			for z = -100, -292, -24 do
				local d = Vector3.new(x - q.X, 0, z - q.Z)
				local k = d.Magnitude > 24 and d.Magnitude < 42 and d.Unit:Dot(look) or 0
				if k > score and math.abs(x) ~= 36 and not floor._marty.Walled(q, Vector3.new(x, 0, z)) then
					best, score = Vector3.new(x, 0, z), k
				end
			end
		end
		return best
	end,
}
Cues.Shadow = {
	stages = { Breakers = true },
	seconds = 5,
	test = function(_, q, _, look)
		return q.X > 44 and q.X < 150 and q.Z < -176 and q.Z > -262 and q.Y < 8 and look.Z < -0.35 and Vector3.new(96, 0, 0) or nil
	end,
}
Cues.Arches = {
	stages = { Breakers = true },
	seconds = 5,
	test = function(floor, q)
		if floor._breakerCount < 1 or q.Z > -278 or q.Y > 8 then
			return nil
		end
		return Vector3.new(q.X, q.X > 10 and 1 or -1, 0)
	end,
}
Cues.Under = {
	stages = { Climb = true, Outlet = true },
	seconds = 5,
	test = function(_, q, v)
		return q.Y > 19 and q.X > -122 and q.X < -84 and v.X > 3 and Vector3.new(q.X, 0, 0) or nil
	end,
}
Cues.Lamps = {
	stages = { Outlet = true },
	seconds = 4.4,
	test = function(_, q)
		return q.Y > 19 and math.abs(q.X) < 42 and q.Z < -50 and Vector3.new(q.X, 0, 0) or nil
	end,
}
Cues.Wheel = {
	stages = { Outlet = true },
	seconds = 5,
	test = function(floor, q)
		if not floor._marty.cues.Lamps then
			return nil
		end
		return q.Y > 19 and q.Z < -52 and math.abs(math.abs(q.X) - 22) < 7 and Vector3.new(q.X > 0 and 22 or -22, 0, 0) or nil
	end,
}
M.Cues = Cues
local ORDER = { "Ring", "Hop", "Cork", "Shadow", "Arches", "Under", "Lamps", "Wheel" }

function M.Step(floor: any)
	local marty = floor._marty
	marty.cues = marty.cues or {}
	if marty:Busy() then
		return
	end
	local off = floor.Off
	for _, id in ORDER do
		local c = Cues[id]
		if c.stages[floor._stage] and not marty.cues[id] then
			for _, p in floor:_Crew() do
				local r = rootOf(p)
				if r and p:GetAttribute("EHMartyKillAt") == nil then
					local look = Vector3.new(r.CFrame.LookVector.X, 0, r.CFrame.LookVector.Z)
					local v = r.AssemblyLinearVelocity
					local at = c.test(floor, r.Position - off, Vector3.new(v.X, 0, v.Z), look.Magnitude > 0.1 and look.Unit or Vector3.zAxis)
					if at and marty:Scare(id, at, c.seconds) then
						marty.cues[id] = true
						return
					end
				end
			end
		end
	end
end
return M
