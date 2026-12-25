--!nonstrict
-- HIS FOOTSTEPS. Every sound here is one real contact: it is played at the moment and at the place his foot (or his hand, on
-- all fours) lands, by whoever animates him (MartyFloor4, MartyF4Core, MartyF3Client, F3Scenes), so sound and body always match.
-- (Dec 25, Ryan: 'not huge thumps, loud but realistic sounding footsteps') a hard shoe on concrete: the heel, then the sole
-- a moment after, a little different every time. No drum, no body hit. A holder stays where the foot landed.
local Steps = {}
local Debris = game:GetService('Debris')
local random = Random.new()
local SHOE = require(game.ReplicatedStorage.Game.Shared.Config.ImmersionConfig).ConcreteSound
local base = Instance.new('Sound')
base.Name = 'MartyStep' base.SoundId = SHOE base:SetAttribute('Fear', true)
base.RollOffMode = Enum.RollOffMode.InverseTapered base.RollOffMinDistance = 16 base.RollOffMaxDistance = 150
if game:GetService('RunService'):IsClient() then task.defer(function() pcall(function() game:GetService('ContentProvider'):PreloadAsync({ base }) end) end) end
local function play(holder, volume, rate, low, after)
	local function go()
		if not holder.Parent then return end
		local s = base:Clone()
		s.Volume = volume s.PlaybackSpeed = rate
		local eq = Instance.new('EqualizerSoundEffect')
		eq.LowGain = low eq.MidGain = 1 eq.HighGain = -1 eq.Parent = s
		s.Parent = holder
		s:Play()
	end
	if after then task.delay(after, go) else go() end
end
local function holder(position)
	local a = Instance.new('Attachment')
	a.Name = 'MartyRunContact' a.Parent = workspace.Terrain a.WorldPosition = position
	Debris:AddItem(a, 1.2)
	return a
end
-- two contacts a run cycle; four on all fours
function Steps.Contact(before, after, n) n = n or 2 return math.floor(before * n) ~= math.floor(after * n) end
function Steps.Strike(position, right, phase, distance)
	if distance >= 150 then return end
	local side = math.floor(phase * 2) % 2 == 0 and -1 or 1
	local at = holder(position + right * (.4 * side) + Vector3.new(0, .12, 0))
	local close = math.clamp(1 - distance / 80, 0, 1)
	local v = (1.1 + 1.5 * close) * random:NextNumber(.86, 1.06)
	local rate = (side < 0 and .84 or .8) * random:NextNumber(.95, 1.05)
	play(at, v, rate, 4)
	play(at, v * .45, rate * 1.32, -4, .055)
	return at
end
-- on all fours: a bare palm (light, quick) and a shoe dragged down after it
function Steps.Crawl(position, right, phase, distance)
	if distance >= 130 then return end
	local q = math.floor(phase * 4) % 4
	local side = (q == 0 or q == 3) and -1 or 1
	local hand = q % 2 == 0
	local at = holder(position + right * (.7 * side) + Vector3.new(0, .12, 0))
	local v = (.75 + 1.25 * math.clamp(1 - distance / 70, 0, 1)) * random:NextNumber(.82, 1.08)
	if hand then play(at, v * .8, 1.16 * random:NextNumber(.94, 1.06), -2) else play(at, v, .8 * random:NextNumber(.95, 1.05), 4) end
	return at
end
return table.freeze(Steps)
