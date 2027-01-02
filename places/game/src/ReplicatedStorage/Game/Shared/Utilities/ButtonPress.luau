--!strict
-- (Dec 23e, Ryan: 'a button animation when you press it and a sound') One press look for every push button.
-- WORLD: a cap tagged BWPressCap moves by PressMove (Vector3, in the cap's own space) while its job is held.
--   PressFor  = Ref name of the interaction target (the server puts EHInUseBy on it, so every client sees the press)
--   PressLamp = optional: name of a lamp part beside the cap, or 'self'; it brightens for a moment
-- SCREEN: a GuiButton with attribute BWPress ('Full' = dip + click, 'Quiet' = dip only, it already has a sound).
--   Its authored children PressPad (UIPadding) and PressTint (UIGradient) are what moves; nothing is built here.
-- Presentation only: it LISTENS and never touches jobs, prompts or button callbacks.
-- HOW TO CALL IT (client): ButtonPress.Start(playerGui) once, from the client Bootstrap. A new interact system either
--   keeps setting USE_ATTRIBUTE on its targets while they are held (nothing else to do), or calls
--   ButtonPress.Press(cap) when a hold starts and ButtonPress.Release(cap) when it ends.
local ENABLED = true -- the one on/off switch: false = no button moves and nothing clicks, everything still works
local USE_ATTRIBUTE = 'EHInUseBy' -- set on the interaction target while somebody holds it
local RunService = game:GetService('RunService')
local SoundService = game:GetService('SoundService')
local Tags = game:GetService('CollectionService')
local UIS = game:GetService('UserInputService')

local IN, OUT = 0.06, 0.12 -- seconds
local UI_SHIFT = 2 -- pixels the label moves down inside the button
local UI_DIM = 0.22 -- how much darker a pressed button gets
local LAMP_TIME, LAMP_LIFT = 0.25, 0.45
-- all three are clips the game already uses (from = where the click starts inside the clip)
local WORLD_IN = { id = 'rbxassetid://9116283749', from = 0.08, speed = 0.86, volume = 0.5 }
local WORLD_OUT = { id = 'rbxassetid://9116283546', from = 0.14, speed = 0.8, volume = 0.32 }
local UI_CLICK = { id = 'rbxassetid://9118026602', from = 0, speed = 1.35, volume = 0.12 }

type Clip = { id: string, from: number, speed: number, volume: number }
type Press = { v: number, down: boolean, full: boolean, apply: (number) -> (), released: (() -> ())? }
type Cap = { press: Press, target: BasePart?, link: RBXScriptConnection? }

local ButtonPress = {}
local active: { [Press]: boolean } = {}
local stepper: RBXScriptConnection? = nil

local function where(p: Press): number
	if p.full then
		return p.v * p.v -- coming back: quick, then settling
	end
	return 1 - (1 - p.v) * (1 - p.v)
end
local function step(dt: number)
	for p in active do
		if not p.full then
			p.v = math.min(1, p.v + dt / IN)
			p.full = p.v >= 1 -- (a quick tap still goes all the way in)
		elseif not p.down then
			if p.v >= 1 and p.released then
				p.released()
			end
			p.v = math.max(0, p.v - dt / OUT)
		end
		local ok = pcall(p.apply, where(p))
		if not ok or (p.full and p.v <= 0) or (p.down and p.v >= 1) then
			active[p] = nil
		end
	end
	if next(active) == nil and stepper then
		stepper:Disconnect()
		stepper = nil
	end
end
local function wake(p: Press)
	active[p] = true
	if not stepper then
		stepper = RunService.RenderStepped:Connect(step)
	end
end
local function push(p: Press)
	if p.down then
		return
	end
	if p.full then
		p.v = 1 - math.sqrt(1 - math.clamp(p.v * p.v, 0, 1)) -- pressed again on its way out: carry on from there
		p.full = false
	end
	p.down = true
	wake(p)
end
local function letGo(p: Press)
	if p.down then
		p.down = false
		wake(p)
	end
end
local function newPress(apply: (number) -> (), released: (() -> ())?): Press
	return { v = 0, down = false, full = false, apply = apply, released = released }
end
local function newSound(clip: Clip, name: string, parent: Instance): Sound
	local s = Instance.new('Sound')
	s.Name = name
	s.SoundId = clip.id
	s.Volume = clip.volume
	s.PlaybackSpeed = clip.speed
	s.RollOffMode = Enum.RollOffMode.InverseTapered
	s.RollOffMinDistance = 4
	s.RollOffMaxDistance = 45
	s.Parent = parent
	return s
end
local function play(s: Sound, clip: Clip)
	s.PlaybackSpeed = clip.speed * (0.97 + math.random() * 0.06)
	s:Play()
	s.TimePosition = clip.from
end

------------------------------------------------------------------ world buttons
local caps: { [BasePart]: Cap } = {}
local function lampOf(cap: BasePart): BasePart?
	local name = cap:GetAttribute('PressLamp')
	if type(name) ~= 'string' then
		return nil
	elseif name == 'self' then
		return cap
	end
	local best: BasePart?, dist = nil, 2
	if cap.Parent then
		for _, d in cap.Parent:GetDescendants() do
			if d:IsA('BasePart') and d.Name == name and (d.Position - cap.Position).Magnitude < dist then
				best = d
				dist = (d.Position - cap.Position).Magnitude
			end
		end
	end
	return best
end
local lit: { [BasePart]: boolean } = {}
local function flashLamp(cap: BasePart)
	local lamp = lampOf(cap)
	if not lamp or lit[lamp] then
		return
	end
	lit[lamp] = true
	local was = lamp.Color
	lamp.Color = was:Lerp(Color3.new(1, 1, 1), LAMP_LIFT)
	local set = lamp.Color
	task.delay(LAMP_TIME, function()
		lit[lamp] = nil
		if lamp.Color == set then -- (the floor may have given the lamp a new colour meanwhile)
			lamp.Color = was
		end
	end)
end
local function findTarget(cap: BasePart): BasePart?
	local want = cap:GetAttribute('PressFor')
	local a: Instance? = cap.Parent
	if type(want) ~= 'string' then
		return nil
	end
	local owner = nil
	while a and a ~= workspace and a.Name ~= 'DescentEnvironment' and a.Name ~= 'Runtime' do
		owner = a
		a = a.Parent
	end
	for _, t in Tags:GetTagged('EHInteractable') do
		if owner and t:IsA('BasePart') and t:GetAttribute('Ref') == want and t:IsDescendantOf(owner) then
			return t
		end
	end
	return nil
end
local function pressCap(cap: BasePart, press: Press)
	if press.down then
		return
	end
	push(press)
	flashLamp(cap)
	local s = cap:FindFirstChild('PressIn')
	if s and s:IsA('Sound') then
		play(s, WORLD_IN)
	end
end
local function link(cap: BasePart, c: Cap)
	local target = findTarget(cap)
	if not target or target == c.target then
		return
	end
	if c.link then
		c.link:Disconnect()
	end
	c.target = target
	local press = c.press
	local function read()
		if target:GetAttribute(USE_ATTRIBUTE) ~= nil then
			pressCap(cap, press)
		else
			letGo(press)
		end
	end
	c.link = target:GetAttributeChangedSignal(USE_ATTRIBUTE):Connect(read)
	read()
end
local function addCap(cap: Instance)
	if not cap:IsA('BasePart') or caps[cap] or not cap:IsDescendantOf(workspace) then
		return
	end
	local at = 0 -- how far in the cap is now; only the difference is applied, so a moving cabin carries it along
	newSound(WORLD_IN, 'PressIn', cap)
	local out = newSound(WORLD_OUT, 'PressOut', cap)
	local press = newPress(function(x)
		local move = cap:GetAttribute('PressMove')
		if typeof(move) == 'Vector3' and x ~= at then
			cap.CFrame *= CFrame.new(move * (x - at))
			at = x
		end
	end, function()
		play(out, WORLD_OUT)
	end)
	local c: Cap = { press = press, target = nil, link = nil }
	caps[cap] = c
	link(cap, c)
end
local function dropCap(cap: Instance)
	local c = cap:IsA('BasePart') and caps[cap]
	if not c then
		return
	end
	caps[cap :: BasePart] = nil
	active[c.press] = nil
	pcall(c.press.apply, 0)
	if c.link then
		c.link:Disconnect()
	end
	for _, n in { 'PressIn', 'PressOut' } do
		local s = cap:FindFirstChild(n)
		if s then
			s:Destroy()
		end
	end
end

------------------------------------------------------------------ screen buttons
local wired: { [GuiButton]: boolean } = setmetatable({}, { __mode = 'k' }) :: any
local held: { [Press]: InputObject } = {}
local click: Sound? = nil
local function pressKind(input: InputObject): boolean
	return input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch
		or input.KeyCode == Enum.KeyCode.ButtonA
end
local function addButton(b: Instance)
	if not b:IsA('GuiButton') or wired[b] or b:GetAttribute('BWPress') == nil then
		return
	end
	wired[b] = true
	local pad, tint = b:FindFirstChild('PressPad'), b:FindFirstChild('PressTint')
	local top, bottom = 0, 0
	if pad and pad:IsA('UIPadding') then
		top, bottom = pad.PaddingTop.Offset, pad.PaddingBottom.Offset
	end
	local press = newPress(function(x)
		if pad and pad:IsA('UIPadding') then
			local px = math.round(UI_SHIFT * x)
			pad.PaddingTop = UDim.new(pad.PaddingTop.Scale, top + px)
			pad.PaddingBottom = UDim.new(pad.PaddingBottom.Scale, bottom - px)
		end
		if tint and tint:IsA('UIGradient') then
			local k = 1 - UI_DIM * x
			tint.Color = ColorSequence.new(Color3.new(k, k, k))
			tint.Enabled = x > 0
		end
	end)
	b.InputBegan:Connect(function(input)
		if not pressKind(input) or not b.Active or not b.Interactable then
			return
		end
		held[press] = input
		push(press)
		if click and b:GetAttribute('BWPress') == 'Full' then
			play(click, UI_CLICK)
		end
	end)
end
local function release(input: InputObject?)
	for p, by in held do
		if
			not input
			or by == input
			or (input.UserInputType ~= Enum.UserInputType.Touch and pressKind(input) and by.UserInputType == input.UserInputType)
		then
			held[p] = nil
			letGo(p)
		end
	end
end

local started = false
function ButtonPress.Start(playerGui: Instance)
	if started or not ENABLED then
		return
	end
	started = true
	click = newSound(UI_CLICK, 'ButtonPressClick', SoundService)
	UIS.InputEnded:Connect(release)
	UIS.WindowFocusReleased:Connect(function()
		release(nil)
	end)
	playerGui.DescendantAdded:Connect(addButton)
	for _, d in playerGui:GetDescendants() do
		addButton(d)
	end
	Tags:GetInstanceAddedSignal('BWPressCap'):Connect(addCap)
	Tags:GetInstanceRemovedSignal('BWPressCap'):Connect(dropCap)
	Tags:GetInstanceAddedSignal('EHInteractable'):Connect(function()
		for cap, c in caps do
			link(cap, c)
		end
	end)
	for _, cap in Tags:GetTagged('BWPressCap') do
		addCap(cap)
	end
end
function ButtonPress.Press(cap: BasePart)
	local c = caps[cap]
	if c then
		pressCap(cap, c.press)
	end
end
function ButtonPress.Release(cap: BasePart)
	local c = caps[cap]
	if c then
		letGo(c.press)
	end
end
return table.freeze(ButtonPress)
