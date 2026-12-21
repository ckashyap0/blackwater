--!nonstrict
-- Check-in conversation at the gatehouse window (Nov 2, restyled Nov 3). One timing definition shared by the server and every client.
-- The server starts it: when someone holds CHECK IN, ElevatorService sets the yard attribute CheckInTalkAt (server
-- time). Every client then plays the same lines on the same clock in StarterGui.CheckInTalk.Root.Line
-- (look edited there - every frame is authored in StarterGui, nothing is built here). Nov 4: simple white dialogue -
-- a dark see-through panel, the speaker's portrait on the left (your Roblox headshot / a live view of Hale's face),
-- the name in bold italic and the line in plain white, typing out cleanly. The box fades in with the first line
-- and out after the last; between lines it stays up. "{name}" is filled in on each
-- screen with THAT player's own Roblox username (Tom sees "Tom.", Bobby sees "Bobby."). Timing never depends on the
-- name, so everyone stays in sync and the server knows exactly when the talk ends.
-- FrontDeskNPC reads M.State() to look at whoever is watching and move his head while he speaks.
local RunService = game:GetService('RunService')
local Players = game:GetService('Players')

local M = {}
-- (Nov 4, Ryan's script: a sleepy Hale on the early shift)
--  kind = 'typing': no words - "typing..." in italics while Hale turns back to his screen and types for `dur` s
--  card = true: he hands the keycard over during this line
M.Lines = {
	{who = 'him', text = "*yawn* Oh. Hey there. What can I do for you?"},
	{who = 'you', text = "Hi! It's my first day working here."},
	{who = 'him', text = "Right, the new hire. Martin mentioned you. What's your name?"},
	{who = 'you', text = "It's {name}."},
	{who = 'him', text = "Okay, give me a second. I'll get you into the system."},
	{who = 'him', kind = 'typing', text = 'typing...', dur = 4},
	{who = 'him', text = "There we go. Here's your keycard, it gets you into the facility. Anything else?", card = true},
	{who = 'you', text = "Nope, that's everything. Thanks, have a good one!"},
}
M.Speakers = {him = 'Hale', you = '{name}'}  -- (Nov 4: plain names over the line; {name} = this screen's username)
M.CharsPerSecond = 28      -- typing speed (a little slower: it's early)
M.NameChars = 10           -- length {name} is timed as, whatever the real name is
M.Hold = 1.2               -- after a line finishes typing
M.PerChar = .025           -- extra reading time per character
M.Lead = 1.1              -- before the first line (Nov 17: the glass slides open first - M.SashOpen)
M.FadeIn, M.FadeOut = .25, .5   -- each line fades in, and out before the next
M.Gap = .2                 -- dark between two lines
M.SashOpen = .75          -- (Nov 17) the service window's glass slides open over this long, from the moment the talk starts
M.SashClose = .8          -- and slides shut over this long once the box has faded out

-- line timings (seconds after CheckInTalkAt): {shown, start, typed, finish}
local timeline, total = {}, 0
do
	local t = M.Lead
	for i, l in M.Lines do
		if l.dur then          -- a fixed-length beat (the typing pause)
			timeline[i] = {shown = t, start = t, typed = t + .01, finish = t + l.dur}
			t = t + l.dur + M.Gap
		else
			local n = #(string.gsub(l.text, '{name}', string.rep('x', M.NameChars)))
			local typing = n / M.CharsPerSecond
			local start = t + M.FadeIn * .6
			local finish = start + typing + M.Hold + n * M.PerChar + M.FadeOut
			timeline[i] = {shown = t, start = start, typed = start + typing, finish = finish}
			t = finish + M.Gap
		end
	end
	total = t
end
M.Timeline = timeline
M.Duration = total
M.KeycardAt = timeline[#timeline].start + .8
for i, l in M.Lines do if l.card then M.KeycardAt = timeline[i].start + .8 end end

function M.LineAt(t)
	for i, tl in timeline do
		if t >= tl.shown and t < tl.finish then
			return i, M.Lines[i], tl, math.clamp((t - tl.start) / (tl.typed - tl.start), 0, 1)
		end
	end
end

local function findYard(from)
	local o = from
	while o and o ~= workspace do
		if o:GetAttribute('CheckInTalkAt') ~= nil then return o end
		o = o.Parent
	end
end
M.FindYard = findYard

function M.State(fromInstance)
	local yard = findYard(fromInstance)
	local at = yard and yard:GetAttribute('CheckInTalkAt')
	if type(at) ~= 'number' then return nil end
	local t = workspace:GetServerTimeNow() - at
	-- once you have said goodbye he goes back to his screen and his work
	if t < 0 or t > timeline[#timeline].typed + .6 then return nil end
	local i, line, tl, k = M.LineAt(t)
	-- typing = the pause where he turns back to the computer and types you into the system
	return {t = t, index = i, typing = line ~= nil and line.kind == 'typing',
		speaking = line ~= nil and line.who == 'him' and line.kind == nil and t < tl.typed + .25}
end

local started = false
function M.Start()
	if started or not RunService:IsClient() then return end
	started = true
	local player = Players.LocalPlayer
	local AuthoredGui = require(script.Parent.AuthoredGui)
	-- (Nov 3) after the talk: "Get back in the car" in the task bar, with the car outlined, until the crew is in
	local okS, Sources = pcall(require, script.Parent:WaitForChild('ObjectiveSources', 5))
	if okS and Sources then
		Sources.Register('CarGetIn', function(p)
			if p ~= player or p:GetAttribute('EHInCar') or p:GetAttribute('EHCinematic') then return nil end
			local runtime = workspace:FindFirstChild('Runtime')
			local w = runtime and runtime:FindFirstChild('ServiceWindow', true)
			local yard = w and findYard(w)
			if not yard or not yard:GetAttribute('CarGetInReady') or yard:GetAttribute('GateDriveAt') then return nil end
			local car = yard:FindFirstChild('ArrivalCar', true)
			return car and {key = yard, text = 'Get back in the car', targets = {car}} or nil
		end)
	end
	-- (Nov 21, Ryan) once the car has pulled up, the task bar says to talk to Hale (no outline on people)
	if okS and Sources then
		Sources.Register('HaleCheckIn', function(p)
			if p ~= player or p:GetAttribute('EHCinematic') then return nil end
			local runtime = workspace:FindFirstChild('Runtime')
			local yard = runtime and runtime:FindFirstChild('SurfaceYard', true)
			if not yard or yard:GetAttribute('CheckInTalkAt') or yard:GetAttribute('CarGetInReady') or yard:GetAttribute('GateDriveAt') then return nil end
			local drive = yard:GetAttribute('ArrivalDriveAt')
			if type(drive) ~= 'number' or workspace:GetServerTimeNow() < drive + 8 then return nil end
			return {key = yard, text = 'Talk to Hale at the gatehouse', targets = {}}
		end)
	end
	local gui = AuthoredGui.Get(player:WaitForChild('PlayerGui'), 'CheckInTalk')
	-- (Dec 20, Ryan: 'on mobile the dialogue box overlaps the crouch button') on touch the box is inset on both sides
	do local UIS=game:GetService('UserInputService');local box=gui:FindFirstChild('Box',true)
		if box and UIS.PreferredInput==Enum.PreferredInput.Touch then box.Size=UDim2.new(0.56,0,box.Size.Y.Scale,box.Size.Y.Offset) end end
	gui.Enabled = false
	local box = gui:WaitForChild('Root'):WaitForChild('Box')       -- CanvasGroup: fades as one piece
	local text = box:WaitForChild('Text')
	local line = text:WaitForChild('Line')
	local speaker = text:WaitForChild('Speaker')
	local portrait = box:WaitForChild('Portrait')
	local face, haleView = portrait:WaitForChild('Face'), portrait:WaitForChild('HaleView')
	local baseT, baseS, baseSp = line.TextTransparency, line.TextStrokeTransparency, speaker.TextTransparency
	local basePos, boxPos = line.Position, box.Position
	-- (R37) phones: a line too long for the box grows the box upward (up to 96 px more), then shrinks the text a
	-- step at a time (never below 18), so a line is never cut off
	local baseH, baseTS = box.Size.Y.Offset, line.TextSize
	local fitting = false
	local function fitStep()
		if not fitting then return end
		if line.TextFits then fitting = false return end
		if box.Size.Y.Offset < baseH + 96 then
			box.Size = UDim2.new(box.Size.X.Scale, box.Size.X.Offset, 0, box.Size.Y.Offset + 24)
		elseif line.TextSize > 18 then
			line.TextSize -= 2
		else
			fitting = false
		end
	end
	-- your portrait: your own Roblox headshot
	task.spawn(function()
		local ok, img = pcall(function() return Players:GetUserThumbnailAsync(player.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150) end)
		if ok then face.Image = img end
	end)
	-- Hale's portrait: a still copy of him in the viewport, framed on his face
	local haleReady = false
	local function buildHale()
		if haleReady then return end
		local npc = game:GetService('CollectionService'):GetTagged('FrontDeskNPC')[1]
		if not (npc and npc:IsDescendantOf(workspace)) then return end
		local head = npc:FindFirstChild('Head', true); if not head then return end
		haleReady = true
		local wm = Instance.new('WorldModel'); wm.Parent = haleView
		local copy = npc:Clone(); for _, d in copy:GetDescendants() do if d:IsA('LuaSourceContainer') or d:IsA('Sound') then d:Destroy() end end
		copy.Parent = wm
		local hp = head.WorldPosition
		local scr = npc.Parent and npc.Parent:FindFirstChild('Prop_CRT_Screen', true)
		-- (he looks down at his screen in this still pose: the camera sits along his gaze, a little below
		-- his eyes, so the portrait is his face straight on)
		local dir = (scr and (scr.Position - hp) or head.WorldCFrame.LookVector).Unit
		local cam = Instance.new('Camera'); cam.FieldOfView = 20; cam.Parent = haleView; haleView.CurrentCamera = cam
		local at = hp + Vector3.new(0, .3, 0) + dir * .15
		cam.CFrame = CFrame.lookAt(at + (dir + Vector3.new(0, .25, 0)).Unit * 3.6, at)
	end
	-- (Nov 17) THE SERVICE WINDOW: when someone checks in, Hale's sliding glass pane (ServiceHatch.ServiceSash) slides
	-- open (eased) before the first line, and shuts again after the talk. Everyone sees the same thing from the
	-- server's CheckInTalkAt. Purely local: the pane is moved on each screen.
	do
		local sashModel, sashParts, sashBy, lastK = nil, nil, nil, nil
		local function smoothS(x) x = math.clamp(x, 0, 1) return x * x * x * (x * (x * 6 - 15) + 10) end
		RunService.RenderStepped:Connect(function()
			if not (sashModel and sashModel:IsDescendantOf(workspace)) then
				sashModel = nil; sashParts = nil
				local runtime = workspace:FindFirstChild('Runtime')
				local m = runtime and runtime:FindFirstChild('ServiceSash', true)
				if not m then return end
				sashModel = m; sashBy = m:GetAttribute('SlideBy') or Vector3.new(0, 0, 1.16); lastK = nil
				local base = m:GetPivot(); sashParts = {}
				for _, p in m:GetDescendants() do if p:IsA('BasePart') then sashParts[p] = base:ToObjectSpace(p.CFrame) end end
				sashModel:SetAttribute('ClosedPivot', base)
			end
			local yard = findYard(sashModel)
			local at = yard and yard:GetAttribute('CheckInTalkAt')
			local k = 0
			if type(at) == 'number' then
				local t = workspace:GetServerTimeNow() - at
				local shutAt = total
				if t >= 0 and t < shutAt then k = smoothS(t / M.SashOpen)
				elseif t >= shutAt then k = 1 - smoothS((t - shutAt) / M.SashClose) end
			end
			if k == lastK then return end
			lastK = k
			local base = sashModel:GetAttribute('ClosedPivot')
			local cf = base + base:VectorToWorldSpace(sashBy) * k -- (SlideBy is in the pane's own frame)
			for p, off in sashParts do if p.Parent then p.CFrame = cf * off end end
		end)
	end
	local first, last = timeline[1], timeline[#timeline]
	local function smooth(x) x = math.clamp(x, 0, 1) return x * x * (3 - 2 * x) end
	local sw, nextLook, lastIndex = nil, 0, nil
	local Tick = require(script.Parent.DialogueTick); Tick.Preload()
	local Guard = require(script.Parent.TalkGuard)
	RunService.RenderStepped:Connect(function()
		if Guard.Blocked() then if gui.Enabled then gui.Enabled = false end; lastIndex = nil; return end -- (Nov 16) never over a scene change
		if not (sw and sw:IsDescendantOf(workspace)) then
			sw = nil
			if gui.Enabled then gui.Enabled = false end
			if os.clock() < nextLook then return end
			nextLook = os.clock() + 1
			local runtime = workspace:FindFirstChild('Runtime')
			sw = runtime and runtime:FindFirstChild('ServiceWindow', true)
			if not sw then return end
		end
		local yard = findYard(sw)
		local at = yard and yard:GetAttribute('CheckInTalkAt')
		local t = type(at) == 'number' and (workspace:GetServerTimeNow() - at) or -1
		local i, l, tl, k = nil, nil, nil, 0
		if t >= 0 and t <= total then i, l, tl, k = M.LineAt(t) end
		if not l then
			-- between two lines the box stays up, empty for a moment
			if t >= first.shown and t < last.finish then
				line.TextTransparency, line.TextStrokeTransparency = 1, 1 -- (the name and face hold between lines)
				return
			end
			if gui.Enabled then gui.Enabled = false end
			lastIndex = nil
			return
		end
		if not gui.Enabled then gui.Enabled = true end
		if l.kind == 'typing' then
			-- "typing..." in italics, the dots counting up while he types
			local dots = string.rep('.', 1 + math.floor((t - tl.shown) * 2.5) % 3)
			local want = '<i>typing' .. dots .. '</i>'
			if line.Text ~= want then line.Text = want end
		end
		if i ~= lastIndex then
			lastIndex = i
			fitting = false
			line.RichText = l.kind == 'typing'
			if l.kind ~= 'typing' then line.Text = (string.gsub(l.text, '{name}', player.Name)) end
			-- (Nov 13) sized exactly before it types (DialogueFit): never cut off on any screen
			task.spawn(require(script.Parent.DialogueFit).Fit, box, line, line.Text, baseH, baseTS, 54) -- (54 = 22 px inset + 32 px speaker row)
			speaker.Text = (string.gsub(M.Speakers[l.who] or '', '{name}', player.Name))
			if l.who == 'him' then buildHale() end
			face.Visible = l.who == 'you'; haleView.Visible = l.who == 'him'
		end
		local n = utf8.len(line.ContentText) or #line.Text
		fitStep()
		line.MaxVisibleGraphemes = (k >= 1) and -1 or math.floor(n * k + .5)
		if l.kind ~= 'typing' then Tick.Step(tostring(at) .. ':' .. i, (k >= 1) and n or math.floor(n * k + .5), line.ContentText) end -- (Nov 13) soft tick as it types
		-- the box: in with the first line (rising a few pixels), out after the last
		local b = smooth((t - first.shown) / .3) * smooth((last.finish - t) / .8) -- (R36) a slower, clearly visible fade out once the talk is done
		box.GroupTransparency = 1 - b
		box.Position = boxPos -- (Nov 8) fades in place
		-- the words (and who is speaking) fade in and out line by line inside it
		local a = smooth((t - tl.shown) / M.FadeIn) * smooth((tl.finish - t) / M.FadeOut)
		line.TextTransparency = 1 - (1 - baseT) * a
		line.TextStrokeTransparency = 1 - (1 - baseS) * a
		-- (Nov 21, Ryan) the name stays up with the portrait (set below with it)
		-- (Nov 4) the words drift down a few pixels as they fade out (clean, eased)
		local outK = 1 - smooth((tl.finish - t) / M.FadeOut)
		line.Position = basePos -- (Nov 8) no drop: the words fade out in place
		-- the portrait fades with the words, line by line
		-- (Nov 21, Ryan) the portrait only fades when the speaker changes: two lines in a row from the same person
		-- keep the face up (only the words fade between them)
		local list = M.Lines		local prevSame = i > 1 and list[i - 1] and list[i - 1].who == l.who
		local nextSame = list[i + 1] and list[i + 1].who == l.who
		local pIn = prevSame and 1 or smooth((t - tl.shown) / M.FadeIn)
		local pOut = nextSame and 1 or smooth((tl.finish - t) / M.FadeOut)
		local pa = pIn * pOut
		face.ImageTransparency = 1 - pa; haleView.ImageTransparency = 1 - pa
		speaker.TextTransparency = 1 - (1 - baseSp) * pa

	end)
end

return M
