--!nonstrict
-- HIS FOOTSTEPS. Every sound here is one real contact: it is played at the moment and at the place his foot (or his hand, on
-- all fours) lands, by whoever animates him (MartyFloor4, MartyF4Core, MartyF3Client, F3Scenes), so sound and body always match.
-- (Dec 25, Ryan: 'not huge thumps, loud but realistic sounding footsteps') a shoe stamped on a hard floor, four takes (Utilities.MartyNoise);
-- on all fours the knees and the heels of his hands come down and his clothes drag after them (Dec 27). A holder stays where the foot landed.
-- With a wall between you and him every contact is muffled and rings in the other room (as the big man in Resident Evil 2 does).
local Steps = {}
local Debris = game:GetService('Debris')
local random = Random.new()
local lastCrawl, lastJoint = 0, 0
local Noise = require(script.Parent.MartyNoise)
local function holder(position)
	local a = Instance.new('Attachment')
	a.Name = 'MartyRunContact' a.Parent = workspace.Terrain a.WorldPosition = position
	Debris:AddItem(a, 1.2)
	return a
end
local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Exclude rp.RespectCanCollide = true
local function walled(position)
	local cam, me = workspace.CurrentCamera, game:GetService('Players').LocalPlayer
	if not cam then return false end
	rp.FilterDescendantsInstances = me and me.Character and { me.Character, cam } or { cam }
	local from = cam.CFrame.Position
	return workspace:Raycast(from, position + Vector3.new(0, 2.5, 0) - from, rp) ~= nil
end
-- two contacts a run cycle; four on all fours
function Steps.Contact(before, after, n) n = n or 2 return math.floor(before * n) ~= math.floor(after * n) end
function Steps.Strike(position, right, phase, distance)
	if distance >= 150 then return end
	local side = math.floor(phase * 2) % 2 == 0 and -1 or 1
	local at = holder(position + right * (.4 * side) + Vector3.new(0, .12, 0))
	local v = (.34 + .5 * math.clamp(1 - distance / 80, 0, 1)) * random:NextNumber(.86, 1.06)
	Noise.Step(at, v, (side < 0 and .95 or .9) * random:NextNumber(.96, 1.04), walled(position))
	return at
end
-- on all fours: the heel of a hand (light, quick), then a knee and the drag behind it; now and then a joint that should not bend so far
function Steps.Crawl(position, right, phase, distance)
	if distance >= 130 or os.clock() - lastCrawl < .115 then return end -- (Dec 27: never more than eight hands and feet a second, or it is only a rattle)
	lastCrawl = os.clock()
	local side = math.floor(phase * 2) % 2 == 0 and -1 or 1
	local at = holder(position + right * (.7 * side) + Vector3.new(0, .12, 0))
	local v = (.26 + .44 * math.clamp(1 - distance / 70, 0, 1)) * random:NextNumber(.82, 1.08)
	local far = walled(position)
	Noise.Limb(at, v, true, far)
	-- the knee on the other side lands just after the hand
	task.delay(.075, function() Noise.Limb(holder(position - right * (.6 * side) + Vector3.new(0, .12, 0)), v * random:NextNumber(.85, 1), false, far) end)
	if distance < 60 and os.clock() - lastJoint > 1.5 then lastJoint = os.clock() + random:NextNumber(0, .9) Noise.Play('Joints', at, .55, 1.05) end
	return at
end
return table.freeze(Steps)
