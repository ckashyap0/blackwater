--!nonstrict
-- (Dec 25, Ryan: 'when he is near you your screen should start thrusting just like in slow mo with the heart beat, as he goes away
-- it lightly fades, and when he is really close a FAST beat') THE FEAR PULSE, one for every floor. Client only.
--   Pulse.Near(key, studs, seconds)   he is this far from this player (call it while it is true; it runs out by itself)
--   Pulse.Kick(k)                     a scare just landed: the heart races at once, then slows down over a few seconds
--   Pulse.From(position, seconds)      (Dec 27) he is THERE: the edges close in from that side (behind you = from below)
--   Pulse.On()                        true while the heart is heard (Utilities.MartyFear keeps its own heart quiet then)
-- Same heart and picture as Utilities.LiftScene. Screen: StarterGui.FearPulse.Edges. The picture never beats more than 2.8
-- times a second, and only leans darker, so nothing flashes.
-- (Dec 25, Ryan: 'it should just be the vignette, not change the camera') it only closes the edges in on each beat: no zoom, no blur, no shake.
local RunService = game:GetService('RunService')
local Players = game:GetService('Players')
local Lighting = game:GetService('Lighting')
local SoundService = game:GetService('SoundService')
local player = Players.LocalPlayer
local P = { Far = 68, Close = 8, Slow = 62, Fast = 164 }
local HEART = 'rbxassetid://9119872797'
local near = {}
local S = { k = 0, beat = 1, amp = 0, at = 0, bound = false, idle = 0 }
local function smooth(u) u = math.clamp(u, 0, 1) return u * u * (3 - 2 * u) end
local function calm() return (player:GetAttribute('EHReduceMotion') == true or player:GetAttribute('EHReduceFlashing') == true) and 0 or 1 end
local function thump(vol, speed)
	local s = Instance.new('Sound')
	s.SoundId = HEART s.Volume = vol s.PlaybackSpeed = speed s:SetAttribute('Fear', true)
	s.Parent = SoundService
	s.TimePosition = .02
	s:Play()
	task.delay(.8, function() if s.Parent then game:GetService('TweenService'):Create(s, TweenInfo.new(.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { Volume = 0 }):Play() end end) -- (R111)
	task.delay(1.45, function() s:Destroy() end)
end
local function beat(k, second)
	local m = second and .62 or 1
	thump((.7 + 1.5 * k) * m, (second and .56 or .66) + .16 * k) -- (Dec 27) one sound a beat, quieter: it must never cover where he is
end
-- how much of the closing-in each edge gets (1 = its share when there is no side to show)
local function sides()
	local f = S.from
	local want = { Left = 1, Right = 1, Top = 1, Bottom = 1 }
	local cam = workspace.CurrentCamera
	if f and os.clock() < f.t and cam then
		local v = cam.CFrame:PointToObjectSpace(f.p)
		local m = math.max(math.sqrt(v.X * v.X + v.Z * v.Z), .1)
		local x, z = v.X / m, v.Z / m -- x > 0 right, z > 0 behind
		want.Right, want.Left = .55 + .95 * math.max(x, 0), .55 + .95 * math.max(-x, 0)
		want.Bottom, want.Top = .55 + 1.05 * math.max(z, 0), .5
	end
	S.side = S.side or { Left = 1, Right = 1, Top = 1, Bottom = 1 }
	for n, w in want do S.side[n] += (w - S.side[n]) * .14 end
	return S.side
end
local function picture()
	local k = S.k
	local a = os.clock() - S.at
	local pulse = S.amp * smooth(a / .06) * math.exp(-math.max(a - .06, 0) * (4.4 + 4 * k)) * k
	if not S.cc or not S.cc.Parent then S.cc = Instance.new('ColorCorrectionEffect') S.cc.Name = 'FearPulse' S.cc.Parent = Lighting end
	S.cc.Saturation = -.5 * k S.cc.Contrast = .1 * k + .1 * pulse S.cc.Brightness = -.02 * k - .02 * pulse
	local pg = player:FindFirstChild('PlayerGui')
	local g = pg and pg:FindFirstChild('FearPulse')
	if g then
		g.Enabled = k > .02
		local side = sides()
		for _, e in g.Edges:GetChildren() do if e:IsA('Frame') then e.BackgroundTransparency = 1 - math.clamp((.42 * k + .5 * pulse * (calm() == 1 and 1 or .4)) * (side[e.Name] or 1), 0, .94) end end
	end
end
local function clear()
	S.k = 0 S.beat = 1
	if S.cc then S.cc:Destroy() S.cc = nil end
	local pg = player:FindFirstChild('PlayerGui')
	local g = pg and pg:FindFirstChild('FearPulse')
	if g then g.Enabled = false end
	if S.bound then S.bound = false RunService:UnbindFromRenderStep('FearPulse') end
end
local function step(dt)
	dt = math.min(dt, 1 / 20)
	local t = os.clock()
	local want = 0
	for key, e in near do
		if t > e.t then near[key] = nil else want = math.max(want, math.clamp((P.Far - e.d) / (P.Far - P.Close), 0, 1)) end
	end
	-- a camera cut, the lift scene and the catch have a picture and a heart of their own
	if player:GetAttribute('EHCinematic') ~= nil or player:GetAttribute('EHMartyKillAt') ~= nil or (player:GetAttribute('EHLifeState') or 'Alive') ~= 'Alive' then want = 0 S.k *= math.exp(-dt * 5) end
	S.k += (want - S.k) * (1 - math.exp(-dt * (want > S.k and 3.2 or .5))) -- comes on fast, lets go slowly
	local k = S.k
	if k < .015 and want == 0 then
		S.idle += dt
		if S.idle > .5 then clear() return end
	else S.idle = 0 end
	local bpm = P.Slow + (P.Fast - P.Slow) * k ^ 1.4
	if k > .04 then
		S.beat += dt * bpm / 60
		if S.beat >= 1 then S.beat %= 1 S.dum = false S.at, S.amp = t, 1 beat(k, false)
		elseif S.beat > .3 and not S.dum then S.dum = true beat(k, true) if bpm < 85 then S.at, S.amp = t, .6 end end
	end
	picture()
end
local function bind()
	if S.bound then return end
	S.bound = true S.idle = 0 S.beat = 1
	RunService:BindToRenderStep('FearPulse', Enum.RenderPriority.Camera.Value + 12, function(dt)
		local ok, e = pcall(step, dt)
		if not ok then clear() if not S.warned then S.warned = true warn('[ElevatorHorror] fear pulse: ' .. tostring(e)) end end
	end)
end
function P.Near(key, studs, seconds)
	near[key] = { d = studs, t = os.clock() + (seconds or .35) }
	if studs < P.Far then bind() end
end
function P.From(p, seconds) S.from = { p = p, t = os.clock() + (seconds or .4) } end
function P.Kick(k) bind() S.k = math.max(S.k, k or 1) S.beat = 1 end
function P.On() return S.bound and S.k > .04 end
function P.Clear() table.clear(near) S.from = nil clear() end
return P
