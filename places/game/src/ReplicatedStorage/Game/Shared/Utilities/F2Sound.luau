--!nonstrict
-- (F2Sound: sounds with a place, for Floor 2. Utilities.SoundFade is the older, shared one: it only fades a Sound out or in)
-- NOTHING SWITCHES ON (R109, Ryan: 'have spatial audio: things shouldn't just appear, but a fade in, a fade out, smooth and seamless'). Client only.
-- Every sound has a place in the room, comes up on a slope and goes down on one, and reaches nothing at the end of its range (InverseTapered: the engine's
-- default never gets to zero, so it was cut off as you walked away). A wall between you and it takes the top off, and that changes slowly as well.
--   Fade.One(id, at, volume, speed, o)       one shot at a Vector3, Attachment or part. o = {from, near, far, rise, fall, len}. Cleans itself up
--   Fade.Loop(id, parent, volume, speed, o)  comes up over o.rise (default 1.2 s) and stays. Returns the Sound
--   Fade.To(sound, volume, seconds)          Fade.Stop(sound, seconds)   down, and gone
--   Fade.Tone(sound)                         the wall test, by itself, for a sound somebody else made
local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local M = {}
local rp = RaycastParams.new()
rp.FilterType, rp.RespectCanCollide = Enum.RaycastFilterType.Exclude, true
local function placeOf(s)
	local h = s.Parent
	return h and (h:IsA("Attachment") and h.WorldPosition or h:IsA("BasePart") and h.Position) or nil
end
local function walled(p)
	local cam = workspace.CurrentCamera
	if not (cam and p) then
		return false
	end
	local d = p - cam.CFrame.Position
	if d.Magnitude < 5 then
		return false
	end
	local ex = { cam }
	for _, q in game:GetService("Players"):GetPlayers() do
		table.insert(ex, q.Character)
	end
	rp.FilterDescendantsInstances = ex
	return workspace:Raycast(cam.CFrame.Position, d * 0.96, rp) ~= nil
end
function M.To(s, volume, seconds)
	if s.Parent then
		TweenService:Create(s, TweenInfo.new(math.max(seconds or 0.4, 0.02), Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { Volume = volume }):Play()
	end
end
function M.Stop(s, seconds)
	seconds = seconds or 0.6
	M.To(s, 0, seconds)
	Debris:AddItem(s, seconds + 0.1)
end
local toned = {}
function M.Tone(s)
	local eq = Instance.new("EqualizerSoundEffect")
	eq.Name, eq.LowGain, eq.MidGain, eq.HighGain = "FadeWall", 0, 0, 0
	local k = walled(placeOf(s)) and 1 or 0
	eq.HighGain, eq.MidGain = -14 * k, -5 * k
	eq.Parent = s
	toned[s] = { eq = eq, k = k, want = k, at = 0 }
	return eq
end
local function set(id, volume, speed, o, loop)
	local s = Instance.new("Sound")
	s.SoundId, s.Volume, s.PlaybackSpeed, s.Looped = id, 0, speed or 1, loop
	s.RollOffMode = Enum.RollOffMode.InverseTapered
	s.RollOffMinDistance, s.RollOffMaxDistance = o.near or 12, o.far or 140
	return s
end
function M.One(id, at, volume, speed, o)
	o = o or {}
	local holder, own = at, false
	if typeof(at) == "Vector3" then
		holder, own = Instance.new("Attachment"), true
		holder.Name = "FadeSound"
		holder.Parent = workspace.Terrain
		holder.WorldPosition = at
	end
	local s = set(id, volume, speed, o, false)
	s.Parent = holder
	M.Tone(s)
	s.TimePosition = o.from or 0
	s:Play()
	M.To(s, volume, o.rise or 0.05)
	task.spawn(function()
		local t0 = os.clock()
		while s.Parent and not s.IsLoaded and os.clock() - t0 < 3 do
			task.wait()
		end
		local len = math.min(o.len or 99, math.max((s.TimeLength - (o.from or 0)) / math.max(speed or 1, 0.05), 0.2))
		local fall = math.min(o.fall or 0.45, len * 0.5)
		task.wait(math.max(len - fall, 0))
		M.To(s, 0, fall)
		task.wait(fall + 0.05)
		if own then
			holder:Destroy()
		else
			s:Destroy()
		end
	end)
	return s
end
function M.Loop(id, parent, volume, speed, o)
	o = o or {}
	local s = set(id, volume, speed, o, true)
	s.Parent = parent
	M.Tone(s)
	s:Play()
	if volume > 0 then
		M.To(s, volume, o.rise or 1.2)
	end
	return s
end
if RunService:IsClient() then
	RunService.Heartbeat:Connect(function(dt)
		local c = os.clock()
		for s, e in toned do
			if not s.Parent then
				toned[s] = nil
			else
				if c > e.at then
					e.at = c + 0.22 + math.random() * 0.1
					e.want = walled(placeOf(s)) and 1 or 0
				end
				if math.abs(e.want - e.k) > 0.004 then
					e.k += (e.want - e.k) * (1 - math.exp(-dt * 5))
					e.eq.HighGain, e.eq.MidGain = -14 * e.k, -5 * e.k
				end
			end
		end
	end)
end
return M
