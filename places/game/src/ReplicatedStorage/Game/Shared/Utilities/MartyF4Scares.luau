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

local SYNC=true -- (Dec 23) the server picks, spaces and times every scare (GameServer.Floors.F4ScareSync; the SYNC block below). false = each screen by itself, as on Dec 22
local Scares={Synced=SYNC}
local function GlitchLamp(at) require(RS.Game.Shared.Utilities.MartyGlitchFx).LampDip(at,.3,.16,.3) end -- (one lamp near him sags once)
local STUDIO=game:GetService('RunService'):IsStudio()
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
	rig.parts={};for _,x in rig.model:GetDescendants() do if x:IsA('BasePart') then x.CanQuery=false;x.CanTouch=false;x.CastShadow=SYNC and x.Size.Magnitude>1.5;table.insert(rig.parts,x) end end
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
	if player:GetAttribute('EHCinematic') then return end -- (Dec 24) in a camera cut it would be asked for, stamped and never drawn: wait for the cut to end
	local r=root();if not r then return end
	local info=P.info
	local d=(r.Position-info.pos):Dot(info.n)*P.side -- how far in front of the door you are (on your side)
	if d<NEAR_DOOR then if d<0 then P=nil end;return end -- (already through / right at it: no scare - he is never there)
	if (r.Position-info.pos).Magnitude>REACH then return end
	if not inView(info.pos+Vector3.new(0,info.size.Y*.25,0),.38) then return end -- (Dec 1: from the reader the doorway sits off to one side)
	if SYNC then Scares._ask('door');return end -- (everybody's screen plays it when the server says so)
	local v=Scares.Variant and Scares.Variant('door')
	if v and v~='drop' then Scares._door(v) elseif Scares._spawnQuick then Scares._spawnQuick() else spawnRig() end -- (Dec 22) VARIETY below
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
		Rig.Eyes(rig,(EYE+(.95-EYE)*smooth((e.t-land)/EYES_RAMP))*(rig.alpha or 1)) -- (gone with him, frame for frame)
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

------------------------------------------------------------------ QUICK (Dec 22 n, Ryan: 'it's too long; it needs to happen
-- very quickly, scarily but also naturally: scary as he quickly comes down'). The whole thing is under a second:
--   0.00  WRONG  the lamp sags, one dry creak and a little dust off the frame
--   0.20  DROP   he falls head first out of the top (gravity: slow, then very fast), already looking at you
--   0.35  CATCH  he overshoots, settles; his arms and his head get there a beat after his body. The one hit
--   0.50  one small wrong thing: his head tips and his mouth comes open. Otherwise dead still, eyes on yours
--   0.80  TUG    a hair lower ... 0.84-0.93 torn back up, eyes and all
-- Why these numbers: a startle needs ~.1-.2 s to land, so the hit and the stop share one frame and the face is held just
-- long enough to be read; the weight is in the ease-in and in what arrives late, not in more time. No neck turning.
-- Nothing here moves, turns or slows the player: no view kick, no mouse slow-down (stab() is only sound and the vignette).
local QUICK=true
-- (Dec 23 evening, Ryan: 'make the duck down for Marty quicker') .10 warning, .08 down, .30 on you, .09 gone: .57 s in all (was .93)
-- (Dec 24, Ryan: 'when he turns over and scares you it's kinda bad. I liked the vignette effects, and when it was scary with
-- a loud noise, and when he didn't put his hands up') Only his head, neck and shoulders now: the arms stay along his body, up
-- behind the doorway. He is bigger, hangs lower and swings out under the lintel at you, the back of his head first; it
-- snaps round, and the scream and the squeeze of the picture land with his face
-- (Dec 25, Ryan: 'when he goes down from the server room door, scary but it can be improved') first only his hair sinks into the
-- top of the doorway and stops, the back of his head to you (peek); then the drop, heavy, with a real swing in it; he hangs
-- there long enough to be read and comes at you once more (lunge); then he is taken up, fast but seen
local Q={wrong=.08,peek=.3,tease=.75,fall=.08,hold=.62,lungeAt=.27,lunge=.08,tug=.05,up=.13,over=.3,tilt=9,snap=.07,away=125,size=2.05,show=4.5,lean=26,tuck=9,inn=1.8} -- (measured: his hands stay behind the top of the doorway from 6, 9 and 14 studs)
-- could this screen see it? (a crew mate two rooms away hears the metal, and that is all)
local function witnessed(at)
	local cam=workspace.CurrentCamera;local d=at-cam.CFrame.Position
	if d.Magnitude>80 or not inView(at,.25) then return false end
	local rp=RaycastParams.new();rp.FilterType=Enum.RaycastFilterType.Exclude;rp.FilterDescendantsInstances={player.Character,cam};rp.RespectCanCollide=true
	local h=workspace:Raycast(cam.CFrame.Position,d,rp);return not h or (h.Position-at).Magnitude<1.5
end
-- ONE LOUD NOISE per scare, each in its own named slot: change a sound here and nowhere else. {id, start s, volume, speed}
Scares.Sounds={
	DoorScream={id='rbxassetid://9125474863',startAt=.49,vol=2.3,speed=.94},   -- PSE creature screech
	BehindScream={id='rbxassetid://9125474518',startAt=.52,vol=2.2,speed=.92}, -- PSE creature screech
	JobScream={id='rbxassetid://9125478014',startAt=.14,vol=2.4,speed=.95},    -- PSE spider screech
}
function Scares._scream(slot) local s=Scares.Sounds[slot];if s then return Fear.Cue('kill',{id=s.id,startAt=s.startAt,vol=s.vol,speed=s.speed,exact=true,muffle=false,life=1.7,fadeAfter=.75,fadeTime=.45}) end end
-- THE SQUEEZE: the picture's edges slam dark (the authored MartyJumpscare.Vignette), hold as long as he is there and let go
-- after; a small punch in of the view with it, one jolt, and a little blur only as it lets go. One slow pulse, never a flash.
-- The view is put back exactly: ours is added last in the frame and taken off first in the next one
local FX={dark=.97,slam=.05,go=.55,fov=7,blur=7,jolt=2.4}
local RunS=game:GetService('RunService')
local fxNow=nil
function Scares._fxLevel(f,t) if t<FX.slam then return math.clamp(t/FX.slam,0,1) end;local g=t-FX.slam-f.hold;return g<=0 and 1 or 1-smooth(g/FX.go) end
function Scares._fxEnd()
	local f=fxNow;fxNow=nil;if not f then return end
	RunS:UnbindFromRenderStep('MartyScareFxOff');RunS:UnbindFromRenderStep('MartyScareFx')
	local cam=workspace.CurrentCamera;if cam and f.out and math.abs(cam.FieldOfView-f.out)<1e-3 then cam.FieldOfView-=f.add end
	if f.blurFx then f.blurFx:Destroy() end
	local g=f.gui;if g and g.Parent and not player:GetAttribute('EHCinematic') then
		g.Vignette.Visible=false;local st=g:FindFirstChild('Static')
		if (not g.Black.Visible or g.Black.BackgroundTransparency>.99) and not (st and st.Visible) then g.Enabled=false end
	end
end
function Scares._squeeze(hold)
	Scares._fxEnd();local pg=player and player:FindFirstChild('PlayerGui');if not pg then return end
	local f={t0=os.clock(),hold=hold,gui=pg:FindFirstChild('MartyJumpscare')};fxNow=f
	local still=game:GetService('GuiService').ReducedMotionEnabled
	if not still and Scares._kit and Scares._kit.jolt then pcall(Scares._kit.jolt,FX.jolt) end
	RunS:BindToRenderStep('MartyScareFxOff',Enum.RenderPriority.First.Value,function()
		local cam=workspace.CurrentCamera;if cam and f.out and math.abs(cam.FieldOfView-f.out)<1e-3 then cam.FieldOfView-=f.add end;f.out=nil
	end)
	RunS:BindToRenderStep('MartyScareFx',Enum.RenderPriority.Last.Value+20,function()
		local t=os.clock()-f.t0
		if t>FX.slam+f.hold+FX.go or player:GetAttribute('EHCinematic') then Scares._fxEnd();return end
		local k=Scares._fxLevel(f,t);local g=f.gui
		if g and g:FindFirstChild('Vignette') then g.Enabled=true;g.Vignette.Visible=true;for _,e in g.Vignette:GetChildren() do if e:IsA('Frame') then e.BackgroundTransparency=1-FX.dark*k end end end
		local cam=workspace.CurrentCamera;if cam and not still then f.add=-FX.fov*k;cam.FieldOfView+=f.add;f.out=cam.FieldOfView end
		if t>FX.slam+f.hold then
			if not f.blurFx then f.blurFx=Instance.new('BlurEffect');f.blurFx.Name='MartyScareBlur';f.blurFx.Parent=game:GetService('Lighting') end
			f.blurFx.Size=FX.blur*k
		end
	end)
end
local function stab(at,k,slot,hold)
	k=k or 1
	if SYNC and not witnessed(at) then Fear.Cue('metal',{at=at,vol=1.2*k,speed=.7,near=10,far=120,life=1.8,fadeAfter=.7,fadeTime=.5});return end
	Fear.Duck(.9,.05)
	Scares._scream(slot or 'DoorScream') -- (one voice, nothing else over it)
	Fear.Beat(1.6);Scares._squeeze(hold or .45)
end
-- his face exactly on your eyes, by the shortest turn from wherever the pose left it. extra = a small added turn
local function aim(rig,extra,k)
	local hb=rig.bones.Head;local ax=rig.axes and rig.axes.Head;if not ax then return end
	local W=hb.TransformedWorldCFrame;local from=W:VectorToWorldSpace(-ax.Z)
	local eye=rig.bones.EyeL and (rig.bones.EyeL.TransformedWorldCFrame.Position+rig.bones.EyeR.TransformedWorldCFrame.Position)/2 or W.Position
	local to=(workspace.CurrentCamera.CFrame.Position-eye).Unit
	local a=from:Cross(to);local ang=math.asin(math.clamp(a.Magnitude,0,1));if from:Dot(to)<0 then ang=math.pi-ang end
	ang=math.min(ang,1.25)*(k or 1) -- (never further than a neck goes)
	local turn=a.Magnitude>1e-3 and CFrame.fromAxisAngle(a.Unit,ang) or CFrame.identity
	hb.Transform=hb.Transform*(W:Inverse()*CFrame.new(W.Position)*turn*CFrame.new(-W.Position)*W)*(extra or CFrame.identity)
end
-- (Dec 23) close to, the glow round his eyes read as a pair of round glasses: it is for far off, near you there are only the eyes
local function halo(rig,k) local d=(rig.bones.Head.TransformedWorldCFrame.Position-workspace.CurrentCamera.CFrame.Position).Magnitude;pcall(Rig.Halo,rig,k*math.clamp((d-16)/16,0,1)) end
local function roll(rig,deg) return Rig.Rot(rig,'Head','Z',math.rad(deg)) end
local function spawnQuick()
	local info,side=P.info,P.side
	local toYou=info.n*side
	local spot=info.pos-toYou*Q.inn
	local hidden=Vector3.new(spot.X,info.top+HANG*Q.size+.4,spot.Z)
	local r=root();local face=r and flat(r.Position-hidden) or toYou
	if SYNC or face.Magnitude<.5 or face.Unit:Dot(toYou)<.8 then face=toYou end -- (square enough to the opening that he never leans through the jamb)
	local cfH=CFrame.lookAt(hidden,hidden+face)*CFrame.Angles(0,0,math.pi)
	local rig=newRig(cfH);if not rig then P=nil;return end
	Scares._grow(rig,Q.size);Scares._lamp(rig);alpha(rig,0)
	if not Ledger.Take('door') then if STUDIO then workspace:SetAttribute('BWF4Played','door: ledger already used') end;rig.model:Destroy();P=nil;return end
	D={quick=true,toYou=toYou,pivot=Vector3.new(spot.X,info.top,spot.Z),rig=rig,t=0,hidden=cfH,info=info,side=side,born=os.clock(),rs=math.random()<.5 and -1 or 1}
	P=nil
	Fear.Threat('door',.5,3)
end
-- anybody (not just you) at or past the doorway: every screen decides it from the same bodies
function Scares._past(info,side,lim)
	for _,p in Players:GetPlayers() do
		local r=p.Character and p.Character:FindFirstChild('HumanoidRootPart')
		if r and (r.Position-info.pos).Magnitude<12 and (r.Position-info.pos):Dot(info.n)*side<lim then return true end
	end
	return false
end
-- one steady plain light just in front of his face, so the eyes and the mouth read in the dark doorway
function Scares._lamp(rig)
	local p=Instance.new('Part');p.Name='FaceLight';p.Anchored=true;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false;p.CastShadow=false;p.Transparency=1;p.Size=Vector3.one*.1
	local l=Instance.new('PointLight');l.Color=Color3.fromRGB(226,226,216);l.Brightness=0;l.Range=7;l.Shadows=false;l.Parent=p;p.Parent=rig.model;rig.lamp=l
end
local function dust(at)
	local p=Instance.new('Part');p.Name='MartyDust';p.Anchored=true;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false;p.Transparency=1;p.Size=Vector3.new(1,.1,5);p.CFrame=at;p.Parent=workspace
	local e=Instance.new('ParticleEmitter');e.Texture='rbxasset://textures/particles/smoke_main.dds';e.Color=ColorSequence.new(Color3.fromRGB(96,92,84));e.LightEmission=0;e.LightInfluence=1
	e.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.12),NumberSequenceKeypoint.new(1,.5)});e.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.55),NumberSequenceKeypoint.new(1,1)})
	e.Lifetime=NumberRange.new(.5,.9);e.Speed=NumberRange.new(.5,1.5);e.Acceleration=Vector3.new(0,-9,0);e.EmissionDirection=Enum.NormalId.Bottom;e.SpreadAngle=Vector2.new(20,20);e.Enabled=false;e.Rate=0;e.Parent=p
	e:Emit(12);game:GetService('Debris'):AddItem(p,1.2)
