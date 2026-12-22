--!strict
-- Level 5 only. All source recordings are ProSoundEffects assets already used by BlackWater.
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")
local ContentProvider = game:GetService("ContentProvider")
local cues = {
	-- delay, asset, gain, speed, hold, release
	-- (Dec 22, Ryan: 'make sure sounds look good') each hit is built the way a startle works: a hush first, then everything on
	-- the same instant - a sub you feel, a hard metal edge, a rough animal voice on top - and a short dark tail.
	Peek = {
		{0, 9113551901, .62, .62, .5, .6}, -- sub thump
		{0, 9116887596, .5, .81, .32, .5}, -- tank wall flexing
		{0, 9047014318, .34, .92, 1.1, 1.0}, -- strings, held under the stare
		{.05, 9113973119, .5, .62, .7, .6}, -- a rasp, close
	},
	LiftHush = {
		{0, 9039693361, .3, .9, .5, .12}, -- the air is drawn out of the cabin, cut dead at the hit
	},
	Lift = {
		{0, 9113551901, .95, .55, .6, .7}, -- sub thump
		{0, 9120188288, .72, .7, .4, .6}, -- hard metal edge
		{0, 9125474863, .62, .74, .55, .3}, -- the voice, pitched down
		{.02, 9125474229, .42, .86, .4, .3}, -- a second, rougher one across it
		{0, 9047014318, .42, .86, 1.0, .9},
	},
	LiftOut = {
		{0, 9039693523, .42, 1.25, .5, .35}, -- a rush of air as he goes
		{.1, 9116887596, .3, .5, .4, .8}, -- the cabin settling
	},
	Spook = {
		{0, 9116887596, .56, .95, .28, .45},
		{.06, 9116893799, .35, .78, .22, .27},
	},
}
-- (Dec 22) the sounds are real Sound objects made once, loaded before anyone reaches the lift and kept: a Sound made at the
-- moment of the scare was still downloading, so the hit was silent
local bank: {[any]: Sound} = {}
local function make(row: {number}): Sound
	local sound = Instance.new("Sound")
	sound.Name = "BW5_Scare"
	sound.SoundId = "rbxassetid://" .. row[2]
	sound.Volume = row[3]
	sound.PlaybackSpeed = row[4]
	sound.Parent = SoundService
	return sound
end
local function layer(row: {number})
	local sound = bank[row]
	if not sound or not sound.Parent then sound = make(row); bank[row] = sound end
	sound:SetAttribute("Run", (sound:GetAttribute("Run") or 0) + 1)
	local run = sound:GetAttribute("Run")
	sound.Volume = row[3]
	sound.TimePosition = 0
	sound:Play()
	task.delay(row[5], function()
		if sound.Parent and sound:GetAttribute("Run") == run then
			TweenService:Create(sound, TweenInfo.new(row[6], Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Volume = 0}):Play()
			task.wait(row[6] + .05)
			if sound:GetAttribute("Run") == run then sound:Stop() end
		end
	end)
end

local Audio = {}
function Audio.Play(cue: "Peek" | "Lift" | "LiftHush" | "LiftOut" | "Spook")
	for _, row in cues[cue] do
		if row[1] == 0 then layer(row) else task.delay(row[1], layer, row) end
	end
end

function Audio.OnFive()
	local runtime = workspace:FindFirstChild("Runtime")
	local env = runtime and runtime:FindFirstChild("DescentEnvironment")
	if env then
		for _, floor in env:GetChildren() do
			if floor:GetAttribute("EncounterId") == "Level5" and floor:GetAttribute("TaskActive") then return true end
		end
	end
	return false
end

if game:GetService("RunService"):IsClient() then
	task.spawn(function()
		for _, rows in cues do for _, row in rows do bank[row] = make(row) end end
		-- a dropped connection must not leave a scare silent: ask again for whatever has not arrived
		for try = 1, 12 do
			local left = {}
			for _, sound in bank do if not sound.IsLoaded then table.insert(left, sound) end end
			if #left == 0 then break end
			pcall(function() ContentProvider:PreloadAsync(left) end)
			task.wait(math.min(2 * try, 15))
			for _, sound in left do
				if not sound.IsLoaded and not sound.IsPlaying then local id = sound.SoundId; sound.SoundId = ""; sound.SoundId = id end
			end
		end
	end)
end
return Audio
