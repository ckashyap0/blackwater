--!nonstrict
-- DOWN THE HATCH (R87, Ryan: 'he comes down the ladder and jumps on you, but he actually takes your life'). Client only; every screen plays it from the
-- server's stamps (Floors.MartyF3:_Down): MF3DownAt, then MF3JumpAt + MF3DownUserId (whoever he is after), or MF3DownBackAt (nobody to be seen).
--   0.00  steel, up at the hatch      .30  hand under hand down the ladder, rung by rung, looking over his shoulder
--   2.05  he lets go and comes at you through the air (.5 s). The shared catch (Utilities.MartyCatch) takes over from there
--   back  he hangs where he is, looks along the room, and climbs out again
-- The climb and the leap are the ones of the ladder scene (Utilities.F3Abstract). No blood, no flashes.
local Players = game:GetService('Players')
local RunService = game:GetService('RunService')
local U = script.Parent
local F = require(U.F3Figure)
local Refs = require(U.FloorRefs)
local Fear = require(U.MartyFear)
local Noise = require(U.MartyNoise)
local Pulse = require(U.FearPulse)
local player = Players.LocalPlayer
local V = Vector3.new
local smooth = F.Smooth
local STEEL = 'rbxassetid://9126003568'
local WAIT, FAST, LET, LEAP = .3, 5.2, 4.6, .5 -- (R91) slow enough to see every hand take its rung
local M = {}
local now
local function finish(S)
	if S.done then return end
	S.done = true
	if S.conn then S.conn:Disconnect() end
	S.him:Destroy()
	if S.cam and not S.handed then require(U.F3Mono).Off(.3) end
	if S.lamp then S.lamp:Destroy() end
	if S.cam and not player:GetAttribute('EHMartyKillAt') then
		workspace.CurrentCamera.CameraType = Enum.CameraType.Custom workspace.CurrentCamera.FieldOfView = S.fov
		player:SetAttribute('EHCinematic', nil)
	end
	if now == S then now = nil end
end
-- (R112) as in F3Closet
function M.Mine() return now and now.cam and now.him and now.him.model or nil end
function M.Hand()
	local S = now
	if not (S and S.cam) then return nil end
	local lamp = S.lamp
	S.lamp = nil S.handed = true
	finish(S)
	return lamp
