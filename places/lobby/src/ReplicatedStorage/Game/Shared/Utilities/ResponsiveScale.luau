--!strict
-- Keeps on-screen UI sized consistently across phones, tablets, and desktop monitors by
-- driving a UIScale off the camera's ViewportSize relative to a 1080p baseline, instead of
-- relying on raw pixel offsets alone (which is why the UI used to look different per device).
local Module={}
-- (Dec 13 uiscale, Ryan: 'on mobile and other devices make sure UI is scaled the SAME') ONE rule for every device,
-- the same as the Game place's HudScale: UI keeps its proportions to the screen, measured against the 1280x720 design
-- canvas (min of the width and height ratios), with no phone / tablet / console special cases. The only floor is a
-- shared readability floor (FLOOR of the design look) that bites on any screen smaller than ~960x540 - phones - so
-- text stays readable and touch targets stay tappable there; it is a screen-size rule, not a device-type rule.
local DESIGN=Vector2.new(1280,720)
local FLOOR=.75
Module.DESIGN,Module.FLOOR=DESIGN,FLOOR
function Module.Global(viewport:Vector2):number
	if viewport.X<=0 or viewport.Y<=0 then return 1 end
	return math.max(math.min(viewport.X/DESIGN.X,viewport.Y/DESIGN.Y),FLOOR)
end
local LOOK=.7468 -- the HUD's authored look at 1280x720 (what the old 1080p-baseline curve gave there), unchanged
local function compute(viewport)
	if viewport.X<=0 or viewport.Y<=0 then return 1 end
	return LOOK*Module.Global(viewport)
end
-- Attaches (or reuses) a live-updating UIScale on `gui`. Safe to call once per ScreenGui;
-- self-cleans when the gui is destroyed, so it's safe to call from any controller's Init.
function Module.Watch(gui)
	local scale=gui:FindFirstChildOfClass("UIScale") or Instance.new("UIScale")
	scale.Parent=gui
	local conn
	local function refresh()
		local camera=workspace.CurrentCamera
		if camera then scale.Scale=compute(camera.ViewportSize) end
	end
	local function hook()
		if conn then conn:Disconnect() end
		local camera=workspace.CurrentCamera
		conn=camera and camera:GetPropertyChangedSignal("ViewportSize"):Connect(refresh)
		refresh()
	end
	hook()
	local camConn=workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(hook)
	gui.Destroying:Connect(function()
		if conn then conn:Disconnect() end
		camConn:Disconnect()
	end)
	return scale
end
-- For panels authored once at a fixed pixel size against a "designed at 1280x720" canvas,
-- that should look IDENTICAL on every device -- just uniformly bigger or smaller, never
-- reflowed. Fits BOTH dimensions (min of the width and height ratios), not just height --
-- a portrait phone is narrow but tall, so scaling off height alone would blow the UI up way
-- past what the narrow width can actually fit (this was the "way too big on iPhone" bug).
-- Clamped so extreme screens don't get illegibly tiny or absurdly huge. Use this for centered
-- dialog-style panels; use Watch() above for HUD elements that should reflow instead.
-- compact (optional): {Width=,Height=,Below=} - a tighter canvas used on touch screens and on any screen
-- shorter than Below pixels, so phones and tablets get the panel nearly full-height (big enough to tap)
-- instead of the desktop's roomy 72%.
local UIS=game:GetService("UserInputService")
function Module.WatchDesignSize(gui,designWidth,designHeight,minScale,maxScale,compact)
	local scale=gui:FindFirstChildOfClass("UIScale") or Instance.new("UIScale")
	scale.Parent=gui
	local lo,hi=minScale or .5,maxScale or 1.6
	local function refresh()
		local camera=workspace.CurrentCamera
		if camera and camera.ViewportSize.X>0 and camera.ViewportSize.Y>0 then
			local vp=camera.ViewportSize
			-- (Dec 13 uiscale) same rule on every device: proportional to the design canvas; the compact canvas is only
			-- the most the panel may grow to on a small screen (any device) so it is still tappable and always fits
			local s=math.min(vp.X/designWidth,vp.Y/designHeight)
			if compact then
				local fit=math.min(vp.X/(compact.Width or designWidth),vp.Y/(compact.Height or designHeight))
				s=math.max(s,math.min(fit,math.min(DESIGN.X/designWidth,DESIGN.Y/designHeight)*FLOOR))
			end
			scale.Scale=math.clamp(s,lo,hi)
		end
	end
	local conn
	local function hook()
		if conn then conn:Disconnect() end
		local camera=workspace.CurrentCamera
		conn=camera and camera:GetPropertyChangedSignal("ViewportSize"):Connect(refresh)
		refresh()
	end
	hook()
	local camConn=workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(hook)
	gui.Destroying:Connect(function()
		if conn then conn:Disconnect() end
		camConn:Disconnect()
	end)
	return scale
end
return table.freeze(Module)
