--!nonstrict
-- MARTY IN THE CORE ROOM - Floor 4, the blackout and the core restart. Everything here is drawn on THIS screen only
-- (each player gets their own); nothing is replicated. Called every frame by Utilities.MartyFloor4 (Core.Step).
-- (Nov 22 c rewrite, Ryan: 'the jumpscares are a bit cringy and don't fit our game'; 'it's the same thing over and over
-- - use the list I sent'; 'remove when he jumps on you - it should be subtle and immersive the whole time')
-- No stutter-glitching, no face in your face, no stingers. He is a man standing where he should not be - and when you
-- look properly, the lamps sag for half a second and he isn't there. Every scare is a different idea, never the same
-- one twice for one player, and they get stronger as the restart goes on:
--
--   1 ON THE WAY  (blackout, heading for the core room): up to twice, far down the hall in your torch beam, a figure
--                 standing still. Keep looking at it and the lamps dip - and the hall is empty.
--   2 IN THE ROOM (blackout + restart), a DIRECTOR: one at a time, 11-17 s apart, up to 6, never the same kind twice:
--     steps    AUDIO CUE    slow footsteps in the dark behind you, circling. They stop dead the moment you turn round.
--     clang    FAKE-OUT     something heavy goes over somewhere behind you in the dark. Then a creak. Then nothing.
--     edge     PERIPHERAL   he stands at the very edge of your view. Turn to him: the lamps sag - nobody there.
--     drum     CORNER PEEK  his head and one shoulder lean slowly out from behind the reactor drum, watch you, ease back.
--     doorway  THRESHOLD    he stands in the room's doorway against the corridor's red lamp. A dip: the doorway is empty.
--     lamps    DARKNESS     the red lamps sag and go out round you; in the black, a slow breath right beside you;
--                           they come back. Nothing there.
--     ceiling  AMBUSH       (late) a drip lands near you, a creak from above. If you look up: he is hanging there,
--                           upside down, face to you. The lamps dip - gone.
--     strobe   FLASHES      (Nov 22 d, Ryan: 'do some flashes - during a flash he can be peeking from the top, like
--                           Spider-Man turned over') the red lamps strobe, black between; in each flash he is hanging
--                           upside down from the ceiling, CLOSER each time - far, nearer, right over you - and in the
--                           last flash there is nobody there.
--   3 THE ZONE    (restart running): out of the core room for 5 s you hear running footsteps coming from the dark; at 9 s
--                 he comes for you (a natural run, 13.5 studs/s - slower than your sprint). Back inside the room: he
--                 stops and is gone in the dark. If he reaches you: the view sinks to black and you come to inside.
-- Never while the real Marty (the server's) is on your screen or close, never on top of another local scare.
-- (Dec 11, R48) REALISM: frame time capped at 1/30 s; each flicker flash finds him a little further cocked and at
-- another point in his breath (motion you never see between flashes); the neck's cracks wind up the other way first,
-- snap a few degrees past and settle. All of it is still dormant behind RED_QUIET. false = the old code exactly.
local REALISM=true
local Pitch=require(game:GetService('ReplicatedStorage').Game.Shared.Utilities.SoundPitch) -- (Nov 23) 0.92-1.08 on every hit/step/pickup
local Players=game:GetService('Players')
local SoundService=game:GetService('SoundService')
local PathfindingService=game:GetService('PathfindingService')
local RS=game:GetService('ReplicatedStorage')
local Rig=require(RS.Game.Shared.Utilities.MartyRig)
local Poses=require(RS.Game.Shared.Config.MartyF4Poses)
local Refs=require(RS.Game.Shared.Utilities.FloorRefs)
local L4=require(RS.Game.Shared.Config.Level4)
local Order=require(RS.Game.Shared.Config.MartyPeekPoses).Order
local Fear=require(RS.Game.Shared.Utilities.MartyFear)
local GlitchFx=require(RS.Game.Shared.Utilities.MartyGlitchFx) -- (Nov 22 e) the shared glitch-out
local Imm=require(RS.Game.Shared.Config.ImmersionConfig)

local Core={}
local player=Players.LocalPlayer
local SCALE=3.57
local EYE=.3
-- his footsteps are the SAME concrete steps as yours (ImmersionConfig) - heavier and slower. You can't tell them apart.
local STEP=Imm.ConcreteSound or 'rbxasset://sounds/action_footsteps_plastic.mp3'

-- room + reactor drum, measured in Studio. Level 4 is AUTHORED 150 studs lower than it plays, so everything here is
-- placed relative to the RebootZone part (authored at y -127.0), which moves with the floor. See setFrame().
local A_ZONE_Y=-127.0
local DRUM0=Vector3.new(0,-130,-165.2);local DRUM_R=5.3
local DRUM=DRUM0
local DOOR0={Vector3.new(0,-130,-139),Vector3.new(0,-130,-133),Vector3.new(0,-130,-145)}
local DOOR=DOOR0
local DOORWAY0=Vector3.new(0,-130,-149.2) -- standing in the room's doorway, just outside the room
local DOORWAY=DOORWAY0
local ZONE=nil
local function setFrame(zone)
	ZONE=zone
	local d=Vector3.new(0,zone.Position.Y-A_ZONE_Y,0)
	DRUM=DRUM0+d;DOORWAY=DOORWAY0+d
	DOOR={};for _,p in DOOR0 do table.insert(DOOR,p+d) end
end
-- the core room = the restart zone (Config.Level4.RebootRoom, offsets from the RebootZone part; the server uses the same box)
local function inRoom(p)
	if not ZONE then return false end
	local o=p-ZONE.Position;local b=L4.RebootRoom
	if not b then return Vector3.new(o.X,0,o.Z).Magnitude<=(L4.RebootRadius or 16) end
	return o.X>=b[1] and o.Y>=b[2] and o.Z>=b[3] and o.X<=b[4] and o.Y<=b[5] and o.Z<=b[6]
end

-- timings
-- (Nov 23, Ryan: 'it happens wayy too often... quality over quantity') three in the room, well apart, each its own idea
-- (Nov 23 b, Ryan: 'the jumpscares are the same... HIGH impact and only very few times... he should NEVER run at
-- you') the plan (vault: Jumpscare Plan (Nov 23)): on the way, only the NECK (now ending in a head crunch); in the
-- room, only the FLICKER. The 'far' figure, the peek, the lamps and the strobe are retired.
local APPROACH_MAX,APPROACH_GAP=0,14
local ROOM_GAP={13,18};local ROOM_MAX=2 -- (Nov 23 c) the false-alarm tell, then the one real scare
local OUT_WARN,OUT_LIMIT=5,9          -- seconds out of the room: running steps start / he comes
local CHASE_SPEED0,CHASE_SPEED=9,15 -- (Nov 22 e, a bit faster) still slower than your sprint (18): you can always make it back in
local CATCH_DIST=3.2
local CATCH_COOLDOWN=14

------------------------------------------------------------------ helpers
local function smooth(u) u=math.clamp(u,0,1);return u*u*(3-2*u) end
local function flat(v) return Vector3.new(v.X,0,v.Z) end
local function excl(extra)
	local p=RaycastParams.new();p.FilterType=Enum.RaycastFilterType.Exclude
	local list={player.Character,workspace.CurrentCamera}
	for _,x in extra or {} do table.insert(list,x) end
	for _,pl in Players:GetPlayers() do if pl.Character then table.insert(list,pl.Character) end end
	p.FilterDescendantsInstances=list;return p
end
local function clear(a,b,extra) return workspace:Raycast(a,b-a,excl(extra))==nil end
-- room for a man here (nothing solid or visible in a 2.4 x 6 x 2.4 box above the feet; `down` = hanging from a ceiling)
local function roomFor(floor,feet,down)
	local op=OverlapParams.new();op.FilterType=Enum.RaycastFilterType.Include;op.FilterDescendantsInstances={floor};op.RespectCanCollide=false
	local c=feet+Vector3.new(0,down and -3.9 or 3.9,0)
	for _,p in workspace:GetPartBoundsInBox(CFrame.new(c),Vector3.new(2.4,6,2.4),op) do
		if p.CanCollide or p.Transparency<.95 then return false end
	end
	return true
end
local function inView(pos,cone)
	local cam=workspace.CurrentCamera;if not cam then return false end
	local d=pos-cam.CFrame.Position
	return cam.CFrame.LookVector:Dot(d.Unit)>(cone or math.cos(math.rad(cam.FieldOfView*.62)))
end
local function step(at,vol,speed)
	local holder=Instance.new('Attachment');holder.WorldPosition=at;holder.Parent=workspace.Terrain
	local f=Instance.new('Sound');f.SoundId=STEP;f.Volume=vol;f.PlaybackSpeed=Pitch.Get(speed)
	f.RollOffMode=Enum.RollOffMode.InverseTapered;f.RollOffMinDistance=6;f.RollOffMaxDistance=90;f.Parent=holder;f:Play()
	task.delay(1.6,function()holder:Destroy()end)
end

------------------------------------------------------------------ one copy of him, for these scares
-- his poses + the Blender glitch frames (G1..), built once (the glitch when he runs at you)
local SETS,GORDER=nil,nil
local function sets()
	if SETS then return SETS end
	SETS={};for k,v in Poses.Poses do SETS[k]=v end
	local ok,g,order=pcall(Rig.GlitchSets)
	if ok and g then for k,v in g do SETS[k]=v end;GORDER=order end
	return SETS
end
local function newRig(feetCF,pose)
	local rig=Rig.Build(feetCF,sets());if not rig then return nil end
	rig.parts={}
	for _,x in rig.model:GetDescendants() do if x:IsA('BasePart') then x.CanQuery=false;x.CanTouch=false;x.CastShadow=false;table.insert(rig.parts,x) end end
	rig.model.Name='MartyF4Core_';rig.model.Parent=workspace
	Rig.Set(rig,pose or 'Stand')
	rig.att=Instance.new('Attachment');rig.att.Parent=rig.model.PrimaryPart;rig.att.WorldPosition=feetCF.Position+feetCF.UpVector*5
	rig.cf=feetCF
	return rig
end
local function standCF(feet,face) face=flat(face);if face.Magnitude<.01 then face=Vector3.new(0,0,-1) end;return CFrame.lookAt(feet,feet+face.Unit) end
local function place(rig,cf) rig.cf=cf;rig.model:PivotTo(cf*rig.feet:Inverse()*rig.base);rig.att.WorldPosition=cf.Position+cf.UpVector*5 end
local function alpha(rig,a)
	if rig.alpha==a then return end;rig.alpha=a
	for _,p in rig.parts do p.LocalTransparencyModifier=1-a end
	Rig.Eyes(rig,EYE*a)
end
local function setPose(rig,name) local t=rig.tf[name];if t then for _,n in Order do rig.bones[n].Transform=t[n] end end end
local function blendPose(rig,a,b,u) local A,B=rig.tf[a],rig.tf[b];if A and B then for _,n in Order do rig.bones[n].Transform=A[n]:Lerp(B[n],u) end end end
local function kill(rig) if rig and rig.model.Parent then rig.model:Destroy() end end
-- (Nov 22 d, Ryan: 'he should glitch out') one glitch frame: a wrong pose (his own or a Blender glitch frame), a jump
-- sideways, a dropped frame
local GPOSES={'Stand','Tilt','Reach','Close','Lean','Behind'}
local function glitchFrame(rig,amount,vis)
	local r=math.random()
	if GORDER and r<.5 then setPose(rig,'G'..GORDER[math.random(1,#GORDER)]) else setPose(rig,GPOSES[math.random(1,#GPOSES)]) end
	local side=rig.cf.RightVector
	local j=(math.random()-.5)*1*(amount or 1)
	rig.model:PivotTo((rig.cf+side*j)*rig.feet:Inverse()*rig.base)
	alpha(rig,math.random()<.25 and .1 or (vis or 1))
end

------------------------------------------------------------------ state
local S={floorRef=nil}
local function reset(floor)
	if S.ev and S.ev.rig then kill(S.ev.rig) end
	if S.chase then kill(S.chase.rig) end
	S={floorRef=floor,approach={n=0,last=-99,spots={}},room={n=0,next=nil,used={}},out=0,chase=nil,ev=nil,lastCatch=-99,lastTry=-99}
end

------------------------------------------------------------------ the events
-- every event is {kind, t, ...} stepped by its EV function; it returns true when it is over. `kit.dip()` sags this
-- screen's lamps and torch for ~0.6 s (the moment he is gone); `kit.dark(sec)` puts them out for longer.
local EV={}

-- he is seen properly (looked at, near the middle of the view) for `need` seconds -> the dip, and gone in it
local function seenFor(e,dt,pos,need,cone)
	local cam=workspace.CurrentCamera
	if inView(pos,cone or .93) and clear(cam.CFrame.Position,pos,{e.rig and e.rig.model}) then e.seen=(e.seen or 0)+dt else e.seen=math.max(0,(e.seen or 0)-dt*.5) end
	return e.seen>=need
end
-- (Nov 22 f, Ryan: 'you need a SUDDEN SOUND for each... make him glitch out') caught looking: the stab and the
-- shriek (Fear.Scare), and he breaks up (Utilities.MartyGlitchFx) while the lamps sag
local function goneInDip(e,kit,sting)
	if e.out then return end
	e.out=os.clock()
	local rig=e.rig
	if sting then Fear.Scare(rig and rig.bones.Head.TransformedWorldCFrame.Position,math.clamp(sting+.2,.6,1)) end
	if rig then e.gfx=GlitchFx.new(rig,{len=.45,att=rig.att,quiet=true,setAlpha=function(k) alpha(rig,k) end,onScreen=function() return true end,dip=kit.dip}) else kit.dip() end
end
local function outStep(e)
	if e.out and (not e.gfx or e.gfx:Step(e.dt or 1/60)) then kill(e.rig);return true end
	return false
end

-- FAR: standing far down the hall in your torch (on the way to the core room)
EV.far=function(e,dt,kit)
	local rig=e.rig;e.t+=dt
	alpha(rig,smooth(e.t/.8))
	if outStep(e) then return true end
	if not e.out and seenFor(e,dt,rig.cf.Position+Vector3.new(0,5.5,0),1.1,.95) then goneInDip(e,kit,.45) end
	if not e.out and e.t>9 then alpha(rig,0);kill(rig);return true end
	return false
end
-- EDGE: at the very edge of your view; turn to him and he is gone in the dip
EV.edge=function(e,dt,kit)
	local rig=e.rig;e.t+=dt
	alpha(rig,smooth(e.t/.6))
	if outStep(e) then return true end
	if not e.out and e.t>.4 and seenFor(e,dt,rig.cf.Position+Vector3.new(0,5.8,0),.12,.88) then goneInDip(e,kit,.7) end
	if not e.out and e.t>6 then kill(rig);return true end
	return false
end
-- DRUM: a slow lean out from behind the reactor drum, a long look, an easy lean back
EV.drum=function(e,dt,kit)
	local rig=e.rig;e.t+=dt
	local life=3.4
	local out=e.t<.9 and smooth(e.t/.9) or (e.t<life-.9 and 1 or 1-smooth((e.t-(life-.9))/.9))
	alpha(rig,math.min(1,e.t/.3))
	place(rig,standCF(e.hide:Lerp(e.show,out),e.faceTo))
	if e.t>1.1 and not e.tilt then e.tilt=true;Fear.Cue('creak',{at=e.show+Vector3.new(0,5,0),vol=.6,speed=.8,near=8,far=60,life=4}) end
	blendPose(rig,'Stand','Tilt',smooth((e.t-1.1)/1.4)*.8)
	if e.t>.9 and not e.felt and inView(e.show+Vector3.new(0,6,0)) then e.felt=true;Fear.Scare(e.show+Vector3.new(0,6,0),.8,'drum') end
	if e.t>=life then kill(rig);return true end
	return false
end
-- DOORWAY: in the doorway against the corridor lamp
EV.doorway=function(e,dt,kit)
	local rig=e.rig;e.t+=dt
	alpha(rig,smooth(e.t/1.2))
	if outStep(e) then return true end
	if not e.out and seenFor(e,dt,rig.cf.Position+Vector3.new(0,5.5,0),.9,.92) then goneInDip(e,kit,.6) end
	if not e.out and e.t>10 then kill(rig);return true end
	return false
end
-- CEILING: a drip, a creak above - and if you look up, he is hanging there upside down
EV.ceiling=function(e,dt,kit)
	local rig=e.rig;e.t+=dt
	if e.t>.7 and not e.cued then e.cued=true;Fear.Cue('creak',{at=rig.cf.Position,vol=.7,speed=.7,near=6,far=50,life=4}) end
	alpha(rig,smooth((e.t-.2)/1))
	if outStep(e) then return true end
	local head=rig.bones.Head.TransformedWorldCFrame.Position
	if not e.out and e.t>.8 and seenFor(e,dt,head,.45,.9) then goneInDip(e,kit,1) end
	if not e.out and e.t>8 then kill(rig);return true end
	return false
end
-- STEPS: slow footsteps circling behind you in the dark; they stop dead when you turn round
EV.steps=function(e,dt,kit)
	e.t+=dt
	local root=player.Character and player.Character:FindFirstChild('HumanoidRootPart');local cam=workspace.CurrentCamera
	if not root or not cam then return true end
	local back=-flat(cam.CFrame.LookVector);if back.Magnitude<.1 then return true end;back=back.Unit
	e.ang=(e.ang or (math.random()<.5 and -.6 or .6))+dt*.32*(e.dir or 1)
	local dir=(CFrame.Angles(0,e.ang,0)*CFrame.new(back)).Position
	local at=root.Position-Vector3.new(0,2.8,0)+dir*(8.5-math.min(3,e.t*.35))
	-- turned round to it: one more step - then silence
	if inView(at+Vector3.new(0,2,0),.6) and e.t>.8 then
		if not e.stopped then e.stopped=os.clock();task.delay(.45,function() step(at,.42,.62) end) end
	end
	if e.stopped then return os.clock()-e.stopped>2 end
	e.next=(e.next or .3)-dt
	if e.next<=0 then e.next=.78+math.random()*.12;step(at,.5,.6) end
	return e.t>9
end
-- CLANG: something heavy goes over somewhere behind you; a creak; nothing
EV.clang=function(e,dt,kit)
	e.t+=dt
	if not e.a then e.a=true;Fear.Cue('impact',{at=e.at,vol=.95,speed=.75,near=10,far=150,life=6}) end
	if e.t>1.6 and not e.b then e.b=true;Fear.Cue('creak',{at=e.at,vol=.55,speed=.7,near=8,far=80,life=5});Fear.Threat('clang',.55,5) end
	return e.t>5
end
-- LAMPS: the red lamps sag and go out round you; a slow breath beside you in the black; they come back
EV.lamps=function(e,dt,kit)
	e.t+=dt
	if not e.a then e.a=true;kit.dark(4.2);Fear.Cue('clunk',{vol=.5,speed=1.3,life=3}) end
	if e.t>1.7 and not e.b then
		e.b=true
		local root=player.Character and player.Character:FindFirstChild('HumanoidRootPart');local cam=workspace.CurrentCamera
		if root and cam then
			local side=cam.CFrame.RightVector*(math.random()<.5 and 1 or -1)
			Fear.Cue('exhale',{at=root.Position+Vector3.new(0,1.6,0)+side*1.6-flat(cam.CFrame.LookVector).Unit*.6,vol=.8,near=2,far=18,life=5,muffle=false})
			Fear.Threat('lamps',.75,6)
		end
	end
	return e.t>5
end

-- TELL: his stutter in the lamps, one ragged breath far behind you, then nothing (the false alarm)
EV.tell=function(e,dt,kit)
	e.t+=dt
	if e.t>.5 and not e.a then e.a=true;Fear.Cue('elec',{at=e.from,vol=.5,near=8,far=80,life=2}) end
	if e.t>2.6 and not e.b then e.b=true;Fear.Cue('growl',{at=e.from,vol=.55,speed=.5,near=6,far=90,life=3,fadeAfter=1.4,fadeTime=.5});Fear.Threat('tell',.5,4) end
	return e.t>5
end
-- STROBE: the lamps strobe; in each flash he hangs upside down from the ceiling, closer each time; the last flash: nobody
EV.strobe=function(e,dt,kit)
	local rig=e.rig;e.t+=dt
	local bright,idx=false,0
	for _,s in e.pat do if s[3]>1 then idx+=1 end;if e.t>=s[1] and e.t<s[2] then bright=s[3]>1;break end end
	if bright then
		if e.shown~=idx then
			e.shown=idx
			Fear.Cue('elec',{at=e.spots[1].Position,vol=.9,near=8,far=80,life=2})
			if idx<=#e.spots then
				place(rig,e.spots[idx]);setPose(rig,idx==#e.spots and 'Reach' or 'Behind')
				if idx==#e.spots then Fear.Scare(e.spots[idx].Position,1,'strobe') end
			end
		end
		alpha(rig,idx<=#e.spots and 1 or 0)
	else
		alpha(rig,0)
	end
	if e.t>e.len then
		kill(rig)
		local root=player.Character and player.Character:FindFirstChild('HumanoidRootPart')
		if root then Fear.Cue('exhale',{at=root.Position+Vector3.new(0,4.5,0),vol=.6,near=3,far=25,life=4,muffle=false}) end
		return true
	end
	return false
end

-- FLICKER (Nov 23 b, from Ryan's reference video - Monochrome / Boiled One): the red lamps fail. In the dark, nothing.
-- Each time they flash back he is CLOSER - far down the room, half way, an arm's length - dead still, never once seen
-- moving. A long black. The last flash: his face, right in front of yours, filling the view - the hit, the view
-- rumbles, black. The lamps come back. Nobody there. {start, end, lamp level}: level > 1 = a lit beat
local FLICKER={{0,.55,.02},{.55,.9,1.5},{.9,1.5,.02},{1.5,1.8,1.6},{1.8,2.4,.02},{2.4,2.62,1.7},{2.62,3.55,.02},{3.55,3.95,2.4},{3.95,4.8,.02}}
local FLICKER_LEN=5.4
local function faceSpot(rig)
	-- feet so that his face is ~1.6 studs in front of your eyes, looking into them
	local cam=workspace.CurrentCamera;local lv=flat(cam.CFrame.LookVector);if lv.Magnitude<.3 then lv=Vector3.new(0,0,-1) end;lv=lv.Unit
	local headUp=rig.bones.Head.TransformedWorldCFrame.Position.Y-rig.cf.Position.Y
	local at=cam.CFrame.Position+lv*1.75
	local feet=Vector3.new(at.X,cam.CFrame.Position.Y-headUp+.1,at.Z)
	return CFrame.lookAt(feet,feet-lv)
end
EV.flicker=function(e,dt,kit)
	local rig=e.rig;e.t+=dt
	local lit,idx=false,0
	for _,s in e.pat do if s[3]>1 then idx+=1 end;if e.t>=s[1] and e.t<s[2] then lit=s[3]>1;break end end
	if lit then
		if e.shown~=idx then
			e.shown=idx
			local root=player.Character and player.Character:FindFirstChild('HumanoidRootPart')
			if idx<=#e.spots then
				local sp=e.spots[idx]
				place(rig,standCF(sp,(root and root.Position or sp)-sp));setPose(rig,'Stand');blendPose(rig,'Stand','Tilt',.35*idx)
				if REALISM then pcall(function()
					-- between flashes he has moved: the head a little further over, the chest somewhere else in a breath
					Rig.Nudge(rig,'UpperTorso',Rig.Rot(rig,'UpperTorso','X',math.rad(1.4)*math.sin(idx*2.1+math.random())),Rig.ARMS)
					Rig.Nudge(rig,'Head',Rig.Rot(rig,'Head','Z',math.rad(3*idx)*(e.cock or 1)))
				end) end
				-- each flash: the lamp catching, and your heart
				Fear.Cue('elec',{at=sp+Vector3.new(0,9,0),vol=.7+.15*idx,near=8,far=80,life=1.5});Fear.Beat(1+idx*.45)
			else
				-- the face
				setPose(rig,'Close');place(rig,faceSpot(rig)) -- (arms out at you, face up: Loom3 bows his head)
				-- (his looming pose leans in: put his FACE, not his feet, 1.6 studs in front of your eyes)
				local cam=workspace.CurrentCamera
				local want=cam.CFrame.Position+cam.CFrame.LookVector*1.6
				place(rig,rig.cf+(want-rig.bones.Head.TransformedWorldCFrame.Position))
				local head=rig.bones.Head.TransformedWorldCFrame.Position
				Fear.Scare(head,1.4,'flicker');Fear.Ear('scream',0,{vol=1.1,life=2.5})
				e.rumble=os.clock();if kit.jolt then pcall(kit.jolt,3.2) end
			end
		end
		alpha(rig,1)
		if e.rumble then Rig.Eyes(rig,.95) end
	else
		alpha(rig,0)
	end
	if e.rumble then local k=math.max(0,1-(os.clock()-e.rumble)/.9);Fear.Static(math.random()<.5*k,.35*k) end
	if e.t>e.len then
		Fear.Static(false);kill(rig)
		local root=player.Character and player.Character:FindFirstChild('HumanoidRootPart')
		if root then Fear.Ear('exhale',math.random()<.5 and -1 or 1,{vol=.7,life=4}) end
		return true
	end
	return false
end

-- PEEK (Nov 22 e, Ryan: 'he never peeks from the upper part down like Spider-Man') upside down, out of the ceiling:
-- a creak overhead - then his head and shoulders come slowly down out of the ceiling in front of you, upside down,
-- face to you, the head cocking over. Look at him and he holds your eyes a moment - then he is jerked back up into
-- the dark with a scrape. (His body is above the ceiling tiles - you only ever see what hangs below them.)
local PEEK_DROP=2.7
EV.peek=function(e,dt,kit)
	local rig=e.rig;e.t+=dt
	if e.t>.25 and not e.c1 then e.c1=true;Fear.Cue('creak',{at=e.ceil,vol=.75,speed=.7,near=6,far=60,life=4}) end
	local d
	if e.back then
		local u=(os.clock()-e.back)/(e.fast and .22 or .9)
		d=e.backFrom*(1-smooth(u))
		if u>=1 then kill(rig);return true end
	else
		d=PEEK_DROP*smooth((e.t-.7)/1.6)
		local head=rig.bones.Head.TransformedWorldCFrame.Position
		if e.t>1.4 and not e.seen and seenFor(e,dt,head,.45,.9) then e.seen=os.clock();Fear.Scare(e.ceil,1,'peek') end
		if e.seen and os.clock()-e.seen>.85 then
			e.back=os.clock();e.backFrom=d;e.fast=true
			Fear.Cue('scrape',{at=e.ceil,vol=.85,near=6,far=70,life=3,fadeAfter=1.4})
			Fear.Cue('rattle',{at=e.ceil,vol=.7,near=6,far=70,life=3})
		elseif e.t>7.5 then e.back=os.clock();e.backFrom=d end
	end
	place(rig,e.base-Vector3.new(0,d,0)) -- (world down: the frame itself is upside down)
	blendPose(rig,'Stand','Tilt',smooth((e.t-1.6)/1.6)*.9)
	alpha(rig,d>.05 and 1 or 0)
	return false
end
-- where he can hang upside down with his feet up above the ceiling and his head coming down out of it (`drop`
-- studs of him below the tiles): the ceiling there must be solid, and nothing hanging under it
local function hangFrom(floor,b,faceTo,drop)
	local rp=RaycastParams.new();rp.FilterType=Enum.RaycastFilterType.Include;rp.FilterDescendantsInstances={floor}
	local up=workspace:Raycast(b,Vector3.new(0,40,0),rp)
	if not up or up.Instance.Transparency>.3 then return nil end
	local c=up.Position
	-- clear under it (a column a little wider than his shoulders), all the way down past his head
	for _,o in {Vector3.zero,Vector3.new(.9,0,0),Vector3.new(-.9,0,0),Vector3.new(0,0,.9),Vector3.new(0,0,-.9)} do
		local h=workspace:Raycast(c+o-Vector3.new(0,drop+.6,0),Vector3.new(0,drop+.75,0),rp)
		if not h or h.Instance~=up.Instance then return nil end
	end
	local H=7.5
	local feet=c+Vector3.new(0,H,0) -- (all of him hidden above the ceiling to begin with)
	return CFrame.lookAt(feet,feet+flat(faceTo-feet))*CFrame.Angles(0,0,math.pi),c
end

-- NECK (Nov 22 e, Ryan: 'Marty shall be at the end of the hallway creaking his neck before they enter, inducing
-- fear'): once, on the way to the core room, he is standing in the room's doorway at the end of the hall, facing you,
-- arms dead at his sides - and his head rolls slowly over on his neck, one side, then jerks, then back the other way,
-- every turn with a dry crack. He never moves his feet. Come close (or keep him waiting) and he breaks up and is gone.
local NECK_KEYS={ -- {time, roll deg, pitch deg, crack?}
	{0,0,0},{1.5,7,-4},{1.85,33,-9,'short'},{3.3,35,-10},{4.9,-27,-4,'long'},{5.5,-37,-12,'short'},{6.9,-35,-11},
	{7.9,-12,6},{8.15,24,-14,'short'},{9.6,26,-13},{11.2,-30,-6,'long'},{12.4,-30,-6},
}
-- (R48) the joint gives on a crack: right as he arrives at a crack key (the frame its sound plays) the head jerks a
-- few degrees on past the mark and settles back over ~0.2 s (a fast give, an exponential settle; no bounce)
local function crackGive(s) if s<0 then return 0 end;return (1-math.exp(-s/.015))*math.exp(-s/.07)*.16 end
local function neckAt(t)
	local L=NECK_KEYS[#NECK_KEYS][1]
	if t>L then t=1.85+(t-1.85)%(L-1.85) end
	for i=1,#NECK_KEYS-1 do
		local a,b=NECK_KEYS[i],NECK_KEYS[i+1]
		if t>=a[1] and t<b[1] then
			local u=smooth((t-a[1])/(b[1]-a[1]))
			if REALISM and a[4] and i>1 then
				local p,g=NECK_KEYS[i-1],crackGive(t-a[1])
				return a[2]+(b[2]-a[2])*u+(a[2]-p[2])*g,a[3]+(b[3]-a[3])*u+(a[3]-p[3])*g,i
			end
			return a[2]+(b[2]-a[2])*u,a[3]+(b[3]-a[3])*u,i
		end
	end
	return NECK_KEYS[#NECK_KEYS][2],NECK_KEYS[#NECK_KEYS][3],#NECK_KEYS
end
local function turnHead(rig,base,roll,pitch)
	local hb=rig.bones.Head
	hb.Transform=base
	local W=hb.TransformedWorldCFrame
	local pivot=W.Position
	local rot=CFrame.fromAxisAngle(rig.cf.LookVector,math.rad(roll))*CFrame.fromAxisAngle(rig.cf.RightVector,math.rad(pitch))
	local turn=CFrame.new(pivot)*rot*CFrame.new(-pivot)
	hb.Transform=(W*base:Inverse()):Inverse()*turn*W
end
-- his head turned about his own up axis (yaw), `side` picks the way round
local function turnYaw(rig,base,deg,side)
	local hb=rig.bones.Head
	hb.Transform=base
	local W=hb.TransformedWorldCFrame
	local pivot=W.Position
	local turn=CFrame.new(pivot)*CFrame.fromAxisAngle(rig.cf.UpVector,math.rad(deg*(side or 1)))*CFrame.new(-pivot)
	hb.Transform=(W*base:Inverse()):Inverse()*turn*W
end
EV.neck=function(e,dt,kit)
	local rig=e.rig;e.t+=dt
	if e.gfx then
		if e.gfx:Step(dt) then kill(rig);return true end
		return false
	end
	alpha(rig,smooth(e.t/1.4))
	setPose(rig,'Stand')
	local roll,pitch,key=neckAt(e.t)
	turnHead(rig,rig.tf.Stand.Head,roll,pitch)
	-- the cracks, on the keys that have one (each one played as he arrives at it)
	local L=NECK_KEYS[#NECK_KEYS][1]
	local loop=e.t>L and math.floor((e.t-1.85)/(L-1.85)) or 0
	local id=loop*100+key
	if id~=e.lastKey then
		e.lastKey=id
		local k=NECK_KEYS[key]
		if k and k[4] then
			local head=rig.bones.Head.TransformedWorldCFrame.Position
			local x=Instance.new('Sound');x.SoundId=k[4]=='long' and 'rbxassetid://9113546532' or 'rbxassetid://9113542363'
			x.Volume=k[4]=='long' and .8 or .95;x.PlaybackSpeed=(k[4]=='long' and .8 or .9)+math.random()*.08
			x.RollOffMode=Enum.RollOffMode.InverseTapered;x.RollOffMinDistance=8;x.RollOffMaxDistance=90
			local at=Instance.new('Attachment');at.WorldPosition=head;at.Parent=workspace.Terrain;x.Parent=at;x:Play()
			task.delay(4,function() at:Destroy() end)
			if k[4]=='long' then Fear.Cue('creak',{at=head,vol=.4,speed=.6,near=6,far=60,life=4}) end
		end
	end
	if e.t>.9 and not e.felt and inView(rig.cf.Position+Vector3.new(0,6,0),.8) then e.felt=true;Fear.Threat('neck',.7,8);Fear.Sting(.5,{silent=true,len=2.4}) end
	-- close enough, or kept waiting: he breaks up
	local root=player.Character and player.Character:FindFirstChild('HumanoidRootPart')
	local near=root and flat(root.Position-rig.cf.Position).Magnitude<15
	-- (Nov 23 b, Ryan: 'an INSANELY SCARY head crunch and vanish') close enough: his head SNAPS round on his neck - a
	-- full half turn in a tenth of a second, one loud crunch, the hit - he holds it there a beat, and breaks up
	if e.crunch then
		local u=math.clamp((os.clock()-e.crunch)/.1,0,1)
		setPose(rig,'Stand');turnYaw(rig,rig.tf.Stand.Head,180*u*u,e.crunchSide)
		if os.clock()-e.crunch>.45 then
			e.gfx=GlitchFx.new(rig,{len=.4,att=rig.att,setAlpha=function(k) alpha(rig,k) end,onScreen=function() return true end,dip=kit.dip})
		end
		return false
	end
	if near or e.t>16 or (root and inRoom(root.Position)) then
		if near and inView(rig.cf.Position+Vector3.new(0,5,0),.6) then
			e.crunch=os.clock();e.crunchSide=math.random()<.5 and 1 or -1
			local head=rig.bones.Head.TransformedWorldCFrame.Position
			Fear.Cue('crunch',{at=head,vol=1.2,speed=.85,near=6,far=70,life=2});Fear.Cue('crunch',{at=head,vol=1,speed=.7,near=6,far=70,life=2})
			Fear.Scare(head,1.2,'neck');Rig.Eyes(rig,.95)
		else
			e.gfx=GlitchFx.new(rig,{len=.75,att=rig.att,setAlpha=function(k) alpha(rig,k) end,onScreen=function() return inView(rig.cf.Position+Vector3.new(0,5,0),.5) end,dip=kit.dip})
		end
	end
	return false
end
-- once, on the way to the core room: the doorway at the end of the hall is in front of you, a good way off, clear
local function hallStep(floor,now,dt,kit)
	-- (Dec 4 c, Ryan: 'he shouldn't stand there at the end of the hall - just remove it') the hall stand is gone
	if true then return false end
	if S.hallDone then return false end
	local root=player.Character and player.Character:FindFirstChild('HumanoidRootPart');local cam=workspace.CurrentCamera
	if not root or not cam then return false end
	if inRoom(root.Position) then S.hallDone=true;return false end -- (already inside: too late for this one)
	local feet=kit.grounded(floor,DOORWAY)
	local d=flat(feet-root.Position).Magnitude
	if d<24 or d>80 then return false end
	if not inView(feet+Vector3.new(0,5,0),.82) then return false end
	if not clear(cam.CFrame.Position,feet+Vector3.new(0,5.8,0)) or not clear(cam.CFrame.Position,feet+Vector3.new(0,1.2,0)) or not roomFor(floor,feet) then return false end
	local rig=newRig(standCF(feet,root.Position-feet),'Stand');if not rig then return false end
	alpha(rig,0)
	S.hallDone=true
	startEv('neck',{rig=rig})
	return true
end

------------------------------------------------------------------ starting the events
local function startEv(kind,fields)
	fields=fields or {}
	fields.kind=kind;fields.t=0
	S.ev=fields
	return fields
end

-- 1 on the way to the core room
local function approachStep(floor,now,dt,kit)
	local a=S.approach
	if a.n>=APPROACH_MAX or os.clock()-a.last<APPROACH_GAP then return end
	local root=player.Character and player.Character:FindFirstChild('HumanoidRootPart');local cam=workspace.CurrentCamera
	if not root or not cam or inRoom(root.Position) then return end
	if flat(root.Position-DRUM).Magnitude>90 then return end
	if math.random()>dt*.5 then return end
	local lv=flat(cam.CFrame.LookVector);if lv.Magnitude<.5 then return end;lv=lv.Unit
	for _,sp in a.spots do if (sp-root.Position).Magnitude<22 then return end end
	for _,ang in {0,6,-6,12,-12} do
		local dir=(CFrame.Angles(0,math.rad(ang),0)*CFrame.new(lv)).Position
		local dist=22+math.random()*8
		local feet=kit.grounded(floor,root.Position-Vector3.new(0,3,0)+dir*dist)
		if math.abs(feet.Y-(root.Position.Y-3))<3 and roomFor(floor,feet) and clear(cam.CFrame.Position,feet+Vector3.new(0,5.8,0)) and clear(cam.CFrame.Position,feet+Vector3.new(0,1,0)) then
			local rig=newRig(standCF(feet,root.Position-feet),'Stand');if not rig then return end
			alpha(rig,0)
			startEv('far',{rig=rig})
			a.n+=1;a.last=os.clock();table.insert(a.spots,root.Position)
			return
		end
	end
end

-- 2 in the room: the director
-- (Nov 22 e) the restart only takes ~30 s, so the director gets 3-4 scares in: the upside-down peek is ALWAYS first,
-- the strobe second (they were 4th and never came round)
-- (Nov 23 c, research: Doors teaches a cue, then a false alarm (Halt's flicker that brings no Rush), then the real
-- thing) the TELL comes first: the lamps stutter in his rhythm, a breath far off, nothing comes. Next time the same
-- stutter means the flicker scare - you learned the cue, and now you dread it
local ORDER_EARLY={'tell','flicker'}
local RED_QUIET=true -- (Nov 24) see Core.Step
local TELL={{0,.3,.03},{.3,.5,1.4},{.5,.95,.03},{.95,1.1,1.3},{1.1,1.7,.03}}
local function tryKind(kind,floor,kit,root,cam)
	local eye=cam.CFrame.Position
	local lv=flat(cam.CFrame.LookVector);if lv.Magnitude<.4 then return false end;lv=lv.Unit
	if kind=='steps' then startEv('steps',{dir=math.random()<.5 and 1 or -1});return true
	elseif kind=='peek' then
		local sv=Vector3.new(-lv.Z,0,lv.X)
		for _,d in {6.5,5.5,8,4.8,9.5} do for _,off in {0,1.2,-1.2,2.4,-2.4} do
			local b=root.Position+lv*d+sv*off
			if inRoom(b) then
				local base,ceil=hangFrom(floor,b,root.Position,PEEK_DROP)
				if base and clear(eye,ceil-Vector3.new(0,PEEK_DROP-.6,0)) then
					local rig=newRig(base,'Stand');if not rig then return false end
					alpha(rig,0)
					startEv('peek',{rig=rig,base=base,ceil=ceil});return true
				end
			end
		end end
		return false
	elseif kind=='clang' then
		for _,ang in {180,150,-150,120,-120} do
			local dir=(CFrame.Angles(0,math.rad(ang),0)*CFrame.new(lv)).Position
			local at=root.Position+dir*(16+math.random()*8)
			if inRoom(at) or ang~=180 then startEv('clang',{at=at});return true end
		end
	elseif kind=='lamps' then startEv('lamps');return true
	elseif kind=='tell' then
		if not kit.flash(TELL,2.4) then return false end
		startEv('tell',{from=root.Position-lv*28});return true
	elseif kind=='flicker' then
		-- three places straight ahead of you, far -> near, each with room for him and a clear line from your eyes
		local spots={}
		for _,d in {15,9,4.6} do
			local found=nil
			for _,ang in {0,5,-5,10,-10} do
				local dir=(CFrame.Angles(0,math.rad(ang),0)*CFrame.new(lv)).Position
				local feet=kit.grounded(floor,root.Position-Vector3.new(0,3,0)+dir*d)
				if math.abs(feet.Y-(root.Position.Y-3))<2.5 and roomFor(floor,feet) and clear(eye,feet+Vector3.new(0,5.8,0)) then found=feet;break end
			end
			if not found then return false end
			table.insert(spots,found)
		end
		local rig=newRig(standCF(spots[1],root.Position-spots[1]),'Stand');if not rig then return false end
		alpha(rig,0)
		local pat,len=kit.flash(FLICKER,FLICKER_LEN)
		if not pat then kill(rig);return false end
		Fear.Duck(FLICKER_LEN+1,.08)
		startEv('flicker',{rig=rig,spots=spots,pat=pat,len=len});return true
	elseif kind=='strobe' then
		-- three places to hang, in front of you, each closer: room for him upside down under the ceiling, in the room
		local rp=RaycastParams.new();rp.FilterType=Enum.RaycastFilterType.Include;rp.FilterDescendantsInstances={floor}
		local spots={}
		local sv=Vector3.new(-lv.Z,0,lv.X)
		for i,d in {13,8.5,4.6} do
			local found=nil
			for _,off in {0,1.5,-1.5,3,-3} do
				local b=root.Position+lv*d+sv*(off+(i==2 and .8 or 0))
				if inRoom(b) then
					-- (Nov 22 e) robust: he hangs from the ceiling with as much of him below it as the room allows (his head
					-- always well above yours); whatever does not fit is up above the tiles, out of sight
					local up=workspace:Raycast(b,Vector3.new(0,40,0),rp)
					if up then
						local room=up.Position.Y-(root.Position.Y+3.2) -- ceiling to just above your head
						local below=math.min(7.5,room)
						if below>=2.4 then
							local base=hangFrom(floor,b,root.Position,below-.1)
							if base then found=base-Vector3.new(0,below,0);break end
						end
					end
				end
			end
			if not found then return false end
			table.insert(spots,found)
		end
		local rig=newRig(spots[1],'Behind');if not rig then return false end
		alpha(rig,0)
		local pat,len=kit.flash()
		if not pat then kill(rig);return false end
		startEv('strobe',{rig=rig,spots=spots,pat=pat,len=len});return true
	elseif kind=='edge' then
		local s=math.random()<.5 and 1 or -1
		for _,ang in {60,52,68} do
			local dir=(CFrame.Angles(0,math.rad(ang*s),0)*CFrame.new(lv)).Position
			local feet=kit.grounded(floor,root.Position-Vector3.new(0,3,0)+dir*(7+math.random()*4))
			if inRoom(feet+Vector3.new(0,2,0)) and roomFor(floor,feet) and clear(eye,feet+Vector3.new(0,5.8,0)) then
				local rig=newRig(standCF(feet,root.Position-feet),'Stand');if not rig then return false end
				alpha(rig,0);startEv('edge',{rig=rig});return true
			end
		end
	elseif kind=='drum' then
		-- behind the drum from where you stand, at its rim on one side: only his head and a shoulder clear it
		local u=flat(root.Position-DRUM);if u.Magnitude<DRUM_R+3 then return false end;u=u.Unit
		local tries={}
		for _,L in {7,7.5,6.5,8} do for _,D in {-3,-2,-4} do for _,sg in {1,-1} do table.insert(tries,{L,D,sg}) end end end
		for i=#tries,2,-1 do local j=math.random(1,i);tries[i],tries[j]=tries[j],tries[i] end
		for _,t in tries do
			local v=Vector3.new(-u.Z,0,u.X)*t[3]
			local show=kit.grounded(floor,DRUM+u*t[2]+v*t[1])
			if clear(eye,show+Vector3.new(0,6.2,0)) and not clear(eye,show-v*1.3+Vector3.new(0,3,0)) and inView(show+Vector3.new(0,5,0)) and roomFor(floor,show) then
				local hide=kit.grounded(floor,show-v*2.2)
				local rig=newRig(standCF(hide,root.Position-show),'Stand');if not rig then return false end
				alpha(rig,0);startEv('drum',{rig=rig,show=show,hide=hide,faceTo=root.Position-show});return true
			end
		end
	elseif kind=='doorway' then
		-- only when the doorway is behind you (you find him when you turn round)
		local feet=kit.grounded(floor,DOORWAY)
		if inView(feet+Vector3.new(0,5,0),.2) then return false end
		if not clear(eye,feet+Vector3.new(0,5.5,0)) or not roomFor(floor,feet) then return false end
		local rig=newRig(standCF(feet,root.Position-feet),'Stand');if not rig then return false end
		alpha(rig,0);startEv('doorway',{rig=rig});return true
	elseif kind=='ceiling' then
		-- hanging upside down from the ceiling a little in front of you, his head well above yours
		local rp=RaycastParams.new();rp.FilterType=Enum.RaycastFilterType.Include;rp.FilterDescendantsInstances={floor}
		local base=root.Position+lv*3.2
		local up=workspace:Raycast(base,Vector3.new(0,40,0),rp);if not up then return false end
		local ceil=up.Position
		if ceil.Y-root.Position.Y<10.5 then return false end -- (too low: his head would be in yours)
		if not roomFor(floor,ceil-Vector3.new(0,.05,0),true) then return false end
		local cf=CFrame.lookAt(ceil,ceil+(-lv))*CFrame.Angles(0,0,math.pi) -- feet on the ceiling, upside down, facing you
		local rig=newRig(cf,'Behind') or newRig(cf,'Stand');if not rig then return false end
		alpha(rig,0)
		Fear.Cue('drip',{at=root.Position+Vector3.new(0,1.2,0)+lv*.8,vol=.8,near=3,far=30,life=3,muffle=false})
		startEv('ceiling',{rig=rig});return true
	end
	return false
end
local function roomStep(floor,now,dt,kit)
	local r=S.room
	local root=player.Character and player.Character:FindFirstChild('HumanoidRootPart');local cam=workspace.CurrentCamera
	if not root or not cam or not inRoom(root.Position) then r.next=nil;return end
	if r.n>=ROOM_MAX then return end
	if not r.next then r.next=os.clock()+2.5+math.random()*1.5;return end
	if os.clock()<r.next then return end
	r.next=os.clock()+ROOM_GAP[1]+math.random()*(ROOM_GAP[2]-ROOM_GAP[1])
	-- what is left, in a loose order (quiet ones first); the ceiling only once the restart is well under way
	local left={}
	for _,k in ORDER_EARLY do if not r.used[k] then table.insert(left,k) end end
	local p=floor:GetAttribute('RebootProgress') or 0
	-- ((Nov 23) the late 'ceiling' hang is gone: the peek already drops him from the ceiling - no idea twice)
	-- a little shuffle inside the order, so no two runs are the same
	if left[1]=='tell' then -- (the false alarm always comes before the flicker)
	elseif #left>=3 and math.random()<.5 and left[1]~='ceiling' and left[1]~='peek' then left[2],left[3]=left[3],left[2] elseif #left>=2 and math.random()<.5 and left[1]~='ceiling' and left[1]~='peek' then left[1],left[2]=left[2],left[1] end
	for _,k in left do
		if tryKind(k,floor,kit,root,cam) then r.used[k]=true;r.n+=1;return end
	end
end

------------------------------------------------------------------ 3 the zone
local function zoneSpot(floor,kit)
	for i=1,20 do
		local o=ZONE and (ZONE.Position+Vector3.new(math.random(-14,14),-3,math.random(2,24))) or nil
		if o then local feet=kit.grounded(floor,o);if inRoom(feet+Vector3.new(0,3,0)) and roomFor(floor,feet) then return feet end end
	end
	return kit.grounded(floor,ZONE.Position)
end
local function runPose(rig,c,dist)
	c.phase+=dist/(2*Poses.RunStride*SCALE)
	local NF=Poses.RunFrames or 4
	local x=(c.phase%1)*NF;local i=math.floor(x);local u=x-i
	local A1,B1=rig.tf['R'..(i+1)],rig.tf['R'..((i+1)%NF+1)]
	if A1 and B1 then
		c.cur=c.cur or {}
		for _,n in Order do local w=A1[n]:Lerp(B1[n],u);c.cur[n]=c.cur[n] and c.cur[n]:Lerp(w,.5) or w;rig.bones[n].Transform=c.cur[n] end
	end
end
local function chaseStep(floor,now,dt,kit,inZone)
	local c=S.chase;if not c then return end
	local root=player.Character and player.Character:FindFirstChild('HumanoidRootPart');local cam=workspace.CurrentCamera
	if not root or not cam then kill(c.rig);S.chase=nil;return end
	local rig=c.rig
	if not rig then return end -- (still finding his way)
	c.t+=dt
	if c.gone then
		-- (Nov 22 d, Ryan: 'when he fades out from running from you it's weird - make him glitch out instead') back in the
		-- room (or into a vent): he breaks apart mid-stride - wrong poses, jumping sideways, frames dropping - and is gone
		-- (Nov 22 e, Ryan: 'the glitch isn't glitching') the shared signal-break (Utilities.MartyGlitchFx)
		if c.burst then c.burst:Finish();c.burst=nil end
		if not c.gfx then c.gfx=GlitchFx.new(rig,{len=.7,att=rig.att,setAlpha=function(k) alpha(rig,k) end,onScreen=function() return inView(c.pos+Vector3.new(0,4,0),.5) end,dip=kit and kit.dip}) end
		if c.gfx:Step(dt) then kill(rig);S.chase=nil end
		return
	end
	if c.caught then return end
	if inZone then c.gone=os.clock();return end
	alpha(rig,smooth(c.t/.6))
	-- re-path to you every half second
	if (not c.pts or os.clock()-c.pathAt>.5) and not c.computing then
		c.computing=true
		local from,to=c.pos+Vector3.new(0,2.5,0),root.Position
		task.spawn(function()
			local path=PathfindingService:CreatePath({AgentRadius=1.4,AgentHeight=7,AgentCanJump=false,WaypointSpacing=4})
			local ok=pcall(function() path:ComputeAsync(from,to) end)
			if ok and path.Status==Enum.PathStatus.Success then
				local pts={};for _,w in path:GetWaypoints() do table.insert(pts,w.Position) end
				c.pts=pts;c.wi=2
			end
			c.pathAt=os.clock();c.computing=false
		end)
	end
	local target
	local toYou=flat(root.Position-c.pos)
	if toYou.Magnitude<9 and clear(c.pos+Vector3.new(0,3,0),root.Position,{rig.model}) then target=root.Position
	elseif c.pts then
		while c.wi<=#c.pts and flat(c.pts[c.wi]-c.pos).Magnitude<1.2 do c.wi+=1 end
		target=c.pts[math.min(c.wi,#c.pts)]
	end
	if target then
		c.speed=math.min(CHASE_SPEED,math.max(CHASE_SPEED0,c.speed+dt*3))
		local d=flat(target-c.pos);local st=math.min(d.Magnitude,c.speed*dt)
		local dir=d.Magnitude>.01 and d.Unit or flat(rig.cf.LookVector)
		c.dir=c.dir and c.dir:Lerp(dir,1-math.exp(-dt*9)).Unit or dir
		c.pos=kit.grounded(floor,c.pos+dir*st)
		place(rig,standCF(c.pos,c.dir))
		local before=c.phase
		runPose(rig,c,st)
		if math.floor(c.phase*2)~=math.floor(before*2) then step(c.pos,.9,.72) end
		-- glitching as he runs (a fifth of a second every second or two), his rasp, the building round him
		c.gNext=c.gNext or os.clock()+1
		-- (Nov 23 c) calmer: every 3-5.5 s, mostly a silent dropped frame; 1 in 4 a loud tear
		if false and not c.burst and os.clock()>=c.gNext then c.gNext=os.clock()+3+math.random()*2.5;local big=math.random()<.25;c.burst=GlitchFx.new(rig,{len=big and .22 or .08,keep=true,loud=big,quiet=not big,att=rig.att,setAlpha=function(k) alpha(rig,k) end,onScreen=function() return inView(c.pos+Vector3.new(0,4,0),.5) end}) end
		if c.burst and c.burst:Step(dt) then c.burst=nil end
		c.rasp=(c.rasp or .5)-dt
		if c.rasp<=0 then c.rasp=1.2+math.random()*.9;Fear.Cue('growl',{at=rig.att,vol=.9,speed=.5+math.random()*.1,near=6,far=90,life=3,fadeAfter=1.4,fadeTime=.5}) end
		if math.random()<dt*.4 then Fear.Cue(math.random()<.5 and 'scrape' or 'rattle',{at=c.pos+Vector3.new(0,4,0),vol=.7,near=8,far=100,life=4,fadeAfter=2}) end
		if not c.seen and inView(c.pos+Vector3.new(0,5,0)) and clear(cam.CFrame.Position,c.pos+Vector3.new(0,5,0),{rig.model}) then c.seen=true end -- (Nov 30 b: no gasp / pant)
	end
	if flat(root.Position-c.pos).Magnitude<CATCH_DIST then
		-- (Nov 22 c) no face, no scream: the view sinks to black and you come to inside the room
		c.caught=os.clock()
		if c.burst then c.burst:Finish();c.burst=nil end
		Fear.Jumpscare({dur=.5,hold=1.1,onBlack=function()
			kill(rig)
			local spot=zoneSpot(floor,kit)
			local scr=Refs.Find(floor,'RebootScreen')
			local look=scr and flat(scr.Position-spot) or Vector3.new(0,0,-1)
			if look.Magnitude<.1 then look=Vector3.new(0,0,-1) end
			pcall(function() player.Character:PivotTo(CFrame.lookAt(spot+Vector3.new(0,3.2,0),spot+Vector3.new(0,3.2,0)+look.Unit)) end)
			pcall(function() root.AssemblyLinearVelocity=Vector3.zero end)
			task.delay(1.2,function() if S.chase==c then S.chase=nil end;S.out=0;S.lastCatch=os.clock() end)
		end})
	elseif c.t>25 then kill(rig);S.chase=nil end
end
local function startChase(floor,kit)
	local root=player.Character and player.Character:FindFirstChild('HumanoidRootPart');local cam=workspace.CurrentCamera
	if not root or not cam or not ZONE then return end
	S.chase={t=0,speed=0,phase=0,pathAt=0,computing=true}
	local c=S.chase
	local away=flat(root.Position-ZONE.Position);away=away.Magnitude>.1 and away.Unit or -flat(cam.CFrame.LookVector).Unit
	task.spawn(function()
		-- somewhere 24-38 studs off, on YOUR side away from the room (so he never blocks the way back), out of sight
		local best
		local function try(feet)
			if math.abs(feet.Y-(root.Position.Y-3))>4 or not roomFor(floor,feet) then return false end
			if inView(feet+Vector3.new(0,4,0)) and clear(cam.CFrame.Position,feet+Vector3.new(0,4,0)) then return false end
			local path=PathfindingService:CreatePath({AgentRadius=1.4,AgentHeight=7,AgentCanJump=false,WaypointSpacing=4})
			local ok=pcall(function() path:ComputeAsync(feet+Vector3.new(0,2.5,0),root.Position) end)
			if not ok or path.Status~=Enum.PathStatus.Success then return false end
			local pts={};for _,w in path:GetWaypoints() do table.insert(pts,w.Position) end
			local len=0;for k=2,#pts do len+=(pts[k]-pts[k-1]).Magnitude end
			-- a real way to you: it starts where he stands, ends at you, and is never shorter than the straight line
			if #pts>=2 and flat(pts[1]-feet).Magnitude<4 and flat(pts[#pts]-root.Position).Magnitude<5 and len>=flat(root.Position-feet).Magnitude*.95 and len<80 then best={feet=feet,pts=pts};return true end
			return false
		end
		for i=1,16 do
			local a=math.rad((i*137.5)%360);local dir=Vector3.new(math.cos(a),0,math.sin(a))
			if dir:Dot(away)<-.1 then continue end
			if try(kit.grounded(floor,root.Position-Vector3.new(0,3,0)+dir*(24+math.random()*14))) then break end
		end
		if not best then for _,p in DOOR do if try(kit.grounded(floor,p)) then break end end end
		if S.chase~=c then return end
		if not best or inRoom(root.Position) then S.chase=nil;return end
		c.pos=best.feet;c.pts=best.pts;c.wi=2;c.pathAt=os.clock();c.computing=false
		local first=flat((best.pts[2] or root.Position)-best.feet)
		c.rig=newRig(standCF(best.feet,first.Magnitude>.1 and first or flat(root.Position-best.feet)),'R1')
		if c.rig then alpha(c.rig,0) else S.chase=nil end
	end)
end

------------------------------------------------------------------ every frame
function Core.Step(floor,now,dt,kit)
	if REALISM then dt=math.min(dt,1/30) end
	if S.floorRef~=floor then reset(floor) end
	if not S.framed then local z=Refs.Find(floor,'RebootZone');if not z then return end;setFrame(z);S.framed=true end
	local stage=floor:GetAttribute('Stage')
	local bAt=floor:GetAttribute('BlackoutAt');local back=floor:GetAttribute('PowerBackAt')
	local live=stage=='Reboot' and type(bAt)=='number' and not back and now-bAt>8
	local char=player.Character;local root=char and char:FindFirstChild('HumanoidRootPart')
	local hum=char and char:FindFirstChildOfClass('Humanoid')
	local downed=(player:GetAttribute('EHKnockedUntil') or 0)>now or player:GetAttribute('EHInVent')~=nil or not hum or hum.Health<=0
	if not live or not root or downed then
		if S.ev then if S.ev.rig then kill(S.ev.rig) end;S.ev=nil end
		-- (in a vent, knocked down, or the restart over: a running Marty glitches out - he never just pops)
		if S.chase and not S.chase.caught then
			if S.chase.rig and S.chase.rig.model.Parent then
				if not S.chase.gone then S.chase.gone=os.clock() end
				pcall(chaseStep,floor,now,dt,kit,true)
			else S.chase=nil end
		end
		S.out=0
		return
	end
	-- (Nov 24, Ryan: 'when it turns red it shouldn't scare you OTHER than the two fade outs and one where he appears
	-- and the next moment he is gone'; 'you shouldn't be able to get captured until you go to the room') RED_QUIET: in
	-- the red phase this module does nothing at all - no core-room flicker or false alarm, no neck in the doorway, no
	-- out-of-the-zone chase. The red phase is the server's three beats (GameServer.Floors.MartyFloor4) and nothing else.
	if RED_QUIET then S.out=0;return end
	-- the zone (= the core room)
	local started=floor:GetAttribute('RebootStartedAt')~=nil
	local inZone=inRoom(root.Position)
	if started and ZONE then
		if inZone then S.out=math.max(0,S.out-dt*3) else S.out+=dt end
		if S.out>=OUT_WARN*.5 then Fear.Threat('zone',math.clamp(.3+(S.out-OUT_WARN*.5)/(OUT_LIMIT-OUT_WARN*.5)*.5,0,.8),.3) end
		-- the warning: running steps far off in the dark, closer every second you stay out
		if S.out>=OUT_WARN and not S.chase and os.clock()-S.lastCatch>CATCH_COOLDOWN then
			S.warnT=(S.warnT or 0)+dt
			local gap=math.max(.3,.55-(S.out-OUT_WARN)*.06)
			if S.warnT>=gap then S.warnT=0
				local cam=workspace.CurrentCamera
				local bk=-flat(cam.CFrame.LookVector).Unit
				local k=math.clamp((S.out-OUT_WARN)/(OUT_LIMIT-OUT_WARN),0,1)
				step(root.Position+bk*(36-18*k)-Vector3.new(0,2.8,0),.35+.5*k,.72)
			end
		end
		if S.out>=OUT_LIMIT and not S.chase and os.clock()-S.lastCatch>CATCH_COOLDOWN and os.clock()-S.lastTry>2 and not kit.busy() then
			S.lastTry=os.clock()
			if S.ev then if S.ev.rig then kill(S.ev.rig) end;S.ev=nil end
			startChase(floor,kit)
		end
	end
	if S.chase then Fear.Threat('chase',.95,.3);if S.chase.rig and not S.chase.gone then Fear.Music(.85,.4) end;pcall(chaseStep,floor,now,dt,kit,inZone);return end
	-- one event at a time (never on top of the real one or of another local scare)
	if S.ev then
		local fn=EV[S.ev.kind];S.ev.dt=dt
		local ok,done=pcall(fn,S.ev,dt,kit)
		if not ok or done then if S.ev and S.ev.rig then kill(S.ev.rig) end;S.ev=nil end
		return
	end
	if kit.busy() then return end
	-- (Nov 22 f, Ryan: 'he doesn't do the head peek from the top in the facilitator room') the room's scares only
	-- wait while the real Marty is actually on your screen (they used to wait whenever he was within 22 studs, which
	-- during the restart was most of the time)
	if not (kit.realSeen and kit.realSeen()) then roomStep(floor,now,dt,kit) end
	if S.ev or kit.realClose(root.Position) then return end
	if not hallStep(floor,now,dt,kit) then approachStep(floor,now,dt,kit) end
end

function Core.Busy() return S.ev~=nil or S.chase~=nil end
function Core.Clear() reset(nil) end
Core.InRoom=function(p) return inRoom(p) end
return Core