end
-- everything about him at time t, from t alone (Edit mode checks call it too)
local function quickPose(e,t)
	local rig=e.rig;local R=Q.show+.4
	local p0=Q.wrong+Q.peek;local c=p0+Q.fall;local yankAt=e.yankAt or c+Q.hold
	local s=t-c;local drop
	if t<Q.wrong then drop=0
	elseif t<p0 then drop=(.4+Q.tease)*smooth((t-Q.wrong)/(Q.peek*.7))
	elseif s<0 then local u=(t-p0)/Q.fall;local a=.4+Q.tease;drop=a+(R+Q.over-a)*u*u
	else drop=R+Q.over*math.exp(-s/.075)*math.cos(2*math.pi*s/.24) end
	-- the second one: he jerks lower and nearer, and stays there
	local jab=s>0 and smooth((s-Q.lungeAt)/Q.lunge) or 0
	drop+=.45*jab
	local y=t-yankAt
	if y>0 then
		if y<Q.tug then drop=drop+.12*smooth(y/Q.tug) else local u=math.clamp((y-Q.tug)/Q.up,0,1);drop=(drop+.12)*(1-u*u) end
	end
	local on=drop>.05 and y<Q.tug+Q.up
	alpha(rig,on and 1 or 0)
	-- he swings out under the lintel towards you as he comes down, about the top of the doorway
	local cf=e.hidden-Vector3.new(0,drop,0)
	if e.toYou then cf=CFrame.new(e.pivot)*CFrame.fromAxisAngle(e.toYou:Cross(Vector3.yAxis),math.rad(Q.lean*math.clamp(drop/R,0,1.05)+6*jab))*CFrame.new(-e.pivot)*cf end
	if e.toYou and jab>0 then cf=cf+e.toYou*.9*jab end
	place(rig,cf);setPose(rig,'Stand')
	-- (his arms stay where they are when he stands: along his body, so up behind the doorway. Only pressed in a little)
	for i,n in {'LeftUpperArm','RightUpperArm'} do Rig.Nudge(rig,n,Rig.Rot(rig,n,'Z',math.rad(i==1 and Q.tuck or -Q.tuck))) end
	-- his chest and head whip a little as he is caught
	local whip=s>0 and math.exp(-s/.05)*math.cos(2*math.pi*s/.22) or 0
	Rig.Nudge(rig,'UpperTorso',Rig.Rot(rig,'UpperTorso','X',math.rad(7*whip)),Rig.ARMS)
	local w=smooth((s-.02)/.07)
	-- the back of his head first; it snaps round past you and settles on you
	local u=math.clamp(s/Q.snap,0,1);local yaw=Q.away*(1-u*u)-(s>Q.snap and 9*math.exp(-(s-Q.snap)/.03) or 0)
	aim(rig,Rig.Rot(rig,'Head','Y',math.rad(e.rs*yaw))*roll(rig,e.rs*Q.tilt*w)*Rig.Rot(rig,'Head','X',math.rad(9*whip)))
	pcall(Rig.Face,rig,1.08*w)
	if rig.lamp then local hp=rig.bones.Head.TransformedWorldCFrame.Position;rig.lamp.Parent.CFrame=CFrame.new(hp+(workspace.CurrentCamera.CFrame.Position-hp).Unit*1.5+workspace.CurrentCamera.CFrame.RightVector*1.9*e.rs+Vector3.new(0,-1,0));rig.lamp.Brightness=on and 2.1 or 0 end
	Rig.Eyes(rig,on and .9 or 0);halo(rig,on and .7 or 0)
	return y>=Q.tug+Q.up,s,y
end
local function stepQuick(dt)
	local e=D;e.t+=dt
	if e.at then e.t=workspace:GetServerTimeNow()-e.at;if e.t<0 then return end end
	local top=Vector3.new(e.info.pos.X,e.info.top,e.info.pos.Z)-e.info.n*e.side*1.4
	if not e.w then e.w=true
		Fear.Duck(1.4,.05);Fear.Cue('creak',{at=top,vol=.8,speed=1.5,near=6,far=60,life=.5,fadeAfter=.1,fadeTime=.08})
		pcall(GlitchLamp,top);pcall(dust,CFrame.lookAt(top-Vector3.new(0,.3,0),top-Vector3.new(0,.3,0)+e.info.n))
	end
	-- step right in under him and he is gone at once
	if not e.yankAt and e.t<Q.wrong+Q.peek+Q.fall+Q.hold and Scares._past(e.info,e.side,.4) then e.yankAt=e.t end
	local over,s,y=quickPose(e,e.t)
	if s>=0 and not e.hit then e.hit=true;Fear.Cue('thump',{id='rbxassetid://9113523963',at=top,vol=1.6,speed=.7,exact=true,near=14,far=90,life=1}); -- (his weight: the same thump as his steps)
		stab(head(e.rig),1,'DoorScream',Q.hold) end -- (a sound is heard ~.05 s after it is asked for: as the head comes round)
	if y>=Q.tug and not e.gone then e.gone=true;Fear.Cue('whoosh',{at=top,vol=.9,speed=2.1,near=6,far=60,life=.8,fadeAfter=.25,fadeTime=.2}) end
	if over or os.clock()-e.born>4 then e.rig.model:Destroy();D=nil end
end
if QUICK then Scares._spawnQuick=spawnQuick end
Scares._quick={pose=quickPose,Q=Q,aim=aim,stab=stab}

