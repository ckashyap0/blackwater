--!strict
-- THE TIMELINE OF FLOOR 2 (R108, Ryan: 'must be unique', and his list of eighteen moments). Nothing is drawn by chance any more: every moment has its one place
-- in the run, comes once, for the whole crew at the same second, and no two are alike. Four screams, two hunts, and the hunts are not the same hunt.
--    0:00  Slap     the intercom is answered: drops, and one heavy wet hand on the glass over your head        here
--    0:45  (passer) first drain valve: somebody walks under the water, and snaps his head up               client, DrainAAt / DrainBAt
--    1:45  Rails    second valve: the railing bends towards your hands, finger marks come as you crank             here
--    3:00  Rain     SCREAM 1. It rains upwards; he drops off a pillar onto the beam behind you                     here
--    4:15  HUNT 1   'Roof': up the pillars, along the ceiling, down on top of you (Floors.MartyF2)                 the last lamp
--    5:45  Crack    something races up and down inside the hollow pillar; a hand comes out of the split            here
--    7:00  Shower   the lights are out; he goes over the stall and down the drain                                  here
--    8:00  Glass    a man made of water sprints at you and bursts in your face                                     here
--    9:00  Above    the last gate is thrown up, and something runs over the roof                                   its job
--    9:45  Tug      SCREAM 2. The winch                                                                            its job
--   10:30  Shot     SCREAM 3. Off two pillars and past your shoulder; your torch goes                              here
--   11:30  HUNT 2   'Flood': the water comes up over the floor and he is under it                                  the second sample
--   12:30  (test)   lights, glass behind your ear, wet prints                                                      client, TestedAt
--   13:15  (hush)   steps that stop at your neck                                                                   client, HushAt
--   14:00  Stair    a hand on the step under your boots                                                            here
--   14:45  Mirror   your reflection turns the wheel too                                                            here
--   15:30  (rise)   nearer with every turn; then he hits the rail                                                  client, F2Near / DoorAt
--   16:15  (come)   SCREAM 4. The lamps burst behind you, he drops as the doors shut                               Floors.MartyF2
-- test(floor, q, v, look) -> where, or nil. q = that player, in-game coordinates. The pictures: Utilities.F2Beats (scenes) and F2Scares (paths).
local Config = require(game.ReplicatedStorage.Game.Shared.Config.Level2) :: any
local NoPool = Config.NoPool
local function pool(x: number, z: number): boolean
	return math.abs(x) <= 120 and z <= -88 and z >= -280 and NoPool[x .. "," .. z] == nil
end
local M = {}
M.__index = M
local function rootOf(p: any): BasePart?
	local c = p.Character
	return c and c:FindFirstChild("HumanoidRootPart")
end
local function since(floor: any, name: string): number
	local at = floor.Model:GetAttribute(name)
	return at and workspace:GetServerTimeNow() - at or -1
end
local V = Vector3.new
type Cue = { stages: { [string]: boolean }, seconds: number, now: boolean?, test: (any, Vector3, Vector3, Vector3) -> Vector3? }
local Cues = {} :: { [string]: Cue }
Cues.Slap = {
	stages = { Drain = true },
	seconds = 3,
	now = true,
	test = function(floor)
		return since(floor, "AnsweredAt") > 0.05 and V(7.6, 36, -26.2) or nil
	end,
}
-- the second wheel, from its first turn. x = the wheel, y = the way the bending comes from
Cues.Rails = {
	stages = { Drain = true, Pillars = true },
	seconds = 5,
	now = true,
	test = function(floor)
		local d = floor._drains
		for k, x in { A = -84, B = 84 } do
			local other = k == "A" and "B" or "A"
			if d[other] and since(floor, "Drain" .. other .. "At") > 1 and (d[k] or floor:_StepOf("BW2Drain" .. k) >= 1) then
				return V(x, x > 0 and 1 or -1, 0)
			end
		end
		return nil
	end,
}
-- a pillar in front of you, bare, with nothing between
local function pillarAhead(floor: any, q: Vector3, look: Vector3, near: number, far: number): Vector3?
	local best, score = nil :: Vector3?, 0.55
	for x = -12, 132, 24 do
		for z = -100, -292, -24 do
			local p = V(x, 0, z)
			local d = V(x - q.X, 0, z - q.Z)
			local k = d.Magnitude > near and d.Magnitude < far and d.Unit:Dot(look) or 0
			if k > score and x ~= 36 and not floor.Lamped[x .. "," .. z] and not floor._marty.Walled(q, p) then
				best, score = p, k
			end
		end
	end
	return best
