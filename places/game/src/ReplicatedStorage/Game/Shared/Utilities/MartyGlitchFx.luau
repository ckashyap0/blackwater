--!nonstrict
-- MARTY GLITCH-OUT. One shared effect for every time Marty breaks apart (the lift doors, the core chase, the hunt,
-- the hallway, the one behind you) and for the short bursts while he runs.
-- (Dec 1, Ryan: 'he should just glitch, not your view on him... he smiles at you VERY creepily in the first frame - that
-- is key', with a reference strip and the brief: rigid posture snaps into erratic, low-framerate twitches, the head
-- jerking at an impossible angle with no smooth transition, a corrupted static rippling over him, a sharp distorted
-- audio tear, then an abrupt vanish - no slow fade; a tad of misalignment, not limbs flying apart)
--   (Dec 2, Ryan: his face stays as it was - no forced grin; and no limb disengage)
--   * low-framerate twitches: he updates at an uneven 6-14 fps, freezing on a frame, then SNAPPING - the head jerked
--     to a wrong angle (the body holds its pose)
--   * a hair of misalignment: small hard sideways tears of the whole body, skipped frames along the way he faces
--   * corrupted static over HIM only: frames flash a hard red / green / blue cast (the RGB break in the reference)
--   * sound: a sharp static tear + an electrical crackle the moment the twitching starts
--   * the vanish is abrupt: he stays solid while he breaks, the last few frames stutter on/off, then he is simply gone
--   * NOTHING touches your screen (no colour drain, no blur, no static bars) - only he glitches
-- Usage: local fx=GlitchFx.new(rig,{len=.8,att=attachment,setAlpha=function(k) end,dip=fn,onScreen=fn,keep=bool,quiet=bool})
--        each frame: if fx:Step(dt) then (done) end      fx:Finish() ends it at once
--        keep=true: a short burst while he keeps running (visible again after, no dip)
local RS=game:GetService('ReplicatedStorage')
local Fear=require(RS.Game.Shared.Utilities.MartyFear)
local Order=require(RS.Game.Shared.Config.MartyPeekPoses).Order

local GFX={};GFX.__index=GFX
local TICKS={1/14,1/11,1/9,1/7,1/6}
local RGB={Color3.fromRGB(255,40,50),Color3.fromRGB(50,255,110),Color3.fromRGB(60,110,255)}
local rad=math.rad
local function rnd(a) return rad((math.random()-.5)*2*a) end

function GFX.new(rig,opts)
	opts=opts or {}
	local self=setmetatable({rig=rig,opts=opts,t=0,acc=0,len=opts.len or .8,smileT=0,nextTick=0,done=false},GFX)
	self.pivot0=rig.model:GetPivot()
	self.base={};self.cur={}
	for _,n in Order do local b=rig.bones[n];local t=b and b.Transform or CFrame.identity;self.base[n]=t;self.cur[n]=t end
	local hl=Instance.new('Highlight');hl.Name='GlitchTint';hl.FillTransparency=1;hl.OutlineTransparency=1
	hl.DepthMode=Enum.HighlightDepthMode.Occluded;hl.Adornee=rig.model;hl.Parent=rig.model;self.hl=hl
	self.conn=rig.model.Destroying:Connect(function() self:_Clean() end)
	return self
end
function GFX:_Clean()
	if self.hl then self.hl:Destroy();self.hl=nil end
	if self.conn then self.conn:Disconnect();self.conn=nil end
end
-- the audio tear, once, the moment he starts to break
function GFX:_Tear()
	if self.tore then return end;self.tore=true
	if self.opts.quiet then return end
	local left=math.max(.06,self.len-self.t)
	Fear.Cue('static',{at=self.opts.att,vol=self.opts.keep and .7 or 1.15,near=6,far=70,life=left+.5,fadeAfter=left,fadeTime=.06})
	if not self.opts.keep then Fear.Cue('elec',{at=self.opts.att,vol=.85,near=6,far=70,life=1.5}) end
end
function GFX:_Pose()
	local rig=self.rig
	for _,n in Order do local b=rig.bones[n];if b then b.Transform=self.cur[n] end end
end
function GFX:_Frame(u)
	local rig=self.rig
	-- most frames: frozen. Some: a SNAP - the head to a wrong angle, the chest a few degrees off; or partway into a
	-- Blender glitch frame. Always relative to where he was (never piles up into a spin)
	local r=math.random()
	if r>.4 then
		-- (Dec 2, Ryan: 'don't do the limb disengage') only the head snaps; the body holds its pose
		for _,n in Order do self.cur[n]=self.base[n] end
		if self.cur.Head then self.cur.Head=self.cur.Head*CFrame.Angles(rnd(42),rnd(58),rnd(38)) end
	end
	-- a hair of misalignment: a hard sideways tear / a skipped frame along the way he faces
	local cf=self.pivot0
	local skip=(math.random()<.45) and (math.random()-.35)*.8 or 0
	local tear=(math.random()<.45) and (math.random()<.5 and -1 or 1)*(.06+math.random()*.24) or 0
	self.lastPivot=cf+cf.LookVector*skip+cf.RightVector*tear
	rig.model:PivotTo(self.lastPivot)
	-- corrupted static over him: a hard colour cast on some frames
	if self.hl then
		if math.random()<.45 then self.hl.FillColor=RGB[math.random(1,3)];self.hl.FillTransparency=.5+math.random()*.25 else self.hl.FillTransparency=1 end
	end
	-- visibility: a running burst drops the odd frame; a glitch-out stays SOLID while it breaks, then stutters out
	local off
	if self.opts.keep then off=math.random()<.2 else off=u>.8 and math.random()<.55 end
	if self.opts.setAlpha then self.opts.setAlpha(off and 0 or 1) end
end
function GFX:Step(dt)
	if self.done then return true end
	self.t+=dt
	if self.t<self.smileT then
		-- the first frame: dead still, and he smiles at you
		self.rig.model:PivotTo(self.pivot0);self:_Pose()
		if self.opts.setAlpha then self.opts.setAlpha(1) end
		return false
	end
	self:_Tear()
	local u=(self.t-self.smileT)/math.max(.01,self.len-self.smileT)
	if u>=1 then self:Finish();return true end
	self.acc+=dt
	if self.acc>=self.nextTick then self.acc=0;self.nextTick=TICKS[math.random(1,#TICKS)];self:_Frame(u)
	elseif self.lastPivot then self.rig.model:PivotTo(self.lastPivot) end
	self:_Pose()
	return false
end
function GFX:Finish()
	if self.done then return end
	self.done=true
	self:_Clean()
	if self.opts.keep then if self.opts.setAlpha then self.opts.setAlpha(1) end;return end
	-- abrupt: gone, with one hard click of static (no rush of air, no fade)
	if self.opts.setAlpha then self.opts.setAlpha(0) end
	if not self.opts.quiet then Fear.Cue('static',{at=self.opts.att,vol=.9,near=6,far=60,life=.4,fadeAfter=.05,fadeTime=.04}) end
	if self.opts.dip then pcall(self.opts.dip) end
end
return GFX
