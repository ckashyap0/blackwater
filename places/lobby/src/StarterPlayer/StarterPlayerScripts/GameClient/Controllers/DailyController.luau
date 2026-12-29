--!strict
-- DAILY REWARDS (R95, lobby). Everything you see is authored in StarterGui.ShopControls (edit it there):
--   DailyButton > Icon (calendar), Badge (shown while a reward is waiting)
--   DailyPanel  > Header (Title, Underline, Close)
--               > Grid > Day1..Day30 (attribute Day): Num, Label, Dim + Done (shown once claimed), UIStroke
--               > Today > Kicker, Art > one view per kind (Coins / Scare / Life / Beam), Reward, Note, Claim
-- Server: DailyService. Player attributes: EHDailyCount, EHDailyDay, EHDailyReady.
local GuiService = game:GetService("GuiService")
local Input = game:GetService("UserInputService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local Shared = game.ReplicatedStorage.Game.Shared
local Scope = require(Shared.Utilities.CleanupScope) :: any
local AuthoredGui = require(Shared.Utilities.AuthoredGui) :: any
local PanelFade = require(Shared.Utilities.PanelFade) :: any
local Config = require(Shared.Config.DailyConfig) :: any
local Tokens = require(Shared.Config.TokenConfig) :: any
local Cosmetics = require(Shared.Config.CosmeticsConfig) :: any

local GOLD = Color3.fromRGB(226, 182, 81)
local GREEN = Color3.fromRGB(110, 220, 130)
local WHITE = Color3.fromRGB(235, 232, 225)
local FAINT = Color3.fromRGB(150, 146, 138)
local INK = Color3.fromRGB(26, 20, 8)
local DARK = Color3.fromRGB(22, 22, 24)
local SIZE = #Config.Rewards
local SHOW_CLAIMED = 2.4 -- seconds the reward you just got stays up before tomorrow's takes its place
-- the shop's own UI sounds
local SOUNDS = {
	Hover = { "rbxassetid://118800406096048", 0.3 },
	Click = { "rbxassetid://103859976078601", 0.5 },
	Cash = { "rbxassetid://120891770644830", 0.5 },
}

local Controller = {}
Controller.__index = Controller
function Controller.new(player: Player, gui: Instance)
	return setmetatable({
		Name = "DailyController",
		Dependencies = { "FocusController" },
		_player = player,
		_gui = gui,
		_cells = {},
		_sounds = {},
	} :: any, Controller)
end

-- kind of art, what it says
local function describe(n: number): (string, string, string)
	local r = Config.Rewards[(n - 1) % SIZE + 1]
	if r.Token then
		for _, t in Tokens.Tokens do
			if t.Id == r.Token then
				return r.Token, t.Name, t.Description
			end
		end
	elseif r.Cosmetic and n <= SIZE then
		for _, e in Cosmetics[r.Cosmetic[1]] do
			if e.Id == r.Cosmetic[2] then
				return "Beam", e.Name .. " beam", "Only from day " .. SIZE .. ". Put it on in the LOCKER."
			end
		end
	end
	return "Coins", (r.Coins or r.Else) .. " coins", "Spend them on flashlight skins and beam colors."
end

function Controller._Sound(self: any, name: string)
	SoundService:PlayLocalSound(self._sounds[name])
end
function Controller.Init(self: any, deps: any)
	self._focus = deps.FocusController
	self._scope = Scope.new()
	for name, spec in SOUNDS do
		local s = Instance.new("Sound")
		s.Name = "Daily" .. name
		s.SoundId = spec[1] :: string
		s.Volume = spec[2] :: number
		s.Parent = SoundService
		self._sounds[name] = s
		self._scope:Add(s)
	end
	local controls = AuthoredGui.Get(self._gui, "ShopControls")
	self._button = controls:WaitForChild("DailyButton")
	self._badge = self._button:WaitForChild("Badge")
	self._panel = controls:WaitForChild("DailyPanel")
	self._today = self._panel:WaitForChild("Today")
	self._claim = self._today:WaitForChild("Claim")
	self._panel.Visible = false
	self._fade = PanelFade.new(self._panel, function(shown: boolean)
		if shown then
			self:_Refresh()
		end
	end)
	for _, cell in self._panel:WaitForChild("Grid"):GetChildren() do
		local day = cell:GetAttribute("Day")
		if day then
			self._cells[day] = { frame = cell, stroke = cell:FindFirstChildOfClass("UIStroke"), accent = cell:GetAttribute("Accent") }
		end
	end
	-- cameras don't replicate: each view keeps its shot in attributes
	for _, vp in self._panel:GetDescendants() do
		if vp:IsA("ViewportFrame") and vp:GetAttribute("CamCFrame") then
			local cam = Instance.new("Camera")
			cam.CFrame = vp:GetAttribute("CamCFrame")
			cam.FieldOfView = vp:GetAttribute("CamFov") or 30
			cam.Parent = vp
			vp.CurrentCamera = cam
		end
	end
	local close = self._panel:FindFirstChild("Close", true)
	self._scope:Add(self._button.Activated:Connect(function()
		self:_Sound("Click")
		self:SetOpen(not self._fade:IsShown())
	end))
	self._scope:Add(close.Activated:Connect(function()
		self:_Sound("Click")
		self:SetOpen(false)
	end))
	self._scope:Add(self._claim.Activated:Connect(function()
		self:_Claim()
	end))
	for _, b in { self._button, close, self._claim } do
		self._scope:Add(b.MouseEnter:Connect(function()
			self:_Sound("Hover")
		end))
	end
	self._scope:Add(Input.InputBegan:Connect(function(input: InputObject)
		if self._fade:IsShown() and (input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.ButtonB) then
			self:SetOpen(false)
		end
	end))
end

-- claimed so far this round, is one waiting, seconds to the next day
function Controller._State(self: any): (number, boolean, number)
	local now = workspace:GetServerTimeNow()
	local count = self._player:GetAttribute("EHDailyCount") or 0
	local waiting = self._player:GetAttribute("EHDailyReady") == true
		and (self._player:GetAttribute("EHDailyDay") or 0) < math.floor(now / Config.DaySeconds)
	return count, waiting, Config.DaySeconds - now % Config.DaySeconds
end
function Controller._Show(self: any, n: number, kicker: string)
	local kind, name, note = describe(n)
	self._today.Kicker.Text = kicker
	self._today.Reward.Text = name
	self._today.Note.Text = note
	for _, v in self._today.Art:GetChildren() do
		if v:IsA("GuiObject") then
			v.Visible = v.Name == kind
		end
	end
end
function Controller._Button(self: any, text: string, on: boolean, color: Color3?)
	local b = self._claim
	b.Text = text
	b.Active = on
	b.Interactable = on
	b.BackgroundColor3 = on and GOLD or DARK
	b.TextColor3 = color or (on and INK or FAINT)
end
-- opening: also paint while the panel is still hidden, so it fades in already right
function Controller._Refresh(self: any, opening: boolean?)
	local count, waiting, left = self:_State()
	self._badge.Visible = waiting
	if not self._panel.Visible and not opening then
		return
	end
	local ready = self._player:GetAttribute("EHDailyReady") == true
	-- a finished round stays on show, all claimed, until the next day opens day 1 again
	local done = count % SIZE
	if done == 0 and count > 0 and not waiting then
		done = SIZE
	end
	for day, c in self._cells do
		local claimed, nextUp = day <= done, day == done + 1
		c.frame.Dim.Visible = claimed
		c.frame.Done.Visible = claimed
		c.frame.Label.Visible = not claimed
		c.frame.Num.TextColor3 = nextUp and GOLD or FAINT
		c.stroke.Color = nextUp and GOLD or (not claimed and c.accent) or WHITE
		c.stroke.Thickness = nextUp and 2 or 1
		c.stroke.Transparency = nextUp and 0 or (not claimed and c.accent) and 0.45 or 0.86
	end
	if self._asking then
		return -- (the button says so; the answer repaints it)
	end
	if self._got and os.clock() - self._got.at < SHOW_CLAIMED then
		self:_Show(self._got.n, "YOU GOT")
		self:_Button("CLAIMED", false, GREEN)
		return
	end
	local n = count + 1
	local day = (n - 1) % SIZE + 1
	if not ready then
		self:_Show(n, "DAILY REWARDS")
		self:_Button("LOADING", false)
	elseif waiting then
		self:_Show(n, "TODAY  ·  DAY " .. day)
		self:_Button("CLAIM", true)
	else
		self:_Show(n, "NEXT  ·  DAY " .. day)
		self:_Button(string.format("READY IN %dH %02dM", left // 3600, left % 3600 // 60), false)
	end
end
function Controller._Claim(self: any)
	local _, waiting = self:_State()
	if self._asking or not waiting or not self._remote then
		return
	end
	local stamp = os.clock()
	self._asking = stamp
	self:_Sound("Click")
	self:_Button("· · ·", false)
	self._remote:FireServer("Claim")
	task.delay(12, function()
		if self._asking == stamp then
			self._asking = nil
			self:_Refresh()
		end
	end)
end
function Controller._Answer(self: any, kind: string, n: number?)
	self._asking = nil
	if kind == "Claimed" and n then
		self._got = { n = n, at = os.clock() }
		self:_Sound("Cash")
		local c = self._cells[(n - 1) % SIZE + 1]
		local flash = c and c.frame:FindFirstChild("Flash")
		if flash and self._fade:IsShown() then
			flash.BackgroundTransparency = 0.35
			TweenService:Create(flash, TweenInfo.new(0.7, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { BackgroundTransparency = 1 }):Play()
		end
	end
	self:_Refresh()
	if kind == "Failed" then
		self:_Button("TRY AGAIN", true)
	end
end
function Controller.SetOpen(self: any, open: boolean)
	if open == self._fade:IsShown() then
		return
	end
	if open then
		self:_Refresh(true)
		self._fade:Show(true)
	else
		self._fade:Show(false)
	end
	self._focus:Set("Daily", open)
	if open and Input.PreferredInput == Enum.PreferredInput.Gamepad then
		GuiService.SelectedObject = self._claim
	elseif not open and GuiService.SelectedObject and GuiService.SelectedObject:IsDescendantOf(self._panel) then
		GuiService.SelectedObject = nil
	end
end

function Controller.Start(self: any)
	self._alive = true
	for _, attr in { "EHDailyCount", "EHDailyDay", "EHDailyReady" } do
		self._scope:Add(self._player:GetAttributeChangedSignal(attr):Connect(function()
			self:_Refresh()
		end))
	end
	-- the crew panel takes over the screen
	self._scope:Add(self._player:GetAttributeChangedSignal("EHPartyView"):Connect(function()
		if self._player:GetAttribute("EHPartyView") ~= nil then
			self:SetOpen(false)
		end
	end))
	task.spawn(function()
		self._remote = game.ReplicatedStorage.Game.Network:WaitForChild("Daily")
		if self._alive then
			self._scope:Add(self._remote.OnClientEvent:Connect(function(kind: string, n: number?)
				self:_Answer(kind, n)
			end))
		end
	end)
	-- the countdown, and the badge coming back at the start of a new day
	task.spawn(function()
		while self._alive do
			self:_Refresh()
			task.wait(1)
		end
	end)
end
function Controller.Destroy(self: any)
	self._alive = false
	if self._scope then
		self._scope:Destroy()
	end
end
return table.freeze(Controller)
