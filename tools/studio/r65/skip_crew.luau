-- Studio Play, Client. A made-up crew on this client's own copy of the cabin, timed on the ride clock. Run it before the ride starts.
-- {ride second, votes, crew, this player has voted}
task.spawn(function()
	local plr = game.Players.LocalPlayer
	local function cabin()
		local r = workspace:FindFirstChild("Runtime")
		r = r and r:FindFirstChild("DescentEnvironment")
		return r and r:FindFirstChild("Elevator")
	end
	local steps = {
		{ 8.5, 0, 4 }, { 10.5, 1, 4 }, { 12, 2, 4 }, { 13.5, 2, 3 }, { 15, 1, 2 }, { 16.5, 0, 1 }, { 18, 1, 2 },
		{ 19.5, 2, 4, true }, { 21, 3, 4 }, { 22, 2, 4 }, { 22.05, 2, 3 }, { 22.1, 3, 4 }, { 24.3, 4, 4 },
	}
	for _, s in steps do
		repeat task.wait() until cabin() and cabin():GetAttribute("IntroStarted") and (cabin():GetAttribute("IntroElapsed") or 0) >= s[1] - .001
		local c = cabin()
		c:SetAttribute("SkipVotes", s[2])
		c:SetAttribute("SkipCrew", s[3])
		if s[4] then plr:SetAttribute("EHSkippedIntro", c:GetAttribute("IntroRunId")) end
	end
end)
return "crew armed"
