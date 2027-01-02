--!nonstrict
-- (Dec 25, Ryan: 'I want it to be terrifying ... add occasional jumpscares ... introduce him climbing on the ceiling, not in the giant
-- room, closer to you, and then he poofs') FLOOR 3'S SCENES. Client only; the server only runs the real hunts (Floors.MartyF3).
-- This is the director: what plays, when, how often. The scenes themselves are in F3MoreScenes (Valve, Ladder, Friend, Locker), F3Abstract
-- (Runner, Ladder), F3Ahead (what finds you) and F3Moves (R77: every way he moves that is not running).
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
local okL, Ledger = pcall(require, U.ScareLedger)
local player = Players.LocalPlayer
local V = Vector3.new
local M = { Log = {} }
local Pace=require(script.Parent.F3Pacing)
local Ahead = require(U.F3Ahead) -- (R75) scares built round what you are doing, not round a place
local Gone = require(U.F3Gone) -- (R75) how he leaves
local Dread = require(U.F3Dread) -- (R85) what it is like in between
local R = nil -- this run

local function root() local c = M.Char or player.Character return c and c:FindFirstChild('HumanoidRootPart') end
local function flat(v) return V(v.X, 0, v.Z) end
local function unit(v, or_) v = flat(v) return v.Magnitude > .05 and v.Unit or or_ or V(0, 0, -1) end
local function cam() return workspace.CurrentCamera end
local function lookingAt(p, dot) local d = p - cam().CFrame.Position return d.Magnitude > .1 and cam().CFrame.LookVector:Dot(d.Unit) > (dot or .9) end
local function hunted(floor) local s = floor:GetAttribute('MF3State') return s == 'Hunt' or s == 'Search' or s == 'Drop' or s == 'Telegraph' or s == 'Kill' or s == 'Closet' end
local frameDt = 1 / 60 -- (Dec 27) looks are counted in real time, whatever the frame rate
RunService.RenderStepped:Connect(function(dt) frameDt = math.min(dt, .1) end)
-- (R86) somebody down at the bypass wheel is out of his reach: a hunt up in the hall does not cut short what happens at the window there
local function below() return player:GetAttribute('EHL3InChamber') == true end
local function stopped(floor, hide)
	if M.Test then return floor.Parent == nil end
	-- (R87) down there you are not safe any more: once he is on his way to the hatch, or on the ladder, everything else makes room for him
	return floor.Parent == nil or (hunted(floor) and not (below() and not floor:GetAttribute('MF3Below') and not floor:GetAttribute('MF3DownAt'))) or player:GetAttribute('EHCinematic') ~= nil or (player:GetAttribute('EHHiding') ~= nil and not hide) or player:GetAttribute('EHInVent') ~= nil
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
function C:ok() return not self.dead and not stopped(self.floor, self.hide) and os.clock() - self.t0 < 48 and root() ~= nil end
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
-- (R77) he is done here. If any of him is on your screen he is not taken away: he goes on by himself until you have lost him (Gone.Out).
-- now = true only when the picture is black, or he is under water, or up in the dark
function C:gone(f, now, gait)
	if f.shown and f.at then self.whereAt = f.at.Position end
	if now or not f.shown or M.Test or Gone.Unseen(f) then f:Show(false) return end
	local i = table.find(self.made, f)
	if i then table.remove(self.made, i) end
	-- (R85, Ryan: 'he walks by you fast' after nearly every one of them) he used to turn and run, often straight past you. Now the dark has him
	Gone.Sink(f)
end
-- (R81: 'some scares turn real') this one is not over. He is standing there; the server is asked whether he may really be. true = he is: the real
-- one takes this one's place where he stands (Floors.MartyF3:Real), and the hunt is on. look(a) is called every frame while the answer comes
function C:real(f, look)
	if M.Test or not f.at then return false end
	local floor = self.floor
	local r = workspace:FindFirstChild('Runtime') and game.ReplicatedStorage.Game:FindFirstChild('Network')
	r = r and r:FindFirstChild('Level3Task')
	if not r or hunted(floor) then return false end
	self.whereAt = f.at.Position
	F.Handoff = os.clock()
	r:FireServer('Real', self.whereAt)
	local t = os.clock()
	while os.clock() - t < .7 and floor.Parent do
		if look then look(os.clock() - t) end
		if floor:GetAttribute('MF3State') == 'Hunt' then
			F.Handoff = os.clock()
			local i = table.find(self.made, f)
			if i then table.remove(self.made, i) end
			task.spawn(function() for _ = 1, 4 do RunService.RenderStepped:Wait() end f.lamp.gone = true f:Destroy() end) -- (never a gap: the real one is drawn by then)
			return true
		end
		RunService.RenderStepped:Wait()
	end
	return false
end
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
		if type(x) == 'table' and x.lamp then
			-- (cut short while he is in front of you: by a hunt, the light fails for one breath; by anything else he leaves on his own feet)
			if x.shown and not M.Test and self.floor.Parent and not Gone.Unseen(x) then
				if hunted(self.floor) then pcall(Gone.Blink, x:Head().Position) task.delay(.1, function() x.lamp.gone = true x:Destroy() end)
				else Gone.Sink(x) end
				continue
			end
			x.lamp.gone = true -- (his light fades out by itself)
		end
		-- (a scene that was cut short while the picture was dark eases back; it never jumps)
		if x == self.cc and self.cc.Parent and self.cc.Brightness < -.02 then
			local cc, b, t0 = self.cc, self.cc.Brightness, os.clock()
			task.spawn(function() while os.clock() - t0 < .35 do cc.Brightness = b * (1 - F.Smooth((os.clock() - t0) / .35)) RunService.RenderStepped:Wait() end cc:Destroy() end)
		else pcall(function() x:Destroy() end) end
	end
	table.clear(self.made)
end
local FACE = { roar = 1, stare = .5 }
local smooth_ = F.Smooth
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
	self:gone(him, true)
	if not self:wait(.2 + math.random() * .35) then return false end
	local t = os.clock()
	while os.clock() - t < .8 do if not self:ok() then return false end self:shade(1 - F.Smooth((os.clock() - t) / .8)) RunService.RenderStepped:Wait() end
	return true -- (R76: and then nothing. The quiet after it is his)
end
-- (R83, Ryan: 'make sure every scare is on the player's feet: frightened') THE SAME SCARE, AND THIS TIME IT DOES NOT STOP. Any scene that has him in
-- front of you may end like this instead: a breath of silence, and he is at your face from where he is, smiling, both hands up. You cannot tell
-- beforehand which it will be, so none of them is safe to stand and watch. Your view is never moved; one dark at the end of it
function C:hot(p)
	if M.Hot ~= nil then return M.Hot end -- (tests)
	if M.Test then return false end
	if not R or R.floor ~= self.floor then return false end
	local t = os.clock()
	if t - (R.rushAt or -999) < 75 or (R.played or 0) < 1 or R.rng:NextNumber() > p then return false end
	R.rushAt = t
	return true
end
function C:rush(him, dark)
	local head0 = him:Head().Position
	if not M.Room() or not sees(cam().CFrame.Position, head0) then self:gone(him) return self:wait(.3) or true end
	self.loud = true
	Fear.Duck(1.1, .02)
	local from, rot0 = him:Keep(), him.at.Rotation
	him:From(from, 0)
	if not self:wait(.16) then return false end
	local T = math.clamp((cam().CFrame.Position - head0).Magnitude / 42, .24, .55)
	Fear.Cue('whoosh', { at = head0, vol = 1.5, speed = 1.1, near = 14, life = 1.2, muffle = false, attack = .04 })
	local t0, seed, hit = os.clock(), math.random() * 99, false
	while true do
		if not self:ok() then return false end
		local a = os.clock() - t0
		if a > T + .62 then break end
		local cf = cam().CFrame
		local u = math.clamp(a / T, 0, 1) u = u * u * (1.6 - .6 * u) -- (he is fastest when he gets to you)
		local after = math.max(0, a - T)
		local into = smooth_(a / (T * .8))
		local j = .045 * smooth_(after / .08)
		local aim = cf.Position + cf.LookVector * (2.05 - .4 * smooth_(after / .6)) + V(math.noise(a * 23, seed) * j * 2, -.06 + math.noise(a * 27, seed + 4) * j * 2, 0)
		local rot = CFrame.lookAlong(Vector3.zero, -cf.LookVector, cf.UpVector) * CFrame.Angles(0, 0, math.rad(16 * smooth_(after / .5)))
		him:Run(.2 + a * 1.9):From(from, smooth_(a / .14)):PlaceHead(head0:Lerp(aim, u), rot0:Lerp(rot, into))
		for _, s in { -1, 1 } do
			local on = smooth_((a - T * (s > 0 and .45 or .6)) / (T * .45))
			if on > 0 then him:Arm(s == 1 and 'Left' or 'Right', cf.Position + cf.LookVector * (1.25 - .2 * smooth_(after / .5)) + cf.RightVector * (s * .74) + cf.UpVector * (.1 * s - .12), -cf.UpVector + cf.RightVector * s, cf.UpVector * .8 - cf.LookVector * .45, on, -cf.LookVector) end
		end
		him:Face({ stare = 1, grin = 1 + .3 * into }, 1)
		him.lamp.Range = 6 + 4 * (1 - into) him.lamp.Brightness = 2
		him.light.CFrame = CFrame.new(him:Head().Position:Lerp(cf.Position + cf.LookVector * .4 + V(.35, .4, 0), into))
		if a >= T * .92 and not hit then hit = true Noise.Hit(nil, 1, 'rush') Pulse.Kick(1.2) end
		RunService.RenderStepped:Wait()
	end
	self:shade(1)
	self:gone(him, true)
	if dark then dark() end
	if not self:wait(.45 + math.random() * .5) then return false end
	Noise.Play('Breath', cam().CFrame * V(math.random() < .5 and -.8 or .8, 0, 1), .9, .8) -- (still there, somewhere behind you, in the dark)
	if not self:wait(.5) then return false end
	local t = os.clock()
	while os.clock() - t < .8 do if not self:ok() then return false end self:shade(1 - F.Smooth((os.clock() - t) / .8)) RunService.RenderStepped:Wait() end
	return true
end
-- (R75) he leaves: at a sprint, behind the nearest thing that hides him. Nowhere to go: the light fails for one breath and he is not there
function C:vanish(him)
	Pulse.Kick(.7)
	self:gone(him)
	return self:wait(.9)
end

------------------------------------------------------------------ the scenes
local X = {}
M.X = X
-- (Dec 27) the new ones, and the pool again
local More = require(U.F3MoreScenes)
M.More = More
More.Install(X, { root = root, flat = flat, unit = unit, cam = cam, lookingAt = lookingAt, sees = sees, ground = ground, feetY = feetY, ray = ray, showers = setmetatable({}, { __mode = 'k' }) })
require(U.F3Abstract).Install(X, { root = root, flat = flat, unit = unit, cam = cam, lookingAt = lookingAt, sees = sees, ground = ground, feetY = feetY }) -- (Dec 27) Runner, Hole, and the ladder again
local Traces = require(U.F3Traces) -- (R81) where he is while you do not see him
local help = { root = root, flat = flat, unit = unit, cam = cam, lookingAt = lookingAt, sees = sees, feetY = feetY, ray = ray, test = function() return M.Test == true end }
Ahead.Install(X, help)
require(U.F3Moves).Install(X, help, Ahead.K) -- (R77) wall, water, pipe, floor, duct: every way of moving but running
require(U.F3Slow).Install(X, help, Ahead.K) -- (R85) three slow ones
require(U.F3Fresh).Install(X, help, Ahead.K) -- (R79) seven that answer what you do
local KEY = { Window = true, Back = true, Rail = true, Shoulder = true, Plank = true, Grip = true, Under = true, Drum = true, Chair = true, Torch = true, Echo = true, Over = true, Twin = true,
	 Runner = true, Valve = true, Ladder = true, Friend = true, Locker = true, Door = true, Pass = true, Peek = true, Beside = true, Ajar = true, Above = true, Bolt = true, Steam = true,
	Slam = true, Wrap = true, Plunge = true, Swing = true, Flip = true, Spill = true, Lanes = true, Drift = true, Barrel = true, Turn = true }
local LOUD = { Ladder = true, Door = true, Runner = true, Slam = true, Flip = true }
-- (R76, Ryan: 'you can only use each type of scare MAXIMUM twice ... space out the same scares') every one of these plays ONCE a run. What it is
-- made of (KIND) never comes twice running, and never again near the place where one of the last three happened
-- (R77, Ryan: 'he shouldn't run all that ... never have Marty stand still') he runs in two of them (Pass, and Runner on the stair). In the rest he
-- climbs, falls, swings, slides or is a noise, and none of them has him stand there
local WILD = {
	-- (R79, Ryan: 'when he's on the side of your screen it looks so bad'; 'when he crawls there are two of them, flickering') Peek, Beside, Drift, Lanes
	-- and Spill no longer play. The one crawl of a run is the one he likes: round the side of the tank (Wrap)
	-- (R85, Ryan: 'some of these ideas suck ... come up with new ideas') out: Under, Twin, Echo, Ajar, Flip. In: Back, Rail, Shoulder (Utilities.F3Slow)
	-- (R85 b, Ryan: 'the majority of the things should not be random, only a few') the big ones have their own place in the shift now (PLAN, watch()).
	-- What is left here is dealt: at most EXTRAS of these a run
	-- (R86, Ryan: 'half the time I just hear sounds but can't find it') out: Above and Grip, which are next to nothing to look at
	run = { 'Pass', 'Wrap', 'Barrel', 'Torch', 'Plank' },
	-- (R82, Ryan: 'the tape rewind needs to go') Rewind is out
	work = {},
	still = { 'Shoulder', 'Torch', 'Wrap', 'Plank' },
}
local EXTRAS = 3
-- THE SHIFT, the same for everybody every time. stage: this long after it began; the scene then waits up to `wait` seconds for the right picture.
--   Dosing   Back     somebody with his back to you, humming
--   Samples  Slam     the lab window (watch: the machine is a third of the way)
--   leaving  Door     the way out of the lab (step)
--   Beds     Plunge   the first filter is shut: he dives into one that is not
--   Beds     Drum     the second filter: the waste can
--   Beds     Chair    the third filter
--   Power    Rail     over the rail of the upper walkway
--   Power    Over     the second breaker
--   Bypass   Swing    along the pipe. Ladder, as you carry the key to the wheel. Window, while you hold the wheel
-- and the three HIDEs (Floors.MartyF3.M.Plans)
local PLAN = { { stage = 'Dosing', after = 25, id = 'Back', wait = 60 }, { stage = 'Power', after = 6, id = 'Rail', wait = 60 }, { stage = 'Bypass', after = 10, id = 'Swing', wait = 75 } }
local FRESH = { Back = true, Rail = true, Shoulder = true, Plank = true, Grip = true, Under = true, Drum = true, Chair = true, Torch = true, Echo = true, Over = true, Twin = true }
local HERE = { Wrap = true, Plunge = true, Swing = true, Flip = true, Spill = true, Slam = true, Ajar = true } -- they need one certain thing of the floor: when it is there they go first
local KIND = { Window = 'glass', Back = 'stand', Rail = 'high', Shoulder = 'close', Plank = 'hide', Grip = 'trace', Under = 'floor', Drum = 'thing', Chair = 'turn', Torch = 'hand', Echo = 'sound', Over = 'air', Twin = 'twin', Pass = 'run', Runner = 'run', Drift = 'fours', Wrap = 'fours', Spill = 'fours', Lanes = 'fours', Plunge = 'air', Swing = 'air', Turn = 'air', Slam = 'hit', Flip = 'hit', Friend = 'stand',
	Peek = 'hide', Ajar = 'hide', Beside = 'close', Ladder = 'close', Door = 'close', Locker = 'sound', Valve = 'sound', Above = 'sound', Bolt = 'thing', Steam = 'thing', Barrel = 'thing' }
-- (R80, Ryan: 'reduce how often he just runs past you and use the more creative ones instead ... trigger the creative ones way more often')
-- running past you (Pass) and running at you on the stair (Runner) each happen in about one run in three, and Pass only when nothing better
-- fits. A creative one may come back once, somewhere else, a good while later: AGAIN seconds and at least four others in between
-- (R85, Ryan: 'only use him walking by you fast once or twice, nothing more') one of the two in a run, never both; and nobody runs off at the end
-- of a scene any more (C:gone, Gone.Sink)
local RUNS, AGAIN = .5, 170
-- (R82, Ryan: 'I love the pipe climb and the chair one, use that as well') these go first when there is room for them, and may come back sooner
local LOVED = { Swing = true, Chair = true, Drum = true, Slam = true, Over = true, Barrel = true, Plank = true } -- (R84: the window, the upside down smile, the barrel)
local LONG = { BW3DosingValve = true, BW3FanPrime = true, BW3F4Wheel = true } -- jobs long enough for somebody to walk up behind you

------------------------------------------------------------------ playing them
local running, lastEnd = nil, -math.huge
local due
local Refs87 = require(U.FloorRefs)
-- scenes with nothing of him to look at, or that make sure of it themselves
local UNSEEN = { Torch = true, Barrel = true, Locker = true, Valve = true, Friend = true, Door = true, Window = true }
local ONCE = { Back = true, Slam = true, Plunge = true, Drum = true, Chair = true, Rail = true, Over = true, Swing = true, Ladder = true } -- (the shift's own)
-- the ones that stand and wait for you. Until you have found him, he makes it easy: a lamp that swells and sinks over him, and a knock from
-- exactly there every couple of seconds. Both stop the moment you look
-- (R110) the moment you first see him the room answers: a lamp, some dust, a push of air (Utilities.HorrorFx). Not for the ones that hide first
local MARKED = { Back = true, Rail = true, Chair = true, Over = true, Plunge = true, Twin = true, Friend = true }
local WAITS = { Back = true, Rail = true, Plunge = true, Over = true }
local function watchHim(c, id)
	task.spawn(function()
		local a, l, k, nextAt = nil, nil, 0, 1.6
		local t0, last = os.clock(), os.clock()
		while not c.dead do
			RunService.RenderStepped:Wait()
			local t = os.clock()
			local dt = math.min(t - last, .1) last = t
			local at = c.mark
			for _, x in c.made do if type(x) == 'table' and x.lamp and x.shown and x.at then at = x:Head().Position end end
			local eye = cam().CFrame.Position
			local on = at ~= nil and lookingAt(at, .82) and (c.glass or sees(eye, at + (eye - at).Unit * .9))
			if on and MARKED[id] and not c.marked then
				for _, x in c.made do if type(x) == 'table' and x.lamp and x.shown and x.at then c.marked = true pcall(require(U.HorrorFx).Arrive, x.at.Position) break end end
			end
			if on then c.seenT = (c.seenT or 0) + dt end
			if WAITS[id] and at then
				if not a then
					a = Instance.new('Part') a.Name = 'F3SceneCall' a.Anchored = true a.CanCollide = false a.CanQuery = false a.CanTouch = false a.Transparency = 1 a.Size = V(.1, .1, .1)
					l = Instance.new('PointLight') l.Color = Color3.fromRGB(255, 214, 160) l.Range = 30 l.Brightness = 0 l.Shadows = false l.Parent = a a.Parent = workspace
				end
				local lost = (c.seenT or 0) < .25
				a.CFrame = CFrame.new(at + V(0, 4.5, 0) + (eye - at).Unit * 2)
				k += ((lost and t - t0 > .8 and 1 or 0) - k) * (1 - math.exp(-dt * 3))
				l.Brightness = k * (.75 + .55 * math.sin((t - t0) * 2.6))
				if lost and t - t0 > nextAt then nextAt = t - t0 + 2.4 Fear.Cue('metal', { id = 'rbxassetid://9126003568', at = at, vol = 1.1, speed = .8, near = 22, life = 1.8, muffle = false, exact = true }) end
			end
		end
		if a then a:Destroy() end
	end)
end
local function play(floor,id,a,b,debugRun,pre)
	if running then return false end
	local token
	if not debugRun then
		token=id=='Window' and Pace.Force(floor,id) or Pace.Begin(floor,id,KEY[id],KEY[id],id=='Door') -- (R81) R.count says how often a scene may come; this used to strike one off for good after a single false start,
		-- the door after the lab too: that is why it sometimes never came -- (the door is owed: it does not wait for the rest to be over)
		if not token then return false end
	end
	local c = pre or new(floor) -- (pre: the one that already found its spot)
	running = c
	c.id = id c.began = os.clock()
	player:SetAttribute('EHF3Scene', id)
	if type(c.found) == 'table' and typeof(c.found[1]) == 'Vector3' then c.whereAt = c.found[1] end
	watchHim(c, id)
	task.spawn(function()
		local ok, res = pcall(X[id], c, a, b)
		c.dead = true
		Pace.Finish(token,ok and res,LOUD[id] or c.loud)
		-- (R86, Ryan: 'make sure the players see all the scares') one that you did not see did not happen. It comes again, until you have
		if ok and res and not UNSEEN[id] and (c.seenT or 0) < .4 and not M.Test then
			res = nil
			if R and R.floor == floor then
				R.missed[id] = (R.missed[id] or 0) + 1
				if not debugRun then Pace.Missed(floor) end
				if ONCE[id] and R.missed[id] < 5 then due(floor, id, 90) elseif not ONCE[id] then R.extra = math.max(0, (R.extra or 0) - 1) R.wildAt = math.min(R.wildAt, os.clock() + 12) end
			end
		end
		c:clean()
		if not (ok and res) then require(U.F3Mono).Off(.4) end
		if not ok then warn('[ElevatorHorror] F3 scene ' .. id .. ': ' .. tostring(res)) end
		table.insert(M.Log, { id = id, ok = ok, res = res, a = a })
		if ok and res and okL and Ledger.Hook then pcall(Ledger.Hook, 'f3s:' .. id) end
		if R and ok and res and R.floor == floor then
			R.count[id] = (R.count[id] or 0) + 1
			R.kindWas = KIND[id]
			R.played = (R.played or 0) + 1
			R.when[id] = { at = os.clock(), n = R.played }
			if KIND[id] == 'fours' then R.crawled = true end -- (R78, Ryan: the crawling is good, 'make it happen once')
			local r = root()
			if r then table.insert(R.last, 1, r.Position) R.last[4] = nil end
			if c.whereAt then Traces.Saw(c.whereAt) end
			-- (R81: 'the scares have no consequences') any of them can be the start of something. The longer it has been, the likelier
			R.calm = (R.calm or 0) + 1
			if not hunted(floor) and R.rng:NextNumber() < math.min(.55, .1 + .11 * R.calm) then
				local at = c.whereAt
				task.delay(R.rng:NextNumber() < .4 and .15 or R.rng:NextNumber(1.2, 6), function()
					if not R or R.floor ~= floor or running or stopped(floor) then return end
					local net = game.ReplicatedStorage.Game:FindFirstChild('Network')
					local e = net and net:FindFirstChild('Level3Task')
					if e then e:FireServer('Real', at) end
				end)
			end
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
-- one of the shift's own scenes: once, as soon as there is a place for it that you can see
function due(floor, id, wait)
	if not R.count[id] then queue(id, wait, nil, nil, function() return X['Can' .. id](new(floor)) end) end
end
local function start(floor)
	local rng = Random.new(math.floor((floor:GetAttribute('ActivatedAt') or os.clock()) * 10) % 1e6 + player.UserId % 1e4)
	Traces.Reset()
	R = { floor = floor, q = {}, seen = {}, bag = {}, rng = rng, shut = 0, count = {}, missed = {}, yaws = {}, last = {}, wildAt = os.clock() + rng:NextNumber(70, 110),
		uneaseAt = math.huge, when = {}, played = 0, passes = rng:NextNumber() < RUNS }
	R.runs = not R.passes
	for _, k in { 'ExtractFanAt', 'BypassOpenAt', 'MetMartyAt' } do R.seen[k] = floor:GetAttribute(k) end
	for i = 1, 6 do R.seen['Bed' .. i] = floor:GetAttribute('Bed' .. i .. 'ShutAt') if R.seen['Bed' .. i] and i ~= 4 then R.shut += 1 end end
	for i = 1, 4 do R.seen['Br' .. i] = floor:GetAttribute('Breaker' .. i .. 'At') end
	R.glass = (floor:GetAttribute('AnalyseProgress') or 0)>=55 and 3 or 0
end
-- (R84, Ryan: 'the player should be on their feet overall') BETWEEN THE SCARES. Nothing to see: somebody running behind you and stopping, nails down
-- the steel, a scream from another part of the works. Never while he is really about, so it can never be mistaken for him or hide him
local RunSteps = require(U.MartyRunSteps)
local function unease(floor)
	local r = root()
	if not r then return end
	local look = flat(cam().CFrame.LookVector)
	look = look.Magnitude > .1 and look.Unit or Vector3.zAxis
	local side = R.rng:NextNumber() < .5 and -1 or 1
	local dir = CFrame.Angles(0, side * math.rad(R.rng:NextNumber(115, 175)), 0) * look
	local at = r.Position + dir * R.rng:NextNumber(20, 32) - Vector3.new(0, 2.8, 0)
	local u = R.rng:NextNumber()
	if u < .2 then
		-- running, or a jog; now and then it comes toward you before it stops
		local run = R.rng:NextNumber() < .6
		local gap, go = run and .21 or .33, run and 3.5 or 2.7
		local across = CFrame.Angles(0, side * math.rad(R.rng:NextNumber() < .35 and 170 or 95), 0) * dir
		for i = 1, R.rng:NextInteger(5, 8) do
			task.delay((i - 1) * gap, function()
				if not R or R.floor ~= floor or running or stopped(floor) or hunted(floor) then return end
				local p = at + across * go * i
				RunSteps.Strike(p, dir, i / 2, (cam().CFrame.Position - p).Magnitude, run and 16 or 10)
			end)
		end
	elseif u < .66 then Noise.Play('Scratch', at + Vector3.new(0, R.rng:NextNumber(2, 7), 0), 1.5, R.rng:NextNumber(.9, 1.08))
	elseif u < .76 then Noise.Play('Far', at + dir * 30 + Vector3.new(0, 8, 0), 2.1)
	elseif u < .84 then Noise.Play('Knock', at + Vector3.new(0, 5, 0), 1.6)
	elseif u < .9 then Noise.Play('Groan', at + dir * 20 + Vector3.new(0, 10, 0), 2)
	elseif u < .95 then Noise.Play('Hum', at + dir * 22, 1.4)
	else Noise.Play('Riser', nil, .5) end -- (it climbs, it stops, and nothing is there)
end
local wild
local function near(p, d) local r = root() return p ~= nil and r ~= nil and (r.Position - p).Magnitude < d end
-- the doors out of the lab, while he owes you one there
local function inLab(floor) local r = root() if not r then return false end local q = r.Position - F.Offset(floor) return q.X > 50 and q.X < 130 and q.Z > -80 and q.Z < -28 and q.Y > -284 end
local function doorOwed(floor)
	local left = floor:GetAttribute('MF3LabLeftAt')
	return left ~= nil and not R.count.Door and workspace:GetServerTimeNow() - left < 240 and inLab(floor)
end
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
	-- No fake charge when ventilation succeeds. Let the machinery winding down be audible.
	local a = floor:GetAttribute('AnalyseProgress')
	if a and R.glass==0 and a>=30 then
		R.glass=3
		if not R.count.Slam then queue('Slam', 45, nil, nil, function() return X.CanSlam({ floor = floor, off = off }) end) end -- (R77) you wait for the machine; he hits the window
	end
	for i = 1, 6 do
		if i ~= 4 and fresh('Bed' .. i .. 'ShutAt', 'Bed' .. i) then
			R.shut += 1
			if R.shut == 1 then due(floor, 'Plunge', 75) elseif R.shut == 2 then due(floor, 'Drum', 90) elseif R.shut == 3 then due(floor, 'Chair', 60) end
		end
	end
	for i = 1, 4 do
		if fresh('Breaker' .. i .. 'At', 'Br' .. i) then
			R.brk = (R.brk or 0) + 1
			if R.brk == 2 then due(floor, 'Over', 45) end
		end
	end
	local now = floor:GetAttribute('Stage')
	if now ~= R.stage then R.stage = now R.stageAt = os.clock() end
	for i, e in PLAN do
		if e.stage == now and not R.seen['Plan' .. i] and os.clock() - R.stageAt > e.after then R.seen['Plan' .. i] = true due(floor, e.id, e.wait) end
	end
	-- (R75, Ryan: 'the water stuff shouldn't be overused'; 'as soon as I'm done with a task I'm outta there') Pool, Shower and the figure
	-- on the filter rim (Breaker) no longer play: they waited at the job you had already left. X.* stays for M.Run
	-- Leave the hatch clear for the real escape sequence.
	-- (Dec 27) down in the bypass: the first turn of the wheel, your back to the ladder
	local turns = floor:GetAttribute('WheelTurns') or 0
	-- (R86) the ladder a little sooner, as you carry the key across to the wheel; the wheel itself belongs to the window
	local stand = Refs87.Find(floor, 'BypassStand')
	if turns < 1 and not R.seen.Ladder and q.Y < -297 and not (stand and stand:GetAttribute('EHInstalledItem')) and X.CanLadder({ floor = floor }) then R.seen.Ladder = true queue('Ladder', 14, nil, nil, function() return (floor:GetAttribute('WheelTurns') or 0) < 1 and X.CanLadder({ floor = floor }) end) end
	local job = player:GetAttribute('EHActiveInteraction')
	-- (R87, Ryan: 'the window thing didn't play, that should always come') it used to wait for the second turn and for a moment with nothing else going
	-- on, and there are only five seconds of that. Now it begins with the first turn, whoever in the crew is turning; whatever is on gives way (the
	-- ladder one gets to finish first, if it is quick about it); and if the wheel is done before it got its chance, he comes to the glass all the same
	if not R.count.Window and (R.winTries or 0) < 4 and X.CanWindow({ floor = floor, off = off }) then
		local on = job == 'BW3BypassWheel' or floor:GetAttribute('BypassOpenAt') ~= nil
		for _, p in Players:GetPlayers() do if p:GetAttribute('EHActiveInteraction') == 'BW3BypassWheel' then on = true end end
		if on and not stopped(floor) then
			R.winAt = R.winAt or os.clock()
			if not running then R.winTries = (R.winTries or 0) + 1 play(floor, 'Window')
			elseif running.id ~= 'Window' and (running.id ~= 'Ladder' or os.clock() - R.winAt > 3.5) then running.dead = true end
		end
	end
	if false and LONG[job] and R.job ~= job then queue('Valve', 2, job, nil, function() return player:GetAttribute('EHActiveInteraction') == job end) end
	R.job = job
	local t = os.clock()
	local st = floor:GetAttribute('Stage')
	if t > R.uneaseAt then
		if running or hunted(floor) or stopped(floor) or st == 'Arrival' or st == 'Lift' or player:GetAttribute('EHHiding') or player:GetAttribute('EHCinematic') then R.uneaseAt = t + 20
		else R.uneaseAt = t + R.rng:NextNumber(60, 120) unease(floor) end
	end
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
local function mayPlay(id, t)
	if id == 'Pass' then return R.passes and not R.count.Pass and (R.played or 0) >= 5 end
	local n = R.count[id]
	if not n then return true end
	local w = R.when[id]
	return n < 2 and (LOVED[id] or HERE[id]) and KIND[id] ~= 'fours' and w ~= nil and t - w.at > (LOVED[id] and 130 or AGAIN) and (R.played or 0) - w.n >= 5
end
-- (R75) one try a tenth of a second, so a search for the right spot never costs a frame
function wild(floor, t)
	local swing = turned(t)
	if (R.extra or 0) >= EXTRAS or player:GetAttribute('EHL3Task') or #R.q > 0 or not Pace.Ready(floor, true) then R.list = nil return false end
	local st = floor:GetAttribute('Stage')
	if st == 'Arrival' or st == 'Lift' then return false end
	-- you looked over your shoulder. Most of the time there is nothing there
	if swing > 1.9 and t > (R.turnAt or 0) and not R.count.Turn and R.kindWas ~= 'run' then
		R.turnAt = t + 7
		if R.rng:NextNumber() < .42 then
			local c = new(floor)
			if X.CanTurn(c) then R.extra = (R.extra or 0) + 1 return play(floor, 'Turn', nil, nil, nil, c) end
		end
	end
	if t < R.wildAt then return false end
	local r = root()
	local kind = player:GetAttribute('EHActiveInteraction') and 'work' or flat(r.AssemblyLinearVelocity).Magnitude > 7 and 'run' or 'still'
	if R.kind ~= kind then R.kind = kind R.list = nil R.since = t end
	if not R.list then
		-- standing about is not enough: a while of it is
		if kind == 'still' and t - R.since < 4 then return false end
		for _, p in R.last do if kind ~= 'work' and (p - r.Position).Magnitude < 24 then return false end end -- (never where the last ones were)
		R.list = {}
		for _, id in WILD[kind] do if mayPlay(id, t) and KIND[id] ~= R.kindWas and not (KIND[id] == 'fours' and R.crawled) and (id ~= 'Slam' or R.glass == 3) then table.insert(R.list, { id = id, k = R.rng:NextNumber() + (LOVED[id] and not R.count[id] and .7 or 0) + (id == 'Pass' and -3 or R.count[id] and (LOVED[id] and -.2 or -1.2) or (id == 'Flip' or id == 'Ajar') and 1.3 or HERE[id] and .75 or FRESH[id] and .7 or 0) }) end end
		table.sort(R.list, function(a, b) return a.k > b.k end)
	end
	local e = table.remove(R.list, 1)
	if not e then R.list = nil R.wildAt = t + .4 return false end
	local c = new(floor)
	if X['Can' .. e.id] == nil or X['Can' .. e.id](c) then
		-- (R81: he is in one place) seen by the tanks a minute ago, he is not at the other end of the hall now
		local was, at = Traces.Where(t), type(c.found) == 'table' and c.found[1]
		if was and typeof(at) == 'Vector3' and flat(was - at).Magnitude > 95 and R.rng:NextNumber() < .8 then return false end
		R.list = nil R.wildAt = t + R.rng:NextNumber(45, 80) R.extra = (R.extra or 0) + 1
		return play(floor, e.id, nil, nil, nil, c)
	end
	return false
end
local function step(floor)
	if not R or R.floor ~= floor then start(floor) end
	watch(floor)
	local t = os.clock()
	-- (R110, Ryan: 'after you die, all processes should still work') a scene that is owed waits for you: while you are down, dead, being stood up again or hunted its
	-- time does not run, so nothing is lost by dying in the middle of it
	do
		local gap = math.min(t - (R.tWas or t), 1) R.tWas = t
		if (player:GetAttribute('EHLifeState') or 'Alive') ~= 'Alive' or player:GetAttribute('EHMartyKillAt') or player:GetAttribute('EHReviveHold') or hunted(floor) then
			for _, e in R.q do e.untilT += gap end
			if R.stageAt then R.stageAt += gap * .5 end
		end
	end
	for i = #R.q, 1, -1 do if t > R.q[i].untilT then table.remove(R.q, i) end end
	if hunted(floor) then
		R.calm = 0
		local p = floor:GetAttribute('MF3Pos')
		if typeof(p) == 'Vector3' then Traces.Saw(p) end
	end
	do
		local r = root()
		local st = floor:GetAttribute('Stage')
		if r then Traces.Step(floor, t, { root = r.Position, eye = cam().CFrame.Position, look = cam().CFrame.LookVector, feet = feetY() or r.Position.Y - 3,
			free = false and not hunted(floor) and not stopped(floor) and st ~= 'Arrival' and st ~= 'Lift' and t - lastEnd > 4 }) end
	end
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
	if R.runs and not R.count.Runner and (R.tryRun or 0) < t then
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
	if doorOwed(floor) then return end -- (R81) nothing else gets in its way while you are still in there
	wild(floor, t)
end
function M.Start(getFloor, scope)
	-- (R110) Studio only: set the player attribute BWDebugScene to a scene's name and it plays here, in the running game
	if RunService:IsStudio() then scope:Add(player:GetAttributeChangedSignal('BWDebugScene'):Connect(function() local id = player:GetAttribute('BWDebugScene') if id and X[id] then player:SetAttribute('BWDebugScene', nil) M.Run(id) end end)) end
	local acc = 0
	scope:Add(RunService.RenderStepped:Connect(function(dt)
		local floor = getFloor()
		if not floor then
			if R then R = nil RunSteps.Full = nil Fear.Soft = nil Pulse.Clear() pcall(Fear.Clear) Dread.Off() end
			return
		end
		pcall(Dread.Step, dt, not running and not hunted(floor) and not stopped(floor) and floor:GetAttribute('Stage') ~= 'Lift' and os.clock() - lastEnd > 3)
		RunSteps.Full = true Fear.Soft = true -- (R76) on this floor only a scream in your face is loud
		pcall(Fear.Step, dt)
		Fear.Quiet(.3) -- (Utilities.FearPulse is the heart here; no panting)
		acc += dt
		if acc < .1 then return end
		acc = 0
		local ok, e = pcall(step, floor)
		if not ok and not M.warned then M.warned = true warn('[ElevatorHorror] F3 scenes: ' .. tostring(e)) end
	end))
	scope:Add(function() if running then running.dead = true running:clean() end R = nil Dread.Off() Pulse.Clear() player:SetAttribute('EHF3Scene', nil) end)
end
return M
