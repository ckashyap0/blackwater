--!nonstrict
-- HIS FOOTSTEPS. Every sound here is one real contact: it is played at the moment and at the place his foot (or his hand, on
-- all fours) lands, by whoever animates him (MartyFloor4, MartyF4Core, MartyF3Client, F3Scenes), so sound and body always match.
-- (Dec 25, Ryan: 'not huge thumps, loud but realistic sounding footsteps') a shoe stamped on a hard floor, four takes (Utilities.MartyNoise);
-- on all fours a bare palm slaps between them. No drum, no body hit. A holder stays where the foot landed.
local Steps = {}
local Debris = game:GetService('Debris')
local random = Random.new()
local lastCrawl = 0
local Noise = require(script.Parent.MartyNoise)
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
	local v = (.34 + .5 * math.clamp(1 - distance / 80, 0, 1)) * random:NextNumber(.86, 1.06)
	Noise.Step(at, v, (side < 0 and .95 or .9) * random:NextNumber(.96, 1.04))
	return at
end
-- on all fours: a bare palm (light, quick) and a shoe dragged down after it
function Steps.Crawl(position, right, phase, distance)
	if distance >= 130 or os.clock() - lastCrawl < .115 then return end -- (Dec 27: never more than eight hands and feet a second, or it is only a rattle)
	lastCrawl = os.clock()
	local q = math.floor(phase * 4) % 4
	local side = (q == 0 or q == 3) and -1 or 1
	local hand = q % 2 == 0
	local at = holder(position + right * (.7 * side) + Vector3.new(0, .12, 0))
	local v = (.26 + .44 * math.clamp(1 - distance / 70, 0, 1)) * random:NextNumber(.82, 1.08)
	if hand then Noise.Palm(at, v, random:NextNumber(.82, .94)) else Noise.Step(at, v, random:NextNumber(.86, .94)) end
	return at
end
return table.freeze(Steps)
