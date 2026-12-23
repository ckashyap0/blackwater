--!strict
-- MARTY AT THE LIFT DOOR (Dec 23b, Ryan: 'if all players make it on time do loud banging noises and him physically banging
-- on the elevator door as it closes and you depart'). Client only: what the crew inside hears, sees and feels.
-- The server (Floors.MartyFloor4) writes one plan on the cabin as the doors start to close, and every screen plays it on
-- server time, so all of them get the same blows together. The cabin outlives Floor 4, so the blows go on as it leaves.
--   MartyBangAt    server time the plan counts from
--   MartyBangPlan  't:weight:fist,...'  fist = L, R, B (both) or M (muffled: he is above you now)
-- Each blow: a slam, a low thump and a rattle at the door, the leaves and the cabin give a little, the light dips (never
-- more than twice a second, never to black). Doors that open again end it.
local RunService = game:GetService('RunService')
local Players = game:GetService('Players')
local M = {}
export type Hit = { t: number, w: number, k: string }
export type Plan = { at: number, hits: { Hit }, text: string }
local LATE = 0.3 -- a blow this late (a hitch, a late joiner) is skipped, not bunched up
local DOOR = Vector3.new(0, 25.4, -8.3) -- where the leaves meet, outside, in the cabin's fixed place
local DIP_GAP = 0.5
local started = false
local plan: Plan? = nil
local nextHit = 1
local kick, kickSide, kickAt = 0, 0, -9
local dipAt, dipDepth = -9, 0
local lights: { [Light]: number } = {}
local leaves: { { model: Model, base: CFrame?, set: CFrame? } } = {}

local function cabinNow(): Instance?
	local rt = workspace:FindFirstChild('Runtime')
	local env = rt and rt:FindFirstChild('DescentEnvironment')
	return env and env:FindFirstChild('Elevator') or nil
end

-- the plan the server has set for this ride, or nil
function M.Plan(): Plan?
	local cabin = cabinNow()
	local at = cabin and cabin:GetAttribute('MartyBangAt')
	local text = cabin and cabin:GetAttribute('MartyBangPlan')
	if type(at) ~= 'number' or type(text) ~= 'string' then
		plan = nil
		return nil
	end
	local old = plan
	if old and old.at == at and old.text == text then
		return old
	end
	local hits: { Hit } = {}
	for _, one in string.split(text, ',') do
		local p = string.split(one, ':')
		local t, w = tonumber(p[1]), tonumber(p[2])
		if t and w then
			table.insert(hits, { t = t, w = w, k = p[3] or 'B' })
		end
	end
	local new: Plan = { at = at, hits = hits, text = text }
	plan = new
	nextHit = 1
	return new
end

local function inside(): boolean
	local me = Players.LocalPlayer
	local root = me and me.Character and me.Character:FindFirstChild('HumanoidRootPart')
	if not root or not root:IsA('BasePart') then
		return false
	end
	local p = root.Position
	return math.abs(p.X) < 9 and p.Z > -8 and p.Z < 9 and p.Y > 18 and p.Y < 33
end

local function blow(h: Hit, late: number)
	local ok, Fear = pcall(function()
		return require(script.Parent.MartyFear) :: any
	end)
	if not ok then
		return
	end
	local far = h.k == 'M'
	local cabin = cabinNow()
	local left = cabin and cabin:GetAttribute('TravelStartedAt')
	local up = type(left) == 'number' and math.max(0, workspace:GetServerTimeNow() - left - 0.6) * 5 or 0
	local side = h.k == 'L' and 1 or h.k == 'R' and -1 or 0 -- (he faces in: his left is your right)
	local at = DOOR + Vector3.new(side * 0.9, up, 0)
	local w = h.w
	local function play(pool: string, vol: number, speed: number, cut: number)
		local s = Fear.Cue(pool, { at = at, vol = vol * w, speed = speed, near = 14, far = 120, life = 3, muffle = false })
		if s and (far or cut < 0) then
			local eq = Instance.new('EqualizerSoundEffect')
			eq.HighGain = far and -34 or cut
			eq.MidGain = far and -12 or cut / 3
			eq.LowGain = far and 2 or 3
			eq.Parent = s
		end
	end
	play('metal', far and 1.2 or 2.4, 0.62 - 0.1 * (w - 0.8), 0)
	play('impact', far and 1.6 or 2.6, 0.72, 0)
	play('whomp', far and 0.7 or 1.5, 0.55, -24)
	if not far then
		task.delay(0.045, play, 'rattle', 1.5, 1.05, 0)
	end
	if late < 0.2 then
		kick, kickSide, kickAt = far and w * 0.18 or w, side, os.clock()
		if not far and os.clock() - dipAt >= DIP_GAP then
			dipAt, dipDepth = os.clock(), math.clamp(0.28 + 0.2 * w, 0, 0.55)
		end
		if not far and inside() then
			pcall(Fear.Beat, 0.5 + 0.7 * w)
		end
	end
end

local function settle()
	for l, b in lights do
		if l.Parent then
			l.Brightness = b
		end
	end
	table.clear(lights)
	for _, v in leaves do
		if v.base and v.set and v.model.Parent and v.model:GetPivot() == v.set then
			v.model:PivotTo(v.base)
		end
	end
	table.clear(leaves)
end

-- the door leaves and the light, on top of whatever drew them this frame
local function shake(cabin: Instance)
	local age = os.clock() - kickAt
	local k = kick * math.exp(-age * 11)
	if #leaves == 0 then
		for _, d in cabin:GetDescendants() do
			if d:IsA('Model') and d:GetAttribute('DoorVisual') then
				table.insert(leaves, { model = d })
			elseif d:IsA('SurfaceLight') and d.Parent and d.Parent.Name == 'Diffuser' then
				lights[d] = d.Brightness
			end
		end
	end
	for _, v in leaves do
		if v.model.Parent then
			local here = v.model:GetPivot()
			if not v.set or here ~= v.set then
				v.base = here -- (the slide moved it this frame)
			end
			local base = v.base :: CFrame
			-- pushed in, then back past its rest and still: a heavy leaf in its track
			local z = 0.11 * k * math.cos(age * 34)
			local set = k > 0.01 and CFrame.new(0, 0, z) * base or base
			v.model:PivotTo(set)
			v.set = v.model:GetPivot()
		end
	end
	local d = os.clock() - dipAt
	local dim = d < 0.04 and d / 0.04 or math.exp(-(d - 0.04) * 6)
	for l, b in lights do
		if l.Parent then
			l.Brightness = b * (1 - dipDepth * dim)
		end
	end
	local cam = workspace.CurrentCamera
	if cam and k > 0.01 and inside() and Players.LocalPlayer:GetAttribute('EHReduceMotion') ~= true then
		local a = math.rad(0.75) * k
		cam.CFrame *= CFrame.new(0, 0, 0.05 * k * math.cos(age * 30))
			* CFrame.Angles(a * math.cos(age * 38), a * 0.4 * math.sin(age * 31), a * 0.6 * (kickSide == 0 and 0.5 or kickSide) * math.cos(age * 27))
	end
end

function M.Start()
	if started or not RunService:IsClient() then
		return
	end
	started = true
	RunService:BindToRenderStep('BlackwaterMartyLiftBang', Enum.RenderPriority.Camera.Value + 10, function()
		local p = M.Plan()
		if not p then
			if #leaves > 0 then
				settle()
			end
			return
		end
		local cabin = cabinNow()
		if not cabin then
			return
		end
		local e = workspace:GetServerTimeNow() - p.at
		while p.hits[nextHit] and e >= p.hits[nextHit].t do
			local h = p.hits[nextHit]
			nextHit += 1
			if e - h.t < LATE then
				blow(h, e - h.t)
			end
		end
		if nextHit > 1 then
			shake(cabin)
		end
	end)
end

return M