------------------------------------------------------------------ VARIETY (Dec 22, Ryan: 'do not add any more Marty
-- jumpscares on Floor 4 but it's too repetitive... be abstract with the jumpscares')
-- Nothing here is an extra scare. Each run draws a small deck and gives every card in it a version this player has not
-- had this session (remembered through teleports with TeleportService's own per-game setting):
--   door    drop = head down from the top, under a second (always the first run) | tall = a black shape too tall for the doorway, no head;
--           it bends down to find you | back = far in, facing away; it never turns | empty = the hush, a knock over the
--           frame, one crack - and nobody comes
--   behind  turn = one breath behind you; turn round, a blink of him (here now) | shadow = a man's shadow climbs the wall in front of you |
--           breath = only the breath; it stops when you turn and goes on once, further off
--   cross   walk = he crosses the hall (MartyFloor4) | stand = tall, black, back to you in the crossing; gone as his head
--           starts to turn | shadow = a shadow walks along
--           the hall wall ahead of you, footsteps and nobody | steps = footsteps cross and stop half way
--   knock   three = three knocks and the badge swings (MartyFloor4) | inside = somebody breathing in the locker until you
--           come close | swing = the badge is already swinging, no sound
--   chair   face = turned to the door (MartyFloor4) | wall = the chairs have turned their backs | scrape = you hear it move,
--           nothing has
--   peek_*  lean = as before | shape = the same lean, only a black shape with two points for eyes | low = his
--           face at knee height | none = the frame creaks, a breath (Utilities.MartyPeek reads these with Scares.Variant)
-- MartyFloor4's own versions are rested from here without touching it: 'behind' through ScareLedger, the others by
-- hiding what they look for on THIS screen (an attribute or a name on this client's copy).
local VARIETY=true
local DECK={'behind','cross','peek_SupervisorDoor','peek_LockerDoor'} -- DECK_DRAW of these a run, the others rest
local DECK_DRAW=2
local CORE_PEEK=0 -- No second doorway peek during the Floor 4 reboot.
local DETAILS={'knock','chair'} -- one of these a run
local MAX_FAKES=1        -- 'nothing comes' versions a run
local VARS={door={'drop','tall','back','empty'},behind={'turn','shadow','breath'},cross={'walk','stand','shadow','steps'},
	knock={'three','inside','swing'},chair={'face','wall','scrape'},peek={'lean','shape','low','none'}}
local FAKE={empty=true,breath=true,steps=true,scrape=true,none=true}
local FIRST={door='drop'}
local BEND=.8            -- how far the too-tall one bends (his face comes in under the frame)
local TALL=1.42          -- how much bigger than himself the too-tall one is (the doorway is 9 studs, he is then ~10.5)
local SEEN_KEY='BWF4SeenVariants'
local TeleportService=game:GetService('TeleportService')
local CS=game:GetService('CollectionService')
local GlitchFx=require(RS.Game.Shared.Utilities.MartyGlitchFx)
local Pitch=require(RS.Game.Shared.Utilities.SoundPitch)
local STEP='rbxassetid://9120880314' -- the floor's own concrete step (ImmersionConfig)
local EV=nil     -- the one event of ours on screen
local plan=nil   -- [id]=version this run ('off' = resting)
local rest={}    -- what was hidden on this screen, to put back
local forced=nil -- tests: Scares.Force{door='tall'}

local seen=nil
local function memory()
	if seen then return seen end
	local ok,t=pcall(function() return TeleportService:GetTeleportSetting(SEEN_KEY) end)
	seen=(ok and type(t)=='table') and t or {}
	return seen
end
local function draw(id,list,noFake)
	local m=memory();local had=type(m[id])=='table' and m[id] or {}
	if #had==0 and FIRST[id] then m[id]={FIRST[id]};return FIRST[id] end
	local function options(skip) local o={};for _,v in list do if not (noFake and FAKE[v]) and not table.find(skip,v) then table.insert(o,v) end end;return o end
	local o=options(had)
	if #o==0 then had={had[#had]};o=options(had) end -- (every version seen: start again, never the last one twice)
	if #o==0 then o=options({}) end
	local v=#o>0 and o[math.random(1,#o)] or list[1]
	table.insert(had,v);m[id]=had
	return v
end
local lastForce=nil
local function forceStudio()
	local f=STUDIO and workspace:GetAttribute('BWF4Force') or nil
	if type(f)=='string' and f~=lastForce then for k,v in f:gmatch('([%w_]+)=(%w+)') do plan[k]=v end;rest.done={} end
	lastForce=f
end
local function makePlan()
	lastForce=nil
	plan={}
	local fakes=0
	local function give(id,key)
		local list=VARS[key or id];local taken={}
		if key=='peek' then for k,v in plan do if k:sub(1,5)=='peek_' then taken[v]=true end end;list=table.clone(list);for i=#list,1,-1 do if taken[list[i]] then table.remove(list,i) end end end
		local v=draw(id,list,fakes>=MAX_FAKES or (id=='door' and #(memory().door or {})<2))
		if FAKE[v] then fakes+=1 end
		plan[id]=v
	end
	for _,id in DECK do plan[id]='off' end;for _,id in DETAILS do plan[id]='off' end;plan.peek_HallBDoor='off'
	if SYNC then return end -- (the server has the deck)
	give('door')
	local d=table.clone(DECK);for i=#d,2,-1 do local j=math.random(1,i);d[i],d[j]=d[j],d[i] end
	for i=1,DECK_DRAW do give(d[i],d[i]:sub(1,5)=='peek_' and 'peek' or nil) end
	if math.random()<CORE_PEEK then give('peek_HallBDoor','peek') end
	give(DETAILS[math.random(1,#DETAILS)])
	-- (Studio only) workspace attribute BWF4Force='door=tall,cross=shadow' picks versions by hand
	forceStudio()
	if forced then for k,v in forced do plan[k]=v end end
	pcall(function() TeleportService:SetTeleportSetting(SEEN_KEY,memory()) end)
end
function Scares.Variant(id) if not VARIETY then return nil end;return plan and plan[id] end
function Scares.Plan() return plan end
function Scares.Force(t) forced=t;if plan then for k,v in t or {} do plan[k]=v end end end

local function mfOf(floor) return floor:FindFirstChild('MartyF4') end
-- rest MartyFloor4's own version of a card on this screen (looked at once a second: the floor streams in)
local function hush(floor)
	if not Ledger.Used('behind') and not rest.behind then rest.behind=true;Ledger.Take('behind') end
	local mf=mfOf(floor)
	local list=mf and mf:FindFirstChild('Crossings')
	if list then
		rest.cross=rest.cross or {}
		for _,c in list:GetChildren() do
			local to=c:GetAttribute('To')
			if typeof(to)=='Vector3' then
				-- (the floor plays 150 studs above where To was written: without this he never crossed at all)
				if math.abs(to.Y-c.Position.Y)>1 then to=Vector3.new(to.X,c.Position.Y,to.Z);c:SetAttribute('To',to) end
				rest.cross[c.Name]={from=c.Position,to=to}
				if plan.cross~='walk' then c:SetAttribute('To',nil) end
			end
		end
	end
	if SYNC and floor:GetAttribute('F4Feed')=='empty' then -- (MartyFloor4's camera picture, with him in it, rests this run: see feedEmpty)
		local cc=mf and mf:FindFirstChild('CCTV');local w=cc and cc:FindFirstChild('WallSpot');if w then w.Name='WallSpotRest' end
	end
	if plan.knock~='three' then
		local cl=mf and mf:FindFirstChild('Clues');local b=cl and cl:FindFirstChild('MartyBadge')
		if b then b.Name='MartyBadgeRest';rest.badge=b end
	end
	if plan.chair~='face' then
		local dr=floor:FindFirstChild('Dressing');local br=dr and dr:FindFirstChild('BreakRoom')
		if br then for _,x in br:GetChildren() do if x:GetAttribute('MartyMoved') then x:SetAttribute('MartyMoved',nil);rest.chair=x end end end
	end
end

------------------------------------------------------------------ shared pieces
local function ground(floor,p)
	local rp=RaycastParams.new();rp.FilterType=Enum.RaycastFilterType.Include;rp.FilterDescendantsInstances={floor:FindFirstChild('Architecture') or floor}
	local h=workspace:Raycast(p+Vector3.new(0,3,0),Vector3.new(0,-8,0),rp);return h and h.Position or p
end
local function clearTo(p,ignore)
	local rp=RaycastParams.new();rp.FilterType=Enum.RaycastFilterType.Exclude;rp.FilterDescendantsInstances={player.Character,workspace.CurrentCamera,ignore};rp.RespectCanCollide=true
	local o=workspace.CurrentCamera.CFrame.Position;local h=workspace:Raycast(o,p-o,rp);return not h or (h.Position-p).Magnitude<1
end
local function footstep(at,vol,speed)
	local a=Instance.new('Attachment');a.WorldPosition=at;a.Parent=workspace.Terrain
	local f=Instance.new('Sound');f.SoundId=STEP;f.Volume=vol;f.PlaybackSpeed=Pitch.Get(speed);f.RollOffMode=Enum.RollOffMode.InverseTapered;f.RollOffMinDistance=6;f.RollOffMaxDistance=90;f.Parent=a;f:Play()
	task.delay(1.6,function() a:Destroy() end)
end
-- a bigger him: the model and every baked pose, about his feet
local function grow(rig,k)
	local base=rig.feet:Inverse()*rig.base
	rig.model:ScaleTo(rig.model:GetScale()*k)
	for _,t in rig.tf do for n,c in t do t[n]=CFrame.new(c.Position*k)*c.Rotation end end
	rig.base=rig.feet*(CFrame.new(base.Position*k)*base.Rotation)
	if rig.fp then -- (his face bones too, or the skin tears round the mouth)
		for n,c in rig.fp.rest do rig.fp.rest[n]=CFrame.new(c.Position*k)*c.Rotation end
		for _,t in rig.fp.poses do for n,c in t do t[n]=CFrame.new(c.Position*k)*c.Rotation end end
	end
	rig.k=(rig.k or 1)*k
	place(rig,rig.cf)
end
-- only a shape: flat black, whatever light falls on him
local function shape(rig)
	local h=Instance.new('Highlight');h.Name='MartyShape';h.FillColor=Color3.fromRGB(4,4,5);h.OutlineColor=h.FillColor;h.FillTransparency=0;h.OutlineTransparency=0
	h.DepthMode=Enum.HighlightDepthMode.Occluded;h.Adornee=rig.model;h.Parent=rig.model;return h
end
local function lerpPose(rig,a,b,u) local A,B=rig.tf[a],rig.tf[b];for _,n in Order do rig.bones[n].Transform=A[n]:Lerp(B[n],u) end end
local function vanish(rig,quiet) return GlitchFx.Vanish(rig,{quiet=quiet,len=.28,setAlpha=function(k) rig.alpha=nil;alpha(rig,k) end}) end
-- a man's shadow on one flat surface (cf looks out of the surface, its up is where his head points): his own outline, all
-- black, drawn by a viewport picture of him. set(k,size,shift): how dark 0..1, how big, how far sideways
local SHADOW_DARK=.72
local function shadowOn(cf,w,h,pose)
	local rig=Rig.Build(CFrame.new(),Poses.Poses);if not rig then return nil end
	local p=Instance.new('Part');p.Name='MartyShadowOnly';p.Anchored=true;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false;p.CastShadow=false;p.Transparency=1
	p.Size=Vector3.new(w,h,.05);p.CFrame=cf;p.Parent=workspace
	local g=Instance.new('SurfaceGui');g.Name='MartyShadowPicture';g.Adornee=p;g.Face=Enum.NormalId.Front;g.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud;g.PixelsPerStud=30;g.LightInfluence=0;g.ResetOnSpawn=false
	local v=Instance.new('ViewportFrame');v.BackgroundTransparency=1;v.AnchorPoint=Vector2.new(.5,1);v.Position=UDim2.fromScale(.5,1);v.Size=UDim2.fromScale(1,1)
	v.ImageColor3=Color3.new(0,0,0);v.Ambient=Color3.new(0,0,0);v.LightColor=Color3.new(0,0,0);v.ImageTransparency=1;v.Parent=g
	local wm=Instance.new('WorldModel');wm.Parent=v
	for _,x in rig.model:GetDescendants() do if x:IsA('SurfaceAppearance') or x:IsA('Light') or x.Name=='EyeGlow' or x.Name=='FaceCards' then x:Destroy() end end
	rig.model.Parent=wm;setPose(rig,pose or 'Stand')
	local c=Instance.new('Camera');c.FieldOfView=6;local tall=7.9;local dist=tall/2/math.tan(math.rad(3))
	c.CFrame=CFrame.lookAt(Vector3.new(0,tall/2-.15,-dist),Vector3.new(0,tall/2-.15,0));c.Parent=v;v.CurrentCamera=c
	g.Parent=(player and player:FindFirstChild('PlayerGui')) or game:GetService('StarterGui')
	p.Destroying:Connect(function() g:Destroy() end)
	return {part=p,rig=rig,set=function(k,size,shift)
		v.ImageTransparency=1-SHADOW_DARK*math.clamp(k,0,1)
		if size then v.Size=UDim2.fromScale(size,size) end;if shift then v.Position=UDim2.fromScale(.5+shift,1) end
	end}
end
Scares._shadowOn,Scares._grow,Scares._shape,Scares._newRig,Scares._place,Scares._lerp=shadowOn,grow,shape,newRig,place,lerpPose -- (Edit mode checks)
local function start(e) e.t=0;EV=e;return e end
local function finish() local e=EV;EV=nil;if e then if e.stop then pcall(e.stop) end;if e.glitch then e.glitch:Finish() end;if e.fx and not e.fx.done then e.fx:Finish() end;if e.rig and e.rig.model.Parent then e.rig.model:Destroy() end;if e.sh and e.sh.part.Parent then e.sh.part:Destroy() end end end

------------------------------------------------------------------ door: tall / back / empty
local function doorVariant(kind)
	local info,side=P.info,P.side;P=nil
	if not Ledger.Take('door') then return end
	Fear.Duck(5,.1);Fear.Threat('door',.6,5)
	local floorY=info.top-info.size.Y
	local toYou=info.n*side
	if kind=='empty' then
		local top=Vector3.new(info.pos.X,info.top+.6,info.pos.Z)-toYou*1.5
		start({step=function(e)
			if e.t>.25 and not e.a then e.a=true;pcall(GlitchLamp,top);Fear.Cue('thump',{at=top,vol=.8,speed=.7,near=6,far=70,life=2}) end
			if e.t>.95 and not e.b then e.b=true;Fear.Cue('crunch',{at=top,vol=.9,speed=.7,near=5,far=70,life=2}) end
			return e.t>2.2
		end})
		return
	end
	local deep=kind=='tall' and 3.4 or 8
	local spot=Vector3.new(info.pos.X,floorY,info.pos.Z)-toYou*deep
	local rig=newRig(CFrame.lookAt(spot,spot+(kind=='tall' and toYou or -toYou)));if not rig then return end
	shape(rig)
	if kind=='tall' then grow(rig,TALL) end
	setPose(rig,'Stand')
	local e=start({rig=rig,info=info,side=side,fx=GlitchFx.Appear(rig,{stay=true,gather=.14,unfold=.12,len=.3,setAlpha=function(k) alpha(rig,k) end})})
	local function near() if SYNC then return Scares._past(info,side,kind=='tall' and 2.2 or 1) end;local r=root();return r and (r.Position-info.pos):Dot(toYou)<(kind=='tall' and 2.2 or 1) end
	local function leave(loud) if not e.going then e.going=true;if e.glitch then e.glitch:Finish();e.glitch=nil end
		if loud then stab(head(rig),.8) end;e.fx=vanish(rig,loud) end end
	if kind=='tall' then
		-- a chest and two arms in the doorway. A crack. Then it bends, and the face comes down under the frame
		e.step=function(e,dt)
			if e.going then return e.fx:Step(dt) end
			if not e.fx.done then e.fx:Step(dt) end
			if near() then leave(false);return false end
			local u=smooth((e.t-.42)/.34)
			if e.t>.4 and not e.c1 then e.c1=true;crack(head(rig),false) end
			lerpPose(rig,'Stand','Loom1',u*BEND)
			if u>.3 then aim(rig,roll(rig,-10*smooth((e.t-.8)/.16)),smooth((u-.3)/.7));pcall(Rig.Halo,rig,smooth((u-.55)/.35)) end
			if e.t>.74 and not e.hit then e.hit=true;stab(head(rig),1,'DoorScream',.4) end
			if e.t>1.1 then leave(false) end
			return false
		end
	else
		-- far in, his back to you, a black shape. Look long enough and the picture of him starts to slip. He never turns
		e.step=function(e,dt)
			if e.going then return e.fx:Step(dt) end
			if not e.fx.done then e.fx:Step(dt);return false end
			setPose(rig,'Stand')
			if e.at then e.look=math.max(0,e.t-.35) elseif inView(spot+Vector3.new(0,5,0),.9) then e.look=(e.look or 0)+dt end
			if (e.look or 0)>.4 then
				if not e.glitch then e.glitch=GlitchFx.Glitch(rig,{});Fear.Cue('static',{at=head(rig),vol=.45,near=5,far=60,life=1.2,fadeAfter=.7,fadeTime=.2}) end
				lerpPose(rig,'Stand','Tilt',smooth(((e.look or 0)-.4)/.3))
				e.glitch:Step(dt,rig.cf*rig.feet:Inverse()*rig.base)
			end
			if (e.look or 0)>.75 or e.t>5 or near() then leave(false) end
			return false
		end
	end
end

Scares._door=doorVariant

------------------------------------------------------------------ behind you: shadow / breath
local B={still=0}
local BACK,BACK_ROOM=4.6,6       -- studs behind you he stands, and the clear room needed there
local BACK_WAIT=2.5             -- s for you to turn round
local BACK_SHOW=.36             -- s he is there before he goes (+ .28 s of going)
local BACK_NEAR=2.8             -- closer than this he is simply gone: he is never in your face or behind your eyes
local function behindReady(floor,dt)
	-- (Dec 22 n) never while a job window is up: your view is frozen then and you could not turn round. It comes in the few
	-- seconds after you have closed one (or when you simply stand about)
	if player:GetAttribute('EHLoreOpen')==true or player:GetAttribute('EHL4Task')~=nil or player:GetAttribute('EHActiveInteraction')~=nil or player:GetAttribute('EHInVent')~=nil then B.closed=os.clock();B.still=0;return false end
	if floor:GetAttribute('Stage')~='Jobs' or floor:GetAttribute('BlackoutAt') then return false end
	local opened=floor:GetAttribute('ServerDoorOpenAt');local r=root();if type(opened)~='number' or not r then return false end
	local since=os.clock()-(B.closed or -99);local job=since>.8 and since<9
	if workspace:GetServerTimeNow()-opened<(job and 45 or 120) then return false end -- (never in the first moments)
	for i=1,5 do local h=floor:FindFirstChild('BreakerHit'..i,true);if h and h:IsA('BasePart') and (h.Position-r.Position).Magnitude<10 then return false end end
	local pos,st=floor:GetAttribute('MartyPos'),floor:GetAttribute('MartyState')
	if typeof(pos)=='Vector3' and st~='Hidden' and st~='Gone' and (pos-r.Position).Magnitude<30 then return false end
	if r.AssemblyLinearVelocity.Magnitude<3 then B.still+=dt else B.still=math.max(0,B.still-dt*3) end
	return B.still>(job and .5 or 4) and Ledger.Ready('f4_behind',player)
end
local function facing() local l=flat(workspace.CurrentCamera.CFrame.LookVector);return l.Magnitude>.1 and l.Unit or Vector3.new(0,0,-1) end
-- a flat, empty stretch of wall in front of you, 5-14 studs off: the shadow lands there
local function wallAhead(floor)
	local cam=workspace.CurrentCamera;local o=cam.CFrame.Position
	local rp=RaycastParams.new();rp.FilterType=Enum.RaycastFilterType.Exclude;rp.FilterDescendantsInstances={player.Character,cam}
	for _,a in {0,-22,22,-42,42} do
		local dir=CFrame.Angles(0,math.rad(a),0):VectorToWorldSpace(facing())
		local h=workspace:Raycast(o,dir*15,rp)
		if h and h.Distance>4.5 and math.abs(h.Normal.Y)<.1 then
			local n=h.Normal;local rt=Vector3.yAxis:Cross(n).Unit;local ok=true
			for _,q in {{-1.6,0},{1.6,0},{0,2.6},{-1.4,2},{1.4,2},{0,-1.8}} do
				local p=h.Position+n*1.2+rt*q[1]+Vector3.new(0,q[2],0)
				local h2=workspace:Raycast(p,-n*2.4,rp);if not h2 or math.abs((h2.Position-h.Position):Dot(n))>.35 then ok=false;break end
			end
			if ok then return h.Position,n end
		end
	end
	return nil
end
-- room for him behind you: (his feet, the way back) or nil
function Scares._backRoom(floor)
	local r=root();local bk=-facing();local rp=RaycastParams.new();rp.FilterType=Enum.RaycastFilterType.Exclude;rp.FilterDescendantsInstances={player.Character,workspace.CurrentCamera}
	local rt=bk:Cross(Vector3.yAxis)
	for _,o in {{0,-1.5},{0,2},{1.1,.5},{-1.1,.5}} do if workspace:Raycast(r.Position+Vector3.new(0,o[2],0)+rt*o[1],bk*BACK_ROOM,rp) then return nil end end
	local feet=ground(floor,r.Position+bk*BACK)
	if math.abs(feet.Y-ground(floor,r.Position).Y)>.6 then return nil end
	return feet,bk
end
local function behindStart(floor,kind)
	local from=facing();local ear=math.random()<.5 and -1 or 1
	if kind=='turn' then
		-- (Dec 22 n, Ryan: 'too long, and I got teleported behind him, I was so confused') The old one (MartyFloor4) stood 2.4
		-- studs off and lurched 1.3 at you as you turned: his head went THROUGH your view and you looked at him from behind.
		-- Now: one breath behind you. He stands 4.6 studs back and never takes a step; nothing touches you, your view or
		-- your mouse. Turn round yourself: he is there for a blink (~.65 s, one hit) and gone. Don't turn: it ends quietly.
		local feet,bk=Scares._backRoom(floor);if not feet then return end
		local rig=newRig(CFrame.lookAt(feet,feet-bk));if not rig then return end
		Scares._lamp(rig);alpha(rig,0);setPose(rig,'Stand')
		Ledger.Note('f4_behind');Fear.Duck(2.4,.08);Fear.Threat('behind',.6,3)
		start({rig=rig,step=function(e,dt)
			if e.going then return e.fx:Step(dt) end
			if not e.b then e.b=true;Fear.Cue('exhale',{at=feet+Vector3.new(0,6,0)-bk*1.6,vol=1.1,near=3,far=24,muffle=false,life=2.4,fadeAfter=1.4,fadeTime=.6}) end
			local rr=root();if not rr then return true end
			local d=flat(rr.Position-feet).Magnitude
			local cam=workspace.CurrentCamera;local hp=feet+Vector3.new(0,6.3,0)
			if not e.seen then
				if e.t>BACK_WAIT or d<BACK_NEAR or d>10 or player:GetAttribute('EHLoreOpen')==true then return true end -- (never seen: he was never there)
				if e.t>.35 and cam.CFrame.LookVector:Dot((hp-cam.CFrame.Position).Unit)>.76 then e.seen=e.t;stab(hp,1,'BehindScream',BACK_SHOW) end
				if not e.seen then return false end
			end
			local s=e.t-e.seen;alpha(rig,1);setPose(rig,'Stand')
			local w=smooth((s-.08)/.16)
			aim(rig,roll(rig,(e.rs or 1)*12*w));pcall(Rig.Face,rig,1*w);Rig.Eyes(rig,.9)
			local lp=rig.bones.Head.TransformedWorldCFrame.Position;rig.lamp.Parent.CFrame=CFrame.new(lp+(cam.CFrame.Position-lp).Unit*1.6+cam.CFrame.RightVector*1.1+Vector3.new(0,.5,0));rig.lamp.Brightness=e.going and 0 or 1.2
			if s>BACK_SHOW or d<BACK_NEAR then e.going=true;rig.lamp.Brightness=0;e.fx=vanish(rig,true) end
			return false
		end})
		if EV then EV.rs=math.random()<.5 and -1 or 1 end
		return
	end
	if kind=='shadow' then
		local at,n=wallAhead(floor);if not at then return end
		local fy=ground(floor,root().Position).Y
		local sh=shadowOn(CFrame.lookAt(Vector3.new(at.X,fy+4.6,at.Z)+n*.07,Vector3.new(at.X,fy+4.6,at.Z)+n),7.4,9.2,'Behind');if not sh then return end
		Ledger.Note('f4_behind');Fear.Duck(5,.15);Fear.Threat('behind',.7,6)
		start({sh=sh,step=function(e,dt)
			-- it comes up the wall as if he were walking up behind you: small and faint, then bigger than you are
			local u=smooth(e.t/1.3);local s=.62+.46*u
			if e.t>.9 and not e.a then e.a=true;Fear.Ear('exhale',ear,{vol=1,life=3}) end
			if not e.go and (e.t>2.3 or facing():Dot(from)<.3) then e.go=e.t;Fear.Cue('whoosh',{at=sh.part.Position,vol=.6,speed=1.7,near=5,far=30,life=1.5,fadeAfter=.6,fadeTime=.3}) end
			local k,shift=u,0
			if e.go then
				-- gone sideways off the wall, thinning
				local g=math.clamp((e.t-e.go)/.24,0,1)
				shift=ear*.9*g*g;k*=1-g*g
				if g>=1 then return true end
			end
			sh.set(k,s,shift)
			return false
		end})
		return
	end
	Ledger.Note('f4_behind');Fear.Duck(6,.15)
	Fear.Ear('exhale',ear,{vol=1,life=3})
	start({step=function(e)
		if e.t>2.4 and not e.a and not e.off then e.a=true;e.s=Fear.Ear('exhale',ear,{vol=.9,life=3,speed=.9}) end
		if not e.off and facing():Dot(from)<-.2 then
			-- you turned: it stops dead. Nobody. Three seconds later it goes on, once, further away
			e.off=e.t;if e.s and e.s.Parent then e.s:Stop() end
			e.at=root() and root().Position-facing()*14+Vector3.new(0,2,0)
		end
		if e.off and e.t-e.off>2.2 and not e.b then e.b=true;if e.at then Fear.Cue('exhale',{at=e.at,vol=.8,speed=.85,near=5,far=40,life=3}) end end
		return e.t>5 or (e.off and e.t-e.off>4)
	end})
end

------------------------------------------------------------------ the hall: stand / shadow / steps
-- a bare stretch of the hall's side wall ahead of you: a man's shadow walks along it, away from you. Nobody casts it
local WALK_FROM,WALK_TO=8,18
local function wallWalk(floor)
	local r=root();local o=r.Position+Vector3.new(0,1.5,0);local look=facing()
	if math.abs(look.X)<.9 then return false end
	local d=Vector3.new(math.sign(look.X),0,0)
	local rp=RaycastParams.new();rp.FilterType=Enum.RaycastFilterType.Exclude;rp.FilterDescendantsInstances={player.Character,workspace.CurrentCamera}
	for _,sz in (math.random()<.5 and {-1,1} or {1,-1}) do
		local z,ok=nil,true
		for x=WALK_FROM-2,WALK_TO+2,2 do
			for _,y in {1,3} do
				local h=workspace:Raycast(o+d*x+Vector3.new(0,y,0),Vector3.new(0,0,sz*12),rp)
				if not h or math.abs(h.Normal.Z)<.9 or (z and math.abs(h.Position.Z-z)>.6) then ok=false;break end
				z=z or h.Position.Z
			end
			if not ok then break end
		end
		if ok and Ledger.Ready('f4_cross',player) then
			local fy=ground(floor,r.Position).Y;local n=Vector3.new(0,0,-sz)
			local function lay(x) local p=Vector3.new(o.X+d.X*x,fy+4.7,z)+n*.12;return CFrame.lookAt(p,p+n) end
			local sh=shadowOn(lay(WALK_FROM),7.4,9.4,'W1');if not sh then return true end
			Ledger.Note('f4_cross');Fear.Duck(5,.3);Fear.Threat('cross',.5,5)
			start({sh=sh,step=function(e)
				local dist=e.t*3.6;local len=WALK_TO-WALK_FROM
				if dist<len and math.floor(dist/2.6)~=e.n then e.n=math.floor(dist/2.6);footstep(Vector3.new(o.X+d.X*(WALK_FROM+dist),fy,z-sz*1.5),.62,.68) end
				sh.part.CFrame=lay(WALK_FROM+math.min(dist,len));sh.set(smooth(dist/3)*smooth((len-dist)/3))
				local ph=(dist/5.16)%1*8;local i=math.floor(ph);lerpPose(sh.rig,'W'..(i+1),'W'..((i+1)%8+1),ph-i)
				return dist>=len
			end})
			return true
		end
	end
	return false
end
local function crossStart(floor,kind)
	local opened=floor:GetAttribute('ServerDoorOpenAt')
	if floor:GetAttribute('Stage')~='Jobs' or floor:GetAttribute('BlackoutAt') or type(opened)~='number' or workspace:GetServerTimeNow()-opened<50 then return false end
	local r=root();local cam=workspace.CurrentCamera;if not r or not rest.cross then return false end
	if kind=='shadow' then
		-- (in either long hall, away from its ends)
		for _,c in rest.cross do local z=(c.from.Z+c.to.Z)/2;if math.abs(r.Position.Z-z)<7 and math.abs(r.Position.X)>16 and math.abs(r.Position.X)<84 then return wallWalk(floor) end end
		return false
	end
	for _,c in rest.cross do
		local mid=(c.from+c.to)/2;local d=mid+Vector3.new(0,4,0)-cam.CFrame.Position
		if math.abs(r.Position.Z-mid.Z)<7 and math.abs(r.Position.X)>26 and math.abs(r.Position.X)<84 and cam.CFrame.LookVector:Dot(d.Unit)>.9 and d.Magnitude<70 and clearTo(mid+Vector3.new(0,5,0)) and Ledger.Ready('f4_cross',player) then
			local from,to=ground(floor,c.from),ground(floor,c.to);local len=(to-from).Magnitude;local dir=(to-from).Unit
			local away=flat(mid-cam.CFrame.Position).Unit
			Ledger.Note('f4_cross')
			if kind=='stand' then
				local at=ground(floor,mid);local rig=newRig(CFrame.lookAt(at,at+away));if not rig then return true end
				shape(rig);grow(rig,1.22);setPose(rig,'Stand');Fear.Duck(4,.2);Fear.Threat('cross',.55,6)
				start({rig=rig,fx=GlitchFx.Appear(rig,{stay=true,gather=.14,unfold=.12,len=.3,setAlpha=function(k) alpha(rig,k) end}),step=function(e,dt)
					if e.going then return e.fx:Step(dt) end
					if not e.fx.done then e.fx:Step(dt);return false end
					setPose(rig,'Stand')
					local rr=root();local close=rr and flat(rr.Position-at).Magnitude<20
					if inView(at+Vector3.new(0,6,0),.94) then e.look=(e.look or 0)+dt end
					-- his head begins to come round. You never see the end of it
					local u=math.clamp(((e.look or 0)-.5)/.4,0,1)
					if u>0 then if not e.c then e.c=true;crack(head(rig),true) end;turnYaw(rig,70*u*u) end
					if u>=1 or close or e.t>6 then e.going=true;e.fx=vanish(rig,false) end
					return false
				end})
			else
				Fear.Duck(6,.12)
				start({step=function(e)
					local dist=e.t*3.4;local stop=len*.5
					if dist<stop and math.floor(dist/2.6)~=e.n then e.n=math.floor(dist/2.6);footstep(from+dir*dist,.62,.68) end
					return dist>stop+9
				end})
			end
			return true
		end
	end
	return false
end

------------------------------------------------------------------ the locker: breath / swing. The chairs: wall / scrape
local function knockStart(floor,kind,told)
	local b=rest.badge;local r=root()
	if not b or not b.Parent or not r or floor:GetAttribute('Stage')~='Jobs' or floor:GetAttribute('BlackoutAt') then return false end
	local rp=r.Position;if not told and not (rp.X>24 and rp.X<56 and rp.Z>-119 and rp.Z<-104 and (rp-b.Position).Magnitude<14) then return false end
	Ledger.Hook('f4_knock')
	local at=b.Position+Vector3.new(-.6,.6,.9)
	if kind=='inside' then
		start({soft=true,step=function(e)
			local rr=root();local d=rr and (rr.Position-at).Magnitude or 99
			if d<6.5 and not e.off then e.off=e.t;if e.s and e.s.Parent then Fear.FadeOut(e.s,.08) end;task.delay(1.1,function() Fear.Cue('knock',{at=at,vol=.7,speed=.8,near=4,far=30,life=2}) end) end
			if not e.off and e.t>=(e.nx or .4) then e.nx=e.t+3.4;e.s=Fear.Cue('exhale',{at=at,vol=.75,speed=.82,near=3,far=26,life=3}) end
			return (e.off and e.t-e.off>2) or e.t>14
		end})
	else
		local hook=b.Position+Vector3.new(0,1.1,0);local parts={[b]=b.CFrame};for _,d in b:GetDescendants() do if d:IsA('BasePart') then parts[d]=d.CFrame end end
		start({soft=true,step=function(e)
			local a=.34*math.exp(-e.t/3.2)*math.cos(e.t*4.6);local pv=CFrame.new(hook)*CFrame.Angles(0,0,a)*CFrame.new(-hook)
			local over=e.t>12
			for p,c in parts do if p.Parent then p.CFrame=over and c or pv*c end end
			return over
		end})
	end
	return true
end
local C={}
local function chairWatch(floor,kind)
	local c=rest.chair;local r=root();if not c or not c.Parent or not r then return false end
	local p=r.Position;local inRoom=p.X>89 and p.X<121 and p.Z>-137 and p.Z<-104
	if not C.seen then C.seen=inRoom and floor:GetAttribute('Stage')=='Jobs';return false end
	if inRoom then C.away=nil;return false end
	C.away=C.away or os.clock()
	if os.clock()-C.away<8 then return false end
	local at=c:GetPivot().Position
	if kind=='scrape' then
		if flat(p-at).Magnitude>60 then return false end
		Fear.Cue('scrape',{at=at,vol=.9,speed=.8,near=8,far=80,life=2.4,fadeAfter=1.2,fadeTime=.5});Ledger.Hook('f4_chair');return true
	end
	local cam=workspace.CurrentCamera;local d=at-cam.CFrame.Position
	if d.Magnitude<70 and cam.CFrame.LookVector:Dot(d.Unit)>.3 then return false end
	-- every chair that has the room for it now has its back to the door
	local door=Vector3.new(88,0,-128)
	for _,x in c.Parent:GetChildren() do
		if x.Name==c.Name and x:IsA('Model') and (kind~='face' or x==c) then
			local old=x:GetPivot();local q=old.Position
			x:PivotTo(CFrame.lookAt(q,Vector3.new(door.X,q.Y,door.Z))*CFrame.Angles(0,kind=='face' and math.pi or 0,0)) -- (face = the one chair, its seat to the door)
			local cf,size=x:GetBoundingBox()
			local op=OverlapParams.new();op.FilterType=Enum.RaycastFilterType.Exclude;op.FilterDescendantsInstances={x}
			for _,o in workspace:GetPartBoundsInBox(cf+Vector3.new(0,.3,0),size-Vector3.new(.3,.6,.3),op) do if o.Transparency<.95 then x:PivotTo(old);break end end
		end
	end
	Ledger.Hook('f4_chair');return true
end

local function evStep(dt)
	-- (Dec 23) a stamped one runs on the server's clock, wherever this screen's frames fall
	if EV.at then local t=workspace:GetServerTimeNow()-EV.at;if t<0 then return end;dt=math.max(0,t-EV.t);EV.t=t else EV.t+=dt end
	local ok,over=pcall(EV.step,EV,dt)
	if not ok then warn('[MartyF4Scares] '..tostring(over)) end
	if not ok or over then finish() end
end
------------------------------------------------------------------ SYNC (Dec 23, Ryan: 'when he scares from the door it should
-- be on the server so everyone sees it at the same exact time'; 'it shouldn't just be Marty's shadow, and pace his scares')
-- The server (GameServer.Floors.F4ScareSync) draws the run, spaces it out and stamps {id, kind, at}; this module only says
-- 'I am in the right place and looking' (ask) and plays what it is told from that clock. `at` is a little ahead, so every
-- screen starts on the same frame; a late one starts in the right place, and past LATE it is skipped.
-- Signs that are not him: lights (the hall's lamps die one by one towards you), phone (rings once), prints (wet steps that
-- end mid-floor), chair, knock, steps (nobody), and CAM 02 showing the room you are standing in, without you.
local LATE=.6
local LATE_BIG=3
local WALK_SPEED=5.2     -- studs a second across the hall
local LAMP_GAP,LAMP_FADE,LAMP_DARK,LAMP_BACK=.45,.3,2.2,1.4 -- (smooth, and never more than 2.3 lamps a second)
local RING='rbxassetid://9117304246' -- PSE 'Phone Ring 1920s Hand Crank Rattly Buzz 2'
local Http=game:GetService('HttpService')
local SY={armed={}}
local function clock() return workspace:GetServerTimeNow() end
local function v3(a) return Vector3.new(a[1],a[2],a[3]) end
local function peekM() return require(RS.Game.Shared.Utilities.MartyPeek) end
local function send(...)
	local net=RS.Game:FindFirstChild('Network');local r=net and net:FindFirstChild('F4ScareReady');if r then r:FireServer(...) end
end
local function ask(id) local t=os.clock();if t-(SY.askAt or 0)<.15 then return end;SY.askAt=t;send(id) end
Scares._ask=ask
local function sound(id,at,vol,speed,far)
	local a=Instance.new('Attachment');a.WorldPosition=at;a.Parent=workspace.Terrain
	local s=Instance.new('Sound');s.SoundId=id;s.Volume=vol;s.PlaybackSpeed=speed;s.RollOffMode=Enum.RollOffMode.InverseTapered;s.RollOffMinDistance=9;s.RollOffMaxDistance=far or 110;s.Parent=a;s:Play()
	return s,a
end
local PLAY={}
PLAY.door=function(floor,ev)
	P={info={pos=v3(ev.p),n=v3(ev.d),top=ev.top,size=Vector3.new(1,ev.h,8)},side=ev.side}
	if ev.kind=='drop' then Scares._spawnQuick() else Scares._door(ev.kind) end
	P=nil
	pcall(function() local m=memory();m.door=type(m.door)=='table' and m.door or {};if not table.find(m.door,ev.kind) then table.insert(m.door,ev.kind) end;TeleportService:SetTeleportSetting(SEEN_KEY,m) end)
end
PLAY.cross=function(floor,ev)
	local from,to=ground(floor,v3(ev.a)),ground(floor,v3(ev.b));to=Vector3.new(to.X,from.Y,to.Z)
	local len=(to-from).Magnitude;local dir=(to-from).Unit;local look=v3(ev.l)
	Ledger.Note('f4_cross')
	if ev.kind=='steps' then
		Fear.Duck(5,.12)
		start({step=function(e)
			local dist=e.t*3.4;local stop=len*.5
			if dist<stop and math.floor(dist/2.6)~=e.n then e.n=math.floor(dist/2.6);footstep(from+dir*dist,.62,.68) end
			return dist>stop+6
		end})
	elseif ev.kind=='stand' then
		local at=(from+to)/2;local rig=newRig(CFrame.lookAt(at,at+flat(at-look).Unit));if not rig then return end
		shape(rig);grow(rig,1.22);setPose(rig,'Stand');Fear.Duck(3,.2);Fear.Threat('cross',.55,4)
		start({rig=rig,fx=GlitchFx.Appear(rig,{stay=true,gather=.14,unfold=.12,len=.3,setAlpha=function(k) alpha(rig,k) end}),step=function(e,dt)
			if e.going then return e.fx:Step(dt) end
			if not e.fx.done then e.fx:Step(dt);return false end
			setPose(rig,'Stand')
			local u=math.clamp((e.t-1)/.4,0,1)
			if u>0 then if not e.c then e.c=true;crack(head(rig),false) end;turnYaw(rig,70*u*u) end
			if u>=1 then e.going=true;e.fx=vanish(rig,false) end
			return false
		end})
	else
		-- he walks from one doorway to the other, in his own colours, and looks at whoever saw him as he goes
		local cf0=CFrame.lookAt(from,to);local rig=newRig(cf0);if not rig then return end
		alpha(rig,0);Fear.Duck(4,.2);Fear.Threat('cross',.5,4)
		start({rig=rig,step=function(e)
			local dist=e.t*WALK_SPEED;if dist>=len then return true end
			alpha(rig,1);place(rig,cf0+dir*dist)
			local ph=(dist/5.165)%1*8;local i=math.floor(ph);lerpPose(rig,'W'..(i+1),'W'..((i+1)%8+1),ph-i)
			local u=dist/len;local k=smooth((u-.3)/.16)*(1-smooth((u-.8)/.12))
			if k>.001 then
				local hb=rig.bones.Head;local W=hb.TransformedWorldCFrame;local l=flat(look-W.Position).Unit
				local yaw=math.clamp(math.atan2(dir:Cross(l).Y,dir:Dot(l)),-1.35,1.35)*k
				hb.Transform=hb.Transform*(W:Inverse()*CFrame.new(W.Position)*CFrame.Angles(0,yaw,0)*CFrame.new(-W.Position)*W)
			end
			Rig.Eyes(rig,.35*k)
			local n=math.floor(dist/2.58);if n~=e.n then e.n=n;footstep(from+dir*dist,.7,.68) end
			return false
		end})
	end
end
-- HIS ROUND (Dec 25): he walks round the reactor (Floors.F4ScareSync picks the arc), stops, his head comes round to you, gone
local ROUND_SPEED=3.7
PLAY.round=function(floor,ev)
	local c,R=ground(floor,v3(ev.c)+Vector3.new(0,.1,0)),ev.r;c=Vector3.new(ev.c[1],ev.c[2],ev.c[3])
	local dir=ev.b>=ev.a and 1 or -1;local len=math.rad(math.abs(ev.b-ev.a))*R
	local function cfAt(dist)
		local a=math.rad(ev.a)+dir*dist/R;local p=c+Vector3.new(math.sin(a),0,math.cos(a))*R
		return CFrame.lookAt(p,p+Vector3.new(math.cos(a),0,-math.sin(a))*dir)
	end
	local rig=newRig(cfAt(0));if not rig then return end
	alpha(rig,0);Fear.Duck(6,.22);Fear.Threat('round',.45,7)
	start({rig=rig,step=function(e,dt)
		if e.going then return e.fx:Step(dt) end
		local st=floor:GetAttribute('MartyState')
		if st=='Chase' or st=='Kill' or floor:GetAttribute('PowerBackAt') then return true end
		local dist=math.min(e.t*ROUND_SPEED,len);local cf=cfAt(dist)
		alpha(rig,1);place(rig,cf)
		local ph=(dist/5.165)%1*8;local i=math.floor(ph)
		lerpPose(rig,'W'..(i+1),'W'..((i+1)%8+1),ph-i)
		local cam=workspace.CurrentCamera.CFrame.Position
		local close=flat(cam-cf.Position).Magnitude<4.5
		if dist<len then
			local n=math.floor(dist/2.58);if n~=e.n then e.n=n;footstep(cf.Position,1.15,.66) end
		else
			-- he stands: the weight comes back on both feet, then only the head
			e.stop=e.stop or e.t;local s=e.t-e.stop
			local u=smooth(s/.7);local T=rig.tf.Stand
			for _,n in Order do local b=rig.bones[n];b.Transform=b.Transform:Lerp(T[n],u) end
			local k=smooth((s-.75)/1.15)
			if k>0 then
				if not e.cracked then e.cracked=true;crack(head(rig),true) end
				local hb=rig.bones.Head;local W=hb.TransformedWorldCFrame;local l=flat(cam-W.Position);local f=cf.LookVector
				if l.Magnitude>.1 then
					l=l.Unit;local yaw=math.clamp(math.atan2(f:Cross(l).Y,f:Dot(l)),-1.75,1.75)*k
					hb.Transform=hb.Transform*(W:Inverse()*CFrame.new(W.Position)*CFrame.Angles(0,yaw,0)*CFrame.new(-W.Position)*W)
				end
				Rig.Eyes(rig,.5*k)
			end
			if k>=1 and inView(head(rig),.75) and clearTo(head(rig),rig.model) then e.seen=(e.seen or 0)+dt end
			if (e.seen or 0)>.85 or s>6 then close=true end
		end
		if close and e.t>.5 then e.going=true;GlitchLamp(head(rig));e.fx=vanish(rig,false) end
		return false
	end})
end
-- lamps: from the far end towards you, one by one, each with its own relay. The last one stops short of you. It holds, and
-- they all come back together. Only their brightness, and only while nothing else has changed them
local function hallLamps(floor,hall,x,dir)
	local g=floor:FindFirstChild('LightingGroups');g=g and g:FindFirstChild(hall);local list={}
	for _,m in g and g:GetChildren() or {} do
		if m:IsA('Model') then
			local p=m:GetPivot().Position;local d=(p.X-x)*dir
			if d>14 then
				local l={};for _,o in m:GetDescendants() do if o:IsA('Light') and o.Enabled then table.insert(l,{o=o,base=o.Brightness,last=o.Brightness}) end end
				local sa=m:FindFirstChildWhichIsA('SurfaceAppearance',true) -- (the tube itself glows in its texture)
				if #l>0 then table.insert(list,{p=p,d=d,l=l,sa=sa,glow=sa and sa.EmissiveStrength}) end
			end
		end
	end
	table.sort(list,function(a,b) return a.d<b.d end)
	while #list>9 do table.remove(list) end
	return list
end
PLAY.lights=function(floor,ev)
	local list=hallLamps(floor,ev.kind,ev.x,ev.dir);local n=#list;if n<2 then return end
	Ledger.Note('f4_lights');Fear.Duck(5,.15);Fear.Threat('lights',.35,5)
	local function set(k,m) for _,x in m.l do if x.o.Parent and math.abs(x.o.Brightness-x.last)<1e-3 then x.o.Brightness=x.base*k;x.last=x.o.Brightness end end;if m.sa then pcall(function() m.sa.EmissiveStrength=m.glow*(.04+.96*k) end) end end
	local back=(n-1)*LAMP_GAP+LAMP_FADE+LAMP_DARK
	start({stop=function() for _,m in list do set(1,m) end end,step=function(e)
		if floor:GetAttribute('BlackoutAt') then return true end
		for i,m in list do
			local t=e.t-(n-i)*LAMP_GAP
			if t>=0 and not m.off then m.off=true;Fear.Cue('clunk',{at=m.p,vol=.9,speed=.72,near=12,far=120,life=1.6,fadeAfter=.9,fadeTime=.5}) end
			set(math.max(1-smooth(t/LAMP_FADE),smooth((e.t-back)/LAMP_BACK)),m)
		end
		return e.t>back+LAMP_BACK
	end})
end
-- one ring, cut off in the middle of its bell
PLAY.phone=function(floor,ev)
	Ledger.Note('f4_phone');Fear.Duck(3.5,.2)
	local e0=start({step=function(e)
		if not e.s then e.s,e.a=sound(RING,v3(ev.p),1.1,.94,130) end
		if e.t>1.25 and e.s.IsPlaying then e.s:Stop();Fear.Cue('clunk',{at=v3(ev.p),vol=.5,speed=1.5,near=6,far=60,life=1,fadeAfter=.4,fadeTime=.2}) end
		return e.t>2
	end})
	e0.stop=function() if e0.a then e0.a:Destroy() end end
end
-- wet steps, out of nowhere, and the last two side by side: whoever it was stopped here
local function clearPrints() if SY.prints then SY.prints:Destroy();SY.prints=nil end end
PLAY.prints=function(floor,ev)
	clearPrints();Ledger.Hook('f4_prints')
	local folder=Instance.new('Folder');folder.Name='F4WetPrints';folder.Parent=workspace;SY.prints=folder
	local a,d=v3(ev.a),v3(ev.d);local rt=d:Cross(Vector3.yAxis);local N=10
	for i=1,N do
		local s=i%2==0 and 1 or -1
		local g=ground(floor,a+d*((i==N and i-1 or i)*1.32)+rt*s*.42)
		-- (a shoe: the sole and, behind a dry gap, the heel)
		local cf=CFrame.lookAt(g+Vector3.new(0,.012,0),g+Vector3.new(0,.012,0)+d)*CFrame.Angles(0,math.rad(-s*7),0)
		for _,b in {{.44,.72,-.22},{.34,.36,.44}} do
			local p=Instance.new('Part');p.Name='Print';p.Anchored=true;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false;p.CastShadow=false
			p.Size=Vector3.new(b[1],.02,b[2]);p.Material=Enum.Material.SmoothPlastic;p.Color=Color3.fromRGB(9,11,11);p.Reflectance=.04;p.Transparency=.74-.034*i
			local m=Instance.new('SpecialMesh');m.MeshType=Enum.MeshType.Sphere;m.Parent=p
			p.CFrame=cf*CFrame.new(0,0,b[3]);p.Parent=folder
		end
	end
	task.delay(100,function()
		if SY.prints~=folder then return end
		for _,p in folder:GetChildren() do game:GetService('TweenService'):Create(p,TweenInfo.new(14),{Transparency=1}):Play() end
		task.wait(15);if SY.prints==folder then clearPrints() end
	end)
end
PLAY.chair=function(floor,ev) plan.chair=ev.kind;C.seen=true;rest.done=rest.done or {};rest.done.chair=nil end
PLAY.knock=function(floor,ev) knockStart(floor,ev.kind,true) end
PLAY.behind=function(floor,ev) behindStart(floor,ev.kind) end
------------------------------------------------------------------ THE JOB (Dec 23 evening, Ryan: 'have him jumpscare at least once while
-- doing the tasks, like the same thing we had before, except not on the lever one, it should only happen once and only the
-- one player who does the task should experience it'). The old one (Nov 29: at your back while a job window was up) needed
-- you to turn round, and your view is fixed while you work. Now he comes up between you and the machine: the window blinks
-- out, his face is there, mouth tearing open, and he is gone. The server (F4ScareSync) picks the job and the moment, once a
-- run; it goes to this one player only. The window is only made clear for JOB seconds: it stays open, every button and hold
-- goes on working, and the camera and the controls are never touched.
local JQ={rise=.08,hold=.5,go=.07,low=2.1,near=1.15,over=.08,tilt=16,chin=3,lean=13}
function Scares._warm(pools) task.spawn(function() local t={};for _,k in pools do for _,id in Fear.POOLS[k] or {} do local x=Instance.new('Sound');x.SoundId=id;table.insert(t,x) end end;pcall(function() game:GetService('ContentProvider'):PreloadAsync(t) end) end) end
local JOB_SOUNDS={'scream','kill','whomp','crack'}
local function jobWin() local pg=player and player:FindFirstChild('PlayerGui');local g=pg and pg:FindFirstChild('ControlRoomTasks');local w=g and g.Enabled and g:FindFirstChild('Window');return w or nil,g end
-- well into the job, and a good way from done
function Scares._jobMid(id,body)
	if id=='Upload' then local n=tonumber(string.match(body.Upload.Progress.Text,'(%d+)%%'));return n~=nil and n>=20 and n<=55 end
	if id=='Radio' then local x=body.Radio.HoldButton.Fill.Size.X.Scale;return x>=.25 and x<=.6 end
	local n=0
	if id=='Wires' then for i=1,4 do if body.Wires['Wire'..i].Visible then n+=1 end end;return n==2 or n==3 end
	if id=='Dials' then for i=1,3 do if body.Dials['Dial'..i].Gauge.Zone.BackgroundTransparency<.5 then n+=1 end end;return n==1 or n==2 end
	return false
end
-- everything about him at time t, from t alone (Edit mode checks call it too). true = over
function Scares._jobPose(e,t)
	local rig=e.rig;local c=e.cam;local s=t-JQ.rise;local y=s-JQ.hold;local up
	if t<0 then alpha(rig,0);return false end
	if s<0 then local u=t/JQ.rise;up=-JQ.low*(1-u)*(1-u) else up=JQ.over*math.exp(-s/.045)*math.sin(2*math.pi*s/.2) end
	if y>0 then local u=math.clamp(y/JQ.go,0,1);up=-JQ.low*u*u end
	place(rig,e.cf+c.UpVector*up);setPose(rig,'Stand');alpha(rig,y<JQ.go and 1 or 0)
	local w=smooth((s-.09)/.08)
	aim(rig,roll(rig,(e.rs or 1)*(JQ.tilt*w+.7*math.sin(t*38)*(s>0 and 1 or 0)))*Rig.Rot(rig,'Head','X',math.rad(-JQ.chin*w)))
	pcall(Rig.Face,rig,.35+.73*smooth((s+.02)/.08));Rig.Eyes(rig,.9)
	return y>=JQ.go,s,y
end
-- where he comes up: his eyes level with yours, short of whatever you are working on
function Scares._jobRig(cam,ignore,rs)
	local rp=RaycastParams.new();rp.FilterType=Enum.RaycastFilterType.Exclude;rp.FilterDescendantsInstances=ignore
	local clear=9
	for _,a in {0,-14,-28} do
		local d=(cam*CFrame.Angles(math.rad(a),0,0)).LookVector;local h=workspace:Raycast(cam.Position,d*9,rp)
		if h then clear=math.min(clear,(h.Position-cam.Position):Dot(cam.LookVector)) end
	end
	local far=math.clamp(clear-.95,1,JQ.near)
	local turn=cam.Rotation*CFrame.Angles(0,math.pi,0)*CFrame.Angles(0,0,math.rad(JQ.lean*(rs or 1))) -- (he leans in from one side)
	local rig=newRig(turn+(cam.Position-Vector3.new(0,40,0)));if not rig then return nil end
	alpha(rig,0);setPose(rig,'Stand')
	local eye=(rig.bones.EyeL.TransformedWorldCFrame.Position+rig.bones.EyeR.TransformedWorldCFrame.Position)/2
	local cf=turn+(cam*Vector3.new(0,.2,-far)-turn*rig.cf:PointToObjectSpace(eye))
	-- one steady, plain light on his face for as long as he is there (the rooms are dim, and your torch is down)
	local p=Instance.new('Part');p.Name='FaceLight';p.Anchored=true;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false;p.CastShadow=false;p.Transparency=1;p.Size=Vector3.one*.1
	p.CFrame=cam*CFrame.new(-.95,.55,-.35);local l=Instance.new('PointLight');l.Color=Color3.fromRGB(226,226,216);l.Brightness=1.1;l.Range=4;l.Shadows=false;l.Parent=p;p.Parent=rig.model
	return {rig=rig,cam=cam,cf=cf,light=p,rs=rs or 1}
end
PLAY.job=function(floor,ev)
	local win,g=jobWin();if not win or player:GetAttribute('EHL4Task')~=ev.kind then return end -- (the window closed meanwhile: not told, so the server tries again)
	local e=Scares._jobRig(workspace.CurrentCamera.CFrame,{player.Character,workspace.CurrentCamera},ev.seed%2==0 and 1 or -1);if not e then return end
	Fear.Duck(1.6,.04)
	local dim=g:FindFirstChild('Dim')
	e.stop=function()
		if not e.hid then return end;e.hid=nil
		if win.Parent and player:GetAttribute('EHL4Task')==ev.kind and player:GetAttribute('EHLoreOpen')==true then win.GroupTransparency=0;if dim then dim.BackgroundTransparency=.4 end end
	end
	e.step=function(e)
		if floor:GetAttribute('BlackoutAt') or player:GetAttribute('EHCinematic') then return true end
		local over,s,y=Scares._jobPose(e,e.t)
		if not e.hit then
			e.hit=true;send('jobshown');Ledger.Note('f4_job');Fear.Threat('job',.8,3)
			Scares._scream('JobScream');Fear.Beat(1.8);Scares._squeeze(JQ.rise+JQ.hold)
		end
		if not over then e.hid=true;win.GroupTransparency=1;if dim then dim.BackgroundTransparency=1 end end
		return over
	end
	start(e)
end
local function jobCheck(floor)
	local list=floor:GetAttribute('F4JobArmed');if type(list)~='string' or list=='' then return end
	if not SY.jobWarm then
		SY.jobWarm=true
		Scares._warm(JOB_SOUNDS)
	end
	local id=player:GetAttribute('EHL4Task');if not id or not table.find(string.split(list,','),id) or Scares._allowed==false then return end
	local win=jobWin();if not win or win.GroupTransparency>.02 then return end
	if Scares._jobMid(id,win.Body) or (STUDIO and workspace:GetAttribute('BWF4JobMid')==true) then ask('job') end
end
local function playPeek(floor,ev)
	local mf=mfOf(floor);local pk=mf and mf:FindFirstChild('Peeks');local m=pk and pk:FindFirstChild('P'..ev.id:sub(2));if not m then return end
	Ledger.Note('f4_peek');Fear.Duck(2.5,.12)
	if ev.kind=='none' then
		local at=m.Position+m.CFrame.LookVector*1.1+m.CFrame.RightVector*1.8+Vector3.new(0,5.5,0)
		start({step=function(e)
			if not e.a then e.a=true;Fear.Cue('creak',{at=at,vol=.9,speed=.72,near=6,far=70,life=2.4,fadeAfter=1.1}) end
			if e.t>1.7 and not e.b then e.b=true;Fear.Cue('exhale',{at=at,vol=.8,speed=.85,near=5,far=50,life=3}) end
			return e.t>3
		end})
	elseif peekM().Play(m,ev.kind,ev.at,ev.seed) then
		start({step=function() return not peekM().Playing() end,stop=function() peekM().Stop() end})
	end
end
local function play(floor,s)
	local ok,ev=pcall(Http.JSONDecode,Http,s);if not ok or type(ev)~='table' then return end
	local keep=ev.id=='chair' or ev.id=='prints'
	local late=clock()-ev.at
	-- (Dec 24) a screen that hitched as it began still gets the two big ones, whole, from its own start (it used to skip them)
	if (ev.id=='door' or ev.id=='job') and late>.12 and late<=LATE_BIG then ev.at=clock()+.03;late=0 end
	if STUDIO then workspace:SetAttribute('BWF4Played',string.format('%s:%s late %.2f cine %s',ev.id,tostring(ev.kind),clock()-ev.at,tostring(player:GetAttribute('EHCinematic')))) end
	if late>(keep and 90 or LATE) or (not keep and player:GetAttribute('EHCinematic')) then return end
	if not keep then
		if D then if D.rig.model.Parent then D.rig.model:Destroy() end;D=nil end
		if EV then finish() end
	end
	local before=EV
	local fn=PLAY[ev.id] or ev.id:sub(1,5)=='peek_' and playPeek;if fn then fn(floor,ev) end
	if EV and EV~=before then EV.at=ev.at;EV.rs=ev.seed%2==0 and 1 or -1 end
	if D and not D.at then D.at=ev.at;D.rs=ev.seed%2==0 and 1 or -1 end
end
local function receive(floor)
	local s=floor:GetAttribute('F4Scare');if s~=SY.crew then SY.crew=s;if s then play(floor,s) end end
	s=player:GetAttribute('F4ScareMe');if s~=SY.mine then SY.mine=s;if s then play(floor,s) end end
	s=floor:GetAttribute('F4Armed') or ''
	if s~=SY.list then SY.list=s;SY.armed={};for k,v in s:gmatch('([%w_]+):(%w+)') do SY.armed[k]=v end end
	if SY.armed.door and not SY.doorWarm then SY.doorWarm=true;Scares._warm({'sting','screech','metal','whomp','thump','creak','whoosh'}) end -- (its hit must be loaded before he drops, or it lands late)
	s=floor:GetAttribute('F4HushAt') -- four jobs done: the building lets go of its breath until the last one
	if s and not SY.hushed then SY.hushed=true;if clock()-s<5 then Fear.Duck(30,.08) end end
end
-- is this screen in the right place, looking, for one of the cards that may play now?
local function checks(floor,dt)
	local a=SY.armed;if next(a)==nil then return end
	if a.behind and behindReady(floor,dt) and (a.behind=='breath' or a.behind=='shadow' and wallAhead(floor)~=nil or a.behind=='turn' and Scares._backRoom(floor)~=nil) then ask('behind') end
	SY.acc=(SY.acc or 0)+dt;if SY.acc<.1 then return end;SY.acc=0
	local r=root();local cam=workspace.CurrentCamera
	if not r or player:GetAttribute('EHL4Task')~=nil or player:GetAttribute('EHLoreOpen')==true or player:GetAttribute('EHInVent')~=nil then return end
	for id,kind in a do
		if id:sub(1,5)=='peek_' then
			local mf=mfOf(floor);local pk=mf and mf:FindFirstChild('Peeks');local m=pk and pk:FindFirstChild('P'..id:sub(2))
			if m and peekM().Ready(m) and Ledger.Ready('f4_peek',player) then ask(id) end
		elseif id=='cross' and rest.cross then
			for _,c in rest.cross do
				local mid=(c.from+c.to)/2;local d=mid+Vector3.new(0,4,0)-cam.CFrame.Position;local dx=math.abs(r.Position.X-mid.X)
				if math.abs(r.Position.Z-mid.Z)<7 and dx>26 and dx<72 and (kind=='steps' or cam.CFrame.LookVector:Dot(d.Unit)>.9 and clearTo(mid+Vector3.new(0,5,0))) and Ledger.Ready('f4_cross',player) then ask(id) end
			end
		elseif id=='lights' then
			local l=facing()
			if math.abs(l.X)>.88 then for _,hall in {'HallA','HallB'} do
				local g=floor:FindFirstChild('LightingGroups');g=g and g:FindFirstChild(hall);local one=g and g:FindFirstChildWhichIsA('Model')
				if one and math.abs(r.Position.Z-one:GetPivot().Position.Z)<7 and #hallLamps(floor,hall,r.Position.X,math.sign(l.X))>=3 and Ledger.Ready('f4_lights',player) then ask(id) end
			end end
		elseif id=='knock' then
			local b=rest.badge;local p=r.Position
			if b and b.Parent and p.X>24 and p.X<56 and p.Z>-119 and p.Z<-104 and (p-b.Position).Magnitude<14 then ask(id) end
		end
	end
end
-- CAM 02 on the desk in Monitoring: the room, live, exactly as it is. You are not in it. Look away and the signal is gone
local FD=nil
local function feedEmpty(floor)
	if floor:GetAttribute('F4Feed')~='empty' or SY.feedDone then return end
	local r=root();local cc=mfOf(floor);cc=cc and cc:FindFirstChild('CCTV');local c2=cc and cc:FindFirstChild('Camera2')
	if floor:GetAttribute('Stage')~='Jobs' or floor:GetAttribute('BlackoutAt') or not r or not c2 then if FD then FD.gui.Enabled=false;FD.vf:ClearAllChildren();FD=nil;SY.feedDone=true end;return end
	local shift=c2.Position-Vector3.new(117.5,-115.4,-85.5)
	if not FD then
		if os.clock()-(SY.feedAt or 0)<.5 then return end;SY.feedAt=os.clock()
		local desk=shift+Vector3.new(99,-126,-66);if (r.Position-desk).Magnitude>20 then return end
		local gui=player.PlayerGui:FindFirstChild('MartyF4CCTV');local screen=nil
		for _,p in workspace:GetPartBoundsInRadius(desk,3) do if p.Name:find('F4CRT%d__Screen') then screen=p end end
		if not gui or not screen then return end
		local vf=gui.Bg.Feed;vf:ClearAllChildren();vf.Visible=true
		local wm=Instance.new('WorldModel');wm.Parent=vf
		local cam=Instance.new('Camera');cam.FieldOfView=70;cam.CFrame=c2.CFrame;cam.Parent=vf;vf.CurrentCamera=cam
		local lo,hi=shift+Vector3.new(86,-131,-89),shift+Vector3.new(122,-113,-55);local n=0
		for _,name in {'Architecture','Dressing','LightingGroups','Interactables'} do
			local g=floor:FindFirstChild(name)
			for _,x in g and g:GetDescendants() or {} do
				if x:IsA('BasePart') and x.Transparency<.9 and n<900 then
					local p=x.Position
					if p.X>lo.X and p.X<hi.X and p.Y>lo.Y and p.Y<hi.Y and p.Z>lo.Z and p.Z<hi.Z then
						local c=x:Clone();for _,k in c:GetChildren() do if not (k:IsA('SurfaceAppearance') or k:IsA('SpecialMesh') or k:IsA('Decal') or k:IsA('Texture')) then k:Destroy() end end
						c.Anchored=true;c.Parent=wm;n+=1
					end
				end
			end
		end
		gui.Adornee=screen;gui.Enabled=true
		FD={gui=gui,vf=vf,screen=screen,next=0,watch=0}
	end
	local now=os.clock();if now<FD.next then return end;FD.next=now+1/7
	local g=FD.gui.Bg;g.Roll.Position=UDim2.fromScale(0,(now*.11)%1.1-.08);g.Rec.Visible=math.floor(now*2)%2==0;g.Time.Text=string.format('03:12:%02d',math.floor(now)%60)
	g.Static.Visible=now<(FD.noise or 0)
	if g.Static.Visible then for _,c in g.Static:GetChildren() do local v=math.random(40,110);c.BackgroundColor3=Color3.fromRGB(v,v,v) end end
	if FD.off then g.Cam.Text='CAM 02  NO SIGNAL';FD.vf.Visible=false;return end
	g.Cam.Text='CAM 02  MONITORING'
	local cam=workspace.CurrentCamera;local d=FD.screen.Position-cam.CFrame.Position;local on=d.Magnitude<9 and cam.CFrame.LookVector:Dot(d.Unit)>.88
	if on then FD.watch+=1/7 end
	if FD.watch>.6 and not FD.noted then FD.noted=true;Ledger.Hook('f4_feed') end
	if FD.watch>4 or FD.noted and (d.Magnitude>14 or cam.CFrame.LookVector:Dot(d.Unit)<.2) then
		FD.off=true;FD.noise=now+.5;Fear.Cue('static',{at=FD.screen.Position,vol=.7,speed=.9,exact=true,near=3,far=24,life=1.2,fadeAfter=.5,fadeTime=.3})
	end
end
local function syncStart(floor)
	SY={armed={}};FD=nil
	task.spawn(function()
		local net=RS.Game:WaitForChild('Network',20);if net and net:WaitForChild('F4ScareReady',20) then local m=memory();send('hello',table.concat(type(m.door)=='table' and m.door or {},',')) end
	end)
end
local function syncEnd() clearPrints();if FD then FD.gui.Enabled=false;FD.vf:ClearAllChildren();FD=nil end end
local function syncStep(floor,dt)
	receive(floor)
	if SY.prints and floor:GetAttribute('BlackoutAt') then clearPrints() end
	if os.clock()-(rest.at or -9)>1 then rest.at=os.clock();pcall(hush,floor) end
	if EV then evStep(dt);return end
	if D or player:GetAttribute('EHCinematic') then return end
	jobCheck(floor)
	if plan.chair~='off' and not (rest.done and rest.done.chair) and chairWatch(floor,plan.chair) then rest.done=rest.done or {};rest.done.chair=true end
	feedEmpty(floor)
	checks(floor,dt)
end
Scares._play=play -- (Edit mode checks)

local function varietyStep(floor,dt,allowed)
	if SYNC then return syncStep(floor,dt) end
	if EV then evStep(dt);return end
	if os.clock()-(rest.at or -9)>1 then rest.at=os.clock();if STUDIO then forceStudio() end;pcall(hush,floor) end
	if D or P or allowed==false or player:GetAttribute('EHCinematic') then return end
	local done=rest.done or {};rest.done=done
	local v=plan.behind
	if v and v~='off' and not done.behind and behindReady(floor,dt) then behindStart(floor,v);if EV then done.behind=true end;return end
	v=plan.cross
	if (v=='stand' or v=='shadow' or v=='steps') and not done.cross and crossStart(floor,v) then done.cross=true;return end
	v=plan.knock
	if (v=='inside' or v=='swing') and not done.knock and knockStart(floor,v) then done.knock=true;return end
	v=plan.chair
	if (v=='wall' or v=='scrape') and not done.chair and chairWatch(floor,v) then done.chair=true end
end

------------------------------------------------------------------ every frame (Utilities.MartyFloor4)
local S={floor=nil,stage=nil}
function Scares.Busy() return D~=nil or (EV~=nil and not EV.soft) end
function Scares.Clear() Scares._fxEnd();if D and D.glitched then pcall(Fear.Static,false) end;if D and D.rig.model.Parent then D.rig.model:Destroy() end;D=nil;P=nil;S={floor=nil,stage=nil};if EV then pcall(finish) end;if SYNC then syncEnd() end end
function Scares.Step(floor,now,dt,kit,allowed)
	if REALISM then dt=math.min(dt,1/30) end
	if S.floor~=floor then
		Scares.Clear();S.floor=floor;S.stage=floor:GetAttribute('Stage')
		-- (Scares.Clear also runs mid-floor: the deck is only drawn again for another floor)
		if VARIETY and rest.floor~=floor then rest={floor=floor};C={};B={still=0};makePlan();if SYNC then syncStart(floor) end end
	end
	Scares._allowed=allowed;Scares._kit=kit
	local stage=floor:GetAttribute('Stage')
	if S.stage=='Keycard' and stage~='Keycard' and not D and not P and not Ledger.Used('door') then pcall(arm,floor) end
	S.stage=stage
	if P and not D and REALISM and allowed==false then
		-- (R48) another scare, or the real Marty, is on screen: never stack on it. Keep waiting inside the same window.
		if workspace:GetServerTimeNow()-P.openAt>WAIT_MAX then P=nil end
	elseif P and not D then local ok,err=pcall(waitStep);if not ok then warn('[MartyF4Scares] door wait: '..tostring(err));P=nil end end
	if VARIETY and plan then
		local ok,err=pcall(varietyStep,floor,dt,allowed)
		if not ok and S.err~=err then S.err=err;warn('[MartyF4Scares] variety: '..tostring(err)) end -- (said once, never silent)
	end
	if D then local ok,err=pcall(D.quick and stepQuick or REALISM and stepReal or step,dt,kit);if not ok then warn('[MartyF4Scares] door: '..tostring(err));if D and D.rig.model.Parent then D.rig.model:Destroy() end;D=nil end end
end
return Scares
