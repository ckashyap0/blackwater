--!strict
-- R79 (Dec 27, Ryan: 'add a voice chat thing where if you talk too loud he can find you'). Client only. It reads one number from this player's own
-- microphone, how loud it is right now (AudioAnalyzer.RmsLevel on their AudioDeviceInput), and tells the server 1 (loud) or 2 (shouting).
-- Nothing is recorded, nothing that is said is read, and a player without voice chat, or muted, is never heard.
-- Tuning: Config.Level3.Voice. What he does about it: Floors.MartyF3:Voice.
local Players = game:GetService('Players')
local Config = (require(script.Parent.Parent.Config.Level3) :: any).Voice
local M = { Level = 0, Usual = 0.03 }
local analyzer: AudioAnalyzer? = nil
local wire: Wire? = nil
local mic: AudioDeviceInput? = nil
local over, shout, sentAt, lastAt = 0, 0, 0, 0

local function unhook()
	if wire then wire:Destroy() end
	if analyzer then analyzer:Destroy() end
	wire, analyzer, mic = nil, nil, nil
end
local function hook(player: Player): boolean
	if mic and mic.Parent and analyzer then return true end
	unhook()
	local input = player:FindFirstChildOfClass('AudioDeviceInput')
	if not input then return false end
	local a = Instance.new('AudioAnalyzer')
	a.Name = 'F3VoiceLevel'
	pcall(function() a.SpectrumEnabled = false end)
	local w = Instance.new('Wire')
	w.SourceInstance = input
	w.TargetInstance = a
	w.Parent = a
	a.Parent = input
	mic, analyzer, wire = input, a, w
	return true
end
-- one reading: the level of this moment and dt. Returns 0, 1 (loud) or 2 (shouting) once it has lasted long enough
function M.Judge(rms: number, dt: number): number
	-- your own usual talking: learned slowly, and only from talking
	if rms > 0.008 and rms < Config.Shout then M.Usual += (rms - M.Usual) * (1 - math.exp(-dt / 6)) end
	local loud = rms > math.max(Config.Loud, M.Usual * Config.LoudTimes)
	local yell = rms > math.max(Config.Shout, M.Usual * Config.ShoutTimes)
	-- (speech has gaps in it: it drains slower than it fills)
	over = math.clamp(over + (loud and dt or -dt * 0.6), 0, Config.Hold * 1.5)
	shout = math.clamp(shout + (yell and dt or -dt * 0.6), 0, Config.Hold * 1.5)
	if shout >= Config.Hold * 0.7 then return 2 end
	return over >= Config.Hold and 1 or 0
end
function M.Reset() over, shout = 0, 0 end
-- once a frame while Floor 3 is on. tip(text) shows the one line that tells you about it, the first time your microphone gives any sound
local told = false
function M.Step(floor: Instance, tip: (string) -> ())
	local t = os.clock()
	local dt = math.min(t - lastAt, 0.1)
	if dt < 0.03 then return end
	lastAt = t
	local player = Players.LocalPlayer
	if not hook(player) or not analyzer or not mic or mic.Muted then M.Reset() return end
	M.Level = analyzer.RmsLevel
	local stage = floor:GetAttribute('Stage')
	if type(stage) ~= 'string' or not (Config.Stages[stage] or stage == 'Lift') then M.Reset() return end
	if not told and M.Level > 0.01 then
		told = true
		tip((require(script.Parent.Parent.Config.Level3) :: any).Text.VoiceTip)
	end
	local level = M.Judge(M.Level, dt)
	if level == 0 or t - sentAt < Config.Every then return end
	sentAt = t
	M.Reset()
	local network = game.ReplicatedStorage.Game:FindFirstChild('Network')
	local remote = network and network:FindFirstChild('Level3Task')
	if remote and remote:IsA('RemoteEvent') then remote:FireServer('Voice', level) end
end
function M.Stop() unhook() M.Reset() told = false end
return M
