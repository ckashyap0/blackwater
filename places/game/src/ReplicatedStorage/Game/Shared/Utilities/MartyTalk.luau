--!nonstrict
-- R34 (Nov 9), R35: talking to Marty just inside the works gate (GatePlaza spot, his first appearance). Same look and timing as the check-in
-- talk with Hale (Utilities.CheckInTalk): the authored StarterGui.MartyTalk panel is a copy of CheckInTalk, with the
-- speaker's portrait on the left (your Roblox headshot / a still view of Marty's face in Portrait.NpcView), the
-- name over the line and the line typing out.
-- Unlike Hale's talk this one is per player: whoever holds TALK on Marty gets the conversation on their own screen.
-- The server (ElevatorService:_OnMartyTalk) sets two attributes on that player (R36: per spot):
--   EHMartyTalkAt  = server time the talk starts
--   EHMartyTalkSet = spot + 1 for the first talk there, spot + 2 after that (Gate1, Gate2, L51, L52)
-- MartyNPC reads M.State() to turn Marty towards that player while they talk.
-- R34 scope: Marty is in his normal form. He is friendly and he does not catch or chase anyone.
local RunService = game:GetService('RunService')
local Players = game:GetService('Players')
local CS = game:GetService('CollectionService')

local M = {}
-- (R36) one set per spot and talk: <TalkSets attribute on the Marty model><1 first talk | 2 any later talk>.
-- (R37) The yard Marty moves ahead of the crew unseen: Gate (inside the works gate) -> Shaft (outside the shaft
-- hall doors) -> Lift (beside the lift doors). L5 = beside the service panel on Level 5 (he got there first).
-- Warm and helpful, in the same easy voice as Hale; only small things are off.
M.Sets = {
	Gate1 = {
		{who = 'him', text = "There you are! You must be the new hire. Martin Voss, maintenance. Everyone calls me Marty."},
		{who = 'you', text = "Hi, I'm {name}. Nice to meet you."},
		{who = 'him', text = "Good to have you, {name}. Follow the road up to the shaft hall. The lift's inside."},
		{who = 'him', text = "Go on ahead. I'll catch up with you."},
	},
	Gate2 = {
		{who = 'him', text = "Don't mind the smell. After a while you stop noticing it."},
	},
	Shaft1 = {
		{who = 'him', text = "Oh, there you are. Mind your step in there, the floor's always slick."},
		{who = 'you', text = "How did you get here so fast?"},
		{who = 'him', text = "Shortcut round the back. You learn them all after a while."},
	},
	Shaft2 = {
		{who = 'him', text = "Lift's at the far end. Go on."},
	},
	Lift1 = {
		{who = 'him', text = "Here she is. Old, but she still runs."},
		{who = 'him', text = "Take her down. I'll meet you on Level Five."},
	},
	Lift2 = {
		{who = 'him', text = "Level Five. I'll be there."},
	},
	L51 = {
		{who = 'him', text = "Oh, hello there! Made it down alright?"},
		{who = 'you', text = "The lift just dropped! It slammed into the bottom!"},
		{who = 'him', text = "Ah, yeah. She does that sometimes. Brakes catch late."},
		{who = 'him', text = "You'll get used to it. Everyone does, eventually."},
		{who = 'you', text = "...Right. What do we do first?"},
		{who = 'him', text = "Start with the leaking pipe down the hall. Close the valve before the pressure climbs."},
	},
	L52 = {
		{who = 'him', text = "Everything alright? Holler if you need me."},
	},
	-- (R88) Level 5, right behind you once the third breaker is over. Nothing wrong with him at all
	L5B1 = {
		{who = 'him', text = "Hey! Sorry, didn't mean to scare you."},
		{who = 'you', text = "Marty! It's okay. How long were you standing there?"},
		{who = 'him', text = "Long enough. Three breakers, first try. Took me a whole week when I started."},
		{who = 'him', text = "I was about your age. They gave me a torch and said I'd be home by morning."},
		{who = 'you', text = "Were you?"},
		{who = 'him', text = "...You learn to like it down here."},
		{who = 'him', text = "Anyway. I'll be down on Floor Four when you get there. The rest is up to you."},
		{who = 'him', text = "Fill the air tank, then open the maintenance gate. And stick together."},
	},
	L5B2 = {
		{who = 'him', text = "Air tank first, then the gate. You've got this."},
	},
	-- (R45) Level 3, at the landing when the doors open (TalkSets L3A). The crew sees him as the normal man
	-- here and again behind the booth glass (Dec 21 R53). On Floor 4 he walked at them in the dark and they woke on the floor; here he acts like they
	-- dreamed it. Small things are off (wet sleeves, he knows about Four). One sentence per line.
	L3A1 = {
		{who = 'him', text = "There you are. Everyone get down from Four all right?"},
		{who = 'you', text = "Stay back! You came at us in the dark up there!"},
		{who = 'him', text = "Came at you? I've been down here all shift."},
		{who = 'you', text = "You ran at us! Are you even human?"},
		{who = 'him', text = "Am I human? Listen to yourself."},
		{who = 'you', text = "...Then why are your sleeves dripping?"},
		{who = 'him', text = "Leaky pipes. Dosing room's on your left. Set the pump, then shut the valve."},
		{who = 'him', text = "If the drains go black, it goes for light. Keep your torch off it."},
	},
	L3A2 = {
		{who = 'him', text = "Still here? Dosing room, on your left."},
	},
	-- (R41) Level 3, at the bypass key hook: cold. He faces the wall and does not turn (model attribute NoTurn),
	-- and his portrait is not shown for these sets (M.NoPortrait). No names, no warmth. Every line is true.
	L31 = {
		{who = 'him', text = "The wheel's down the hatch, end of the pipe gallery."},
		{who = 'him', text = "Hatch only fits one, so pick who goes."},
		{who = 'you', text = "What about the rest of us?"},
		{who = 'him', text = "You stay on the header console, or that wheel won't turn."},
	},
	L32 = {
		{who = 'him', text = "Just one."},
	},
	-- (Nov 22, Ryan) Level 4, after the power is back: waiting in the lift lobby, as if nothing happened. He
	-- never admits it. (Leaves while nobody can see the spot: MartyDirector.)
	L41 = {
		{who = 'him', text = "Hey. Is everything alright?"},
		{who = 'you', text = "No! You weren't normal back there!"},
		{who = 'him', text = "..."},
		{who = 'you', text = "Was that you??"},
		{who = 'him', text = "I think you're seeing things. Don't worry about it."},
	},
	L42 = {
		{who = 'him', text = "Look for the keycard. Go on."},
	},
	-- (R64, C2) Level 4: the radio is on his channel (Level4Floor:_RadioFound). In this box, never as a subtitle
	R4 = {
		{who = 'him', text = "There you are. In Monitoring, by the radio. Stay where I can hear you."},
	},
	-- (Nov 13) your own line once the main gate has shut behind you: he was standing just inside it a moment ago
	Gone = {
		{who = 'you', text = "Wow, he's already gone. That's weird."},
	},
}
M.Speakers = {him = 'Marty', you = '{name}'}
M.NoPortrait = {L31 = true, L32 = true} -- (R41) sets where Marty's face is never shown
M.CharsPerSecond = 32
M.NameChars = 10
M.Hold = 1.1
M.PerChar = .025
M.Lead = .3
M.FadeIn, M.FadeOut = .25, .5
M.Gap = .2

