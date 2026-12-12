--!nonstrict
-- MARTY'S POOF. One shared effect for every time Marty leaves (the lift doors, the core chase, the hunt, the one
-- behind you, the scares). (Dec 5 rewrite, Ryan's reference strip + 'quick witted, instant, leave nothing behind, a
-- black poof; flash his eyes white so it looks extra scary; a quick poof sound that fits the theme; NO white
-- particles, no colours').
-- Research notes (vault 'Floor 4 - Marty Plan', Round 49): a vanish reads as magic/supernatural when it is FAST
-- (well under half a second) and has a clear 'pop' moment; the eye flash is the last thing the brain registers
-- (eyes are what we track on a face), so it is the hook; smoke that lingers says 'fire', not 'ghost' - so the cloud
-- swells and is gone in ~0.3 s.
-- Timeline (len ~0.42 s):
--   0.00  one VHS tear: the picture of him slides sideways for a frame or two (no colour - just a jump)
--   0.05  black smoke wells up round his body (dark puffs hugging him) and he sinks into a black silhouette;
--         his EYES flash pure white (two tiny neon points, outside the silhouette so they cut through it)
--   0.30  POOF: he is gone in one frame inside a fast black burst; the eyes snap out with him
--   0.30-0.65  the burst thins to nothing (no wisps, no floor ring, no bits, nothing left behind)
-- keep=true (old 'burst while he runs' callers): does nothing - he just runs.
-- Usage: local fx=GlitchFx.new(rig,{len=.42,att=attachment,setAlpha=function(k) end,dip=fn,quiet=bool})
--        each frame: if fx:Step(dt) then (done) end      fx:Finish() ends it at once (the poof)
--        GFX.ShadowIn(model,len)  he forms out of a black silhouette (appearing)
--        GFX.Puff(cf,scale)       the black burst on its own
local RS=game:GetService('ReplicatedStorage')
local Debris=game:GetService('Debris')
local Fear=require(RS.Game.Shared.Utilities.MartyFear)
local Order=require(RS.Game.Shared.Config.MartyPeekPoses).Order

-- (R48) REALISM: the tear reads as the picture failing, not a VFX slide. A frozen first frame, one sideways jump of a
-- random size and side on frame 2 or 3, one dropped frame early on (only when the caller gave setAlpha), a shorter
-- eye flash that is already fading at the pop, and a 2-frame exposure dip on this screen at the pop (not when quiet).
-- Timings, len, pop, keep and every caller stay the same. false = the Dec 5 poof exactly as before.
local REALISM=true
local RunService=game:GetService('RunService')

local GFX={};GFX.__index=GFX
local SHADOW=Color3.fromRGB(4,4,5)
local SMOKE='rbxasset://textures/particles/smoke_main.dds'
-- his eyes, in the Head bone's own space (measured on the rig, Dec 5)
local EYES={Vector3.new(-.105,.478,-.5),Vector3.new(.105,.478,-.5)}
local function smooth(u) u=math.clamp(u,0,1);return u*u*(3-2*u) end

local function smokeEmitter(parent,props)
	local e=Instance.new('ParticleEmitter')
	e.Texture=SMOKE;e.Color=ColorSequence.new(Color3.new(0,0,0));e.LightEmission=0;e.LightInfluence=0
	e.Enabled=false;e.Rate=0;e.Orientation=Enum.ParticleOrientation.FacingCamera
	for k,v in props do e[k]=v end
	e.Parent=parent
	return e
end
local function holder(cf,size)
	local p=Instance.new('Part');p.Name='MartyPoof';p.Anchored=true;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false
	p.Transparency=1;p.Size=size;p.CFrame=cf;p.Parent=workspace
	return p
end
-- the POOF: one fast black burst that swells and is gone (nothing lingers)
function GFX.Puff(cf,scale)
	scale=scale or 1
	cf=typeof(cf)=='CFrame' and cf or CFrame.new(cf)
	local p=holder(cf,Vector3.new(2.2,5,1.4)*scale)
	local burst=smokeEmitter(p,{Shape=Enum.ParticleEmitterShape.Box,ShapeStyle=Enum.ParticleEmitterShapeStyle.Volume,
		Size=NumberSequence.new({NumberSequenceKeypoint.new(0,2.4*scale),NumberSequenceKeypoint.new(.4,4.2*scale),NumberSequenceKeypoint.new(1,4.8*scale)}),
		Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(.35,.15),NumberSequenceKeypoint.new(1,1)}),
		Lifetime=NumberRange.new(.22,.34),Speed=NumberRange.new(6,11),SpreadAngle=Vector2.new(180,180),
		Rotation=NumberRange.new(0,360),RotSpeed=NumberRange.new(-90,90),Drag=9})
	burst:Emit(18)
	Debris:AddItem(p,.7)
	return p
