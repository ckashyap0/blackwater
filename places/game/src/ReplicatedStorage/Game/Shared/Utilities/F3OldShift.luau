--!nonstrict
-- FLOOR 3, THE START (Dec 27, second pass. Ryan: 'at the start it wasn't clear where he was and therefore wasn't scary at all ... it's not
-- scary when he turns for like 2 seconds, everything must be completed insanely quick'). Was: seven men far off in the dark, one turns.
-- THE LAMPS. The lift opens on the landing: three lamps in a line, and under the last one a man, facing you, lit from above, doing
-- nothing. The moment you have seen him, his lamp dies. Then the next one, and he is under it, stopped in the middle of a stride. Then
-- the nearest. Then he is there. Then all three are on again and nobody is on the landing: only wet prints that run up to the lift.
--   seen + 0.00 far lamp out   + 0.30 middle out   + 0.56 near out   + 0.72 his face   + 1.10 black   + 1.35 the lamps are back
-- The lamps only ever go OUT, one after another, and come back once: nothing flashes. Client only, the real lamps, put back exactly.
local Lighting = game:GetService('Lighting')
local RunService = game:GetService('RunService')
local Shared = game.ReplicatedStorage.Game.Shared
local U = Shared.Utilities
local Config = require(Shared.Config.Level3)
local F = require(U.F3Figure)
local Fear = require(U.MartyFear)
local Pulse = require(U.FearPulse)
local Mono = require(U.F3Mono)
local Noise = require(U.MartyNoise)
local player = game:GetService('Players').LocalPlayer
local playedHere = setmetatable({}, { __mode = 'k' })
local M = {}
local V = Vector3.new
local FLOOR_Y = -280
local LAMPS = { -68, -45, -20 } -- the three pendants down the middle (z)
local OUT = { 0, .30, .56 }
local FACE, BLACK, BACK, DONE = .72, 1.1, 1.35, 1.9
local STAND = { { -58, nil }, { -40, .08 }, { -21, .58 } } -- where he is under each lamp, and which moment of the run he stopped in
local WAIT = 4.5 -- he is there this long at most; look away the whole time and it runs anyway

function M.Play(floor, _, alive)
	local off = F.Offset(floor)
	-- every light of the landing and its glowing bulb, by which of the three goes out with it
	local lights, bulbs = {}, {}
	local function zone(p)
		local q = p - off
		if q.Y < -281 or q.Y > -262 or math.abs(q.X) > 48 or q.Z > -6 or q.Z < -79 then return nil end
		return q.Z < -56 and 1 or q.Z < -32 and 2 or 3
	end
	for _, d in floor:GetDescendants() do
		if d:IsA('Light') then
			local h = d.Parent
			local p = h and (h:IsA('Attachment') and h.WorldPosition or h:IsA('BasePart') and h.Position)
			local z = p and zone(p)
			if z then table.insert(lights, { l = d, z = z, b = d.Brightness }) end
		elseif d:IsA('BasePart') and d.Material == Enum.Material.Neon and d.Transparency < 1 then
			local z = zone(d.Position)
			if z then table.insert(bulbs, { p = d, z = z, c = d.Color }) end
		end
	end
	if #lights == 0 then return false end
	local him = F.New('S1')
	if not him then return false end
	local lp = Instance.new('Part')
	lp.Name = 'F3StartLight' lp.Anchored = true lp.CanCollide = false lp.CanQuery = false lp.CanTouch = false lp.Transparency = 1 lp.Size = V(.1, .1, .1)
	local pl = Instance.new('PointLight') pl.Color = Color3.fromRGB(214, 222, 226) pl.Range = 13 pl.Brightness = 0 pl.Shadows = false pl.Parent = lp
	lp.Parent = workspace
	local cc = Instance.new('ColorCorrectionEffect') cc.Name = 'F3Start' cc.Parent = Lighting
	-- (first take: he was a speck in the dark behind two bright lamps.) Only the lamp he is under burns; the others wait for him
	local level = { 1, .16, .16 }
	local name = 'BlackwaterF3Start'
	RunService:BindToRenderStep(name, Enum.RenderPriority.Last.Value, function() -- (after whoever else sets them this frame)
		for _, e in lights do if e.l.Parent then e.l.Brightness = e.b * level[e.z] end end
	end)
	local function bulb(z, on) for _, e in bulbs do if e.z == z and e.p.Parent then e.p.Color = on and e.c or Color3.new(0, 0, 0) end end end
	local function clean()
		RunService:UnbindFromRenderStep(name)
		for _, e in lights do if e.l.Parent then e.l.Brightness = e.b end end
		for z = 1, 3 do bulb(z, true) end
		him:Destroy() lp:Destroy() cc:Destroy() Mono.Off(.4)
	end
	local cam = workspace.CurrentCamera
	local function show(i)
		local s = STAND[i]
		local at = V(0, FLOOR_Y, s[1]) + off
		if s[2] then him:Run(s[2]) else him:Pose('S1') end
		him:Place(CFrame.lookAlong(at, V(0, 0, 1))):Look(cam.CFrame.Position, 1, 50):Face({ stare = 1, grin = i > 1 and 1 or 0 }, 1):Show()
		lp.CFrame = CFrame.new(him:Head().Position + V(0, 3.4, 3.2))
		pl.Brightness = i == 1 and 5 or 3
	end
	local ok, err = pcall(function()
		show(1)
		Fear.Duck(4, .1)
		-- he stands there until you have him
		local seen, t0, last = 0, os.clock(), os.clock()
		while alive() do
			local t = os.clock()
			local dt = t - last last = t
			local d = him:Head().Position - cam.CFrame.Position
			if cam.CFrame.LookVector:Dot(d.Unit) > .93 then seen += dt end
			if (seen > .55 and t - t0 > 1) or t - t0 > WAIT then break end
			RunService.RenderStepped:Wait()
		end
		if not alive() then return end
		local s0, stage, roared, faced = os.clock(), 0, false, false
		while alive() do
			local t = os.clock() - s0
			if t > DONE then break end
			for i = 1, 3 do
				if t >= OUT[i] and stage < i then
					stage = i level[i] = 0 bulb(i, false)
					Fear.Cue('metal', { id = 'rbxassetid://9126003568', at = V(0, FLOOR_Y + 12, LAMPS[i]) + off, vol = 1.1 + .7 * i, speed = .7, near = 24, life = 1.6, muffle = false, exact = true })
					if i < 3 then level[i + 1] = 1 show(i + 1) else him:Show(false) pl.Brightness = 0 end
				end
			end
			if t < BACK then
				local k = F.Smooth(t / .15)
				Mono.Set(k, .02 + .05 * stage)
			end
			if t >= FACE and t < BLACK then
				local a = t - FACE
				local cf = cam.CFrame
				local look = V(cf.LookVector.X, 0, cf.LookVector.Z).Unit
				if not faced then
					faced = true Mono.Face(BACK - FACE + .3) Fear.Scare(nil, 1, 'approach') Pulse.Kick(1)
				end
				-- out of the dark straight into your eyes, and still coming when it goes black
				local d = 1.5 + 2.6 * math.exp(-a * 17) - .5 * a / (BLACK - FACE)
				him:Run(.58):Turn('Head', 'Z', 10 * math.sin(a * 11)):PlaceHead(cf.Position + look * d - V(0, .2, 0), CFrame.lookAlong(Vector3.zero, -look))
				him:Face({ roar = 1, stare = .5 }, math.clamp(a / .07, 0, 1)):Show()
				lp.CFrame = CFrame.new(cf.Position + look * .5 + V(.5, .5, 0)) pl.Range = 7 pl.Brightness = 2.2
			elseif t >= BLACK then
				if not roared then roared = true him:Show(false) pl.Brightness = 0 end
				cc.Brightness = t < BACK and -1 or -1 + F.Smooth((t - BACK) / .5)
				if t >= BACK and stage < 4 then
					stage = 4
					for i = 1, 3 do level[i] = 1 bulb(i, true) end
					Mono.Off(.5)
					-- all the way up to the doors
					local okP, More = pcall(require, U.F3MoreScenes)
					if okP and More.Print then local side = 1 for z = -62, -13, 3.1 do side = -side pcall(More.Print, V(0, FLOOR_Y, z) + off, V(0, 0, 1), side, 16) end end
				end
			end
			RunService.RenderStepped:Wait()
		end
	end)
	clean()
	if not ok then warn('[ElevatorHorror] F3 start: ' .. tostring(err)) end
	return ok
end
-- waits for the lift to open on this floor
function M.Start(getFloor, scope)
	local on, played = true, nil
	scope:Add(function() on = false end)
	task.spawn(function()
		while on do
			task.wait(.1)
			local floor = getFloor()
			if floor and not M.warm then M.warm = true pcall(F.Master) end
			if floor and floor ~= played and not playedHere[floor] and Config.Arrival.Marty == false then
				local rt = workspace:FindFirstChild('Runtime')
				local cabin = rt and rt:FindFirstChild('DoorState', true)
				if not cabin then for _, d in rt and rt:GetDescendants() or {} do if d:GetAttribute('DoorState') ~= nil then cabin = d break end end end
				local st = cabin and cabin:GetAttribute('DoorState')
				if st == 'Opening' or st == 'Open' then
					played = floor
					playedHere[floor] = true
					if workspace:GetServerTimeNow() - (cabin:GetAttribute('DoorStartedAt') or workspace:GetServerTimeNow()) < 4 and floor:GetAttribute('Stage') ~= 'Lift' then
						player:SetAttribute('EHF3Scene', 'Start')
						pcall(M.Play, floor, nil, function() return on and floor.Parent ~= nil and (player:GetAttribute('EHLifeState') or 'Alive') == 'Alive' end)
						player:SetAttribute('EHF3Scene', nil)
					end
				end
			end
		end
	end)
end
return M
