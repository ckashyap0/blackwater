--!nonstrict
-- SPOOK TOKEN, client half (Nov 30). Server half: GameServer.Services.TokenService (Network.Tokens "Spook").
-- Authored: StarterGui.SpookToken > Use (Key, Label, Count, AutoScale), Toast, Flash.
--   * the button shows while you have a Spook Token and are out on a floor with at least one teammate
--   * J (or tapping the button) spends one: a random teammate on the floor gets a short scare on their screen -
--     the picture snaps dark, a stinger hits and their view jolts - and a line saying who spooked them
--   * never during a cutscene, never on someone who is down; nothing is spent if nobody can be spooked
local Players=game:GetService("Players")
local CAS=game:GetService("ContextActionService")
local TweenService=game:GetService("TweenService")
local UIS=game:GetService("UserInputService")
local RunService=game:GetService("RunService")
local Shared=game.ReplicatedStorage.Game.Shared
local AuthoredGui=require(Shared.Utilities.AuthoredGui)
local Floor5Audio=require(Shared.Utilities.Floor5ScareAudio)
local Scope=require(Shared.Utilities.CleanupScope)
local TokenConfig=require(Shared.Config.TokenConfig)
local Controller={};Controller.__index=Controller
local SCARE;for _,t in TokenConfig.Tokens do if t.Id=="Scare" then SCARE=t end end
local STINGER="rbxassetid://9047014318" -- (Dec 20 f5verify) APMOfficial 'Beautiful Horror - Stinger 1' (was a non-vetted upload)
local CLANG="rbxassetid://9120188288"        -- PSE low metal hit

function Controller.new(player,gui) return setmetatable({Name="SpookController",Dependencies={},_player=player,_gui=gui},Controller) end
function Controller:Init()
	self._scope=Scope.new()
	local g=AuthoredGui.Get(self._gui,"SpookToken");self._screen=g
	self._btn=g:WaitForChild("Use");self._count=self._btn:WaitForChild("Count");self._key=self._btn:WaitForChild("Key")
	self._toast=g:WaitForChild("Toast");self._flash=g:WaitForChild("Flash")
end
function Controller:_Have() return SCARE and (self._player:GetAttribute(SCARE.Attr) or 0) or 0 end
function Controller:_CanUse()
	if self:_Have()<1 then return false end
	local p=self._player
	if p:GetAttribute("EHContext")~="ActiveFloor" or p:GetAttribute("EHCinematic") then return false end
	for _,o in Players:GetPlayers() do if o~=p and o:GetAttribute("EHContext")=="ActiveFloor" then return true end end
	return false
end
function Controller:_Refresh()
	local show=self:_CanUse()
	if self._btn.Visible~=show then self._btn.Visible=show end
	self._count.Text="x"..self:_Have()
	self._key.Visible=UIS.PreferredInput==Enum.PreferredInput.KeyboardAndMouse
end
function Controller:_Toast(text)
	local t=self._toast;t.Text=text;t.TextTransparency=0
	local stroke=t:FindFirstChildOfClass("UIStroke");if stroke then stroke.Transparency=.4 end
	self._toastSerial=(self._toastSerial or 0)+1;local s=self._toastSerial
	task.delay(2.6,function()
		if s~=self._toastSerial then return end
		TweenService:Create(t,TweenInfo.new(.6),{TextTransparency=1}):Play()
		if stroke then TweenService:Create(stroke,TweenInfo.new(.6),{Transparency=1}):Play() end
	end)
end
function Controller:_Use()
	if not self:_CanUse() then return end
	if self._sentAt and os.clock()-self._sentAt<12 then return end
	self._sentAt=os.clock()
	if self._remote then self._remote:FireServer("Spook") end
end
local function sound(id,vol,speed)
	local s=Instance.new("Sound");s.SoundId=id;s.Volume=vol;s.PlaybackSpeed=speed or 1;s.Parent=game:GetService("SoundService");s:Play()
	task.delay(6,function()s:Destroy()end)
end
function Controller:_Scare(from)
	-- dark snap + stinger + a short jolt of the view (the camera is handed straight back)
	if Floor5Audio.OnFive() then
		Floor5Audio.Play("Spook")
	else
		sound(STINGER,1,1.05);sound(CLANG,.7,.7)
	end
	local f=self._flash;f.BackgroundTransparency=.05
	TweenService:Create(f,TweenInfo.new(.55,Enum.EasingStyle.Quad,Enum.EasingDirection.In),{BackgroundTransparency=1}):Play()
	local t0=os.clock()
	local name="BWSpookJolt"
	RunService:BindToRenderStep(name,Enum.RenderPriority.Camera.Value+5,function()
		local e=os.clock()-t0;local cam=workspace.CurrentCamera
		if e>.45 or not cam then RunService:UnbindFromRenderStep(name);return end
		local k=(1-e/.45)^2*.035
		cam.CFrame=cam.CFrame*CFrame.Angles((math.noise(e*30,1)*2)*k,(math.noise(e*30,2)*2)*k,0)
	end)
	self:_Toast(string.upper(from).." SPOOKED YOU")
end
function Controller:Start()
	local net=game.ReplicatedStorage.Game:WaitForChild("Network")
	task.spawn(function()
		self._remote=net:WaitForChild("Tokens",30)
		if not self._remote then return end
		self._scope:Add(self._remote.OnClientEvent:Connect(function(kind,a)
			if kind=="Spooked" then self:_Scare(a or "SOMEONE")
			elseif kind=="SpookSent" then self:_Toast("YOU SPOOKED "..string.upper(a or "A TEAMMATE"))
			elseif kind=="SpookNone" then self._sentAt=nil;self:_Toast("NOBODY TO SPOOK RIGHT NOW") end
		end))
	end)
	self._scope:Add(self._btn.Activated:Connect(function()self:_Use()end))
	CAS:BindAction("BlackwaterSpook",function(_,state)
		if state~=Enum.UserInputState.Begin or not self:_CanUse() then return Enum.ContextActionResult.Pass end
		self:_Use();return Enum.ContextActionResult.Sink
	end,false,Enum.KeyCode.J)
	self._scope:Add(function()CAS:UnbindAction("BlackwaterSpook")end)
	self._scope:Add(RunService.Heartbeat:Connect(function()
		self._tick=(self._tick or 0)+1;if self._tick%15==0 then self:_Refresh() end
	end))
	self:_Refresh()
end
function Controller:Destroy() if self._scope then self._scope:Destroy() end end
return table.freeze(Controller)