end
Cues.Rain = {
	stages = { Pillars = true },
	seconds = 8.5,
	test = function(floor, q, _, look)
		if floor._pillarCount < 2 or floor._pillarCount > 3 or q.Y > 8 or q.X < -20 or q.Z > -90 then
			return nil
		end
		return pillarAhead(floor, q, look, 11, 27)
	end,
}
-- the second pillar you bring a clamp to. The hand comes when you are at it (Level2Floor sets F2CrackAt)
Cues.Crack = {
	stages = { Cracks = true },
	seconds = 7,
	test = function(floor, q)
		if floor._crackCount < 1 or q.Y > 8 then
			return nil
		end
		for i = 1, 3 do
			if not floor._cracks[i] and floor:_StepOf("BW2Crack" .. i) == 0 and floor._clampsHeld > 0 then
				local at = floor._crackSpot[i]
				if (V(at.X, 0, at.Z) - V(q.X, 0, q.Z)).Magnitude < 15 then
					floor._crackNow = i
					return at
				end
			end
		end
		return nil
	end,
}
Cues.Shower = {
	stages = { Chlorine = true, Breakers = true },
	seconds = 4.5,
	now = true,
	test = function(floor)
		return since(floor, "ChlorDarkAt") > 2.5 and V(158.5, 0, -153.1) or nil
	end,
}
-- you carry the wheel: out of a pool ahead of you
Cues.Glass = {
	stages = { Breakers = true },
	seconds = 9,
	test = function(floor, q, _, look)
		if not floor._wheel or q.Y > 8 or q.Z > -88 then
			return nil
		end
		local best, score = nil :: Vector3?, 0.62
		for x = -120, 120, 24 do
			for z = -88, -280, -24 do
				local d = V(x - q.X, 0, z - q.Z)
				local k = d.Magnitude > 24 and d.Magnitude < 46 and pool(x, z) and d.Unit:Dot(look) or 0
				if k > score and floor._marty:_Clear(V(x, 2.3, z), V(q.X, 2.3, q.Z)) then
					best, score = V(x, 0, z), k
				end
			end
		end
		return best
	end,
}
-- on your way to the first sample. The way he flies is worked out from here and from where you stand (F2Scares.Shot)
Cues.Shot = {
	stages = { Samples = true },
	seconds = 3,
	test = function(floor, q, v, look)
		if not floor._bottles or floor._sampleCount > 1 or q.Y > 8 or q.X < -30 or q.Z > -92 or q.Z < -300 or v.Magnitude < 4 then
			return nil
		end
		local at = pillarAhead(floor, q, look, 12, 30)
		local bare = floor.Model:GetAttribute("F2Lamped")
		return at and M.Scares.Build("Shot", at, 2, q, bare) and at or nil
	end,
}
-- the last one on the stairs
Cues.Stair = {
	stages = { Climb = true },
	seconds = 3,
	now = true,
	test = function(_, q)
		return math.abs(q.X + 142) < 3.4 and q.Z > -80 and q.Z < -66 and q.Y > 9 and q.Y < 21 and V(q.X, 0, q.Z) or nil
	end,
}
-- hands on an outlet wheel
Cues.Mirror = {
	stages = { Outlet = true },
	seconds = 5,
	now = true,
	test = function(floor)
		for k, x in { A = -22, B = 22 } do
			local t = floor._outletPart[k]
			if t and t:GetAttribute("EHInUseBy") ~= nil then
				return V(x, 0, 0)
			end
		end
		return nil
	end,
}
M.Cues = Cues
M.Scares = require(game.ReplicatedStorage.Game.Shared.Utilities.F2Scares) :: any
M.Order = { "Slap", "Rails", "Rain", "Crack", "Shower", "Glass", "Shot", "Stair", "Mirror" }

function M.Step(floor: any)
	local marty = floor._marty
	marty.cues = marty.cues or {}
	if marty:Busy() then
		return
	end
	local off = floor.Off
	for _, id in M.Order do
		local c = Cues[id]
		if c.stages[floor._stage] and not marty.cues[id] then
			for _, p in floor:_Crew() do
				local r = rootOf(p)
				if r and p:GetAttribute("EHMartyKillAt") == nil then
					local look = V(r.CFrame.LookVector.X, 0, r.CFrame.LookVector.Z)
					local v = r.AssemblyLinearVelocity
					local q = r.Position - off
					local at = c.test(floor, q, V(v.X, 0, v.Z), look.Magnitude > 0.1 and look.Unit or Vector3.zAxis)
					if at and marty:Scare(id, at, c.seconds, p.UserId, c.now, q) then
						marty.cues[id] = true
						return
					end
				end
			end
		end
	end
end
return M