end
-- the smoke welling up round his body as he sinks into the dark (short-lived puffs hugging him)
local function engulf(cf)
	local p=holder(cf,Vector3.new(2,5.6,1.2))
	local e=smokeEmitter(p,{Enabled=true,Rate=70,Shape=Enum.ParticleEmitterShape.Box,ShapeStyle=Enum.ParticleEmitterShapeStyle.Volume,
		Size=NumberSequence.new({NumberSequenceKeypoint.new(0,1.2),NumberSequenceKeypoint.new(1,2.6)}),
		Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.6),NumberSequenceKeypoint.new(.3,.1),NumberSequenceKeypoint.new(1,1)}),
		Lifetime=NumberRange.new(.18,.28),Speed=NumberRange.new(.5,2),SpreadAngle=Vector2.new(180,180),
		Rotation=NumberRange.new(0,360),RotSpeed=NumberRange.new(-60,60),Drag=4})
	return p,e
end
local function shadowHl(model)
	local hl=Instance.new('Highlight');hl.Name='MartyShadow';hl.FillColor=SHADOW;hl.OutlineColor=SHADOW
	hl.FillTransparency=1;hl.OutlineTransparency=1;hl.DepthMode=Enum.HighlightDepthMode.Occluded
	hl.Adornee=model;hl.Parent=model
	return hl
end
-- two tiny pure-white points on his eyes (outside the model, so the black silhouette never covers them)
local function eyes(rig)
	local head=rig.bones and rig.bones.Head;if not head then return nil end
	local m=Instance.new('Model');m.Name='MartyEyeFlash'
	local list={}
	for _,o in EYES do
		-- a hot white core and a soft halo round it, so it still reads from down a hall
		for _,sz in {.095,.2} do
			local p=Instance.new('Part');p.Shape=Enum.PartType.Ball;p.Size=Vector3.new(sz,sz,sz);p.Material=Enum.Material.Neon
			p.Color=Color3.new(1,1,1);p.Anchored=true;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false;p.CastShadow=false
			p.Transparency=1;p.Parent=m;table.insert(list,{p=p,o=o+Vector3.new(0,0,-.02),halo=sz>.1})
		end
	end
	local l=Instance.new('PointLight');l.Color=Color3.new(1,1,1);l.Brightness=0;l.Range=4;l.Shadows=false;l.Parent=list[1].p
	m.Parent=workspace
	return {model=m,list=list,light=l,head=head}
end
local function eyesStep(e,k)
	if not e then return end
	local h=e.head.TransformedWorldCFrame
	for _,x in e.list do x.p.CFrame=h*CFrame.new(x.o);x.p.Transparency=x.halo and 1-.35*k or 1-k end
	e.light.Brightness=2.2*k
end
-- appearing: he forms out of a black silhouette (black -> his own colours over len). No smoke left behind.
function GFX.ShadowIn(model,len)
	len=len or 1.2
	local hl=shadowHl(model);hl.FillTransparency=.02
	task.spawn(function()
		local t0=os.clock()
		while hl.Parent and os.clock()-t0<len do local u=smooth((os.clock()-t0)/len);hl.FillTransparency=.02+.98*u;task.wait() end
		hl:Destroy()
	end)
end

