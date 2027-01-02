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
local Noise=require(RS.Game.Shared.Utilities.MartyNoise)
local Rig=require(RS.Game.Shared.Utilities.MartyRig)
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
-- (R85, Ryan: 'the vfx are better but more realistic please') SMOKE THAT WAS ONCE REALLY SMOKE. Two flipbooks of our own: a small fluid simulation, lit
-- from above through itself, 64 frames each. It rolls, tears and wears through by itself, so the emitter only has to place it. It takes the room's light
-- (dark in the dark, grey under a lamp) and keeps upright, so the light stays on top of it. PUFF = a body of it, WISP = a thin torn strand
local PUFF,WISP='rbxassetid://86998184973098','rbxassetid://93809714405154'
local function cloud(parent,tex,props)
	local p=table.clone(props)
	p.Texture=tex;p.FlipbookLayout=Enum.ParticleFlipbookLayout.Grid8x8;p.FlipbookMode=Enum.ParticleFlipbookMode.OneShot
	p.Color=p.Color or ColorSequence.new(Color3.fromRGB(46,45,46));p.LightInfluence=p.LightInfluence or .8
	p.Rotation=p.Rotation or NumberRange.new(-24,24);p.RotSpeed=p.RotSpeed or NumberRange.new(-9,9)
	return smokeEmitter(parent,p)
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
	burst:Emit(7)
	cloud(p,PUFF,{Shape=Enum.ParticleEmitterShape.Box,ShapeStyle=Enum.ParticleEmitterShapeStyle.Volume,
		Size=NumberSequence.new({NumberSequenceKeypoint.new(0,2.6*scale),NumberSequenceKeypoint.new(.3,4.6*scale),NumberSequenceKeypoint.new(1,6*scale)}),
		Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.05),NumberSequenceKeypoint.new(.5,.3),NumberSequenceKeypoint.new(1,1)}),
		Lifetime=NumberRange.new(.32,.5),Speed=NumberRange.new(4,8),SpreadAngle=Vector2.new(180,180),Drag=5}):Emit(6)
	Debris:AddItem(p,1.3)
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
	self.len=math.clamp((opts.len or .42)*.62,.2,.3)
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
		-- the eyes hit full fast and stay full: they are cut on the frame he goes (Dec 22)
		eyesStep(self.eyes,smooth((t-.06)/.05))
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
------------------------------------------------------------------ FLOOR 4: THE INK (Dec 22, Ryan: 'a quick, witted black
-- poof'; 'he should glitch, should be hella scary'). Only on Floor 4; every other floor keeps the poof above.
--   Vanish(rig,opts)  VANISH_LEN s: he drops to a flat black shape, his body is pulled into ONE point in his chest with
--                     ink strands trailing in after it, and it shuts. His eyes burn white in the black, go in with his
--                     head, and end on the SAME frame as the last of him (Ryan: 'crisp with the rest of him'). A short breath drawn in, a dull thump, one lamp dips once.
--   Appear(rig,opts)  the reverse and quieter: the dark gathers for GATHER s, and he was standing there; the black
--                     drains off him (opts.stay = he stays a black shape). No thump.
--   Glitch(rig,opts)  while he is visible: his pose is held 2-4 frames at a time, his head is already where the body
--                     goes next, and a black after-image trails behind. Call :Step(dt,pivot) AFTER posing him.
-- opts: att, setAlpha(k 0..1), dip(fn), quiet, len, force (Edit mode tests), auto (runs itself), done(fn, with auto).
-- No screen effects. Lights: ONE lamp on this screen, one dip a call (Glitch: never more than ~2.8 changes a second).
local F4_INK=true
-- (R86, Ryan: 'the poof should be quicker, definitely quicker') all of it, and the smoke with it, in about half the time
local VANISH_LEN=.19
local BLACK_BY=.03       -- s to flat black
local PULL_FROM=.03      -- s the pull starts
local STRANDS=7
local EYE_OUT=.13        -- studs the two points sit in front of his eyes
local LUMP=.97           -- share of the pull where the body shuts (what is left is only the strands)
local GATHER=.26
local APPEAR_LEN=.6
local UNFOLD=.12            -- s for the black shape to come out of the point
local DIP_LEVEL,DIP_HOLD,DIP_BACK=.3,.14,.3
local HOLD_FRAMES={2,4}
local TEAR={.05,.13}     -- studs sideways
local GHOST_LAG=6        -- frames the after-image trails by
local GHOST_ALPHA=.42
local GLITCH_LIGHT_GAP=.72
local Parents=require(RS.Game.Shared.Config.MartyPeekPoses).Parents
local STRAND_BONES={'Head','LeftHand','RightHand','LeftFoot','RightFoot','LeftLowerArm','RightLowerArm','LeftLowerLeg','RightLowerLeg'}

local f4At,f4Is=-1,false
local function onF4()
	if os.clock()-f4At<1 then return f4Is end
	f4At=os.clock();f4Is=false
	local rt=workspace:FindFirstChild('Runtime');local env=rt and rt:FindFirstChild('DescentEnvironment')
	if env then for _,x in env:GetChildren() do if x:GetAttribute('EncounterId')=='Level4' then f4Is=true end end end
	return f4Is
end
GFX.OnFloor4=onF4

-- one lamp near him, on this screen only: sags to `level`, holds, eases back. It is only ever put back if nothing else
-- (the blackout, the chase) has changed it meanwhile.
local dipping={}
local function nearLamp(pos)
	local best,bd=nil,math.huge
	for _,p in workspace:GetPartBoundsInRadius(pos,24) do
		for _,l in p:GetChildren() do
			local x=l:IsA('Attachment') and l:FindFirstChildWhichIsA('Light') or l
			if x:IsA('Light') and x.Enabled and x.Brightness>.05 and not dipping[x] then
				local m=x:FindFirstAncestorWhichIsA('Model')
				local d=(p.Position-pos).Magnitude
				if d<bd and not (m and (m:FindFirstChildOfClass('AnimationController') or m:FindFirstChildOfClass('Humanoid'))) then best,bd=x,d end
			end
		end
	end
	return best
end
local function lampDip(pos,level,hold,back,into)
	local ok,l=pcall(nearLamp,pos);if not ok or not l then return nil end
	dipping[l]=true
	task.spawn(function()
		local base=l.Brightness;local last=base
		local function set(v) if not l.Parent or math.abs(l.Brightness-last)>1e-3 then return false end;l.Brightness=v;last=l.Brightness;return true end
		local go=true;local t0=os.clock()
		while go and into and os.clock()-t0<into do go=set(base*(1-(1-level)*smooth((os.clock()-t0)/into)));task.wait() end
		go=go and set(base*level);task.wait(hold);t0=os.clock()
		while go and os.clock()-t0<back do go=set(base*(level+(1-level)*smooth((os.clock()-t0)/back)));task.wait() end
		if go then set(base) end
		dipping[l]=nil
	end)
	return l
end
GFX.LampDip=lampDip

local function defaultAlpha(rig)
	local parts={};for _,x in rig.model:GetDescendants() do if x:IsA('BasePart') then table.insert(parts,x) end end
	return function(k) for _,p in parts do p.LocalTransparencyModifier=1-k end end
end
local function autoRun(self,opts)
	if not opts.auto then return self end
	task.spawn(function()
		while not self.done do local dt=task.wait();if self.rig.model.Parent==nil then self:Finish();break end;self:Step(math.min(dt,1/30)) end
		if opts.done then pcall(opts.done) end
	end)
	return self
end

-- where his body is on its way into (1) or out of (0) the one point
local coming=setmetatable({},{__mode='k'}) -- [model]=stop fn: he is still forming (GFX.ShadowIn on Floor 4)
local function capture(self,rig)
	self.W0,self.T0,self.late={},{},{}
	for _,n in Order do local b=rig.bones[n];self.W0[n]=b.TransformedWorldCFrame;self.T0[n]=b.Transform end
	self.point=self.W0.UpperTorso.Position
	-- the far ends of him go last (the hands and feet whip in after the body)
	local far=.1;for _,n in Order do far=math.max(far,(self.W0[n].Position-self.point).Magnitude) end
	for _,n in Order do self.late[n]=.3*(self.W0[n].Position-self.point).Magnitude/far end
end
local function pull(self,u)
	local world={}
	for _,n in Order do
		local late=self.late[n];local v=math.clamp((u-late)/(LUMP-late),0,1);v=v*v*(2-v)
		local w0=self.W0[n];local b=self.rig.bones[n]
		local want=CFrame.new(w0.Position:Lerp(self.point,v))*w0.Rotation
		local par=Parents[n];local pw=par and world[par] or b.Parent:IsA('Bone') and b.Parent.TransformedWorldCFrame or b.Parent.CFrame
		b.Transform=(pw*b.CFrame):Inverse()*want;world[n]=want
	end
end

-- (R84, Ryan: 'the poof can be improved ... research video effects for horror games') What was missing: the cloud had no shape and nothing came
-- after it. An effect reads in three beats: a tell, the hit, and what is left. So now:
--   the tell   he goes black, as before
--   the hit    smoke in the SHAPE OF HIM, limb by limb, stays standing where he was while the body is dragged out of it into one point
--   after      the shape leans in on the point, a low skirt of it runs out over the floor, and black ash comes down for a second or two
-- Coming back is the same film the other way round. The smoke takes a little of the room's light, so it is in the room and not on the lens.
local LIMBS={Head={1.15,3},UpperTorso={2,5},LowerTorso={1.7,4},LeftUpperArm={.85,2},RightUpperArm={.85,2},LeftLowerArm={.75,2},RightLowerArm={.75,2},
	LeftHand={.6,1},RightHand={.6,1},LeftUpperLeg={1.05,3},RightUpperLeg={1.05,3},LeftLowerLeg={.85,3},RightLowerLeg={.85,3},LeftFoot={.7,2},RightFoot={.7,2}}
local ASH='rbxasset://textures/particles/sparkles_main.dds'
local function seq(...) local k={};for _,p in {...} do table.insert(k,NumberSequenceKeypoint.new(p[1],p[2],p[3] or 0)) end;return NumberSequence.new(k) end
local function shape(W0,point,life,coming)
	local p=holder(CFrame.new(point),Vector3.new(.2,.2,.2));p.Name='MartyShade'
	for n,q in LIMBS do
		local w=W0[n]
		if w then
			local a=Instance.new('Attachment');a.Parent=p;a.WorldPosition=w.Position
			local to=point-w.Position
			cloud(a,PUFF,{Color=ColorSequence.new(Color3.fromRGB(30,29,30)),
				Size=coming and seq({0,q[1]*2.5,.25},{1,q[1]*1.6,.15}) or seq({0,q[1]*1.45,.15},{.35,q[1]*1.9,.25},{1,q[1]*2.3,.4}),
				Transparency=coming and seq({0,1},{.5,.45,.1},{.85,.15},{1,1}) or seq({0,.02},{.45,.2,.1},{1,1}),
				Lifetime=NumberRange.new(life*.75,life),Speed=NumberRange.new(.05,.5),SpreadAngle=Vector2.new(180,180),
				Drag=1.4,
				Acceleration=coming and Vector3.zero or to*2.6/math.max(life,.3)+Vector3.new(0,.6,0)}):Emit(math.max(1,q[2]-1))
		end
	end
	Debris:AddItem(p,life+.3)
	return p
end
-- what is left on the floor and in the air. feet = the lowest of him
local function after(W0,point)
	local low=math.huge;for _,n in {'LeftFoot','RightFoot'} do if W0[n] then low=math.min(low,W0[n].Position.Y) end end
	if low==math.huge then low=point.Y-3.6 end
	local p=holder(CFrame.new(point.X,low+.1,point.Z),Vector3.new(1.4,.2,1.4));p.Name='MartyShade'
	cloud(p,PUFF,{Shape=Enum.ParticleEmitterShape.Cylinder,ShapeStyle=Enum.ParticleEmitterShapeStyle.Surface,
		EmissionDirection=Enum.NormalId.Top,Size=seq({0,1},{.3,2.6,.4},{1,4.4,.6}),Squash=seq({0,-.45},{1,-.7}),
		Transparency=seq({0,.25},{.4,.5,.1},{1,1}),Lifetime=NumberRange.new(.5,.8),Speed=NumberRange.new(3,6.5),SpreadAngle=Vector2.new(88,88),
		Acceleration=Vector3.new(0,-1.4,0),Rotation=NumberRange.new(-8,8),RotSpeed=NumberRange.new(-5,5),Drag=3.6}):Emit(9)
	-- a last strand or two that goes up from where he stood
	local w=holder(CFrame.new(point),Vector3.new(1,2.4,1));w.Name='MartyShade'
	cloud(w,WISP,{Shape=Enum.ParticleEmitterShape.Box,ShapeStyle=Enum.ParticleEmitterShapeStyle.Volume,Size=seq({0,2.6,.4},{1,5.2,.8}),Transparency=seq({0,1},{.12,.35,.1},{.7,.6},{1,1}),
		Lifetime=NumberRange.new(.6,.95),Speed=NumberRange.new(1,2.4),SpreadAngle=Vector2.new(20,20),EmissionDirection=Enum.NormalId.Top,Drag=.6}):Emit(4)
	Debris:AddItem(w,2.9)
	local h=holder(CFrame.new(point),Vector3.new(1.8,4.6,1.4));h.Name='MartyShade'
	smokeEmitter(h,{Texture=ASH,Color=ColorSequence.new(Color3.fromRGB(16,15,15)),LightInfluence=.6,Shape=Enum.ParticleEmitterShape.Box,ShapeStyle=Enum.ParticleEmitterShapeStyle.Volume,
		Size=seq({0,.16,.09},{1,.05,.03}),Transparency=seq({0,.05},{.7,.25},{1,1}),Lifetime=NumberRange.new(.45,.9),Speed=NumberRange.new(1,4.4),SpreadAngle=Vector2.new(180,180),
		Acceleration=Vector3.new(0,-2.3,0),Rotation=NumberRange.new(0,360),RotSpeed=NumberRange.new(-160,160),Drag=2.6}):Emit(26)
	Debris:AddItem(p,2.2);Debris:AddItem(h,2.4)
end
-- the dark that comes off him while he is there: thin, from his shoulders, his hands and the back of his head, and it stays where he was a moment
-- ago, so anything quick he does leaves a smear behind it
function GFX.Bleed(bones)
	for n,q in {UpperTorso={1.05,7},LeftLowerArm={.55,5},RightLowerArm={.55,5},LowerTorso={.9,4}} do
		local b=bones[n]
		if b and not b:FindFirstChild('Bleed') then
			local e=cloud(b,WISP,{Color=ColorSequence.new(Color3.fromRGB(26,25,26)),
				Size=seq({0,q[1]*1.3},{1,q[1]*2.8,.4}),Transparency=seq({0,1},{.18,.5,.08},{1,1}),Lifetime=NumberRange.new(.6,1.2),
				Speed=NumberRange.new(.1,.6),SpreadAngle=Vector2.new(180,180),Acceleration=Vector3.new(0,.9,0),Drag=1.2,ZOffset=-.4})
			e.Name='Bleed';e.Rate=q[2];e.Enabled=true
		end
	end
end
-- (R85) the slow one (Utilities.F3Gone.Sink): the shape of him in smoke, standing, then coming apart upwards. at = bone name -> CFrame
function GFX.Shroud(at)
	local mid=(at.UpperTorso or at.Head).Position
	shape(at,mid+Vector3.new(0,.6,0),.42,true)
	task.delay(.2,function()shape(at,mid+Vector3.new(0,1.6,0),.5,false);after(at,mid) end)
end
local Ink={};Ink.__index=Ink
-- ink strands: thin black beams from his hands, feet and head into the one point
local function strands(point,W0)
	local p=holder(CFrame.new(point),Vector3.new(2.4,5.4,1.6));p.Name='MartyInk'
	local core=Instance.new('Attachment');core.Parent=p
	local list={}
	for i=1,STRANDS do
		local w=W0[STRAND_BONES[i]]
		if w then
			local a=Instance.new('Attachment');a.Parent=p;a.WorldPosition=w.Position
			local b=Instance.new('Beam');b.Attachment0=a;b.Attachment1=core;b.FaceCamera=true;b.Segments=10
			b.Color=ColorSequence.new(Color3.new(0,0,0));b.LightEmission=0;b.LightInfluence=0;b.Transparency=NumberSequence.new(0,0)
			b.Width0=0;b.Width1=0;b.Parent=p
			table.insert(list,{a=a,b=b,from=w.Position,late=math.random()*.22,curl=(math.random()<.5 and -1 or 1)*(.5+math.random()*1.1),w=.1+math.random()*.16})
		end
	end
	local e=smokeEmitter(p,{Shape=Enum.ParticleEmitterShape.Box,ShapeStyle=Enum.ParticleEmitterShapeStyle.Volume,ShapeInOut=Enum.ParticleEmitterShapeInOut.Inward,
		Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.9),NumberSequenceKeypoint.new(1,.15)}),
		Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.75),NumberSequenceKeypoint.new(.4,.15),NumberSequenceKeypoint.new(1,.5)}),
		Lifetime=NumberRange.new(.12,.2),Speed=NumberRange.new(9,15),Rotation=NumberRange.new(0,360)})
	return {part=p,list=list,smoke=e}
