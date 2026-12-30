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
--   Rails    (R105) nobody to be seen: the railing bends, piece after piece, up to where you work
--   Embrace  (R105) his fingers round the edge of a pillar. He goes round it as you do
--   Escort   (R105) under the floor, hand for hand with you
--   Still    (R106) he hangs on a pillar far off and only moves while you look away. Every run has this one
-- A run gets some of them, not all (Plan), so the second run is not the first one again. Tug (the winch) and Above (the breaker) come from the jobs.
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
Cues.Rails = {
	stages = { Drain = true, Outlet = true },
	seconds = 7,
	test = function(floor, q, v)
		if q.Y < 19 or q.Z > -53 or v.Magnitude > 1.5 or math.abs(q.X) > 126 then
			return nil
		end
		local at = floor.Model:GetAttribute("DrainAAt") or floor.Model:GetAttribute("DrainBAt")
		if floor._stage == "Drain" and at and workspace:GetServerTimeNow() - at < 8.6 then
			return nil
		end
		-- (at a wheel, both hands on it)
		local near = math.min(math.abs(math.abs(q.X) - 84), math.abs(math.abs(q.X) - 22))
		return near < 6 and Vector3.new(q.X, q.X > 0 and 1 or -1, 0) or nil
	end,
}
Cues.Embrace = {
	stages = { Cracks = true, Samples = true },
	seconds = 15,
	test = function(floor, q, v, look)
		if q.Y > 8 or v.Magnitude < 2 or q.Z > -90 then
			return nil
		end
		local best, score = nil :: Vector3?, 0.8
		for x = -132, 132, 24 do
			for z = -100, -268, -24 do
				local d = Vector3.new(x - q.X, 0, z - q.Z)
				local k = d.Magnitude > 17 and d.Magnitude < 31 and d.Unit:Dot(look) or 0
				if k > score and x > -36 and x ~= 36 and not floor.Lamped[x .. "," .. z] and not floor._marty.Walled(q, Vector3.new(x, 0, z)) then
					best, score = Vector3.new(x, 0, z), k
				end
			end
		end
		return best
	end,
}
Cues.Still = {
	stages = { Cracks = true, Breakers = true, Samples = true },
	seconds = 26,
	test = function(floor, q, v, look)
		if q.Y > 8 or v.Magnitude < 2 or q.Z > -84 or q.X < -30 or floor._marty.below < 14 then
			return nil
		end
		local best, score = nil :: Vector3?, 0.86
		for x = -12, 132, 24 do
			for z = -100, -292, -24 do
				local d = Vector3.new(x - q.X, 0, z - q.Z)
				local k = d.Magnitude > 36 and d.Magnitude < 58 and d.Unit:Dot(look) or 0
				if k > score and x ~= 36 and not floor.Lamped[x .. "," .. z] and not floor._marty.Walled(q, Vector3.new(x, 0, z)) then
					best, score = Vector3.new(x, 0, z), k
				end
			end
		end
		return best
	end,
}
Cues.Escort = {
	stages = { Pillars = true, Cracks = true, Breakers = true, Samples = true },
	seconds = 11,
	test = function(floor, q, v)
		return q.Y < 8 and v.Magnitude > 4 and q.Z < -96 and q.Z > -276 and math.abs(q.X) < 112 and floor._marty.below > 24 and Vector3.zero or nil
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
				if k > score and x > -36 and x ~= 36 and not floor._marty.Walled(q, Vector3.new(x, 0, z)) then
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
		if floor._breakerCount < 1 or q.Z > -278 or q.Y > 8 or q.X < -34 then
			return nil
		end
		return Vector3.new(q.X, q.X > 72 and 1 or -1, 0)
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
		if floor._cuePlan.Lamps and not floor._marty.cues.Lamps then
			return nil
		end
		return q.Y > 19 and q.Z < -52 and math.abs(math.abs(q.X) - 22) < 7 and Vector3.new(q.X > 0 and 22 or -22, 0, 0) or nil
	end,
}
M.Cues = Cues
local ORDER = { "Ring", "Rails", "Hop", "Cork", "Still", "Embrace", "Escort", "Shadow", "Arches", "Under", "Lamps", "Wheel" }
-- two of each line, drawn when the floor is made
local DRAW = { { 2, "Ring", "Hop", "Rails" }, { 2, "Cork", "Embrace", "Escort" }, { 1, "Still" }, { 1, "Shadow", "Arches" }, { 2, "Under", "Lamps", "Wheel" } }
function M.Plan(rng: Random): { [string]: boolean }
	local plan = {}
	for _, line in DRAW do
		local left = { table.unpack(line, 2) }
		for _ = 1, line[1] do
			plan[table.remove(left, rng:NextInteger(1, #left))] = true
		end
	end
	return plan
end

function M.Step(floor: any)
	local marty = floor._marty
	marty.cues = marty.cues or {}
	if marty:Busy() then
		return
	end
	local off = floor.Off
	for _, id in ORDER do
		local c = Cues[id]
		if floor._cuePlan[id] and c.stages[floor._stage] and not marty.cues[id] then
			for _, p in floor:_Crew() do
				local r = rootOf(p)
				if r and p:GetAttribute("EHMartyKillAt") == nil then
					local look = Vector3.new(r.CFrame.LookVector.X, 0, r.CFrame.LookVector.Z)
					local v = r.AssemblyLinearVelocity
					local at = c.test(floor, r.Position - off, Vector3.new(v.X, 0, v.Z), look.Magnitude > 0.1 and look.Unit or Vector3.zAxis)
					if at and marty:Scare(id, at, c.seconds, p.UserId) then
						marty.cues[id] = true
						return
					end
				end
			end
		end
	end
end
return M