function GFX.new(rig,opts)
	opts=opts or {}
	local self=setmetatable({rig=rig,opts=opts,t=0,done=false},GFX)
	-- a running burst: nothing. He just runs (glitches only ever when he leaves)
	if opts.keep then self.done=true;if opts.setAlpha then opts.setAlpha(1) end;return self end
	self.len=math.clamp(opts.len or .42,.32,.5)
	self.pop=self.len*.72
	self.pivot0=rig.model:GetPivot()
	-- (the rig's pivot is at his feet: the smoke is centred on his body)
	local okB,bb=pcall(rig.model.GetBoundingBox,rig.model)
	self.center=okB and bb or self.pivot0*CFrame.new(0,2.8,0)
	self.hl=shadowHl(rig.model)
	self.eyes=eyes(rig)
	self.conn=rig.model.Destroying:Connect(function() self:_Clean() end)
	if REALISM then
		self.f=0;self.jf=math.random(2,3);self.jump=(math.random()<.5 and -1 or 1)*(.06+math.random()*.06)
		self.dropT=.02+math.random()*.02;self.dropped=false
	end
	return self
end
function GFX:_Clean()
	if self.hl then self.hl:Destroy();self.hl=nil end
	if self.eyes then self.eyes.model:Destroy();self.eyes=nil end
	if self.smoke then self.smoke[2].Enabled=false;Debris:AddItem(self.smoke[1],.35);self.smoke=nil end
	if self.conn then self.conn:Disconnect();self.conn=nil end
end
function GFX:Step(dt)
	if self.done then return true end
	self.t+=dt
	local t=self.t
	if t>=self.pop then self:Finish();return true end
	local cf=self.pivot0
	if REALISM then
		self.f+=1
		-- one dropped frame (he is not drawn for a frame), the rest of the time he is there
		local drop=self.opts.setAlpha and not self.dropped and self.f>1 and t>=self.dropT and self.f~=self.jf
		if drop then self.dropped=true end
		if self.opts.setAlpha then self.opts.setAlpha(drop and 0 or 1) end
		-- frame 1 is frozen where he stood; one later frame jumps sideways by a random amount, then he holds still
		if self.f==self.jf then cf=cf+cf.RightVector*self.jump end
	else
		if self.opts.setAlpha then self.opts.setAlpha(1) end
		-- the VHS tear: a sideways jump of the whole picture of him for the first ~0.05 s, then he holds still
		if t<.05 then cf=cf+cf.RightVector*((t<.025) and .14 or -.07) end
	end
	self.rig.model:PivotTo(cf)
	-- the dark takes him, the eyes burn white
	local k=smooth((t-.04)/(self.pop-.1))
	if self.hl then self.hl.FillTransparency=1-k;self.hl.OutlineTransparency=1-.5*k end
	if t>=.04 and not self.smoke then
		local p,e=engulf(self.center);self.smoke={p,e}
		if not self.opts.quiet then
			-- the poof sound, part 1: a short breath of air drawn in (pitched up, fast)
			Fear.Cue('suck',{at=self.opts.att,vol=.8,speed=1.7,exact=true,near=6,far=70,life=.8,fadeAfter=.25,fadeTime=.12})
		end
	end
	if REALISM then
		-- the eyes hit full fast, then are already going as he goes: the last thing you see, and briefly
		eyesStep(self.eyes,smooth((t-.06)/.05)*(1-.65*smooth((t-(self.pop-.06))/.06)))
	else
		eyesStep(self.eyes,smooth((t-.06)/.12))
	end
	return false
end
function GFX:Finish()
	if self.done then return end
	self.done=true
	local pv=self.center
	self:_Clean()
	if self.opts.setAlpha then self.opts.setAlpha(0) end
	if pv then pcall(GFX.Puff,pv,1) end
	if not self.opts.quiet then
		-- the poof sound, part 2: one dull, low 'whump' (the plant's own low hit, short) - no electric crackle
		Fear.Cue('whomp',{at=self.opts.att,vol=1.2,speed=.75,exact=true,near=6,far=80,life=1,fadeAfter=.35,fadeTime=.2})
	end
	if self.opts.dip then pcall(self.opts.dip) end
	if REALISM and not self.opts.quiet and RunService:IsClient() then
		-- the picture's exposure dips for a couple of frames at the pop (this screen only)
		pcall(function()
			local cam=workspace.CurrentCamera;if not cam then return end
			local cc=Instance.new('ColorCorrectionEffect');cc.Name='MartyPoofExposure';cc.Brightness=-.12;cc.Parent=cam
			task.delay(.1,function() pcall(function() cc:Destroy() end) end)
		end)
	end
end
return GFX
