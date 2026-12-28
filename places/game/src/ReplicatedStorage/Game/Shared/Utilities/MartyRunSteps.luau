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
-- (R82, Ryan: 'improve his footstep thing') on Floor 3 (Steps.Full) a step has a weight and an end: the heel, the man on top of it, and the sole
-- that comes down after it; on steel the plate gives
local STEEL = { [Enum.Material.Metal] = true, [Enum.Material.DiamondPlate] = true, [Enum.Material.CorrodedMetal] = true }
local function onSteel(position)
	local me = game:GetService('Players').LocalPlayer
	rp.FilterDescendantsInstances = me and me.Character and { me.Character, workspace.CurrentCamera } or { workspace.CurrentCamera }
	local h = workspace:Raycast(position + Vector3.new(0, 1, 0), Vector3.new(0, -2.5, 0), rp)
	return h ~= nil and STEEL[h.Material] == true
end
-- two contacts a run cycle; four on all fours
function Steps.Contact(before, after, n) n = n or 2 return math.floor(before * n) ~= math.floor(after * n) end
function Steps.Strike(position, right, phase, distance, speed)
	if distance >= 150 then return end
	local side = math.floor(phase * 2) % 2 == 0 and -1 or 1
	local at = holder(position + right * (.4 * side) + Vector3.new(0, .12, 0))
	local v = (.34 + .5 * math.clamp(1 - distance / 80, 0, 1)) * random:NextNumber(.86, 1.06)
	-- (R84, Ryan: 'as Marty comes closer I expect footsteps to get louder') barely there down the hall, and on top of you when he is
	local hard = math.clamp(((speed or 16) - 5) / 10, 0, 1)
	if Steps.Full then v = (.1 + 1.2 * math.clamp(1 - distance / 95, 0, 1) ^ 2.1) * (.72 + .28 * hard) * random:NextNumber(.9, 1.06) end
	local rate, far = (side < 0 and .95 or .9) * random:NextNumber(.96, 1.04), walled(position)
	Noise.Step(at, v, rate, far)
	if Steps.Full then local steel = onSteel(position) Noise.Gait(at, v, rate * 1.06, far, speed or 16, steel) Noise.Tread(at, v * .8, rate, far, steel) Noise.Boot(at, v, rate, far, hard) end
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
return Steps