end
function GFX.Vanish(rig,opts)
	opts=opts or {}
	local self=setmetatable({rig=rig,opts=opts,t=0,done=false,len=math.clamp(opts.len or VANISH_LEN,.15,.24)},Ink)
	self.setAlpha=opts.setAlpha or defaultAlpha(rig)
	if coming[rig.model] then coming[rig.model]() end
	capture(self,rig)
	local was=rig.model:FindFirstChild('MartyShape') -- (already only a black shape: he stays one)
	self.black=was~=nil;self.hl=was or shadowHl(rig.model)
	self.eyes=eyes(rig)
	pcall(function() Rig.Eyes(rig,0);Rig.Halo(rig,0) end) -- (his own glow hands over to these two points: never four)
	if self.eyes then for _,x in self.eyes.list do x.p.Size=Vector3.one*(x.halo and .14 or .085)*(rig.k or 1);x.o*=rig.k or 1 end end
	-- (Dec 22) on his real eyes (the face rig's eye bones), just clear of the lids: the old measured spot sat inside his face
	if self.eyes and rig.bones.EyeL and rig.bones.EyeR and rig.axes and rig.axes.Head then
		local h=self.W0.Head;local fwd=-rig.axes.Head.Z;local k=rig.k or 1
		for i,x in self.eyes.list do x.o=h:PointToObjectSpace(rig.bones[i<=2 and 'EyeL' or 'EyeR'].TransformedWorldCFrame.Position)+fwd*EYE_OUT*k end
	end -- (two points, not one blur)
	self.ink=strands(self.point,self.W0)
	self.conn=rig.model.Destroying:Connect(function() self:Finish() end)
	return autoRun(self,opts)
end
function Ink:Step(dt)
	if self.done then return true end
	if self.t==0 then
		Fear.Cue('suck',{at=self.point,vol=self.opts.quiet and .4 or .9,speed=2.1,exact=true,near=6,far=70,life=.7,fadeAfter=.2,fadeTime=.1})
		if not self.opts.quiet then Noise.Play('Gone',self.point,1.7) end -- (R84) air rushing in, and a dull thump
	end
	self.t+=dt
	local t=self.t
	if t>=self.len then self:Finish();return true end
	self.setAlpha(1)
	local black=self.black and 1 or smooth(t/BLACK_BY)
	if self.hl then self.hl.FillTransparency=1-black;self.hl.OutlineTransparency=1-black end
	if t>=BLACK_BY and not self.dipped then
		self.dipped=true
		if self.opts.dip then pcall(self.opts.dip) else lampDip(self.point,DIP_LEVEL,DIP_HOLD,DIP_BACK) end
	end
	-- the pull
	local u=math.clamp((t-PULL_FROM)/(self.len-PULL_FROM),0,1)
	if u>0 then
		pull(self,u)
		if not self.smoked then self.smoked=true;self.ink.smoke:Emit(16);pcall(shape,self.W0,self.point,.34,false) end
		for _,s in self.ink.list do
			local v=math.clamp((u-.15-s.late)/(1-.15-s.late),0,1);v=v*v
			s.a.WorldPosition=s.from:Lerp(self.point,v)
			local k=smooth(u/.25)*(1-.5*v)
			s.b.Width0=s.w*.25*k;s.b.Width1=s.w*2.4*k
			s.b.CurveSize0=s.curl*(1-v);s.b.CurveSize1=-s.curl*.6*(1-v)
		end
	end
	-- the eyes: up as he goes black, then steady, and always on his face wherever it is
	if self.eyes then
		local k=smooth((t-.03)/.05);local h=self.eyes.head.TransformedWorldCFrame
		for _,x in self.eyes.list do x.p.CFrame=h*CFrame.new(x.o);x.p.Transparency=x.halo and 1-.35*k or 1-k end
		self.eyes.light.Brightness=1.4*k
	end
	return false
end
function Ink:Finish()
	if self.done then return end
	self.done=true
	if self.conn then self.conn:Disconnect();self.conn=nil end
	pcall(self.setAlpha,0)
	if self.hl then self.hl:Destroy();self.hl=nil end
	-- (his bones go back where they were, unseen: some callers use the same copy of him again)
	for n,t in self.T0 do local b=self.rig.bones[n];if b and b.Parent then b.Transform=t end end
	self.ink.part:Destroy()
	pcall(after,self.W0,self.point)
	if self.eyes then self.eyes.model:Destroy();self.eyes=nil end -- (this very frame)
	if not self.opts.quiet then
		pcall(Fear.Duck,.3,.1) -- (the room itself is missing for a moment)
		Fear.Cue('whomp',{at=self.point,vol=1.1,speed=.62,exact=true,near=6,far=80,life=.9,fadeAfter=.25,fadeTime=.2})
		-- (R84) the end of a scream, shut off with him
		Fear.Cue('scream',{id='rbxassetid://9113988430',at=self.point,vol=.9,speed=.7,exact=true,near=7,far=80,startAt=.2,life=.5,fadeAfter=.2,fadeTime=.06})
	end
end

local Come={};Come.__index=Come
local function gather(point,len)
	local p=holder(CFrame.new(point),Vector3.new(4,7,3.4));p.Name='MartyInk'
	smokeEmitter(p,{Enabled=true,Rate=48,Shape=Enum.ParticleEmitterShape.Box,ShapeStyle=Enum.ParticleEmitterShapeStyle.Volume,ShapeInOut=Enum.ParticleEmitterShapeInOut.Inward,
		Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.5),NumberSequenceKeypoint.new(1,1.9)}),
		Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.6,.45),NumberSequenceKeypoint.new(1,1)}),
		Lifetime=NumberRange.new(.3,.45),Speed=NumberRange.new(1.5,3.5),Rotation=NumberRange.new(0,360),RotSpeed=NumberRange.new(-30,30)})
	Debris:AddItem(p,len+.6)
	return p