-- line timings per set (seconds after EHMartyTalkAt): {shown, start, typed, finish}
M.Timelines, M.Durations = {}, {}
for set, lines in M.Sets do
	local timeline, t = {}, M.Lead
	for i, l in lines do
		local n = #(string.gsub(l.text, '{name}', string.rep('x', M.NameChars)))
		local typing = n / M.CharsPerSecond
		local start = t + M.FadeIn * .6
		local finish = start + typing + M.Hold + n * M.PerChar + M.FadeOut
		timeline[i] = {shown = t, start = start, typed = start + typing, finish = finish}
		t = finish + M.Gap
	end
	M.Timelines[set], M.Durations[set] = timeline, t
end

function M.Duration(set) return M.Durations[set] or 0 end

function M.LineAt(set, t)
	local lines, timeline = M.Sets[set], M.Timelines[set]
	if not lines then return end
	for i, tl in timeline do
		if t >= tl.shown and t < tl.finish then
			return i, lines[i], tl, math.clamp((t - tl.start) / (tl.typed - tl.start), 0, 1)
		end
	end
end

-- the local player's talk right now, or nil
function M.State()
	local player = Players.LocalPlayer
	if not player then return nil end
	local at, set = player:GetAttribute('EHMartyTalkAt'), player:GetAttribute('EHMartyTalkSet')
	if type(at) ~= 'number' or not M.Sets[set] then return nil end
	local t = workspace:GetServerTimeNow() - at
	if t < 0 or t > M.Durations[set] + .4 then return nil end
	local _, line, tl = M.LineAt(set, t)
	return {t = t, set = set, speaking = line ~= nil and line.who == 'him' and t < tl.typed + .25}
end