end
function M.Stop() if now then finish(now) end end
local function play(floor, at)
	M.Stop()
	local ladder = require(U.F3Abstract).LadderPose
	local l = Refs.Find(floor, 'HatchLadder')
	local him = ladder and l and F.New('S1')
	if not him then return end
	local x, z = l.Position.X, l.Position.Z
	local low = l.Position.Y - 6.5
	local top = low + 13.5
	local S = { him = him, held = -1, fired = {} }
	now = S
	local lamp = Instance.new('Part') lamp.Name = 'F3SceneLight' lamp.Anchored = true lamp.CanCollide = false lamp.CanQuery = false lamp.CanTouch = false lamp.Transparency = 1 lamp.Size = V(.1, .1, .1)
	local light = Instance.new('PointLight') light.Color = Color3.fromRGB(214, 210, 196) light.Range = 13 light.Brightness = 0 light.Shadows = false light.Parent = lamp
	lamp.Parent = workspace S.lamp = lamp
	local function rung(y, v) Fear.Cue('metal', { id = STEEL, at = V(x, y, z), vol = v, speed = 1.3 + .2 * math.random(), near = 14, life = .9, muffle = false, exact = true }) end
	local function once(k, fn) if not S.fired[k] then S.fired[k] = true fn() end end
	S.conn = RunService.RenderStepped:Connect(function()
		local ok, err = pcall(function()
			local clock = workspace:GetServerTimeNow()
			local a = clock - at
			local jump, back = floor:GetAttribute('MF3JumpAt'), floor:GetAttribute('MF3DownBackAt')
			local state = floor:GetAttribute('MF3State')
			if floor.Parent == nil or a > 8 or (state ~= 'Closet' and a > .6) then finish(S) return end
			local cam = workspace.CurrentCamera
			once('hatch', function() rung(top, 1.1) Fear.Duck(4, .1) end)
			if a < WAIT then return end
			if type(jump) ~= 'number' then
				local most = top - low - LET
				local s = math.min(FAST * (a - WAIT), most)
				if type(back) == 'number' then s = most - math.max(0, clock - back - .75) * 11 end
				if s < -1 then finish(S) return end
				ladder(him, x, z, top - s, s)
				local look = cam.CFrame.Position
				if type(back) == 'number' then local u = math.clamp((clock - back) / .75, 0, 1) look = V(x - 9 + 18 * smooth(u), low + 4, z - 16) end
				him:Look(look, smooth(s / 3), 80):Face({ grin = 1, stare = 1 }, 1)
				him:Show()
				local h = him:Head().Position
				lamp.CFrame = CFrame.new(h + V(1.6, -.4, -3)) light.Brightness = 1.9 * smooth(s / 2)
				local n = math.floor(s)
				if n ~= S.held then S.held = n rung(top - s + 5, .8) Noise.Limb(V(x, top - s, z), .5, n % 2 == 0) end
				Pulse.Near('scene', 14, .3)
				S.kept, S.r0, S.from = him:Keep(), him.at.Rotation, him.at.Position
				return
			end
			-- off the ladder
			local who = Players:GetPlayerByUserId(floor:GetAttribute('MF3DownUserId') or 0)
			local char = who and who.Character
			local head = char and char:FindFirstChild('Head')
			if not head or not S.kept then finish(S) return end
			local mine = who == player
			local b = clock - jump
			local u = math.clamp(b / LEAP, 0, 1)
			once('leap', function()
				require(U.F3Abstract).OpenHands(him)
				Noise.Play('Shriek', him:Head().Position, 1.9)
				Fear.Cue('whoosh', { at = him:Head().Position, vol = 1.5, speed = .9, near = 12, life = 1.2, muffle = false, attack = .06 })
				if mine then
					Pulse.Kick(1.2)
					S.cam = true S.fov = cam.FieldOfView S.cam0 = cam.CFrame S.camT = os.clock()
					cam.CameraType = Enum.CameraType.Scriptable player:SetAttribute('EHCinematic', true)
				end
			end)
			local eye = mine and S.cam0.Position or head.Position
			local d = (eye - S.from) * V(1, 0, 1)
			d = d.Magnitude > .1 and d.Unit or V(0, 0, -1)
			local goal = eye - d * 1.9 + V(0, .1, 0)
			local p = (S.from + V(0, 5.6, 0)):Lerp(goal, u * u * .35 + u * .65) + V(0, 1.5 * math.sin(u * math.pi), 0)
			him:Pose('S3'):From(S.kept, smooth(b / .16))
			him:PlaceHead(p, S.r0:Lerp(CFrame.lookAlong(Vector3.zero, d) * CFrame.Angles(math.rad(-28 * u), 0, 0), smooth(b / .22)))
			local side = CFrame.lookAlong(Vector3.zero, -d).RightVector
			for _, k in { 1, -1 } do
				local name = k == 1 and 'Right' or 'Left'
				him:Arm(name, eye + side * (-.85 * k) + V(0, -.45, 0) - d * (.7 + 2.6 * (1 - u)), V(0, -1, 0) - side * (.3 * k), d, smooth((b - .1) / .16), V(0, -1, 0))
				local tuck = 62 * math.sin(math.min(u * 1.25, 1) * math.pi / 2)
				him:Turn(name .. 'UpperLeg', 'X', tuck * (k == 1 and 1 or .6)):Turn(name .. 'LowerLeg', 'X', -tuck * 1.3)
			end
			him:Face({ roar = 1, stare = .6 }, smooth(b / .2))
			lamp.CFrame = CFrame.new(p + d * 2 + V(0, .7, 0)) light.Brightness = 2.1
			if mine and not player:GetAttribute('EHMartyKillAt') then
				-- your head comes round to it, and then you go over backwards
				local fall = smooth((u - .72) / .28)
				local pos = eye + d * (.8 * fall) - V(0, .9 * fall, 0)
				cam.CFrame = S.cam0:Lerp(CFrame.lookAt(pos, p), smooth((os.clock() - S.camT) / .3)) * CFrame.Angles(0, 0, math.rad(7 * fall))
				require(U.F3Mono).Set(.8 * smooth(b / LEAP), 0) -- (R112: the colour goes; the scream grows out of this picture)
				if b > LEAP * .6 then once('fx', function() require(U.HorrorFx).Grab() end) end
			end
			if b > LEAP + .8 then finish(S) end
		end)
		if not ok then warn('[ElevatorHorror] F3 down: ' .. tostring(err)) finish(S) end
	end)
end
local seen
function M.Step(floor)
	local at = floor:GetAttribute('MF3DownAt')
	if at == seen then return end
	seen = at
	if type(at) == 'number' and workspace:GetServerTimeNow() - at < 1 then play(floor, at) end
end
return M