end
function GFX.Appear(rig,opts)
	opts=opts or {}
	local self=setmetatable({rig=rig,opts=opts,t=0,done=false,gather=opts.gather or GATHER,unfold=opts.unfold or UNFOLD,len=math.max(opts.len or APPEAR_LEN,(opts.gather or GATHER)+.15)},Come)
	self.setAlpha=opts.setAlpha or defaultAlpha(rig)
	self.setAlpha(0)
	capture(self,rig)
	local was=rig.model:FindFirstChild('MartyShape');if was then was:Destroy() end
	self.hl=shadowHl(rig.model);self.hl.Enabled=false
	self.smoke=gather(self.point,self.gather)
	pcall(shape,self.W0,self.point,self.gather+self.unfold+.25,true)
	lampDip(self.point,.5,.25,.5,self.gather)
	if not opts.quiet then
		Fear.Cue('suck',{at=self.point,vol=.3,speed=.8,exact=true,near=5,far=40,life=1.2,fadeAfter=.45,fadeTime=.3})
		task.delay(math.max(0,self.gather-.05),function() if not self.done then Noise.Play('Come',self.point,1.7) end end)
	end
	return autoRun(self,opts)
end
function Come:Step(dt)
	if self.done then return true end
	self.t+=dt
	local t=self.t
	if t<self.gather then self.setAlpha(0);return false end
	local e=self.smoke:FindFirstChildOfClass('ParticleEmitter');if e then e.Enabled=false end
	self.hl.Enabled=true
	self.setAlpha(1) -- (never see-through: a black shape from its first frame)
	if t<self.gather+self.unfold then pull(self,LUMP*(1-(t-self.gather)/self.unfold)*.92) elseif not self.whole then self.whole=true;for n,x in self.T0 do self.rig.bones[n].Transform=x end end
	local k=self.opts.stay and 0 or smooth((t-self.gather-self.unfold)/(self.len-self.gather-self.unfold))
	self.hl.FillTransparency=k;self.hl.OutlineTransparency=k
	if t>=self.len then self:Finish();return true end
	return false
