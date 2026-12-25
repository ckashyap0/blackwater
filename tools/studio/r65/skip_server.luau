-- Studio Play, Server. The vote count of ElevatorService on a throwaway copy with a made-up crew (tables, no real players).
local S = game.ServerScriptService.GameServer.Services
local c = S.ElevatorService:Clone()
c.Name = "R65Copy"
c.Parent = S
local ok, Service = pcall(require, c)
c:Destroy()
if not ok then return "require failed: " .. tostring(Service) end
local out, bad = {}, 0
local function check(name, got, want)
	if got ~= want then bad += 1 end
	table.insert(out, (got == want and "ok   " or "FAIL ") .. name .. ": " .. tostring(got) .. (got == want and "" or " (wanted " .. tostring(want) .. ")"))
end
local function crew(n)
	local cabin = Instance.new("Model")
	local parts, plrs = {}, {}
	for i = 1, n do
		parts[tostring(i)] = { connectionState = "Connected" }
		local at = { EHCharacterEpoch = 7 }
		plrs[i] = { UserId = i, GetAttribute = function(_, k) return at[k] end, SetAttribute = function(_, k, v) at[k] = v end }
	end
	local snap = { runId = "run1", phase = "Intro", participants = parts }
	local self = setmetatable({ _active = true, _cabin = cabin, _elapsed = 10, _skipVotes = {}, _skipped = false, _runs = { GetSnapshot = function() return snap end } }, { __index = Service })
	local function line() return tostring(cabin:GetAttribute("SkipVotes")) .. "/" .. tostring(cabin:GetAttribute("SkipCrew")) .. (self._skipped and " skipped" or "") end
	return self, plrs, snap, line
end
do
	local s, p, snap, line = crew(1)
	s:_SkipTally(snap) check("alone, no vote", line(), "0/1")
	s:SkipIntro(p[1], "run1", 7) check("alone, one press", line(), "1/1 skipped")
	check("lands at the start of the fade", s._elapsed, 24)
	check("press after the skip is refused", (s:SkipIntro(p[1], "run1", 7)), false)
end
do
	local s, p, _, line = crew(2)
	s:SkipIntro(p[1], "run1", 7) check("two, one vote", line(), "1/2")
	s:SkipIntro(p[1], "run1", 7) check("two, same player twice", line(), "1/2")
	check("clock untouched", s._elapsed, 10)
	s:SkipIntro(p[2], "run1", 7) check("two, both", line(), "2/2 skipped")
end
do
	local s, p, snap, line = crew(4)
	for i = 1, 3 do s:SkipIntro(p[i], "run1", 7) end
	check("four, three votes", line(), "3/4")
	snap.participants["1"].connectionState = "Disconnected" s:_SkipTally(snap) check("a voter leaves", line(), "2/3")
	snap.participants["1"].connectionState = "Connected" s:_SkipTally(snap) check("and comes back", line(), "3/4")
	snap.participants["5"] = { connectionState = "Connected" } s:_SkipTally(snap) check("someone joins", line(), "3/5")
	snap.participants["5"] = nil
	snap.participants["4"].connectionState = "Disconnected" s:_SkipTally(snap) check("the only one without a vote leaves", line(), "3/3 skipped")
end
do
	local s, p, snap, line = crew(4)
	for i = 1, 3 do s:SkipIntro(p[i], "run1", 7) end
	s._elapsed = 24.4
	check("vote in the last second is refused", (s:SkipIntro(p[4], "run1", 7)), false)
	snap.participants["4"].connectionState = "Disconnected" s:_SkipTally(snap)
	check("non-voter leaves in the last second, no jump", s._elapsed .. " " .. line(), "24.4 3/3")
end
do
	local s, p, snap = crew(2)
	check("wrong run", (s:SkipIntro(p[1], "other", 7)), false)
	check("old character", (s:SkipIntro(p[1], "run1", 3)), false)
	check("not in the crew", (s:SkipIntro({ UserId = 99, GetAttribute = function() return 7 end }, "run1", 7)), false)
	check("junk arguments", (s:SkipIntro(p[1], {}, "x")), false)
	snap.phase = "Playing" check("after the ride", (s:SkipIntro(p[1], "run1", 7)), false)
	check("none of these counted", next(s._skipVotes) == nil, true)
end
do
	local s, p, snap, line = crew(1)
	s._boarding = true
	local _, why = s:SkipIntro(p[1], "run1", 7)
	check("vote while boarding is kept", tostring(why) .. " " .. tostring(s._skipped), "Queued false")
	s._boarding = false s:_SkipTally(snap) check("and counts when the ride starts", line(), "1/1 skipped")
end
return (bad == 0 and "ALL OK " or bad .. " FAILED of ") .. #out .. "\n" .. table.concat(out, "\n")
