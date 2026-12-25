--!nonstrict
-- (Dec 25, Ryan: 'when he is near you your screen should start thrusting just like in slow mo with the heart beat, as he goes away
-- it lightly fades, and when he is really close a FAST beat') THE FEAR PULSE, one for every floor. Client only.
--   Pulse.Near(key, studs, seconds)   he is this far from this player (call it while it is true; it runs out by itself)
--   Pulse.Kick(k)                     a scare just landed: the heart races at once, then slows down over a few seconds
--   Pulse.On()                        true while the heart is heard (Utilities.MartyFear keeps its own heart quiet then)
-- Same heart and picture as Utilities.LiftScene. Screen: StarterGui.FearPulse.Edges. The picture never beats more than 2.8
-- times a second, and only leans darker, so nothing flashes. Reduced motion: heart and edges only.
local RunService = game:GetService('RunService')
local Players = game:GetService('Players')
local Lighting = game:GetService('Lighting')
local SoundService = game:GetService('SoundService')
local player = Players.LocalPlayer
local P = { Far = 68, Close = 8, Slow = 62, Fast = 164 }
local HEART = 'rbxassetid://9119872797'
local near = {}
local S = { k = 0, beat = 1, amp = 0, at = 0, bound = false, off = 0, idle = 0 }
local function smooth(u) u = math.clamp(u, 0, 1) return u * u * (3 - 2 * u) end
local function calm() return (player:GetAttribute('EHReduceMotion') == true or player:GetAttribute('EHReduceFlashing') == true) and 0 or 1 end
local function thump(vol, speed)
	local s = Instance.new('Sound')
	s.SoundId = HEART s.Volume = vol s.PlaybackSpeed = speed s:SetAttribute('Fear', true)
	s.Parent = SoundService
	s.TimePosition = .02
	s:Play()
	task.delay(1.4, function() s:Destroy() end)
end
local function beat(k, second)
	local m = second and .62 or 1
	thump((1 + 3.6 * k) * m, (second and .44 or .52) + .16 * k)
	thump((.4 + 1.5 * k) * m, (second and .74 or .86) + .16 * k) -- (higher up, for small speakers)
end
local function lensBack()
	if S.off ~= 0 then
		local cam = workspace.CurrentCamera
		if cam and math.abs(cam.FieldOfView - S.set) < .02 then cam.FieldOfView = S.set - S.off end
		S.off = 0
	end
end
local function picture()
	local k = S.k
	local a = os.clock() - S.at
	local pulse = S.amp * smooth(a / .06) * math.exp(-math.max(a - .06, 0) * (4.4 + 4 * k)) * k
	if not S.cc or not S.cc.Parent then S.cc = Instance.new('ColorCorrectionEffect') S.cc.Name = 'FearPulse' S.cc.Parent = Lighting end
	if not S.blur or not S.blur.Parent then S.blur = Instance.new('BlurEffect') S.blur.Name = 'FearPulse' S.blur.Size = 0 S.blur.Parent = Lighting end
	local c = calm()
	S.cc.Saturation = -.5 * k S.cc.Contrast = .1 * k + .1 * pulse S.cc.Brightness = -.02 * k - .02 * pulse
	S.blur.Size = 6 * pulse * c
	local pg = player:FindFirstChild('PlayerGui')
	local g = pg and pg:FindFirstChild('FearPulse')
	if g then
		g.Enabled = k > .02
		for _, e in g.Edges:GetChildren() do if e:IsA('Frame') then e.BackgroundTransparency = 1 - math.clamp(.5 * k + .3 * pulse, 0, .85) end end
	end
	local cam = workspace.CurrentCamera
	local off = (-2.5 * k - 5.5 * pulse) * c
	if cam and cam.CameraType == Enum.CameraType.Custom and math.abs(off) > .02 then cam.FieldOfView += off S.off, S.set = off, cam.FieldOfView end
end
local function clear()
	S.k = 0 S.beat = 1
	if S.cc then S.cc:Destroy() S.cc = nil end
	if S.blur then S.blur:Destroy() S.blur = nil end
	local pg = player:FindFirstChild('PlayerGui')
	local g = pg and pg:FindFirstChild('FearPulse')
	if g then g.Enabled = false end
	if S.bound then S.bound = false RunService:UnbindFromRenderStep('FearPulseBack') RunService:UnbindFromRenderStep('FearPulse') end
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
	RunService:BindToRenderStep('FearPulseBack', Enum.RenderPriority.First.Value + 1, lensBack)
	RunService:BindToRenderStep('FearPulse', Enum.RenderPriority.Camera.Value + 12, function(dt)
		local ok, e = pcall(step, dt)
		if not ok then clear() if not S.warned then S.warned = true warn('[ElevatorHorror] fear pulse: ' .. tostring(e)) end end
	end)
end
function P.Near(key, studs, seconds)
	near[key] = { d = studs, t = os.clock() + (seconds or .35) }
	if studs < P.Far then bind() end
end
function P.Kick(k) bind() S.k = math.max(S.k, k or 1) S.beat = 1 end
function P.On() return S.bound and S.k > .04 end
function P.Clear() table.clear(near) clear() end
return P