end
function Come:Finish()
	if self.done then return end
	self.done=true
	pcall(self.setAlpha,1)
	if not self.whole then for n,x in self.T0 do local b=self.rig.bones[n];if b and b.Parent then b.Transform=x end end end
	if self.opts.stay then self.hl.Name='MartyShape';self.hl.Enabled=true;self.hl.FillTransparency=0;self.hl.OutlineTransparency=0 else self.hl:Destroy() end
end

local Broken={};Broken.__index=Broken
function GFX.Glitch(rig,opts)
	opts=opts or {}
	local self=setmetatable({rig=rig,opts=opts,done=false,left=0,off=0,nextOff=0,ring={},gb={}},Broken)
	-- the after-image: a flat black copy of him (his meshes only)
	local was=rig.model.Archivable;rig.model.Archivable=true
	local g=rig.model:Clone();rig.model.Archivable=was
	g.Name='MartyAfterImage'
	local drop={Eyes=true,EyeGlow=true,Teeth=true,Throat=true,FaceCards=true,EyeSpark=true}
	for _,d in g:GetDescendants() do
		if d:IsA('Bone') then self.gb[d.Name]=d
		elseif d:IsA('SurfaceAppearance') or d:IsA('Folder') or d:IsA('Highlight') or drop[d.Name] then d:Destroy()
		elseif d:IsA('MeshPart') then
			d.TextureID='';d.Color=Color3.new(0,0,0);d.Material=Enum.Material.SmoothPlastic;d.CastShadow=false;d.Reflectance=0
			d.Transparency=1-GHOST_ALPHA;d.LocalTransparencyModifier=0
		end
	end
	g.Parent=workspace;self.ghost=g
	self.conn=rig.model.Destroying:Connect(function() self:Finish() end)
	return self
