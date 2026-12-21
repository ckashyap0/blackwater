--!nonstrict
-- Animate authored fixtures. Geometry, light types, sound IDs and tuning remain editable in Studio.
local Scope=require(game.ReplicatedStorage.Game.Shared.Utilities.CleanupScope)
local Controller={};Controller.__index=Controller
function Controller.new()return setmetatable({Name="FixtureController",Dependencies={},_fixtures={}},Controller)end
function Controller:Init()self._scope=Scope.new()end
function Controller:_Track(p)
    if not p:IsA("BasePart")or not p:GetAttribute("EHFlicker")or p:GetAttribute("EHSteadyTaskLight")then return end
    local record=self._fixtures[p]
    if not record then record={lights={},seen={},sound=nil,neon=p.Material==Enum.Material.Neon};self._fixtures[p]=record end
    for _,light in p:GetDescendants()do
        if light:IsA("Light")and not record.seen[light]then
            record.seen[light]=true;table.insert(record.lights,{light=light,base=light.Brightness})
        end
    end
    record.sound=p:FindFirstChildWhichIsA("Sound",true)
end
function Controller:Start()
	self._active=true
	for _,p in workspace:GetDescendants()do self:_Track(p)end
	self._scope:Add(workspace.DescendantAdded:Connect(function(p)if not(p:IsA("BasePart")or p:IsA("Light")or p:IsA("Sound"))then return end;task.defer(function()if self._active then local host=p;while host and host~=workspace do self:_Track(host);if host:IsA("BasePart")then break end;host=host.Parent end end end)end))
	-- Let AtmosphereController own a circuit during its power-up fade.
	local function restoring(p, now)
		local id=p:GetAttribute("Circuit")
		if not id then return false end
		local node=p.Parent
		while node and node~=workspace do
			local at=node:GetAttribute("Circuit"..id.."At")
			if type(at)=="number" then return now-at < 4 end
			node=node.Parent
		end
		return false
	end
	self._scope:Add(game:GetService("RunService").Heartbeat:Connect(function(dt)
		if not next(self._fixtures) then return end
		local now=workspace:GetServerTimeNow()
		for p,r in self._fixtures do
			if not p:IsDescendantOf(workspace)then self._fixtures[p]=nil;continue end
			local seed=tonumber(p:GetAttribute("FlickerSeed"))or 0
			-- Shared server time gives identical sparse pulses to late joiners and all clients.
			local period=math.max(2,tonumber(p:GetAttribute("FlickerPeriod"))or 11)
			local cycle=math.floor((now+seed)/period)
            local phase=(now+seed)%period
            local dipping=phase<1.02 and cycle%3~=1
            -- (Dec 21 f5opt2) resting at full brightness: nothing to work out this frame
            if not dipping and (r.factor or 1)==1 then r.dipping=false;continue end
            if not r.sound or not r.sound.Parent then r.sound=p:FindFirstChildWhichIsA("Sound",true)end
            local powered=false;for _,entry in r.lights do if entry.light.Parent and entry.light.Enabled then powered=true;break end end
            if not powered or restoring(p,now) then
                r.factor=nil
                r.dipping=false
                continue
            end
			-- One continuous dip with zero slope at each end. No material or opacity swaps.
			local target=1
			if dipping then
				local wave=math.sin(math.pi*phase/1.02)
				target=1-(.12+.045*math.sin(seed))*wave*wave
			end
			local previous=r.factor or 1
			local factor=previous+(target-previous)*(1-math.exp(-12*math.min(dt,.1)))
			if math.abs(factor-1)<.0001 then factor=1 end
			if previous~=factor then
             r.factor=factor;for _,entry in r.lights do if entry.light.Parent then entry.light.Brightness=entry.base*factor end end
             -- The server retains ownership of each diffuser.
            end
			local camera=workspace.CurrentCamera;local nearby=camera and (camera.CFrame.Position-p.Position).Magnitude<45
			-- the floor's flickering tubes are not heard from inside the lift during the descent cinematic
			nearby=nearby and game.Players.LocalPlayer:GetAttribute('EHContext')=='ActiveFloor' and not game.ReplicatedStorage.Game:GetAttribute('SurfaceBoarding')
			if nearby and dipping and not r.dipping and r.sound and r.sound.IsLoaded and not r.sound.IsPlaying then r.sound:Play()end
			r.dipping=dipping
		end
	end))
end
function Controller:Destroy()
	self._active=false;if self._scope then self._scope:Destroy()end
	for _,r in self._fixtures do for _,e in r.lights do if e.light.Parent then e.light.Brightness=e.base end end end
end
return table.freeze(Controller)

