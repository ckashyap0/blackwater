--!strict
-- Level 5 only. All source recordings are ProSoundEffects assets already used by BlackWater.
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")
local ContentProvider = game:GetService("ContentProvider")
local Foley=require(script.Parent.MartyFoley)
local cues = {
 Peek={{0,9120371080,.56,.95,.2,.36},{.16,9113983665,.32,.97,.58,.48}},
 LiftHush={{0,9113436640,.36,.97,.34,.1}},
 Lift={{0,9126003568,.63,.94,.27,.42},{.075,9125474863,.52,.91,.38,.27}},
 LiftOut={{0,9113080188,.39,1.04,.3,.36}},
 Spook={{0,9126149124,.55,.91,.46,.52}},
}
-- (Dec 22) the sounds are real Sound objects made once, loaded before anyone reaches the lift and kept: a Sound made at the
-- moment of the scare was still downloading, so the hit was silent
local bank: {[any]: Sound} = {}
-- (Dec 23 e1) measured: these takes open with silence, so they start on the sound itself
local START: {[number]: number} = {
	[9113523963] = .06, [9120371080] = .1, [9113983665] = .38, [9114624343] = .2, [9113436640] = 3, [9113523399] = .06,
	[9126003568] = .46, [9126149124] = .56, [9113080188] = .55, [9116642612] = .08, [9125370141] = .14, [9116822048] = .26,
	[9125474863] = .46,
}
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
	sound.TimePosition = START[row[2]] or 0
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
	 if cue=="Peek" or cue=="Lift" or cue=="Spook" then
  if not Foley.Hit() then return end
  local kind=if cue=="Peek" then "Whisper" elseif cue=="Spook" then "Scratch" else "Startle"
  if Foley.Play(kind,nil,if cue=="Peek" then .49 else .76) then return end
 end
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