end
function Broken:Step(dt,pivot)
	if self.done then return true end
	local rig=self.rig
	pivot=pivot or self.pivot0 or rig.model:GetPivot();self.pivot0=pivot
	local live={};for _,n in Order do live[n]=rig.bones[n].Transform end
	self.left-=1
	if self.left<=0 then
		self.left=math.random(HOLD_FRAMES[1],HOLD_FRAMES[2])
		self.hold=live;self.off=self.nextOff
		self.nextOff=math.random()<.45 and 0 or (math.random()<.5 and -1 or 1)*(TEAR[1]+math.random()*(TEAR[2]-TEAR[1]))
	end
	-- the body: a clean pose, held. The head: already where the next hold will put him
	for _,n in Order do if n~='Head' then rig.bones[n].Transform=self.hold[n] end end
	local right=(rig.cf or rig.feet or pivot).RightVector
	rig.model:PivotTo(pivot+right*self.off)
	local hb=rig.bones.Head;hb.Transform=live.Head
	local W=hb.TransformedWorldCFrame
	hb.Transform=live.Head*(W:Inverse()*(W+right*((self.nextOff-self.off)*1.3)))
	-- the after-image is where he was
	table.insert(self.ring,{piv=pivot+right*(self.off*1.6),tf=self.hold})
	while #self.ring>GHOST_LAG do table.remove(self.ring,1) end
	local old=self.ring[1]
	self.ghost:PivotTo(old.piv-right*(self.nextOff>=0 and .16 or -.16))
	for n,t in old.tf do local b=self.gb[n];if b then b.Transform=t end end
	if self.opts.light~=false and os.clock()-(self.litAt or -9)>GLITCH_LIGHT_GAP then
		self.litAt=os.clock()+math.random()*.5;lampDip(pivot.Position+Vector3.new(0,4,0),.6,.08,.12)
	end
	return false
