--!nonstrict
-- (Dec 11) STEPHOLD: a job worked as a few short holds ("steps") on the real prop instead of one long hold.
-- Server only; the floor still registers the interaction (a plain InteractionService Hold), so E, ButtonX and holding
-- the touch button all work with no new input code. Between steps the job's in-world gauge moves (an authored
-- SurfaceGui named 'Gauge' on a Ref'd part: Title, State, Track with Green, Red and Needle frames). A step whose
-- check fails when the hold starts ('begin') or when it lands ('land') is refused: the floor plays the failure
-- (noise for Marty, a beat, a toast) through def.kick, which can take steps back.
--   local job=StepHold.new(def)          floor: can() -> job:Can(player), done() -> job:Land(player)
--   def.id, def.target      the interaction id and its BasePart (its prompt label follows def.label)
--   def.steps               steps to finish (nil = endless: a pump that only feeds a level)
--   def.now()               server time (the floor's clock, so the dev checks can drive it)
--   def.label(job,now)      -> prompt text           def.check(job,phase,now) -> nil or a failure key
--   def.kick(job,player,key) -> steps to lose (0)     def.step(job,player,now)  after a good step
--   def.done(job,player)    -> ok,why (last step)     def.read(job,now) -> needle 0-1 (or nil), state text, colour
--   def.gauge, def.title, def.zones (table or function(job) -> {green={a,b},red={a,b}})
--   def.spin, def.spinWork  publish EHWork/EHWorkProgress on the target: SetPieceController turns its SpinRef prop
-- Inside a hold InteractionService re-checks canUse every frame; only the moment a hold starts is judged (Can).
local StepHold={};StepHold.__index=StepHold
StepHold.KickGap=.8 -- a key mashed on a refused step costs once
-- (Dec 12, code review) ids whose refused PRESS is free: only a landed step is judged with a penalty (a def can also set
-- freeBegin=true). The dosing kick re-armed its own red (pushAt), so a held key or a teammate looped the kick.
StepHold.FreeBegin={BW3DosingValve=true}
local function holding(player,id)
	return typeof(player)=='Instance' and player:GetAttribute('EHActiveInteraction')==id and player:GetAttribute('EHInteractionState')=='Holding'
end
StepHold.Holding=holding
function StepHold.new(def)
	assert(type(def.id)=='string' and typeof(def.target)=='Instance','StepHold needs id and target')
	local self=setmetatable({def=def,id=def.id,target=def.target,steps=def.steps,step=0,_kickAt=setmetatable({},{__mode='k'}), -- (Dec 12, code review) weak keys: a player who left is not kept alive
		
		now=def.now or function()return workspace:GetServerTimeNow() end},StepHold)
	if def.gauge then self:_BindGauge(def.gauge) end
	return self
end
function StepHold:_BindGauge(part)
	local g=part:FindFirstChild('Gauge');if not (g and g:IsA('SurfaceGui')) then return end
	local tr=g:FindFirstChild('Track',true)
	self._ui={title=g:FindFirstChild('Title',true),state=g:FindFirstChild('State',true),track=tr,needle=tr and tr:FindFirstChild('Needle')}
	if self._ui.title and self.def.title then self._ui.title.Text=self.def.title end
	if tr then tr.Visible=self.def.read~=nil and not self.def.noTrack end
end
function StepHold:_Zones()
	local ui=self._ui;local tr=ui and ui.track;if not tr then return end
	local z=self.def.zones;if type(z)=='function' then z=z(self) end;z=z or {}
	if z==self._zones then return end;self._zones=z
	for name,key in {Green='green',Red='red'} do
		local f=tr:FindFirstChild(name)
		if f then local r=z[key];f.Visible=r~=nil;if r then f.Position=UDim2.fromScale(r[1],0);f.Size=UDim2.fromScale(r[2]-r[1],1) end end
	end
end
-- the prop turns with the steps (SetPieceController: want = progress * EHWork * SpinDeg)
function StepHold:_Spin()
	if not (self.def.spin and self.steps) then return end
	self.target:SetAttribute('EHWork',self.def.spinWork or self.steps)
	self.target:SetAttribute('EHWorkProgress',self.step/self.steps)
end
function StepHold:Can(player)
	if holding(player,self.id) then return true end
	-- a teammate is on it: InteractionService answers Busy, so nothing is judged (or kicked) for this press
	local by=self.target:GetAttribute('EHInUseBy')
	if by~=nil and typeof(player)=='Instance' and by~=player.UserId then return true end
	if self.finished then return false,'Unavailable' end
	local key=self.def.check and self.def.check(self,'begin',self.now())
	if key and (self.def.freeBegin or StepHold.FreeBegin[self.id]) then return false,key end -- (Dec 12, code review) refused, no penalty
	if key then self:Kick(player,key);return false,key end
	return true
end
function StepHold:Land(player)
	if self.finished then return false,'Unavailable' end
	local now=self.now()
	local key=self.def.check and self.def.check(self,'land',now)
	if key then self:Kick(player,key);return false,key end
	self.step+=1;self.lastStepAt=now
	if self.def.step then self.def.step(self,player,now) end
	if self.steps and self.step>=self.steps then
		self.finished=true
		local ok,why=self.def.done(self,player)
		if ok==false then self.finished=false;self.step=self.steps-1 end
		self:_Spin();self:Refresh()
		return ok,why
	end
	self:_Spin();self:Refresh()
	return true,'Step'
end
function StepHold:Kick(player,key)
	local t=os.clock();local who=typeof(player)=='Instance' and player.UserId or 'any' -- (MP audit) by UserId: no Player kept after leaving
	if t-(self._kickAt[who] or -1e9)<StepHold.KickGap then return end
	self._kickAt[who]=t
	self.lastKickAt=self.now();self.lastKick=key
	local lose=self.def.kick and self.def.kick(self,player,key) or 0
	if type(lose)=='number' and lose>0 then self.step=math.max(0,self.step-lose) end
	self:_Spin();self:Refresh()
end
function StepHold:Reset()
	self.step=0;self.finished=false;self:_Spin();self:Refresh()
end
-- dev only (L3:Do=<id>, Level3Checks): finish the job now, skipping the checks
function StepHold:Finish(player)
	if self.finished then return false,'Unavailable' end
	self.step=self.steps or self.step;self.finished=self.steps~=nil
	local ok,why=true,'Step'
	if self.steps then ok,why=self.def.done(self,player);if ok==false then self.finished=false;self.step=self.steps-1 end end
	self:_Spin();self:Refresh();return ok,why
end
-- prompt label and gauge (the floor calls this ~12 times a second for the jobs of the current stage)
function StepHold:Refresh()
	local now=self.now()
	if self.def.label then
		local l=self.def.label(self,now)
		if type(l)=='string' and l~=self._label then self._label=l;self.target:SetAttribute('EHInteractionLabel',l) end
	end
	local ui=self._ui;if not (ui and self.def.read) then return end
	self:_Zones()
	local v,text,color=self.def.read(self,now)
	if ui.needle and type(v)=='number' then
		local q=math.floor(math.clamp(v,0,1)*200+.5)/200
		if q~=self._needle then self._needle=q;ui.needle.Position=UDim2.fromScale(q,.5) end
	end
	if ui.state then
		if type(text)=='string' and text~=self._text then self._text=text;ui.state.Text=text end
		if typeof(color)=='Color3' and color~=self._color then self._color=color;ui.state.TextColor3=color end
	end
end
return StepHold
