--!nonstrict
-- (Dec 25, Ryan: 'I want it to be terrifying ... add occasional jumpscares ... introduce him climbing on the ceiling, not in the giant
-- room, closer to you, and then he poofs') FLOOR 3'S SCENES. Client only; the server only runs the real hunts (Floors.MartyF3).
-- Each part of the floor has ONE scene that always comes, set off by the work itself, never by chance:
--   Gas      the fan clears the fumes and somebody is standing in them. Then he runs.
--   Glass    while the analyser works the lights dip, and each time he is nearer, on the ceiling behind you. Then he is in the room (server).
--   Pool     the third filter drains and he comes up out of it, beside the wheel you just turned.
--   Breakers every breaker lights a part of the hall, and shows him a part nearer. The last one: all light, nobody. Then he drops (server).
--   Hatch    you climb out of the bypass, and hear hands on the ladder below you.
-- (Dec 27) Valve, Shower, Pool, Ladder, Friend and Locker are in Utilities.F3MoreScenes.
-- Between them, from a bag that is shuffled every run, a few that nobody can expect: Ceiling (small rooms only) and Behind.
-- Every scare is a build (small sounds, a dip of light), a hit (Fear.Scare) and an after (the heart, Utilities.FearPulse).
-- SAFETY: a scene makes at most three darks a second and no white flash; nothing touches the camera; a hunt, a cut, a hiding place or going
-- down ends it at once and removes all it made. No blood, no wounds. Studio, in Edit: ServerStorage.ArtTools.SceneTest (M.Test, M.Char, M.Floor).
local Players = game:GetService('Players')
local RunService = game:GetService('RunService')
local Lighting = game:GetService('Lighting')
local U = script.Parent
local F = require(U.F3Figure)
local Fear = require(U.MartyFear)
local Pulse = require(U.FearPulse)
local RunSteps = require(U.MartyRunSteps)
local GFX = require(U.MartyGlitchFx)
local Noise = require(U.MartyNoise)
local Refs = require(U.FloorRefs)
local okL, Ledger = pcall(require, U.ScareLedger)
local player = Players.LocalPlayer
local V = Vector3.new
local M = { Log = {} }
local Pace=require(script.Parent.F3Pacing)
local Ahead = require(U.F3Ahead) -- (R75) scares built round what you are doing, not round a place
local Gone = require(U.F3Gone) -- (R75) how he leaves
local BAG={'Hole'} -- (Dec 27: was Ceiling, on all fours over your head. He crawls in one hunt a run and nowhere else)
local GAP,FIRST={90,140},92
-- the small rooms (authored space): x from, x to. All z -80..-30, floor -280, ceiling -264
local ROOMS = { { -200, -130 }, { -130, -50 }, { -50, 50 }, { 50, 130 }, { 130, 200 } }
local CEIL, HALL = -264, -292.5
local R = nil -- this run

local function root() local c = M.Char or player.Character return c and c:FindFirstChild('HumanoidRootPart') end
local function flat(v) return V(v.X, 0, v.Z) end
local function unit(v, or_) v = flat(v) return v.Magnitude > .05 and v.Unit or or_ or V(0, 0, -1) end
local function cam() return workspace.CurrentCamera end
local function lookingAt(p, dot) local d = p - cam().CFrame.Position return d.Magnitude > .1 and cam().CFrame.LookVector:Dot(d.Unit) > (dot or .9) end
local function hunted(floor) local s = floor:GetAttribute('MF3State') return s == 'Hunt' or s == 'Search' or s == 'Drop' or s == 'Telegraph' or s == 'Kill' or s == 'Closet' end
local frameDt = 1 / 60 -- (Dec 27) looks are counted in real time, whatever the frame rate
RunService.RenderStepped:Connect(function(dt) frameDt = math.min(dt, .1) end)
local function stopped(floor, hide)
	if M.Test then return floor.Parent == nil end
	return floor.Parent == nil or hunted(floor) or player:GetAttribute('EHCinematic') ~= nil or (player:GetAttribute('EHHiding') ~= nil and not hide) or player:GetAttribute('EHInVent') ~= nil
		or (player:GetAttribute('EHLifeState') or 'Alive') ~= 'Alive' or player:GetAttribute('EHMartyKillAt') ~= nil
end
local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Exclude
local function ray(from, dir)
	local ex = {}
	for _, p in Players:GetPlayers() do if p.Character then table.insert(ex, p.Character) end end
	if M.Char then table.insert(ex, M.Char) end
	rp.FilterDescendantsInstances = ex rp.RespectCanCollide = true
	return workspace:Raycast(from, dir, rp)
end
local function clear(a, b) return ray(a, b - a) == nil end
-- the same for eyes: an invisible wall (a rail's collider) does not hide anything
local function sees(a, b)
	for _ = 1, 6 do
		local h = ray(a, b - a)
		if not h then return true end
		if h.Instance.Transparency < .9 then return false end
		a = h.Position + (b - a).Unit * .3
		if (b - a).Magnitude < 1 then return true end
	end
	return false
end
-- the floor under a point, only if it is level with `y` and a man fits there
local function ground(p, y)
	local h = ray(V(p.X, y + 5, p.Z), V(0, -7, 0))
	if not h or math.abs(h.Position.Y - y) > .8 then return nil end
	local op = OverlapParams.new()
	op.FilterType = Enum.RaycastFilterType.Include op.FilterDescendantsInstances = { R and R.floor or workspace } op.RespectCanCollide = true
	for _, x in workspace:GetPartBoundsInBox(CFrame.new(p.X, h.Position.Y + 3.4, p.Z), V(2.4, 5, 2.4), op) do if x ~= h.Instance then return nil end end
	return h.Position
end
local function feetY() local r = root() if not r then return nil end local h = ray(r.Position, V(0, -8, 0)) return h and h.Position.Y or r.Position.Y - 3 end

------------------------------------------------------------------ one scene
local C = {}
C.__index = C
local lamps = {}
RunService.RenderStepped:Connect(function(dt)
	for i = #lamps, 1, -1 do
		local f = lamps[i]
		local w, l = f.lamp, f.lamp.real
		if not f.shown or w.gone then w.Enabled = false end
		if f.shown and not w.gone then w.Enabled = true end
		local want = w.Enabled and w.Brightness or 0
		l.Range = w.Range
		l.Brightness += (want - l.Brightness) * (1 - math.exp(-math.min(dt, .05) * (want > l.Brightness and 16 or 11)))
		if w.gone and l.Brightness < .02 then f.light:Destroy() table.remove(lamps, i) end
	end
end)
local function new(floor) return setmetatable({ floor = floor, off = F.Offset(floor), made = {}, t0 = os.clock() }, C) end
function C:ok() return not self.dead and not stopped(self.floor, self.hide) and os.clock() - self.t0 < 30 and root() ~= nil end
function C:W(x, y, z) return V(x, y, z) + self.off end
-- waits; false = the scene has to stop. test() true ends the wait early
function C:wait(sec, test)
	local t = os.clock()
	while os.clock() - t < sec do
		if not self:ok() then return false end
		if test and test(os.clock() - t) then return true, true end
		RunService.RenderStepped:Wait()
	end
	return self:ok()
end
function C:man(pose)
	local f = F.New(pose)
	if not f then self.dead = true return nil end
	-- a weak cold light in front of him: a shape in the dark is not a scare if nobody can see it
	local a = Instance.new('Part')
	a.Name = 'F3SceneLight' a.Anchored = true a.CanCollide = false a.CanQuery = false a.CanTouch = false a.Transparency = 1 a.Size = V(.1, .1, .1)
	local l = Instance.new('PointLight')
	l.Color = Color3.fromRGB(190, 206, 212) l.Range = 11 l.Brightness = 1.1 l.Shadows = false l.Parent = a
	a.Parent = workspace
	-- (R76) a light that switches on is a flash. What the scenes set here is only what is wanted; the real lamp follows it in about a tenth of a second
	l.Brightness = 0
	f.light = a f.lamp = { Range = 11, Brightness = 1.1, Enabled = true, real = l, up = false }
	table.insert(lamps, f)
	table.insert(self.made, f)
	return f
end
function C:lit(f) local h = f:Head().Position f.light.CFrame = CFrame.new(h + (cam().CFrame.Position - h).Unit * 3 + V(0, 1, 0)) end
function C:gone(f) f:Show(false) end
-- the picture sinks to black (k 0..1) on this screen only
function C:shade(k)
	if not self.cc then self.cc = Instance.new('ColorCorrectionEffect') self.cc.Name = 'F3Scene' self.cc.Parent = Lighting table.insert(self.made, self.cc) end
	self.cc.Brightness = -k self.cc.Contrast = 0
end
-- one dip: down, `fn` in the dark, up. About .5 s, so never more than two a second
function C:dip(depth, fn, up)
	local t = os.clock()
	Fear.Cue('elec', { vol = .8, life = 1.2 })
	while os.clock() - t < .12 do if not self:ok() then return false end self:shade(depth * F.Smooth((os.clock() - t) / .12)) RunService.RenderStepped:Wait() end
	self:shade(depth)
	if fn then fn() end
	if not self:wait(.12) then return false end
	t = os.clock()
	up = up or .3
	while os.clock() - t < up do if not self:ok() then return false end self:shade(depth * (1 - F.Smooth((os.clock() - t) / up))) RunService.RenderStepped:Wait() end
	self:shade(0)
	return true
end
function C:clean()
	if self.undo then pcall(self.undo) self.undo = nil end
	for _, x in self.made do
		if type(x) == 'table' and x.lamp then x.lamp.gone = true end -- (his light fades out by itself)
		-- (a scene that was cut short while the picture was dark eases back; it never jumps)
		if x == self.cc and self.cc.Parent and self.cc.Brightness < -.02 then
			local cc, b, t0 = self.cc, self.cc.Brightness, os.clock()
			task.spawn(function() while os.clock() - t0 < .35 do cc.Brightness = b * (1 - F.Smooth((os.clock() - t0) / .35)) RunService.RenderStepped:Wait() end cc:Destroy() end)
		else pcall(function() x:Destroy() end) end
	end
	table.clear(self.made)
end
local FACE = { roar = 1, stare = .5 }
-- his head at arm's length in the middle of your view, a seconds in
local function pin(him, a, sec)
	local cf = cam().CFrame
	local look = unit(cf.LookVector)
	local d = 3.4 - 1.35 * (1 - (1 - math.clamp(a / .14, 0, 1)) ^ 3) - .3 * a / sec
	local n = .05 * math.clamp(a / .1, 0, 1)
	local j = V(math.noise(a * 21, 1) * n, math.noise(a * 23, 2) * n, math.noise(a * 19, 3) * n)
	him:Pose('S3'):Turn('Head', 'Z', 14 * math.sin(a * 9)):PlaceHead(cf.Position + look * d + V(0, -.15, 0) + j, CFrame.lookAlong(Vector3.zero, -look))
	him:Face(FACE, math.clamp(a / .09, 0, 1))
	if him.light then him.light.CFrame = CFrame.new(cf.Position + look * .6 + V(0, .9, 0)) end
end
M.Pin = pin
-- room for him in front of you?
function M.Room() local cf = cam().CFrame local h = ray(cf.Position, unit(cf.LookVector) * 4.5) return not (h and h.Distance < 3) end
-- IN YOUR FACE: from wherever he is, at arm's length in the middle of your view, his mouth open; then black, then nobody
function C:face(him, sec, id)
	if not M.Room() then return self:vanish(him) end -- (nose against a wall: there is no room for him)
	if not Ahead.Maul(self, him, math.max(sec, .55), id) then return false end -- (R75: his head and both hands, never still, and far louder)
	self:shade(1)
	self:gone(him)
	if not self:wait(.2 + math.random() * .35) then return false end
	local t = os.clock()
	while os.clock() - t < .8 do if not self:ok() then return false end self:shade(1 - F.Smooth((os.clock() - t) / .8)) RunService.RenderStepped:Wait() end
	return true -- (R76: and then nothing. The quiet after it is his)
end
-- (R75) he leaves: at a sprint, behind the nearest thing that hides him. Nowhere to go: the light fails for one breath and he is not there
function C:vanish(him)
	Pulse.Kick(.7)
	local ok = Gone.Go(him, self.floor, 38, function() return self:ok() end)
	self:gone(him)
	return ok
end
-- on all fours at you, over open floor. true when he has reached you
function C:rush(him, speed, reach)
	local phase, last, at = 0, os.clock(), him.at.Position
	Noise.Play('Hiss', at + V(0, 3, 0), 1.6)
	him.lamp.Range = 13
	while true do
		if not self:ok() then return false end
		local t = os.clock() local dt = math.min(t - last, 1 / 20) last = t
		local to = flat(root().Position - at)
		if to.Magnitude < reach then return true end
		if t - self.t0 > 28 or ray(at + V(0, 2.4, 0), to.Unit * math.min(to.Magnitude, 3)) then return false, 'wall' end
		at += to.Unit * math.min(speed * dt, to.Magnitude)
		local b = phase
		phase += speed * dt / (F.Stride or 2.65)
		him:Cycle('C', phase):Place(CFrame.lookAlong(at, to.Unit))
		him:Face(FACE, 1)
		self:lit(him)
		if RunSteps.Contact(b, phase, 4) then RunSteps.Crawl(at, him.at.RightVector, phase, to.Magnitude) end
		Pulse.Near('scene', to.Magnitude, .3)
		RunService.RenderStepped:Wait()
	end
end

------------------------------------------------------------------ the scenes
local X = {}
M.X = X
-- which small room, if any
local function room(c)
	local r = root()
	if not r then return nil end
	local p = r.Position - c.off
	if p.Y > -271 or p.Y < -279.5 or p.Z > -31 or p.Z < -79 then return nil end
	for i, e in ROOMS do if p.X > e[1] + 1 and p.X < e[2] - 1 then return e, i end end
	return nil
end
-- a clear strip of ceiling over your head, from behind you to in front of you: from, direction, length
local function strip(c)
	local e = room(c)
	if not e then return nil end
	local r, look = root(), unit(cam().CFrame.LookVector)
	local y = CEIL + c.off.Y
	for _, turn in { 0, 25, -25, 50, -50, 80, -80 } do
		local dir = CFrame.Angles(0, math.rad(turn), 0):VectorToWorldSpace(look)
		local side = V(-dir.Z, 0, dir.X)
		local a, b = nil, nil
		for d = -16, 11, 1.5 do
			local good = true
			for _, s in { 0, 1.6, -1.6 } do
				local p = r.Position + dir * d + side * s
				local q = p - c.off
				if q.X < e[1] + 2 or q.X > e[2] - 2 or q.Z > -32 or q.Z < -78 then good = false break end
				local h = ray(V(p.X, y - 5, p.Z), V(0, 9, 0))
				if not h or math.abs(h.Position.Y - y) > .3 then good = false break end
			end
			if good then a = a or d b = d elseif d < 6 then a = nil b = nil else break end
		end
		if a and b and a <= -5 and b >= 7 and sees(cam().CFrame.Position, r.Position + dir * b + V(0, y - 2.2 - r.Position.Y, 0)) then return r.Position + dir * a, dir, b - a, y end
	end
	return nil
end
function X.CanCeiling(c) return strip(c) ~= nil end
function X.Ceiling(c, kind)
	local from, dir, len, y = strip(c)
	if not from then return false end
	local him = c:man('KI1')
	if not him then return false end
	from = V(from.X, y, from.Z)
	local down = V(0, -1, 0)
	local rot = CFrame.fromMatrix(Vector3.zero, dir:Cross(down), down)
	-- build: the lamps sag, and something above and behind you moves
	Fear.Duck(4, .1)
	Noise.Play('Clicks', from, 1.1)
	if not c:wait(1.5) then return false end
	local f2, d2, l2 = strip(c) -- (you walked on while it clicked)
	if not f2 then return false end
	from, dir, len = V(f2.X, y, f2.Z), d2, l2
	rot = CFrame.fromMatrix(Vector3.zero, dir:Cross(down), down)
	if not c:dip(.55, function() him:Cycle('K', 0):Place(rot + from):Show() c:lit(him) end) then return false end
	local gone, phase, last, v = 0, 0, os.clock(), 0
	while gone < len do
		if not c:ok() then return false end
		local t = os.clock() local dt = math.min(t - last, 1 / 20) last = t
		-- he comes in rushes: quick, dead still over your head, quick again
		local over = math.abs(gone - (len - 9)) < 1.2 and (c.held or 0) < .55
		if over then c.held = (c.held or 0) + dt end
		v += ((over and 0 or 15) - v) * (1 - math.exp(-dt * 14))
		gone += v * dt
		local b = phase
		phase += v * dt / (F.Stride or 2.65)
		local p = from + dir * gone
		him:Cycle('K', phase):Place(rot + p)
		c:lit(him)
		if RunSteps.Contact(b, phase, 4) then
			RunSteps.Crawl(p, him.at.RightVector, phase, 6)
		end
		Pulse.Near('scene', math.max(9, (p - root().Position).Magnitude), .3)
		RunService.RenderStepped:Wait()
	end
	-- he stops in front of you, spins round where he hangs, and his face is upside down, looking at you
	Noise.Play('Joints', from + dir * gone, 1.4)
	task.delay(.35, Noise.Play, 'Gurgle', from + dir * gone, .9)
	local p, t0 = from + dir * gone, os.clock()
	local seen = 0
	while os.clock() - t0 < 1.6 and seen < .2 do
		if not c:ok() then return false end
		local u = F.Smoother((os.clock() - t0) / .38)
		him:Cycle('K', phase + u):Blend('KI1', F.Smooth((u - .5) * 2)):Turn('Head', 'X', -25 * u):Place(CFrame.fromAxisAngle(down, math.pi * u) * rot + p):Face(FACE, u * .6)
		c:lit(him)
		if lookingAt(p, .7) then seen += frameDt end
		Pulse.Near('scene', 10, .3)
		RunService.RenderStepped:Wait()
	end
	if kind == 'Face' then return c:face(him, .5, 'behind') end
	Fear.Scare(p, .75, 'lamps')
	him:Face(FACE, 1)
	if not c:wait(.12) then return false end
	return c:vanish(him)
end
-- running steps come up behind you and stop. Turn round.
local function behind(c)
	local r = root()
	local y = feetY()
	if not (r and y) then return nil end
	local back = -unit(cam().CFrame.LookVector)
	for _, turn in { 0, 20, -20, 40, -40 } do
		local d = CFrame.Angles(0, math.rad(turn), 0):VectorToWorldSpace(back)
		if clear(r.Position, r.Position + d * 22) and ground(r.Position + d * 5, y) then return d, y end
	end
	return nil
end
function X.CanBehind(c) return behind(c) ~= nil end
function X.Behind(c)
	local d, y = behind(c)
	if not d then return false end
	local him = c:man('S3')
	if not him then return false end
	local p0 = flat(root().Position) + V(0, y, 0)
	Fear.Duck(5, .1)
	local s, phase = 24, 0
	local last = os.clock()
	while s > 4.5 do
		if not c:ok() then return false end
		local t = os.clock() local dt = math.min(t - last, 1 / 20) last = t
		s -= 13 * dt
		local b = phase
		phase += 13 * dt / 9
		if RunSteps.Contact(b, phase) then RunSteps.Strike(p0 + d * s, V(-d.Z, 0, d.X), phase, s) end
		Pulse.Near('scene', s, .3)
		if lookingAt(p0 + d * s + V(0, 4, 0), .75) then break end -- (you turned early: he is there early)
		RunService.RenderStepped:Wait()
	end
	-- silence. Whoever turns, meets him; whoever does not, hears him leave
	local ok, turned = c:wait(4, function() Pulse.Near('scene', 9, .3) return lookingAt(root().Position + d * 5 + V(0, 1, 0), .55) end)
	if not ok then return false end
	if turned then return c:face(him, .45, 'behind') end
	Noise.Play('Inhale', root().Position + d * 3 + V(0, 2, 0), 1)
	return c:wait(1.2)
end
-- THE GAS
function X.Gas(c)
	local r, y = root(), feetY()
	if not (r and y) then return false end
	Fear.Duck(6, .15)
	for i = 0, 2 do task.delay(i * .9, function() if not c.dead and r.Parent then Noise.Play(i == 1 and 'Inhale' or 'Breath', r.Position + unit(cam().CFrame.LookVector) * 14, .9) end end) end
	if not c:wait(2.1) then return false end
	local look = unit(cam().CFrame.LookVector)
	local at
	for _, dist in { 26, 21, 17, 13 } do
		for _, turn in { 0, 18, -18, 36, -36, 60, -60, 100, -100, 150, -150, 180 } do
			local p = root().Position + CFrame.Angles(0, math.rad(turn), 0):VectorToWorldSpace(look) * dist
			local g = ground(p, y)
			if g and clear(root().Position, g + V(0, 3, 0)) and clear(root().Position - V(0, 1.6, 0), g + V(0, 1.4, 0)) then at = g break end
		end
		if at then break end
	end
	if not at then return false end
	local him = c:man('S1')
	if not him then return false end
	if not c:dip(.6, function() him:Place(CFrame.lookAlong(at, unit(root().Position - at))):Show() c:lit(him) end) then return false end
	Noise.Play('Clicks', at + V(0, 5, 0), 1.2)
	local seen = 0
	if not c:wait(5, function(a)
		Pulse.Near('scene', 30, .3)
		him:Pose('S1'):Turn('Head', 'Z', 30 * F.Smoother((a - .5) / 1.2)):Place(CFrame.lookAlong(at, unit(root().Position - at)))
		c:lit(him)
		if lookingAt(at + V(0, 4, 0), .82) then seen += frameDt end
		return seen > 1.1
	end) then return false end
	Fear.Cue('metal', { at = at, vol = 1.8, speed = .8, near = 20, life = 2 })
	local there, why = c:rush(him, 30, 5)
	if not there then if why == 'wall' then return c:vanish(him) end return false end
	return c:face(him, .55, 'approach')
end
-- THE GLASS (n = 1, 2, 3): the lab, while the analyser works (the lab window is at z -80, you stand at z -36)
function X.Glass(c, n)
	if n == 3 then
		-- nobody at the window. The knocking is on this side now
		-- A pair beyond the glass. Wait for the listener to turn before answering on their side.
		local glass=c:W(62,-276,-76)
		local function tap(at,vol,speed)
			Fear.Cue('knock',{at=at,vol=vol,speed=speed,near=18,life=1.5,muffle=false})
		end
		tap(glass,.92,.78)
		if not c:wait(.32) then return false end
		tap(glass,.62,.73)
		if not c:wait(1.3) then return false end
		local ok,turned=c:wait(2.8,function() return lookingAt(glass,.78) end)
		if not ok then return false end
		local here=root().CFrame
		local reply=here:PointToWorldSpace(V(2,1,4))
		tap(reply,1.1,.78)
		if turned and c:wait(.32) then tap(reply,.72,.73) end
		return true
	end
	-- 1: far off by the window, on the ceiling, upside down. 2: the same, half the room nearer, and his mouth is open
	local down, d = V(0, -1, 0), V(0, 0, 1)
	local at
	for _, x in n == 1 and { 100, 80, 110, 70, 90 } or { 88, 94, 82, 100, 76 } do
		for _, z in n == 1 and { -73, -69 } or { -57, -61, -53 } do
			local p, good = c:W(x, CEIL, z), true
			for _, s in { V(0, 0, 0), V(2, 0, 0), V(-2, 0, 0), V(0, 0, 2), V(0, 0, -2) } do local h = ray(p + s - V(0, 5, 0), V(0, 9, 0)) if not h or math.abs(h.Position.Y - p.Y) > .3 then good = false break end end
			if good and sees(cam().CFrame.Position, p - V(0, 2, 0)) then at = p break end
		end
		if at then break end
	end
	if not at then return false end
	local him = c:man('KI1')
	if not him then return false end
	him.lamp.Range = 12 him.lamp.Brightness = 1.4
	local function pose(a) him:Pose('KI1'):Turn('Head', 'X', -25):Turn('Head', 'Z', n == 2 and 22 * F.Smoother(a) or 0):Place(CFrame.fromMatrix(at, d:Cross(down), down)):Face(FACE, n == 2 and .6 or 0) c:lit(him) end
	Noise.Play('Clicks', at, .9 + .3 * n) if not c:wait(1.3) then return false end
	if not c:dip(.75, function() him:Show() pose(0) end) then return false end
	Noise.Play(n == 1 and 'Joints' or 'Gurgle', at, 1 + .3 * n)
	local seen = 0
	if not c:wait(6, function(a) pose(a - .8) Pulse.Near('scene', n == 1 and 42 or 22, .3) if lookingAt(him:Head().Position, .9) then seen += frameDt end return seen > (n == 1 and .9 or 1.1) end) then return false end
	if n == 2 and seen > .1 then Fear.Scare(at, .8, 'door') him:Face(FACE, 1) if not c:wait(.25) then return false end return c:vanish(him) end
	return c:dip(.9, function() c:gone(him) end)
end
-- THE POOL of filter i
function X.Pool(c, i)
	local w = Refs.Find(c.floor, 'BedWater' .. i)
	local st = Refs.Find(c.floor, 'BedStand' .. i)
	if not (w and st) then return false end
	local out = unit(st.Position - w.Position)
	out = math.abs(out.X) > .5 and V(math.sign(out.X), 0, 0) or out
	local at = V(st.Position.X, w.Position.Y - .7, root().Position.Z) - out * 8.5
	at = V(at.X, at.Y, math.clamp(at.Z, w.Position.Z - w.Size.Z / 2 + 4, w.Position.Z + w.Size.Z / 2 - 4))
	local him = c:man('S1')
	if not him then return false end
	Fear.Duck(6, .12)
	for k = 0, 3 do Fear.Cue('drip', { at = at, vol = 1.6, near = 14, life = 1.5, muffle = false }) if not c:wait(.28) then return false end end
	Fear.Cue('water', { at = at, vol = 2.2, speed = .7, near = 16, life = 4, muffle = false })
	Noise.Play('Gurgle', at + V(0, 4, 0), 1.3)
	local seen, t0 = 0, os.clock()
	him:Show()
	while true do
		if not c:ok() then return false end
		local a = os.clock() - t0
		local u = F.Smoother(a / 2)
		local face = unit(root().Position - at)
		him:Pose('S1'):Turn('Head', 'X', 28 * (1 - u) - 8 * u):Turn('Head', 'Z', 26 * F.Smoother((a - 1.8) / .8)):Place(CFrame.lookAlong(at - V(0, 6.6 * (1 - u) + .6, 0), face))
		c:lit(him)
		Pulse.Near('scene', 12, .3)
		if a > 1.2 and lookingAt(him:Head().Position, .85) then seen += frameDt end
		if (a > 2.3 and seen > .7) or a > 5 then break end
		RunService.RenderStepped:Wait()
	end
	if seen>.2 then Noise.Play('Inhale',at+V(0,4,0),.8) end
	return c:vanish(him)
end
-- BREAKER i was the n-th one: how far down the hall he stands now
function X.Breaker(c, i, n)
	local b = Refs.Find(c.floor, 'Breaker' .. i)
	if not b then return false end
	-- the filter beds lie right behind the cabinets: he stands up on a rim of them, over the water. The far bed, the near bed's far
	-- side, the near rim over your shoulder
	local far = ({ 55, 36, 10 })[n]
	local span = ({ { -140, -150 }, { -123, -131 }, { -90, -98 } })[n]
	if not far then return false end
	local at
	for _, dx in { 0, 5, -5, 10, -10, 16, -16 } do
		for z = span[1], span[2], -.5 do
			local h = ray(V(b.Position.X + dx, HALL + 14 + c.off.Y, z + c.off.Z), V(0, -12, 0))
			if h and h.Instance.Name == 'Coping' and sees(root().Position + V(0, 1.5, 0), h.Position + V(0, 5.7, 0)) then at = h.Position break end
		end
		if at then break end
	end
	if not at then return false end
	local him = c:man(n == 1 and 'S1' or 'S2')
	if not him then return false end
	him.lamp.Range = 18 him.lamp.Brightness = 3.2
	him:Place(CFrame.lookAlong(at, unit(root().Position - at))):Show()
	c:lit(him)
	if not c:wait(.7) then return false end
	-- three steps, then nothing: you turn round
	for k = 1, 3 do RunSteps.Strike(at, V(1, 0, 0), k / 2, far * .45) if not c:wait(.36) then return false end end
	local seen = 0
	if not c:wait(5, function() c:lit(him) Pulse.Near('scene', far, .3) if lookingAt(at + V(0, 4, 0), .9) then seen += frameDt end return seen > .25 end) then return false end
	if seen <= .1 then return c:dip(.95, function() c:gone(him) end, .5) end
	-- (R69, Ryan: quick, not staring) the moment you have him he drops off the back of the rim, into the water you just shut
	Noise.Play('Hiss', at + V(0, 4, 0), 1.4)
	local away, t0 = unit(at - root().Position), os.clock()
	while os.clock() - t0 < .42 do
		if not c:ok() then return false end
		local u = (os.clock() - t0) / .42
		him:Mix('S2', 'Land', F.Smooth(u * 2.2)):Place(CFrame.lookAlong(at + away * 3.2 * u + V(0, 2.6 * u - 11 * u * u, 0), -away)):Face({ grin = 1 }, 1)
		c:lit(him)
		RunService.RenderStepped:Wait()
	end
	Fear.Cue('water', { id = 'rbxassetid://9117644077', at = at + away * 3, vol = 4, startAt = .3, near = 14, life = 3, muffle = false, exact = true })
	Pulse.Kick(.8)
	c:gone(him)
	return c:wait(.6) or true
end
-- THE HATCH: he is on the ladder below you
function X.Hatch(c)
	local top = c:W(0, HALL, -127.2)
	Fear.Duck(5, .1)
	local him = c:man('C1')
	if not him then return false end
	for k = 0, 3 do Fear.Cue('clunk', { at = top - V(0, 11 - 2 * k, 0), vol = 1.5 + .3 * k, speed = 1.1, near = 18, life = 1.5, muffle = false }) if not c:wait(.34) then return false end end
	local out = -unit(root().Position - top) -- (his face and his hands toward you)
	him:Show()
	local t0, phase = os.clock(), 0
	while os.clock() - t0 < 1.3 do
		if not c:ok() then return false end
		local u = (os.clock() - t0) / 1.3
		local b = phase
		phase += 1.6 / 60
		if RunSteps.Contact(b, phase, 4) then Fear.Cue('clunk', { at = top, vol = 1.2, speed = 1.2, near = 16, life = 1, muffle = false }) end
		him:Cycle('C', phase):Turn('Head', 'X', -30 * F.Smooth(u)):Place(CFrame.fromMatrix(top - V(0, 11 * (1 - F.Smooth(u)) + .1, 0) + out * -.4, V(0, 1, 0):Cross(out), out)):Face(FACE, u)
		c:lit(him)
		Pulse.Near('scene', 12, .3)
		RunService.RenderStepped:Wait()
	end
	out = unit(root().Position - top)
	Noise.Play('Joints', top, 1.4)
	if not c:wait(.45) then return false end
	him:Pose('Land'):Place(CFrame.lookAlong(top + out * 3, out))
	local there, why = c:rush(him, 26, 5)
	if there then return c:face(him, .5, 'sweep') end
	if why == 'wall' then return c:vanish(him) end
	return false
end

-- (Dec 27) the new ones, and the pool again
local More = require(U.F3MoreScenes)
M.More = More
More.Install(X, { root = root, flat = flat, unit = unit, cam = cam, lookingAt = lookingAt, sees = sees, ground = ground, feetY = feetY, ray = ray, showers = setmetatable({}, { __mode = 'k' }) })
require(U.F3Abstract).Install(X, { root = root, flat = flat, unit = unit, cam = cam, lookingAt = lookingAt, sees = sees, ground = ground, feetY = feetY }) -- (Dec 27) Runner, Hole, and the ladder again
Ahead.Install(X, { root = root, flat = flat, unit = unit, cam = cam, lookingAt = lookingAt, sees = sees, feetY = feetY, ray = ray, test = function() return M.Test == true end })
local KEY = { Runner = true, Valve = true, Ladder = true, Friend = true, Locker = true, Glass = true, Door = true,
	Cross = true, Pass = true, Turn = true, Tilt = true, Nearer = true, Walkoff = true, Peek = true, Edge = true, Beside = true, Ajar = true, Above = true, Bolt = true, Steam = true, Hole = true }
local LOUD = { Ladder = true, Door = true, Runner = true }
-- (R76, Ryan: 'you can only use each type of scare MAXIMUM twice ... space out the same scares') every one of these plays ONCE a run. What it is
-- made of (KIND) never comes twice running, and never again near the place where one of the last three happened
local WILD = {
	run = { 'Cross', 'Pass', 'Tilt', 'Nearer', 'Walkoff', 'Peek', 'Edge', 'Ajar', 'Above', 'Bolt', 'Steam' },
	work = { 'Beside', 'Above', 'Steam' },
	still = { 'Hole', 'Walkoff', 'Peek', 'Bolt', 'Above', 'Edge' },
}
local KIND = { Cross = 'run', Pass = 'run', Tilt = 'run', Turn = 'run', Runner = 'run', Nearer = 'stand', Walkoff = 'stand', Edge = 'stand', Hole = 'stand', Friend = 'stand',
	Peek = 'hide', Ajar = 'hide', Beside = 'close', Ladder = 'close', Door = 'close', Locker = 'sound', Valve = 'sound', Above = 'sound', Glass = 'sound', Bolt = 'thing', Steam = 'thing' }
local LONG = { BW3DosingValve = true, BW3FanPrime = true, BW3F4Wheel = true } -- jobs long enough for somebody to walk up behind you

------------------------------------------------------------------ playing them
local running, lastEnd = nil, -math.huge
local function play(floor,id,a,b,debugRun,pre)
	if running then return false end
	local token
	if not debugRun then
		token=Pace.Begin(floor,id,KEY[id],false,id=='Door') -- (the door is owed: it does not wait for the rest to be over)
		if not token then return false end
	end
	local c = pre or new(floor) -- (pre: the one that already found its spot)
	running = c
	player:SetAttribute('EHF3Scene', id)
	task.spawn(function()
		local ok, res = pcall(X[id], c, a, b)
		c.dead = true
		Pace.Finish(token,ok and res,LOUD[id])
		c:clean()
		if not (ok and res) then require(U.F3Mono).Off(.4) end
		if not ok then warn('[ElevatorHorror] F3 scene ' .. id .. ': ' .. tostring(res)) end
		table.insert(M.Log, { id = id, ok = ok, res = res, a = a })
		if ok and res and okL and Ledger.Hook then pcall(Ledger.Hook, 'f3s:' .. id) end
		if R and ok and res and R.floor == floor then
			R.count[id] = (R.count[id] or 0) + 1
			R.kindWas = KIND[id]
			local r = root()
			if r then table.insert(R.last, 1, r.Position) R.last[4] = nil end
		end
		running = nil lastEnd = os.clock()
		player:SetAttribute('EHF3Scene', nil)
	end)
	return true
end
function M.Busy() return running ~= nil end
function M.Run(id, a, b)
	local floor = M.Floor or (R and R.floor)
	if not floor then return 'no floor' end
	return play(floor,id,a,b,RunService:IsStudio())
end
local function queue(id, seconds, a, b, can) table.insert(R.q, { id = id, untilT = os.clock() + seconds, a = a, b = b, can = can }) end
local function start(floor)
	local rng = Random.new(math.floor((floor:GetAttribute('ActivatedAt') or os.clock()) * 10) % 1e6 + player.UserId % 1e4)
	R = { floor = floor, q = {}, seen = {}, bag = {}, rng = rng, shut = 0, count = {}, yaws = {}, last = {}, wildAt = os.clock() + rng:NextNumber(12, 30) }
	for _, k in { 'ExtractFanAt', 'BypassOpenAt', 'MetMartyAt' } do R.seen[k] = floor:GetAttribute(k) end
	for i = 1, 6 do R.seen['Bed' .. i] = floor:GetAttribute('Bed' .. i .. 'ShutAt') if R.seen['Bed' .. i] and i ~= 4 then R.shut += 1 end end
	for i = 1, 4 do R.seen['Br' .. i] = floor:GetAttribute('Breaker' .. i .. 'At') end
	R.glass = (floor:GetAttribute('AnalyseProgress') or 0)>=55 and 3 or 0
end
local wild
local function near(p, d) local r = root() return p ~= nil and r ~= nil and (r.Position - p).Magnitude < d end
local function watch(floor)
	local function fresh(attr, key)
		local v = floor:GetAttribute(attr)
		key = key or attr
		if v ~= nil and R.seen[key] ~= v then R.seen[key] = v return true end
		return false
	end
	local off = F.Offset(floor)
	local r = root()
	if not r then return end
	local q = r.Position - off
	if fresh('MetMartyAt') then R.nextAt = os.clock() + FIRST end
	-- No fake charge when ventilation succeeds. Let the machinery winding down be audible.
	local a = floor:GetAttribute('AnalyseProgress')
	if a and R.glass==0 and a>=55 then
		R.glass=3
		queue('Glass', 4, R.glass, nil, function() local p = root().Position - off return p.X > 50 and p.X < 130 and p.Z > -78 and p.Y > -284 end)
	end
	for i = 1, 6 do
		if i ~= 4 and fresh('Bed' .. i .. 'ShutAt', 'Bed' .. i) then
			R.shut += 1
		end
	end
	-- (R75, Ryan: 'the water stuff shouldn't be overused'; 'as soon as I'm done with a task I'm outta there') Pool, Shower and the figure
	-- on the filter rim (Breaker) no longer play: they waited at the job you had already left. X.* stays for M.Run
	-- Leave the hatch clear for the real escape sequence.
	-- (Dec 27) down in the bypass: the first turn of the wheel, your back to the ladder
	local turns = floor:GetAttribute('WheelTurns') or 0
	if turns >= 1 and not R.seen.Ladder then R.seen.Ladder = true queue('Ladder', 12, nil, nil, function() return X.CanLadder({ floor = floor }) end) end
	local job = player:GetAttribute('EHActiveInteraction')
	if LONG[job] and R.job ~= job then queue('Valve', 2, job, nil, function() return player:GetAttribute('EHActiveInteraction') == job end) end
	R.job = job
end
-- how far you have turned in the last half second (radians, signed)
local function turned(t)
	local look = cam().CFrame.LookVector
	local y = math.atan2(-look.X, -look.Z)
	table.insert(R.yaws, { t = t, y = y })
	while #R.yaws > 0 and t - R.yaws[1].t > .55 do table.remove(R.yaws, 1) end
	local sum = 0
	for i = 2, #R.yaws do local d = R.yaws[i].y - R.yaws[i - 1].y sum += math.atan2(math.sin(d), math.cos(d)) end
	return math.abs(sum)
end
-- (R75) one try a tenth of a second, so a search for the right spot never costs a frame
function wild(floor, t)
	local swing = turned(t)
	if player:GetAttribute('EHL3Task') or #R.q > 0 or not Pace.Ready(floor, true) then R.list = nil return false end
	local st = floor:GetAttribute('Stage')
	if st == 'Arrival' or st == 'Lift' then return false end
	-- you looked over your shoulder. Most of the time there is nothing there
	if swing > 1.9 and t > (R.turnAt or 0) and not R.count.Turn and R.kindWas ~= 'run' then
		R.turnAt = t + 7
		if R.rng:NextNumber() < .42 then
			local c = new(floor)
			if X.CanTurn(c) then return play(floor, 'Turn', nil, nil, nil, c) end
		end
	end
	if t < R.wildAt then return false end
	local r = root()
	local kind = player:GetAttribute('EHActiveInteraction') and 'work' or flat(r.AssemblyLinearVelocity).Magnitude > 7 and 'run' or 'still'
	if R.kind ~= kind then R.kind = kind R.list = nil R.since = t end
	if not R.list then
		-- standing about is not enough: a while of it is
		if kind == 'still' and t - R.since < 5 then return false end
		for _, p in R.last do if kind ~= 'work' and (p - r.Position).Magnitude < 24 then return false end end -- (never where the last ones were)
		R.list = {}
		for _, id in WILD[kind] do if not R.count[id] and not (R.tried and R.tried[id]) and KIND[id] ~= R.kindWas then table.insert(R.list, { id = id, k = R.rng:NextNumber() }) end end
		table.sort(R.list, function(a, b) return a.k > b.k end)
	end
	local e = table.remove(R.list, 1)
	if not e then R.list = nil R.wildAt = t + .4 return false end
	local c = new(floor)
	if X['Can' .. e.id] == nil or X['Can' .. e.id](c) then
		R.list = nil R.wildAt = t + R.rng:NextNumber(4, 18)
		return play(floor, e.id, nil, nil, nil, c)
	end
	return false
end
local function step(floor)
	if not R or R.floor ~= floor then start(floor) end
	watch(floor)
	local t = os.clock()
	for i = #R.q, 1, -1 do if t > R.q[i].untilT then table.remove(R.q, i) end end
	if running then return end
	-- hiding: once he has gone, there is a second breath in there
	if player:GetAttribute('EHHiding') then
		R.hidAt = R.hidAt or t
		if t - R.hidAt > 4 and not hunted(floor) and not R.count.Locker and floor:GetAttribute('MF3SawUserId') ~= player.UserId and Pace.Ready(floor, true) then play(floor, 'Locker') end
		return
	end
	R.hidAt = nil
	if stopped(floor) then return end
	-- the stair: only the moment you are half way up it, so it can never wait in the queue
	if not R.count.Runner and (R.tryRun or 0) < t then
		R.tryRun = t + .1
		if Pace.Ready(floor, true) and X.CanRunner(new(floor)) then play(floor, 'Runner') return end
	end
	if Pace.Ready(floor, true) then
		for i, e in R.q do
			local ok, can = pcall(e.can)
			if ok and can then table.remove(R.q, i) play(floor, e.id, e.a, e.b) return end
		end
		-- the two that wait for the right picture: your friend standing still, a shower in front of you
		if #R.q == 0 and (R.tryKey or 0) < t and not player:GetAttribute('EHL3Task') and not player:GetAttribute('EHActiveInteraction') then
			R.tryKey = t + .5
			for _, id in { 'Friend' } do
				if not R.count[id] and X['Can' .. id](new(floor)) then play(floor, id) return end
			end
		end
	end
	-- (R76) THE DOOR: he has gone, out of the lab. You go for the way out
	local left = floor:GetAttribute('MF3LabLeftAt')
	if left and not R.count.Door and workspace:GetServerTimeNow() - left > 1.6 and not player:GetAttribute('EHL3Task') then
		local c = new(floor)
		if X.CanDoor(c) and play(floor, 'Door', nil, nil, nil, c) then return end
	end
	if wild(floor, t) then return end
	if not Pace.Ready(floor) then return end
	-- the ones nobody can expect: never beside a scene that is due, never on top of another scare
	if true or #R.q > 0 or #R.bag == 0 or not R.nextAt or t < R.nextAt or t - lastEnd < 18 then return end
	local st = floor:GetAttribute('Stage')
	if st == 'Arrival' or st == 'Lift' or player:GetAttribute('EHL3Task') or player:GetAttribute('EHActiveInteraction') then return end
	if st == 'Vent' or (floor:GetAttribute('AnalyseProgress') and st == 'Samples') then return end -- (their own scene is close)
	if (R.tryAt or 0) > t then return end
	R.tryAt = t + .6
	for i, id in R.bag do
		local c = new(floor)
		if (i == 1 or #R.bag < #BAG) and X['Can' .. id](c) then
			table.remove(R.bag, i)
			R.nextAt = t + R.rng:NextNumber(GAP[1], GAP[2])
			play(floor,id)
			return
		end
	end
end
function M.Start(getFloor, scope)
	local acc = 0
	scope:Add(RunService.RenderStepped:Connect(function(dt)
		local floor = getFloor()
		if not floor then
			if R then R = nil Fear.Soft = nil Pulse.Clear() pcall(Fear.Clear) end
			return
		end
		Fear.Soft = true -- (R76) on this floor only a scream in your face is loud
		pcall(Fear.Step, dt)
		Fear.Quiet(.3) -- (Utilities.FearPulse is the heart here; no panting)
		acc += dt
		if acc < .1 then return end
		acc = 0
		local ok, e = pcall(step, floor)
		if not ok and not M.warned then M.warned = true warn('[ElevatorHorror] F3 scenes: ' .. tostring(e)) end
	end))
	scope:Add(function() if running then running.dead = true running:clean() end R = nil Pulse.Clear() player:SetAttribute('EHF3Scene', nil) end)
end
return M