end
function Broken:Finish()
	if self.done then return end
	self.done=true
	if self.conn then self.conn:Disconnect();self.conn=nil end
	self.ghost:Destroy()
	if self.pivot0 and self.rig.model.Parent then self.rig.model:PivotTo(self.pivot0) end
end

-- every old caller on Floor 4 (the lift doors, cutscenes, behind you, the hunt) gets the new way to go and to come
if F4_INK then
	local oldNew,oldIn=GFX.new,GFX.ShadowIn
	function GFX.new(rig,opts)
		opts=opts or {}
		if opts.keep or not (opts.force or onF4()) then return oldNew(rig,opts) end
		return GFX.Vanish(rig,{att=opts.att,setAlpha=opts.setAlpha,dip=opts.dip,quiet=opts.quiet})
	end
	-- seen arriving (Utilities.MartyFloor4 fades him up see-through at the same time): the dark gathers, he is a solid black
	-- shape at once, and the black drains. Runs just after the caller's own frame, so its fade never shows.
	function GFX.ShadowIn(model,len,att)
		if not onF4() or not RunService:IsClient() then return oldIn(model,len) end
		len=math.max(len or APPEAR_LEN,GATHER+.4)
		local at=model:GetPivot().Position+Vector3.new(0,4,0)
		gather(at,GATHER);lampDip(at,.5,.25,.5,GATHER)
		Fear.Cue('suck',{at=at,vol=.3,speed=.8,exact=true,near=5,far=40,life=1.2,fadeAfter=.45,fadeTime=.3})
		local set=defaultAlpha({model=model})
		local hl=shadowHl(model);hl.FillTransparency=0;hl.OutlineTransparency=0;hl.Enabled=false
		local id='MartyShadowIn'..tostring(math.random(1,1e6));local t=0
		local function stop() RunService:UnbindFromRenderStep(id);coming[model]=nil;if hl.Parent then hl:Destroy() end;if model.Parent then set(1) end end
		coming[model]=stop
		RunService:BindToRenderStep(id,Enum.RenderPriority.Camera.Value+20,function(dt)
			t+=math.min(dt,1/30)
			if not model.Parent or t>=len then stop();return end
			if t<GATHER then set(0);return end
			set(1);hl.Enabled=true
			local k=smooth((t-GATHER-.15)/(len-GATHER-.15));hl.FillTransparency=k;hl.OutlineTransparency=k
		end)
	end
end
return GFX