local function findMarty()
	-- (R36) the nearest Marty in the world (the gate one and the Level 5 one never share a scene, but be sure)
	local me = Players.LocalPlayer
	local root = me and me.Character and me.Character:FindFirstChild('HumanoidRootPart')
	local best, bd = nil, math.huge
	for _, m in CS:GetTagged('MartyNPC') do
		if m:IsDescendantOf(workspace) and m.PrimaryPart then
			local d = root and (m.PrimaryPart.Position - root.Position).Magnitude or 0
			if d < bd then best, bd = m, d end
		end
	end
	return best
end
M.FindMarty = findMarty

local started = false
function M.Start()
	if started or not RunService:IsClient() then return end
	started = true
	local player = Players.LocalPlayer
	local AuthoredGui = require(script.Parent.AuthoredGui)
	local gui = AuthoredGui.Get(player:WaitForChild('PlayerGui'), 'MartyTalk')
	local Panel = require(script.Parent.TalkPanel) -- (Dec 23) sharp portraits, box fade, phone layout
	gui.Enabled = false
	local box = gui:WaitForChild('Root'):WaitForChild('Box')
	local text = box:WaitForChild('Text')
	local line = text:WaitForChild('Line')
	local speaker = text:WaitForChild('Speaker')
	local portrait = box:WaitForChild('Portrait')
	local face, npcView = portrait:WaitForChild('Face'), portrait:WaitForChild('NpcView')
	local baseT, baseS, baseSp = line.TextTransparency, line.TextStrokeTransparency, speaker.TextTransparency
	local basePos, boxPos = line.Position, box.Position
	-- (R37) phones: a line too long for the box grows the box upward (up to 96 px more), then shrinks the text a
	-- step at a time (never below 18), so a line is never cut off
	local baseH, baseTS = box.Size.Y.Offset, line.TextSize
	local fitting, fitWait = false, 0
	local Tick = require(script.Parent.DialogueTick); Tick.Preload()
	local Fit = require(script.Parent.DialogueFit)
	local function fitStep()
		if not fitting then return end
		-- (Nov 13) TextFits still describes the PREVIOUS line on the frame the text changes, so a long line was
		-- waved through and cut off at the bottom of the box: wait for the layout before judging it
		if fitWait > 0 then fitWait -= 1 return end
		fitWait = 1
		if line.TextFits then fitting = false return end
		if box.Size.Y.Offset < baseH + 96 then
			box.Size = UDim2.new(box.Size.X.Scale, box.Size.X.Offset, 0, box.Size.Y.Offset + 24)
		elseif line.TextSize > 18 then
			line.TextSize -= 2
		else
			fitting = false
		end
	end
	Panel.Headshot(player.UserId, face)
	local npcFace = portrait:FindFirstChild('NpcFace') -- (Dec 23) his drawn portrait; the viewport is the fallback
	local pictureReady = Panel.NpcPicture(npcFace)
	-- Marty's portrait: a still copy of him in the viewport, framed on his face from the front
	local builtFor = nil
	local function buildMarty()
		local npc = findMarty()
		if not npc or builtFor == npc then return end
		local mesh = npc.PrimaryPart or npc:FindFirstChildWhichIsA('MeshPart')
		local head = mesh and mesh:FindFirstChild('Head', true)
		if not head then return end
		builtFor = npc
		npcView:ClearAllChildren()
		local wm = Instance.new('WorldModel'); wm.Parent = npcView
		local copy = npc:Clone()
		for _, d in copy:GetDescendants() do if d:IsA('LuaSourceContainer') or d:IsA('Sound') or d:IsA('KeyframeSequence') then d:Destroy() end end
		copy.Parent = wm
		local fwd = mesh.CFrame.LookVector
		local at = head.WorldPosition + Vector3.new(0, .35, 0) + fwd * .2
		local cam = Instance.new('Camera'); cam.FieldOfView = 20; cam.Parent = npcView; npcView.CurrentCamera = cam
		cam.CFrame = CFrame.lookAt(at + (fwd + Vector3.new(0, .12, 0)).Unit * 3.8, at)
	end
	local function smooth(x) x = math.clamp(x, 0, 1) return x * x * (3 - 2 * x) end
	local lastKey = nil
	-- (Nov 13) the gate CLOSING shot (after his intro): Marty leaves while the camera is on the gate
	-- (MartyDirector). When the camera comes back to your eyes you say so, once, on your own screen.
	local goneFor = nil
	-- (Nov 13) through the gate, the task bar points you at Marty until you have talked to him (the gate only
	-- shuts behind the crew after his intro)
	local okS, Sources = pcall(require, script.Parent:WaitForChild('ObjectiveSources', 5))
	if okS and Sources then
		Sources.Register('MartyIntro', function(p)
			if p ~= player or player:GetAttribute('EHCinematic') or player:GetAttribute('EHMartyTalkedGate') then return nil end
			local runtime = workspace:FindFirstChild('Runtime')
			local yard = runtime and runtime:FindFirstChild('SurfaceYard', true)
			if not yard or not yard:GetAttribute('GateOpenedAt') or yard:GetAttribute('GateClosedAt') then return nil end
			local m
			for _, x in CS:GetTagged('MartyNPC') do if x:IsDescendantOf(yard) then m = x break end end
			if not m or (m:GetAttribute('TalkSets') or 'Gate') ~= 'Gate' then return nil end
			return {key = yard, text = 'Talk to Marty', targets = {}} -- (Nov 21, Ryan) no outline on people: the objective is enough
		end)
		-- once the gate has shut (Marty has gone): take the lift down (Nov 16: he no longer waits at the shaft hall / lift)
		Sources.Register('MartyAhead', function(p)
			if p ~= player or player:GetAttribute('EHCinematic') then return nil end
			local runtime = workspace:FindFirstChild('Runtime')
			local yard = runtime and runtime:FindFirstChild('SurfaceYard', true)
			if not yard or not yard:GetAttribute('GateClosedAt') then return nil end
			-- (Nov 16, Ryan) Marty does not turn up again on the surface after the gate: straight to the lift
			return {key = yard, text = 'Take the lift down', targets = {}}
		end)
	end
	player:GetAttributeChangedSignal('EHCinematic'):Connect(function()
		if player:GetAttribute('EHCinematic') ~= nil then return end
		local runtime = workspace:FindFirstChild('Runtime')
		local yard = runtime and runtime:FindFirstChild('SurfaceYard', true)
		local opened = yard and yard:GetAttribute('GateClosedAt')
		if type(opened) ~= 'number' or goneFor == opened then return end
		local now = workspace:GetServerTimeNow()
		if now - opened < 1 or now - opened > 25 then return end
		goneFor = opened
		player:SetAttribute('EHMartyTalkSet', 'Gone'); player:SetAttribute('EHMartyTalkAt', now + .5)
	end)
	local Guard = require(script.Parent.TalkGuard)
	task.spawn(function() require(script.Parent.CrewLine).Start() end) -- (Dec 23) a crew member's line, same box
	-- (R47, owner: 'put the shift tape in the dialogue box we use for hale and marty') a Floor 3 tape line
	-- (RadioLine protocol, EHRadioKind 'Old': the 1974 tapes, the Shift Change lines, the analyser result) plays in
	-- this panel with no portrait. RadioLine skips those lines. A Marty talk always wins over a tape line.
	local function tapeStep()
		local at, txt = player:GetAttribute('EHRadioAt'), player:GetAttribute('EHRadioLine')
		if player:GetAttribute('EHRadioKind') ~= 'Old' or type(at) ~= 'number' or type(txt) ~= 'string' then return false end
		local total = player:GetAttribute('EHRadioSeconds') or 4
		-- a tape that starts during a Marty talk (Floor 3 moves on at his line 7) waits and plays right after it
		local tat, tset = player:GetAttribute('EHMartyTalkAt'), player:GetAttribute('EHMartyTalkSet')
		local tlen = type(tat) == 'number' and M.Durations[tset]
		if tlen and at < tat + tlen and at + total > tat then at = tat + tlen + .4 end
		local t = workspace:GetServerTimeNow() - at
		if t < 0 or t > total then return false end
		if player:GetAttribute('EHCinematic') then
			if gui.Enabled then gui.Enabled = false end
			return true
		end
		if not gui.Enabled then gui.Enabled = true end
		local key = 'tape:' .. tostring(at)
		if key ~= lastKey then
			lastKey = key
			fitting = false
			line.RichText = false
			line.Text = txt
			Panel.Place(box, boxPos)
			task.spawn(Fit.Fit, box, line, txt, baseH, baseTS, 54)
			speaker.Text = player:GetAttribute('EHRadioWho') or 'Shift Tape'
			-- (R88, Ryan: 'when the radio says something make an icon for the radio') the works' own radio where a face would be
			local radio = portrait:FindFirstChild('Radio')
			portrait.Visible = radio ~= nil
			if radio then radio.Visible = true end
			face.Visible = false; npcView.Visible = false
			if npcFace then npcFace.Visible = false end
		end
		local n = utf8.len(line.ContentText) or #txt
		local k = math.clamp((t - .3) / math.max(n / 30, .1), 0, 1)
		fitStep()
		line.MaxVisibleGraphemes = (k >= 1) and -1 or math.floor(n * k + .5)
		Tick.Step(key, (k >= 1) and n or math.floor(n * k + .5), line.ContentText)
		local a = smooth(t / .3) * smooth((total - t) / .8)
		a = Panel.Fade(box, a)
		line.Position = basePos
		line.TextTransparency, line.TextStrokeTransparency = 1 - (1 - baseT) * a, 1 - (1 - baseS) * a
		speaker.TextTransparency = 1 - (1 - baseSp) * a
		local radio = portrait:FindFirstChild('Radio')
		if radio then radio.ImageTransparency = 1 - a end
		return true
	end
	RunService.RenderStepped:Connect(function()
		if Guard.Blocked() then if gui.Enabled then gui.Enabled = false end; lastKey = nil; return end -- (Nov 16) never over a scene change
		local at, set = player:GetAttribute('EHMartyTalkAt'), player:GetAttribute('EHMartyTalkSet')
		local timeline = M.Timelines[set]
		local t = (type(at) == 'number' and timeline) and (workspace:GetServerTimeNow() - at) or -1
		if not timeline or t < 0 or t > M.Durations[set] then
			if tapeStep() then return end
			if gui.Enabled then gui.Enabled = false end
			lastKey = nil
			return
		end
		local first, last = timeline[1], timeline[#timeline]
		local i, l, tl, k = M.LineAt(set, t)
		if not l then
			if t >= first.shown and t < last.finish then
				line.TextTransparency, line.TextStrokeTransparency = 1, 1 -- (the name and face hold between lines)
				return
			end
			if gui.Enabled then gui.Enabled = false end
			lastKey = nil
			return
		end
		if not gui.Enabled then gui.Enabled = true end
		local key = tostring(at) .. ':' .. i
		if key ~= lastKey then
			lastKey = key
			-- (Nov 13) sized exactly before it types (DialogueFit): never cut off on any screen
			fitting = false
			line.RichText = false
			line.Text = (string.gsub(l.text, '{name}', player.Name))
			Panel.Place(box, boxPos)
			task.spawn(Fit.Fit, box, line, line.Text, baseH, baseTS, 54) -- (54 = the box's 22 px inset + the 32 px speaker row above the line)
			speaker.Text = (string.gsub(M.Speakers[l.who] or '', '{name}', player.Name))
			portrait.Visible = true -- (R47) a tape line hides it
			local radio = portrait:FindFirstChild('Radio')
			if radio then radio.Visible = false end
			local hideHim = M.NoPortrait[set] == true
			local him, drawn = l.who == 'him' and not hideHim, pictureReady()
			if him and not drawn then buildMarty() end
			face.Visible = l.who == 'you'; npcView.Visible = him and not drawn
			if npcFace then npcFace.Visible = him and drawn end
		end
		local n = utf8.len(line.ContentText) or #line.Text
		fitStep()
		line.MaxVisibleGraphemes = (k >= 1) and -1 or math.floor(n * k + .5)
		Tick.Step(key, (k >= 1) and n or math.floor(n * k + .5), line.ContentText)
		local b = smooth((t - first.shown) / .3) * smooth((last.finish - t) / .8) -- (R36) a slower, clearly visible fade out once the talk is done
		b = Panel.Fade(box, b)
		local a = smooth((t - tl.shown) / M.FadeIn) * smooth((tl.finish - t) / M.FadeOut) * b
		line.TextTransparency = 1 - (1 - baseT) * a
		line.TextStrokeTransparency = 1 - (1 - baseS) * a
		-- (Nov 21, Ryan) the name stays up with the portrait (set below with it)
		line.Position = basePos
		-- the portrait fades with the words, line by line
		-- (Nov 21, Ryan) the portrait only fades when the speaker changes: two lines in a row from the same person
		-- keep the face up (only the words fade between them)
		local list = M.Sets[set]		local prevSame = i > 1 and list[i - 1] and list[i - 1].who == l.who
		local nextSame = list[i + 1] and list[i + 1].who == l.who
		local pIn = prevSame and 1 or smooth((t - tl.shown) / M.FadeIn)
		local pOut = nextSame and 1 or smooth((tl.finish - t) / M.FadeOut)
		local pa = pIn * pOut * b
		if npcFace then npcFace.ImageTransparency = 1 - pa end
		face.ImageTransparency = 1 - pa; npcView.ImageTransparency = 1 - pa
		speaker.TextTransparency = 1 - (1 - baseSp) * pa
	end)
end

return M
