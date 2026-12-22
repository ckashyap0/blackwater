--!nonstrict
-- MARTY'S SCARES DURING THE JOBS - Floor 4. This screen only.
-- (Nov 23 b, Ryan: 'the JUMPSCARES ARE THE SAME... they aren't scary... he should NEVER RUN AT YOU... HIGH impact and
-- only very few times... what if he peeks from the top and his head goes down but then he creaks his head to turn it
-- 180 and look at you then retracts back VERY QUICKLY') The plan: vault 'Jumpscare Plan (Nov 23)'. Floor 4 has FOUR
-- scares a run, each once, none of them running at you:
--   1 THE SERVER DOOR   (here)               the door opens on the keycard - his head comes down from the top
--   2 BEHIND YOU        (Utilities.MartyFloor4) breathing in one ear while you work - turn round
--   3 THE NECK          (Utilities.MartyF4Core) in the core doorway, cracking his neck - head crunch and gone
--   4 THE FLICKER       (Utilities.MartyF4Core) the lamps fail; closer every flash; his face
-- THE SERVER DOOR: once the keycard has the Server Room door ~60% open and you are looking at it (see DOOR_READY):
--   0.0   the plant goes quiet (Fear.Duck)
--   0.05  in the top of the doorway his head and shoulders DROP down (a thump), upside down, back of his head to you
--         (Nov 26, Ryan: 'I want it back to normal - when he was on top')
--   0.4   CRACK - the head turns a third of the way round. 0.65 CRACK - two thirds. 0.9 a long crack - he is
--         looking straight at you, upside down; his eyes come up
--   2.8   he is YANKED up out of the doorway in a tenth of a second - the hit (his own sound), the view kicks.
--         Gone before you have taken a step (Nov 23 d)
-- (Dec 11, R48) REALISM: the same beats and the same 2.8 s, played as a body instead of a prop. He falls (gravity, not
-- a lift), overshoots the end of his drop and settles, then hangs with a slow pendulum sway and a breath in his chest.
-- Each crack winds up a few degrees the other way, snaps past its mark and settles back; in the holds the neck
-- trembles with strain. His eyes come up a beat after the head lands. The yank: a small tug down, then torn up.
-- He waits while another scare or the real Marty is on screen. false = the old scare exactly as it was.
local REALISM=true
local Players=game:GetService('Players')
local RS=game:GetService('ReplicatedStorage')
local Rig=require(RS.Game.Shared.Utilities.MartyRig)
local Poses=require(RS.Game.Shared.Config.MartyF4Poses)
local Order=require(RS.Game.Shared.Config.MartyPeekPoses).Order
local Fear=require(RS.Game.Shared.Utilities.MartyFear)
local Ledger=require(RS.Game.Shared.Utilities.ScareLedger)

local Scares={}
local player=Players.LocalPlayer
local EYE=.3
local HANG=7.2      -- his length, feet to the top of his head
local SHOW=2.6      -- how much of him comes down below the top of the doorway
-- (Nov 23 d, Ryan: 'his head and creaks should happen fast enough where by the time the player is walking forward he
-- already has retracted') the whole thing is now ~1.4 s: drop 0.1-0.35, cracks 0.45 / 0.65 / 0.85, yanked at 1.15
-- (Nov 24, Ryan: 'way too fast - A TAD BIT SLOWER') ~2 s: you can read each crack and the stare, but he is still
-- gone before you reach the door: drop 0.1-0.4, cracks 0.6 / 0.95 / 1.3, a beat of the stare, yanked at 1.75
-- (Nov 30, Ryan: 'make him go down quicker and turn his head then look up his whole face should glitch out')
-- he SNAPS down (0.12 s), three cracks round, his face tips up at you, then the whole face glitches (jitters,
-- flickers between his face and the scream, the head tears about) until he is yanked
-- (Dec 4, owner: 'slow it down a bit by approx 1.2 seconds') the drop stays a snap; the cracks, the stare and the
-- glitch are spread out so the yank lands at 2.8 s instead of 1.6. Stepping into the doorway still yanks him at once.
local DROP_AT,DROP_TIME=.03,.14
local TURN={{.5,65,'short'},{.85,130,'short'},{1.2,180,'long'}} -- {time, head yaw deg, crack}
local TURN_TIME=.09 -- each turn is a jerk
local LOOK_AT,LOOK_TIME=1.6,.14 -- the face tips up to look at you
local GLITCH_AT=2.0 -- the whole face glitches out from here to the yank
local YANK=2.8
-- (Nov 29, Ryan: 'if you just move back after opening it doesn't show... by the time I go in the room and look back I
-- can see him peeking - he should be gone like before, I liked that PERFECTLY') it no longer fires at one instant
-- you might be looking away: from the moment the door is ~60% open (DOOR_READY s after ServerDoorOpenAt; it slides
-- in 1.7 s) it waits - up to WAIT_MAX s - for you to be on your side of it, within REACH studs, looking at it. Then
-- it plays (~1.3 s). Walk up to the doorway while he hangs there (NEAR_DOOR studs) and he is yanked away at once,
-- so he is always gone before you step in.
-- (Dec 1, Ryan: 'his jumpscare isn't there by the door anymore') it only fired if you stood 5+ studs back from the
-- door - but you are right at the reader beside it when it opens, so it almost never played. Now it plays from the
-- reader too (you only need to be on your side of the doorway), he hangs a little deeper in, and he is yanked when
-- you actually step into the doorway. Longer to catch you looking at it.
local DOOR_READY,WAIT_MAX,REACH,NEAR_DOOR=.7,40,44,1.4 -- (Dec 22, Ryan: every player gets it) each screen waits 40 s (was 12) for its own look
local function smooth(u) u=math.clamp(u,0,1);return u*u*(3-2*u) end
local function flat(v) return Vector3.new(v.X,0,v.Z) end
local function root() local c=player.Character;return c and c:FindFirstChild('HumanoidRootPart') end
local function inView(p,cone) local c=workspace.CurrentCamera;local d=p-c.CFrame.Position;return d.Magnitude>.1 and c.CFrame.LookVector:Dot(d.Unit)>(cone or .8) end
local function newRig(cf)
	local rig=Rig.Build(cf,Poses.Poses);if not rig then return nil end
	rig.parts={};for _,x in rig.model:GetDescendants() do if x:IsA('BasePart') then x.CanQuery=false;x.CanTouch=false;x.CastShadow=false;table.insert(rig.parts,x) end end
	rig.model.Name='MartyF4Scare_';rig.model.Parent=workspace;Rig.Set(rig,'Stand')
	rig.cf=cf;return rig
end
local function place(rig,cf) rig.cf=cf;rig.model:PivotTo(cf*rig.feet:Inverse()*rig.base) end
local function alpha(rig,a) if rig.alpha==a then return end;rig.alpha=a;for _,p in rig.parts do p.LocalTransparencyModifier=1-a end end
local function setPose(rig,name) local t=rig.tf[name];if t then for _,n in Order do rig.bones[n].Transform=t[n] end end end
-- the head turned about his own long axis (he is upside down: that axis points at the floor)
local function turnYaw(rig,deg)
	local hb=rig.bones.Head;local base=rig.tf.Stand.Head
	hb.Transform=base
	local W=hb.TransformedWorldCFrame;local pivot=W.Position
	local turn=CFrame.new(pivot)*CFrame.fromAxisAngle(rig.cf.UpVector,math.rad(deg))*CFrame.new(-pivot)
	hb.Transform=(W*base:Inverse()):Inverse()*turn*W
end
local function head(rig) return rig.bones.Head.TransformedWorldCFrame.Position end
-- tip the head (about its own pivot) so his face points k of the way from level to your eyes
local function lookUp(rig,k,extra)
	local hb=rig.bones.Head
	local W=hb.TransformedWorldCFrame;local pivot=W.Position
	local cam=workspace.CurrentCamera.CFrame.Position
	local to=cam-pivot;local lvl=flat(to);if lvl.Magnitude<.1 or to.Magnitude<.1 then return end
	local axis=lvl.Unit:Cross(to.Unit);local ang=math.asin(math.clamp(axis.Magnitude,-1,1))*k
	if axis.Magnitude<1e-3 then return end
	local turn=CFrame.new(pivot)*CFrame.fromAxisAngle(axis.Unit,ang)*(extra or CFrame.identity)*CFrame.new(-pivot)
	hb.Transform=hb.Transform*(W:Inverse()*turn*W)
end
local function greyHl(rig) local h=rig.model:FindFirstChild('GlitchGrey');if not h then h=Instance.new('Highlight');h.Name='GlitchGrey';h.FillColor=Color3.fromRGB(100,102,104);h.FillTransparency=1;h.OutlineTransparency=1;h.DepthMode=Enum.HighlightDepthMode.Occluded;h.Adornee=rig.model;h.Parent=rig.model end;return h end -- (Dec 1: he drains to grey on a broken frame)
-- the face glitch: every few frames a new broken frame (head torn about, face flicking into the scream)
local function faceGlitch(e,rig,dt)
	e.gAcc=(e.gAcc or 0)+dt
	if not e.gFrame or e.gAcc>=e.gNext then
		e.gAcc=0;e.gNext=({1/30,1/20,1/12,1/8})[math.random(1,4)]
		local r=function(a) return math.rad((math.random()-.5)*2*a) end
		e.gFrame={rot=CFrame.Angles(r(22),r(30),r(18)),face=math.random()<.55 and (.6+math.random()*.5) or math.random()*.25,off=false,grey=math.random()<.5}
		greyHl(rig).FillTransparency=1 -- (Dec 4 c) no colour on him
		if math.random()<.35 then Fear.Static(true,.18+math.random()*.12) end
	end
	local f=e.gFrame
	lookUp(rig,1,f.rot)
	pcall(Rig.Face,rig,f.face)
	Rig.Eyes(rig,1) -- (Dec 17 martymech) photosensitivity: steady eyes (were flicking every frame); off=false above: no blinking out
	alpha(rig,f.off and 0 or 1)
end

------------------------------------------------------------------ the server door
local D=nil
local P=nil -- armed: the door has opened, waiting for you to see it
local function doorInfo(floor)
	local door=floor:FindFirstChild('ServerDoor',true);if not door then return nil end
	local cf,size;if door:IsA('Model') then cf,size=door:GetBoundingBox() else cf,size=door.CFrame,door.Size end
	-- the door's thin axis is its normal
	local axes={{cf.RightVector,size.X},{cf.LookVector,size.Z}}
	local n=axes[1][2]<axes[2][2] and axes[1][1] or axes[2][1];n=flat(n).Unit
	return {pos=cf.Position,size=size,n=n,top=cf.Position.Y+size.Y/2}
end
local function arm(floor)
	local info=doorInfo(floor);local r=root();if not info or not r then return end
	-- your side of the door when it opened (the side you put the card in from)
	P={info=info,openAt=floor:GetAttribute('ServerDoorOpenAt') or workspace:GetServerTimeNow(),side=(r.Position-info.pos):Dot(info.n)>=0 and 1 or -1}
end
local function spawnRig()
	local info=P.info;local side=P.side
	local spot=info.pos-info.n*side*2.6
	local away=-info.n*side
	-- feet up above the doorway, upside down, facing AWAY from you (the back of his head to you)
	local hidden=Vector3.new(spot.X,info.top+HANG+.4,spot.Z)
	local cfH=CFrame.lookAt(hidden,hidden+away)*CFrame.Angles(0,0,math.pi)
	local rig=newRig(cfH);if not rig then P=nil;return end
	alpha(rig,0)
	if not Ledger.Take('door') then rig.model:Destroy();P=nil;return end
	D={rig=rig,t=0,hidden=cfH,cracked={},info=info,side=side,born=os.clock(),seed=math.random()*100}
	P=nil
	Fear.Duck(5,.1)
	Fear.Threat('door',.6,5)
end
-- armed: is it time? (door mostly open, you on your side, in reach, looking at it)
local function waitStep()
	local e=workspace:GetServerTimeNow()-P.openAt
	if e>WAIT_MAX then P=nil;return end
	if e<DOOR_READY then return end
	local r=root();if not r then return end
	local info=P.info
	local d=(r.Position-info.pos):Dot(info.n)*P.side -- how far in front of the door you are (on your side)
	if d<NEAR_DOOR then if d<0 then P=nil end;return end -- (already through / right at it: no scare - he is never there)
	if (r.Position-info.pos).Magnitude>REACH then return end
	if not inView(info.pos+Vector3.new(0,info.size.Y*.25,0),.38) then return end -- (Dec 1: from the reader the doorway sits off to one side)
	spawnRig()
end
local function crack(at,long)
	-- (Nov 23 b, Ryan: 'the door creak was not what I wanted') no creaks here at all: dry neck cracks only
	Fear.Cue('crunch',{at=at,vol=long and 1.15 or 1,speed=long and .72 or .92,near=5,far=70,life=2})
	if long then task.delay(.07,function() Fear.Cue('crunch',{at=at,vol=.9,speed=.62,near=5,far=70,life=2}) end) end
	Fear.Beat(1.2)
end
local function step(dt,kit)
	local e=D;local rig=e.rig;e.t+=dt
	local drop
	if e.yank then
		-- YANKED up: a tenth of a second, frames dropping
		local u=(os.clock()-e.yank)/.1
		drop=(SHOW+.4)*(1-math.clamp(u,0,1))
		alpha(rig,math.random()<.7 and 1 or 0)
		if u>=1.6 then rig.model:Destroy();D=nil;return end
	else
		drop=(SHOW+.4)*smooth((e.t-DROP_AT)/DROP_TIME)
		alpha(rig,drop>.05 and 1 or 0)
		if drop>.05 and not e.dropped then e.dropped=true;Fear.Cue('thump',{at=head(rig),vol=1.2,speed=.8,near=6,far=80,life=2}) end
	end
	place(rig,e.hidden-Vector3.new(0,drop,0))
	-- the head: three jerks round to face you
	setPose(rig,'Stand')
	local yaw=0
	for i,k in TURN do
		local prev=i>1 and TURN[i-1][2] or 0
		if e.t>=k[1] then
			yaw=prev+(k[2]-prev)*smooth((e.t-k[1])/TURN_TIME)
			if not e.cracked[i] then e.cracked[i]=true;crack(head(rig),k[3]=='long') end
		end
	end
	turnYaw(rig,yaw)
	if not e.yank and e.t>=GLITCH_AT then
		if not e.glitched then
			e.glitched=true
			Fear.Cue('static',{at=head(rig),vol=1,near=5,far=70,life=(YANK-GLITCH_AT)+.4,fadeAfter=YANK-GLITCH_AT,fadeTime=.1})
			Fear.Cue('elec',{at=head(rig),vol=.8,near=5,far=70,life=2})
			Fear.Beat(1.3)
		end
		faceGlitch(e,rig,dt)
	else
		if e.t>=LOOK_AT then
			if not e.looked then e.looked=true;crack(head(rig),false) end
			lookUp(rig,smooth((e.t-LOOK_AT)/LOOK_TIME))
		end
		Rig.Eyes(rig,e.t>=TURN[#TURN][1] and .95 or EYE)
	end
	-- walk up to the doorway while he hangs there: gone at once (he is never there when you step in)
	if not e.yank and e.t<YANK then
		local r=root()
		if r and (r.Position-e.info.pos):Dot(e.info.n)*e.side<NEAR_DOOR then e.t=YANK end
	end
	if os.clock()-e.born>5.5 and not e.yank then e.t=YANK end
	if not e.yank and e.t>=YANK then
		e.yank=os.clock()
		Fear.Static(false)
		Fear.Scare(head(rig),1.4,'door')
		if kit and kit.jolt then pcall(kit.jolt,3) end
		-- (Nov 24: no lamp dip on the yank - fewer fades; the hit and the view kick carry it)
	end
end

------------------------------------------------------------------ the server door, as a body (REALISM)
-- Same keys as above (DROP_AT, TURN, LOOK_AT, GLITCH_AT, YANK): only the motion between them changes.
local OVER,SETTLE=.3,.07                 -- he falls this far past his rest depth, and that dies away this fast (s)
local SWAY_DEG,SWAY_PERIOD=1.5,2.3       -- pendulum: 2*pi*sqrt(L/g) for a ~7-stud hang. ~0.19 studs at his head
local WIND,WIND_DEG=.05,6                -- each crack first winds up this far the other way
local OVERSHOOT_DEG,CRACK_SETTLE=5,.035  -- ...snaps past its mark and settles back (exponential, gone in ~0.1 s)
local TREMOR_DEG=1.2                     -- strain in the neck while he holds a turn (smooth noise, not per frame)
local BREATH_DEG,BREATH_PERIOD=1.5,2.6
local EYES_LAG,EYES_RAMP=.15,.12         -- the eyes come up this long after the last turn lands
local LOOK_OVER=.07                      -- the face tips up ~7% past you and settles onto you
local TUG,TUG_TIME,RISE_TIME,LOSE=.25,.05,.12,.15 -- yank: pulled down first, then torn up (ease in); dropped frames
local function quartOut(u) u=math.clamp(u,0,1);local y=1-u;return 1-y*y*y*y end
local CATCH=DROP_AT+DROP_TIME
-- how far below the doorway top he hangs: falls (gravity, faster all the way), catches past his depth, settles
local function dropDepth(t)
	local R=SHOW+.4
	if t<DROP_AT then return 0 end
	if t<CATCH then local u=(t-DROP_AT)/DROP_TIME;return (R+OVER)*u*u end
	local s=t-CATCH
	return R+OVER*math.exp(-s/SETTLE)*math.cos(2*math.pi*s/.3)
end
-- head yaw for the three cracks, and how far into a still hold he is (0..1, for the tremor)
local function crackYaw(t)
	local yaw,hold=0,0
	for i,k in TURN do
		local prev=i>1 and TURN[i-1][2] or 0
		if t>=k[1]-WIND then
			local dir=k[2]>=prev and 1 or -1
			local from=prev-dir*WIND_DEG
			hold=0
			if t<k[1] then yaw=prev-dir*WIND_DEG*smooth((t-(k[1]-WIND))/WIND)
			else
				local u=(t-k[1])/TURN_TIME
				if u<1 then yaw=from+(k[2]+dir*OVERSHOOT_DEG-from)*smooth(u)
				else local s=t-k[1]-TURN_TIME;yaw=k[2]+dir*OVERSHOOT_DEG*math.exp(-s/CRACK_SETTLE);hold=smooth((s-.06)/.15) end
			end
		end
	end
	return yaw,hold
end
local function stepReal(dt,kit)
	local e=D;local rig=e.rig
	-- (Dec 22, Ryan: 'he doesn't look down from the door like he used to') walking straight at the door used to yank him
	-- away before he had turned. Now he hurries instead: the closer you are, the faster every beat, so he always gets to
	-- look down at you - and he is still gone as you step in
	do local r=root();local near=r and (r.Position-e.info.pos):Dot(e.info.n)*e.side or 99;e.near=near
		if near<6 and not e.yank then dt*=1+1.7*(1-math.clamp((near-1.4)/4.6,0,1)) end end
	e.t+=dt
	local drop
	if e.yank then
		local y=os.clock()-e.yank
		local from=e.yankFrom or (SHOW+.4)
		if y<TUG_TIME then
			-- the tell: a short tug down before he goes
			drop=from+TUG*smooth(y/TUG_TIME)
			alpha(rig,from>.05 and 1 or 0)
		else
			if not e.hit then
				e.hit=true
				Fear.Scare(head(rig),1.4,'door')
				if kit and kit.jolt then pcall(kit.jolt,3) end
			end
			local u=(y-TUG_TIME)/RISE_TIME
			local c=math.clamp(u,0,1)
			drop=(from+TUG)*(1-c*c*c)
			alpha(rig,(from<=.05 or math.random()<LOSE) and 0 or 1)
			if u>=1.6 then rig.model:Destroy();D=nil;return end
		end
	else
		drop=dropDepth(e.t)
		e.lastDrop=drop
		alpha(rig,drop>.05 and 1 or 0)
		-- the thump when the drop catches him (the body hitting the end of it), not while he is still falling
		if e.t>=CATCH and not e.dropped then e.dropped=true;Fear.Cue('thump',{at=head(rig),vol=1.2,speed=.8,near=6,far=80,life=2}) end
	end
	local cf=e.hidden-Vector3.new(0,drop,0)
	if e.t>CATCH then
		-- hanging: a slow pendulum about his feet, up above the doorway. Strongest just after the catch, never gone
		local s=e.t-CATCH
		local amp=math.rad(SWAY_DEG)*(.6+.4*math.exp(-s/1.5))
		local n=e.info.n;local m=n:Cross(Vector3.yAxis)
		if m.Magnitude>.1 then
			m=m.Unit
			local a1=amp*math.sin(2*math.pi*s/SWAY_PERIOD)
			local a2=amp*.35*math.sin(2*math.pi*s/(SWAY_PERIOD*1.13)+.9)
			local p=cf.Position
			cf=CFrame.new(p)*CFrame.fromAxisAngle(n,a1)*CFrame.fromAxisAngle(m,a2)*CFrame.new(-p)*cf
		end
	end
	place(rig,cf)
	setPose(rig,'Stand')
	-- a breath in his chest (arms kept where they hang); the face below still finds you every frame
	if not e.yank then
		local b=math.rad(BREATH_DEG)*math.sin(2*math.pi*e.t/BREATH_PERIOD)
		pcall(function() Rig.Nudge(rig,'UpperTorso',Rig.Rot(rig,'UpperTorso','X',b),Rig.ARMS) end)
	end
	-- the head: three cracks round to face you, each wound up, snapped past and settled; strain in the holds
	local yaw,hold=crackYaw(e.t)
	for i,k in TURN do
		if e.t>=k[1] and not e.cracked[i] then e.cracked[i]=true;crack(head(rig),k[3]=='long') end
	end
	local tremor=0
	if hold>0 and not e.yank then tremor=TREMOR_DEG*hold*(math.noise(e.t*7,e.seed)*1.4+math.noise(e.t*13,e.seed+7.3)*.6) end
	turnYaw(rig,yaw+tremor)
	if not e.yank and e.t>=GLITCH_AT then
		if not e.glitched then
			e.glitched=true
			Fear.Cue('static',{at=head(rig),vol=1,near=5,far=70,life=(YANK-GLITCH_AT)+.4,fadeAfter=YANK-GLITCH_AT,fadeTime=.1})
			Fear.Cue('elec',{at=head(rig),vol=.8,near=5,far=70,life=2})
			Fear.Beat(1.3)
		end
		faceGlitch(e,rig,dt)
	else
		if e.t>=LOOK_AT then
			if not e.looked then e.looked=true;crack(head(rig),false) end
			local u=(e.t-LOOK_AT)/LOOK_TIME
			local k=u<1 and quartOut(u)*(1+LOOK_OVER) or 1+LOOK_OVER*math.exp(-(e.t-LOOK_AT-LOOK_TIME)/.04)
			lookUp(rig,k)
		end
		-- the eyes find you a beat after the head has landed
		local land=TURN[#TURN][1]+TURN_TIME+EYES_LAG
		Rig.Eyes(rig,EYE+(.95-EYE)*smooth((e.t-land)/EYES_RAMP))
	end
	-- (Dec 22) his eyes light up as they find you
	do local land=TURN[#TURN][1]+TURN_TIME+EYES_LAG;pcall(Rig.Halo,rig,(rig.alpha or 0)*1.15*smooth((e.t-land)/EYES_RAMP)) end
	-- walk up to the doorway while he hangs there: gone at once (he is never there when you step in)
	if not e.yank and e.t<YANK then
		if e.near<(e.t>=LOOK_AT+LOOK_TIME+.12 and NEAR_DOOR or -.4) then e.t=YANK end
	end
	-- (R48) the fail-safe counts animation time (dt is capped at 1/30, so a slow phone would otherwise lose the end), with a wall-time backstop
	if not e.yank and (e.t>5.5 or os.clock()-e.born>9) then e.t=YANK end
	if not e.yank and e.t>=YANK then
		e.yank=os.clock()
		e.yankFrom=e.lastDrop or (SHOW+.4)
		Fear.Static(false)
		-- (the hit and the view kick land when he is torn up, TUG_TIME later)
	end
end

------------------------------------------------------------------ every frame (Utilities.MartyFloor4)
local S={floor=nil,stage=nil}
function Scares.Busy() return D~=nil end
function Scares.Clear() if D and D.glitched then pcall(Fear.Static,false) end;if D and D.rig.model.Parent then D.rig.model:Destroy() end;D=nil;P=nil;S={floor=nil,stage=nil} end
function Scares.Step(floor,now,dt,kit,allowed)
	if REALISM then dt=math.min(dt,1/30) end
	if S.floor~=floor then Scares.Clear();S.floor=floor;S.stage=floor:GetAttribute('Stage') end
	local stage=floor:GetAttribute('Stage')
	if S.stage=='Keycard' and stage~='Keycard' and not D and not P and not Ledger.Used('door') then pcall(arm,floor) end
	S.stage=stage
	if P and not D and REALISM and allowed==false then
		-- (R48) another scare, or the real Marty, is on screen: never stack on it. Keep waiting inside the same window.
		if workspace:GetServerTimeNow()-P.openAt>WAIT_MAX then P=nil end
	elseif P and not D then local ok,err=pcall(waitStep);if not ok then warn('[MartyF4Scares] door wait: '..tostring(err));P=nil end end
	if D then local ok,err=pcall(REALISM and stepReal or step,dt,kit);if not ok then warn('[MartyF4Scares] door: '..tostring(err));if D and D.rig.model.Parent then D.rig.model:Destroy() end;D=nil end end
end
return Scares
