--!strict
-- CrewLine (Dec 23, Ryan: 'bring up a dialogue box talking "man was that Marty?" and it says the player's username
-- and pfp'). One scripted line shown to everybody as said by one of the crew, in the talk box used for Hale and
-- Marty (authored: StarterGui.CrewLine). No chat is sent.
--   server:  CrewLine.Say(player, 'MartyAtLift')  -> true, or false and why
--   client:  CrewLine.Start() (MartyTalk.Start calls it)
-- Only the server can start one: it writes workspace attributes, and an attribute a client changes stays on that
-- client. The words come only from M.Lines. A line is never used twice on one server. It never covers another
-- talk box, a camera cut or a black screen: it waits up to MaxWait seconds, then is dropped.
local RunService = game:GetService('RunService')
local Players = game:GetService('Players')

local M = {}
M.Lines = {
	MartyAtLift = {
		"Tell me that wasn't Marty. Please.", -- (R88, Ryan: this one, always)
	},
} :: {[string]: {string}}
M.Seconds = 4
-- one line on this screen only
function M.Mine(words: string) game:GetService('Players').LocalPlayer:SetAttribute('EHCrewLineMine', words) end
M.MaxWait = 6
M.MinGap = 8 -- seconds between two lines (server)
M.CharsPerSecond = 32
M.FadeIn, M.FadeOut, M.Lead = .25, .5, .25

---------------------------------------------------------------- server
local used: {[string]: boolean} = {}
local lastAt = -math.huge
local rng = Random.new()
function M.Say(player: Player, key: string): (boolean, string?)
	if not RunService:IsServer() then return false, 'ServerOnly' end
	if typeof(player) ~= 'Instance' or not player:IsA('Player') or player.Parent ~= Players then return false, 'NoPlayer' end
	local lines = M.Lines[key]
	if not lines then return false, 'NoSuchLine' end
	local now = workspace:GetServerTimeNow()
	if now - lastAt < M.MinGap then return false, 'TooSoon' end
	local left = {}
	for _, text in lines do if not used[text] then table.insert(left, text) end end
	if #left == 0 then left = table.clone(lines) end -- (R88) the next crew on this server hears it too
	local text = left[rng:NextInteger(1, #left)]
	used[text] = true
	lastAt = now
	workspace:SetAttribute('EHCrewLineUser', player.UserId)
	workspace:SetAttribute('EHCrewLineName', player.DisplayName)
	workspace:SetAttribute('EHCrewLineText', text)
	workspace:SetAttribute('EHCrewLineAt', now) -- (last: this one starts it)
	return true
end

---------------------------------------------------------------- client
local OTHER_BOXES = {'MartyTalk', 'CheckInTalk', 'RadioLine'}
local started = false
function M.Start()
	if started or not RunService:IsClient() then return end
	started = true
	local player = Players.LocalPlayer
	local playerGui = player:WaitForChild('PlayerGui')
	local Panel = require(script.Parent.TalkPanel)
	local Fit = require(script.Parent.DialogueFit) :: any
	local Tick = require(script.Parent.DialogueTick) :: any
	local Guard = require(script.Parent.TalkGuard) :: any
	local gui = (require(script.Parent.AuthoredGui) :: any).Get(playerGui, 'CrewLine')
	gui.Enabled = false
	local box = gui:WaitForChild('Root'):WaitForChild('Box')
	local text = box:WaitForChild('Text')
	local line, speaker, handle = text:WaitForChild('Line'), text:WaitForChild('Speaker'), text:WaitForChild('Handle')
	local portrait = box:WaitForChild('Portrait')
	local face, noFace = portrait:WaitForChild('Face'), portrait:WaitForChild('NoFace')
	local parts = {} -- (the silhouette's shapes, faded with the box)
	for _, d in noFace:GetDescendants() do
		if d:IsA('Frame') then table.insert(parts, {d, d.BackgroundTransparency}) end
	end
	local baseH, baseTS, basePos = box.Size.Y.Offset, line.TextSize, box.Position
	local baseLine, baseName, baseHandle = line.TextTransparency, speaker.TextTransparency, handle.TextTransparency
	Tick.Preload()
	-- everyone's picture is here long before it is needed
	for _, p in Players:GetPlayers() do Panel.Shot(p.UserId) end
	Players.PlayerAdded:Connect(function(p) Panel.Shot(p.UserId) end)

	local function blocked(): boolean
		if player:GetAttribute('EHCinematic') ~= nil or Guard.Covered() then return true end
		for _, name in OTHER_BOXES do
			local g = playerGui:FindFirstChild(name)
			if g and g:IsA('ScreenGui') and g.Enabled then return true end
		end
		return false
	end
	local function smooth(x: number): number
		x = math.clamp(x, 0, 1)
		return x * x * (3 - 2 * x)
	end
	local token = 0
	local own: {at: number, text: string}? = nil
	local function show(mineOnly: boolean?)
		local at = if mineOnly and own then own.at else workspace:GetAttribute('EHCrewLineAt')
		local words = if mineOnly and own then own.text else workspace:GetAttribute('EHCrewLineText')
		if type(at) ~= 'number' or type(words) ~= 'string' then return end
		token += 1
		local mine = token
		while workspace:GetServerTimeNow() - at <= M.MaxWait and blocked() do
			task.wait(.1)
			if token ~= mine then return end
		end
		if workspace:GetServerTimeNow() - at > M.MaxWait then return end
		speaker.Text = if mineOnly then player.DisplayName else workspace:GetAttribute('EHCrewLineName') or ''
		handle.Visible = false -- (R88, Ryan: no @username)
		line.Text = words
		line.MaxVisibleGraphemes = 0
		local shot = Panel.Shot(if mineOnly then player.UserId else workspace:GetAttribute('EHCrewLineUser') or 0)
		face.Image = shot or ''
		face.Visible = shot ~= nil
		noFace.Visible = shot == nil
		Panel.Fade(box, 0)
		gui.Enabled = true
		Panel.Place(box, basePos)
		task.spawn(Fit.Fit, box, line, words, baseH, baseTS, 54) -- (54 = the box's 22 px inset + the 32 px name row, as in MartyTalk)
		local n = utf8.len(words) or #words
		local start = os.clock()
		while token == mine do
			local t = os.clock() - start
			if t >= M.Seconds or blocked() then break end
			local k = math.clamp((t - M.Lead) * M.CharsPerSecond / n, 0, 1)
			local shown = math.floor(n * k + .5)
			line.MaxVisibleGraphemes = k >= 1 and -1 or shown
			Tick.Step('crew:' .. at, shown, words)
			local b = smooth(t / M.FadeIn) * smooth((M.Seconds - t) / M.FadeOut)
			local a = Panel.Fade(box, b)
			line.TextTransparency = 1 - (1 - baseLine) * a
			speaker.TextTransparency = 1 - (1 - baseName) * a
			handle.TextTransparency = 1 - (1 - baseHandle) * a
			face.ImageTransparency = 1 - a
			for _, e in parts do e[1].BackgroundTransparency = 1 - (1 - e[2]) * a end
			RunService.RenderStepped:Wait()
		end
		if token == mine then gui.Enabled = false end
	end
	workspace:GetAttributeChangedSignal('EHCrewLineAt'):Connect(function() task.spawn(show, false) end)
	-- (R88, Ryan: 'after Marty scares someone while doing a task it should say Marty....? only for the person who experiences that')
	player:GetAttributeChangedSignal('EHCrewLineMine'):Connect(function()
		local words = player:GetAttribute('EHCrewLineMine')
		if type(words) ~= 'string' or words == '' then return end
		own = {at = workspace:GetServerTimeNow(), text = words}
		player:SetAttribute('EHCrewLineMine', nil)
		task.spawn(show, true)
	end)
end

return M
