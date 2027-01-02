--!nonstrict
-- MARTY'S DEATH SCENE - Floor 4, the final chase. Client only - ONLY the caught player sees this from inside it
-- (everyone else sees him holding them up by the neck: MartyFloor4 client, state Kill + heldStep). Played when the
-- server sets EHMartyKillAt on you (GameServer.Floors.MartyFloor4:_Kill lifts you by the neck, then drops you DOWNED
-- KILL_SECONDS later). Unskippable: controls locked (EHCinematic), the camera is ours for the whole scene.
-- (Nov 22 e, Ryan: 'Marty shall hold them by their neck... include that in the cutscene'; 'the teeth should be from
-- HIS MOUTH opening wide'. NO GORE: no blood, no wounds. Roblox Community Standards safe.)
-- (Nov 23, Ryan: 'with the tongue forget it... and the teeth just make him smirk and then scream at you and the
-- camera rumbles vastly' - so: NO teeth, NO tongue. He smirks, then screams in your face: a dark open mouth, the
-- view shaking hard, then a hard cut to black.)
-- (timeline: the T_ constants below, Nov 24)
--   0.00  his hand closes on your neck: the view jerks up off the floor to his face, arm's length away (Hold1)
--   0.30  you hang there, the view held dead still on his face; heart, a low rumble
--   0.60  he smirks at you; a slow breath out of him
--   1.15  he draws you in to his face (Hold2), something scrapes in the walls
--   1.40  SILENCE
--   1.65  he SCREAMS at you: his head snaps forward and his mouth tears open from a slit into a black, stretched,
--         fanged scream on HIS OWN FACE (Nov 24 b: Blender face rig - MartyRig.Face / Config.MartyScreamPose; his face
--         dims down through the catch); the view lunges in and RUMBLES
--   3.60  hard cut to black on the peak of the scream
--   4.50  the server drops you - you come to on the floor, DOWNED (SurvivalService)
-- (MartyMaw was never shown; its code was removed and the model stashed in ServerStorage.BW_Stash_Dec13.cleanup, Dec 20.)
-- (R48, Dec 12) REALISM: a grounded catch. The grab lands with a hit-stop and a whiplash bump, the hold chokes you
-- (blur creeps in, the vignette pulses with your heart), he re-tilts his head once while he studies you, the pull-in
-- has a tell and a lag, the scream shake is heavy and rides his two breath pushes, and the black cuts in on his face
-- surging at the lens with every cut sound stopped dead. false = the Dec 4 c cut. The T_ timings never change
-- (the server's KILL_SECONDS / HOLD_IN match them).
local REALISM=true
-- (Dec 22 m, Ryan: 'when he catches you it doesn't look scary at all, I need him to ROAR') on Floor 4 the catch is now
-- Utilities.MartyCatch (its own timeline is at the top of that file; same total length, same moment control returns).
-- false = this older cut on Floor 4 too. Other floors always play this one.
local F4_ROAR=true
local RunService=game:GetService('RunService')
local Players=game:GetService('Players')
local SoundService=game:GetService('SoundService')
local Lighting=game:GetService('Lighting')
local RS=game:GetService('ReplicatedStorage')
local Rig=require(RS.Game.Shared.Utilities.MartyRig)
local Poses=require(RS.Game.Shared.Config.MartyF4Poses)
local Order=require(RS.Game.Shared.Config.MartyPeekPoses).Order
local Fear=require(RS.Game.Shared.Utilities.MartyFear)
local Anim=require(RS.Game.Shared.Utilities.MartyAnim) -- (Dec 4 c) the scream's face + head, in phases (one module)

local Cut={}
local player=Players.LocalPlayer
local playing=nil
-- (Nov 24, Ryan: 'the time when he picks you up should be a bit faster... HE NEEDS TO SCREAM AT YOU - look at the
-- reference where everything opens its mouth') the whole scene is quicker (GameServer.Floors.MartyFloor4 matches:
-- KILL_SECONDS, HOLD_IN, the 0.3 s lift) and the scream is a real open mouth: a black, stretched, unhinged mouth
-- that tears open from a slit at his lips and drops past his chin (parts only - no teeth, no tongue, nothing gory)
-- (research, Nov 24: J-horror's 'ma' - the beat of dead silence before the hit is what makes it land: 0.35 s here)
-- (Nov 25, Ryan: 'he should look at you then start screaming... a clean animation of him screaming which shakes the
-- camera') the scream is held longer before the black (2.2 s, was 1.6); the server's KILL_SECONDS matches LEN
-- (Nov 26 b, Ryan: 'faster - grab, smirk, scream; he looks at you too long') grab 0.3 -> smirk 0.6 -> drawn in 1.15 ->
-- the silent beat 1.4 -> SCREAM 1.65 -> black 3.6. The server's KILL_SECONDS / HOLD_IN (GameServer.Floors.MartyFloor4) match
local T_GRIP,T_SMIRK,T_PULL,T_SIL,T_SCREAM,T_BLACK=.3,.6,1.15,1.4,1.65,3.6
local LEN=4.5
-- the scream mouth sits on his lips: measured on the rig in Studio (Head bone space, Nov 24)
local SCREAM_L=Vector3.new(.052,.153,-.584)
local SCREAM_H,SCREAM_W=.44,.29
-- where his mouth is on his head, in the Head bone's own space (measured on the rig in Studio)
local MOUTH_L=Vector3.new(-.04,.281,-.293)
local FACE_L=Vector3.new(0,.342,-.94)
local UP_L=Vector3.new(-.243,.912,.332)

local function smooth(u) u=math.clamp(u,0,1);return u*u*(3-2*u) end
local function smoother(u) u=math.clamp(u,0,1);return u*u*u*(u*(u*6-15)+10) end
local function flat(v) return Vector3.new(v.X,0,v.Z) end
-- (R48 helpers) Quart in/out; one damped overshoot that starts at 1 and settles to 0 (~1% undershoot, never bouncy);
-- a short push: sharp rise into x=0, then it dies away
local function quart(u) u=math.clamp(u,0,1);return u<.5 and 8*u^4 or 1-(-2*u+2)^4/2 end
local function settle(u) u=math.clamp(u,0,1);return math.exp(-5*u)*math.cos(u*math.pi*1.5)*(1-u) end
local function push(x) return x<0 and math.exp(-(x/.04)^2) or math.exp(-x*5) end
-- trauma shake (Eiserloh, GDC 2016): amplitude = trauma^2, slow noise (~5 Hz, a little 11 Hz grit), mostly rotation.
-- Returns a camera-space CFrame offset; rotOnly keeps the eye where it is (his grip stays under the view)
local function traumaShake(t,tr,rotOnly)
	local a=math.clamp(tr,0,1);a=a*a;if a<.0005 then return CFrame.identity end
	local function n(f,s) return math.clamp(2*math.noise(t*f,s)+.6*math.noise(t*f*2.3,s+40),-1,1) end
	local rot=CFrame.Angles(math.rad(5)*n(5,21)*a,math.rad(5)*n(4.6,22)*a,math.rad(7)*n(3.4,23)*a)
	if rotOnly then return rot end
	return CFrame.new(n(6,24)*.06*a,n(5.5,25)*.06*a,0)*rot
end

local okCatch,Catch=false,nil
if F4_ROAR then okCatch,Catch=pcall(require,RS.Game.Shared.Utilities:FindFirstChild('MartyCatch')) end
-- Floor 4 only: where he stands (the same spot the older cut uses below), handed to the new scene. false = play the older cut
local function catchF4(killAt)
	if not (F4_ROAR and okCatch) then return false end
	local rt=workspace:FindFirstChild('Runtime');local env=rt and rt:FindFirstChild('DescentEnvironment');local floor=nil
	if env then for _,x in env:GetChildren() do if x:GetAttribute('EncounterId')=='Level4' then floor=x end end end
	if not floor then return false end
	local mp,yaw=floor:GetAttribute('MartyPos'),floor:GetAttribute('MartyYaw')
	if typeof(mp)~='Vector3' or type(yaw)~='number' then return false end
	local ok,on=pcall(Catch.Play,killAt,CFrame.new(mp)*CFrame.Angles(0,yaw,0),{source=function() return workspace:FindFirstChild('MartyF4Local') end}) -- (R112: the scream grows out of the one who has you)
	if not ok then warn('[MartyDeathCut] '..tostring(on)) end
	return ok and on==true
end

function Cut.Busy() return playing~=nil or (okCatch and Catch.Busy()) end


function Cut.Play(killAt,plant)
 if playing then return end
 if plant and plant:GetAttribute('EncounterId')=='Level3' then
  local mp=plant:GetAttribute('MF3Pos')
  if okCatch and typeof(mp)=='Vector3' then
   local feet=CFrame.new(mp)*CFrame.Angles(0,plant:GetAttribute('MF3Yaw') or 0,0)
   local ok,on=pcall(Catch.Play,killAt,feet)
   if ok and on then return end
   if not ok then warn('[MartyDeathCut] F3 capture: '..tostring(on)) end
  end
 elseif catchF4(killAt) then return end
	local cam=workspace.CurrentCamera;if not cam then return end
	local char=player.Character;local root=char and char:FindFirstChild('HumanoidRootPart');if not root then return end
	playing=killAt
	player:SetAttribute('EHCinematic',true) -- controls locked, HUD away
	local pg=player:FindFirstChild('PlayerGui');local g=pg and pg:FindFirstChild('MartyJumpscare')
	if g then g.Enabled=true;g.Black.Visible=true;g.Black.BackgroundTransparency=1;g.Flash.BackgroundTransparency=1;g.Vignette.Visible=true
		for _,e in g.Vignette:GetChildren() do if e:IsA('Frame') then e.BackgroundTransparency=1 end end end
	local fov0=cam.FieldOfView
	cam.CameraType=Enum.CameraType.Scriptable
	local eye0=cam.CFrame
	-- your own head and body are hidden from your own view (the camera is in your head) - but NOT your arms: (Nov 22 f,
	-- Ryan: 'I should see his arms in front of mine') your hands are up clawing at his wrist (heldStep), in front of you
	local ARMS={LeftUpperArm=1,LeftLowerArm=1,LeftHand=1,RightUpperArm=1,RightLowerArm=1,RightHand=1}
	-- (Nov 26, Ryan: 'your whole avatar is in the way, I can't see anything') none of you is drawn on your own screen now
local mine={};for _,d in char:GetDescendants() do if d:IsA('BasePart') or d:IsA('Decal') then table.insert(mine,{d=d,show=false}) end end
	local function hideMine() for _,e in mine do if e.d.Parent then local v=e.show and 0 or 1;if e.d.LocalTransparencyModifier~=v then e.d.LocalTransparencyModifier=v end end end end
	hideMine()
	-- (Nov 30, Ryan: 'when he grabs you it should be ONE person not multiple - I can see multiple') while the cut plays,
	-- every OTHER copy of him on this screen (the floor rig, the core one, a scare, the one behind you) is hidden, so
	-- the only Marty you see is the one holding you. They get their own look back when the cut ends.
	local hidden={}
	-- (Dec 1, Ryan: 'make sure yourself cannot be seen during the cutscene... clean, because when he grabs you many
	-- things overlap') EVERYTHING but him is taken off your screen while he has you, every frame (so a torch, hat or
	-- item that appears mid-scene is caught too): your own body and whatever you hold or wear, the first-person view
	-- model on the camera, your crew's bodies, every other copy of him, their lights / particles / name tags.
	local function hideModel(x)
		local function one(p)
			if (p:IsA('BasePart') or p:IsA('Decal') or p:IsA('Texture')) then
				if p.LocalTransparencyModifier~=1 then if hidden[p]==nil then hidden[p]=p.LocalTransparencyModifier end;p.LocalTransparencyModifier=1 end
			elseif (p:IsA('Light') or p:IsA('ParticleEmitter') or p:IsA('Beam') or p:IsA('Trail') or p:IsA('BillboardGui') or p:IsA('SurfaceGui') or p:IsA('Highlight')) and p.Enabled then
				hidden[p]='en';p.Enabled=false
			end
		end
		one(x);for _,p in x:GetDescendants() do one(p) end
	end
	local function hideOthers()
		for _,x in workspace:GetChildren() do
			if x:IsA('Model') and x.Name:sub(1,5)=='Marty' and x.Name~='MartyDeathCut_' then hideModel(x) end
		end
		for _,pl in Players:GetPlayers() do if pl.Character and pl.Character.Parent then hideModel(pl.Character) end end
		for _,x in cam:GetChildren() do if x:IsA('Model') or x:IsA('BasePart') or x:IsA('Folder') then hideModel(x) end end
	end
	local function restoreOthers()
		for p,v in hidden do if p.Parent then if v=='en' then p.Enabled=true else p.LocalTransparencyModifier=v end end end
		table.clear(hidden)
	end
	-- no HUD at all: every other screen GUI is switched off (and held off) until the cut ends
	local guisOff={}
	local function hideGuis()
		local pg=player:FindFirstChild('PlayerGui');if not pg then return end
		for _,x in pg:GetChildren() do
			if x:IsA('ScreenGui') and x.Name~='MartyJumpscare' and x.Enabled then x.Enabled=false;guisOff[x]=true end
		end
	end
	local function restoreGuis() for x in guisOff do if x.Parent then x.Enabled=true end end;table.clear(guisOff) end
	-- (Dec 1, research: isolate the threat - Monochrome / House of Locust frame the face against black) the world
	-- past a few studs sinks into black fog, so only his face and his arm are left in the frame. Put back after.
	local fogSave={FogStart=Lighting.FogStart,FogEnd=Lighting.FogEnd,FogColor=Lighting.FogColor}
	local atmos={};for _,x in Lighting:GetChildren() do if x:IsA('Atmosphere') then table.insert(atmos,x);x.Parent=nil end end
	local blurOff={};for _,x in cam:GetChildren() do if x:IsA('PostEffect') and x.Enabled then x.Enabled=false;table.insert(blurOff,x) end end
	local function fog(k)
		Lighting.FogColor=Color3.new(0,0,0)
		Lighting.FogStart=fogSave.FogStart+(2.5-fogSave.FogStart)*k
		Lighting.FogEnd=fogSave.FogEnd+(10-fogSave.FogEnd)*k
	end
	local function restoreWorld()
		Lighting.FogStart=fogSave.FogStart;Lighting.FogEnd=fogSave.FogEnd;Lighting.FogColor=fogSave.FogColor
		for _,x in atmos do x.Parent=Lighting end;table.clear(atmos)
		for _,x in blurOff do if x.Parent then x.Enabled=true end end;table.clear(blurOff)
	end
	hideOthers();hideGuis();fog(1)
	-- him, exactly where the server has him (MartyPos / MartyYaw), holding you up by the neck
	local floor=nil;do local rt=workspace:FindFirstChild('Runtime');local env=rt and rt:FindFirstChild('DescentEnvironment');if env then for _,x in env:GetChildren() do if x:GetAttribute('EncounterId')=='Level4' then floor=x end end end end
	local mp=floor and floor:GetAttribute('MartyPos');local yaw=floor and floor:GetAttribute('MartyYaw')
	local feet
	if typeof(mp)=='Vector3' and type(yaw)=='number' then feet=CFrame.new(mp)*CFrame.Angles(0,yaw,0)
	else local f=flat(cam.CFrame.LookVector);if f.Magnitude<.1 then f=Vector3.new(0,0,-1) end;local p=root.Position-Vector3.new(0,3,0)+f.Unit*2.9;feet=CFrame.lookAt(p,p-f.Unit) end
	local rig=Rig.Build(feet,Poses.Poses)
	local light=nil
	if rig then
		for _,x in rig.model:GetDescendants() do if x:IsA('BasePart') then x.CanQuery=false;x.CanTouch=false;x.CastShadow=true end end
		rig.model.Name='MartyDeathCut_';rig.model.Parent=workspace
		Rig.Set(rig,Poses.Poses.Hold1 and 'Hold1' or 'Reach');Rig.Eyes(rig,.35)
		-- the only light at the end: weak and cold, from below his face (your torch, hanging from your hand)
		local att=Instance.new('Attachment');att.Name='CutLight';att.Parent=rig.model.PrimaryPart
		att.WorldPosition=(feet*CFrame.new(.7,4.6,-1.6)).Position
		light=Instance.new('PointLight');light.Brightness=0;light.Range=6;light.Color=Color3.fromRGB(214,222,224);light.Shadows=false;light.Parent=att
	end
	local maw=nil
	-- (Nov 24 b, Ryan: 'embed the scream in the model, use Blender, make it an animation, don't put it on top') no more
	-- parts over his face: HIS OWN face screams (MartyRig.Face - the Blender scream, Config.MartyScreamPose)
	local sm=nil
	-- (Ryan: 'dim his face tone down when he catches you') a dark fill over him, deeper when he screams
	local dim=nil
	if rig then dim=Instance.new('Highlight');dim.Name='MartyDim';dim.FillColor=Color3.fromRGB(16,10,10);dim.FillTransparency=1;dim.OutlineTransparency=1;dim.DepthMode=Enum.HighlightDepthMode.Occluded;dim.Adornee=rig.model;dim.Parent=rig.model end
	local mouthLight=Instance.new('Attachment');mouthLight.Name='MouthLight';mouthLight.Parent=workspace.Terrain
	do local l=Instance.new('PointLight');l.Name='Glow';l.Brightness=0;l.Range=5;l.Color=Color3.fromRGB(226,220,206);l.Shadows=false;l.Parent=mouthLight end
	local function pose(a,b,u)
		if not rig then return end
		local A,B=rig.tf[a] or rig.tf.Reach,rig.tf[b] or rig.tf.Reach
		for _,n in Order do rig.bones[n].Transform=A[n]:Lerp(B[n],u) end
	end
	local function mouthFrame()
		local h=rig.bones.Head.TransformedWorldCFrame
		local m=h*SCREAM_L;local f=h:VectorToWorldSpace(FACE_L);local u=h:VectorToWorldSpace(UP_L)
		return CFrame.lookAt(m,m+f,u),m-u*(SCREAM_H*.4),f
	end
	local function headPos() return rig and rig.bones.Head.TransformedWorldCFrame.Position or (feet*CFrame.new(0,6.3,-.4)).Position end
	-- your eyes: in your head, which is in his hand (the server lifts your body - HOLD_NECK in MartyFloor4)
	-- (Nov 23 d, Ryan: 'I shouldn't see his arm go up and down, it should be around my neck') your eyes ride on HIS
	-- grip: just above his right hand (Hold1/Hold2 keep it ~2 studs out at neck height), so his hand is always round
	-- your neck, under the view, and never bobs about in front of you
	local eyeS=nil
	local function eyePos(dt)
		local want
		if rig and rig.bones.RightHand then
			local hp=rig.bones.RightHand.TransformedWorldCFrame.Position
			local out=flat(hp-feet.Position);out=out.Magnitude>.1 and out.Unit or -feet.LookVector
			want=hp+Vector3.new(0,.62,0)+out*.3
			-- (Nov 26 b, Ryan: 'his right shoulder overlaps in the POV - make it clean') the grip is ~1.4 studs to his right, so
			-- looking back at his face from there skimmed his shoulder: the view keeps its height and distance but sits only
			-- .35 to his right of his centreline - his hand still round your neck under the view, the shoulder out of frame
			local rv=feet.RightVector;local lat=(want-feet.Position):Dot(rv)
			if lat>.35 then want-=rv*(lat-.35) end
		else want=root.Position+Vector3.new(0,1.55,0) end
		-- (Nov 26, Ryan: 'his hand rocks a bit - it should go around the neck') the view is held rigidly just above his grip
		eyeS=want
		return eyeS
	end
	local grade=Instance.new('ColorCorrectionEffect');grade.Name='MartyDeathGrade';grade.Parent=Lighting
	-- (R48) hypoxia: a blur of our own creeps in while he chokes you (gone in the held breath; destroyed in finish)
	local blur=nil
	if REALISM then blur=Instance.new('BlurEffect');blur.Name='MartyDeathBlur';blur.Size=0;blur.Parent=Lighting end
	-- (R48) every sound the cut starts is kept, so the black can stop them all dead (Fear.Clear does not stop cues).
	-- track(fn) runs fn and keeps any new Sound it made in SoundService or on the Terrain (Fear.Cue / Fear.Ear holders)
	local cutSounds={}
	local function track(fn)
		if not REALISM then fn();return end
		local before={}
		for _,s in SoundService:GetDescendants() do before[s]=true end
		for _,s in workspace.Terrain:GetDescendants() do before[s]=true end
		fn()
		for _,s in SoundService:GetDescendants() do if not before[s] and s:IsA('Sound') then table.insert(cutSounds,s) end end
		for _,s in workspace.Terrain:GetDescendants() do if not before[s] and s:IsA('Sound') then table.insert(cutSounds,s) end end
	end
	-- sound
	Fear.Clear()
	track(function() Fear.Cue('impact',{vol=.7,speed=.8,muffle=false,life=3}) end)
	task.delay(.1,function() Fear.Gasp(1.3) end)
	local rumble=Instance.new('Sound');rumble.SoundId=Fear.POOLS.rumble[math.random(1,#Fear.POOLS.rumble)];rumble.Looped=true;rumble.Volume=0;rumble.PlaybackSpeed=.5;rumble.Parent=SoundService;rumble:Play()
	-- (Dec 1, research: low-frequency sound is felt as unease and a sense of presence) the bed under the hold is pitched
	-- right down with its top cut away - a pressure more than a sound
	do local eq=Instance.new('EqualizerSoundEffect');eq.LowGain=9;eq.MidGain=-5;eq.HighGain=-28;eq.Parent=rumble end
	player:SetAttribute('EHTorchDipAt',os.clock())
	local events={}
	local function once(key,fn) if not events[key] then events[key]=true;if key~='black' then track(fn) else fn() end end end
	-- (R48) state for the realism path: the hit-stop frame, the eye's spring (lag behind his grip on the pull), the
	-- heart phase for the vignette pulse
	local hitCF=nil
	local eyeSp,eyeV=nil,Vector3.zero
	local heartPh=0
	local name='BlackwaterMartyDeathCut'
	local sway=math.random()*10
	local look=nil
	-- (Dec 12, agent scream) reduced motion (Roblox setting or EHReduceMotion): the shake at half (trauma^2 = a quarter)
	local calmK=1;do local ok,pref=pcall(function() return game:GetService('GuiService').ReducedMotionEnabled end);if player:GetAttribute('EHReduceMotion')==true or (ok and pref==true) then calmK=.5 end end
	-- (Dec 1, Ryan: 'research how to make a good glitch-out... it should go GREY when he glitches, but scary') what the
	-- research says, and what this does with it:
	--  * unpredictability is what keeps the body on alert, so the glitches come at IRREGULAR moments (never a rhythm)
	--  * the frame-drop / tracking-loss look of analog horror says 'what you are seeing is wrong': each glitch is one
	--    to three broken frames - the picture drains to grey, the contrast slams up, the view jumps sideways and rolls,
	--    his head is torn to a wrong angle and his whole body goes ash-grey, static tears across - then it snaps back
	--  * stillness + silence before the blast makes the startle bigger, so in the held breath there are NO glitches
	--  * the scream itself glitches constantly; at the very end the image FREEZES on his face, tears, and cuts to black
	local gl={nextAt=T_GRIP+.35,untilT=0,static=false}
	-- (Dec 1, research: a subliminal insert - the Exorcist trick - and misdirection) while he only STARES at you, for one
	-- or two frames his scream flashes over his face and is gone. The mind registers it before it can name it.
	local FLASH_AT=math.huge -- (Dec 4 c: no subliminal flash frame - the scream is one clean animation)
	local GREY=Color3.fromRGB(92,94,96)
	-- the end of the cut, in one place: the normal end (LEN+.4) and the error path both come here, once
	local finished=false
	local function finish()
		if finished then return end;finished=true
		RunService:UnbindFromRenderStep(name)
		pcall(restoreOthers);pcall(restoreGuis);pcall(restoreWorld)
		grade:Destroy()
		if blur then blur:Destroy();blur=nil end
		-- (only left over if the scene broke before the black)
		if rig then rig.model:Destroy();rig=nil end
		if mouthLight then mouthLight:Destroy();mouthLight=nil end
		if rumble.Parent then rumble:Destroy() end
		if gl.static then gl.static=false;Fear.Static(false) end
		for _,e in mine do if e.d.Parent then e.d.LocalTransparencyModifier=0 end end
		local okI,IC=pcall(require,RS.Game.Shared.Config.ImmersionConfig) -- (Nov 25: the standing FOV - no zoom after)
		cam.FieldOfView=okI and IC.IdleFOV or fov0;cam.CameraType=Enum.CameraType.Custom
		player:SetAttribute('EHCinematic',nil)
		if g then
			local t1=os.clock()
			local c;c=RunService.RenderStepped:Connect(function()
				local u=math.clamp((os.clock()-t1)/1.6,0,1);g.Black.BackgroundTransparency=u
				if u>=1 then c:Disconnect();g.Enabled=false end
			end)
		end
		playing=nil
	end
	local function step(dt)
		dt=math.min(dt,1/30)
		local t=workspace:GetServerTimeNow()-killAt
		if RunService:IsStudio() and type(workspace:GetAttribute('BWDebugCutT'))=='number' then t=workspace:GetAttribute('BWDebugCutT') end -- (Studio only: hold one moment for screenshots)
		local flashOn=t>=FLASH_AT and t<FLASH_AT+.055
		local fov=fov0
		local dolly=smooth((t-T_SMIRK)/(T_SIL-T_SMIRK))*(1-smooth((t-T_SCREAM)/.2))
		local cf
		-- him: arm out holding you (Hold1); at 3 s he draws you in to his face (Hold2); screaming, his head snaps
		-- forward at you and shudders
		if t<T_PULL then pose('Hold1','Hold1',0) else pose('Hold1','Hold2',smoother((t-T_PULL)/.3)) end
		local scream=smoother((t-T_SCREAM)/.12) -- it snaps open, no build-up
		local open=scream*(.85+.15*math.sin(t*31))
		hideMine();hideOthers();hideGuis();fog(1)
		if rig then
			local hb=rig.bones.Head
			local sh=scream*math.rad(2.5)
			-- (Nov 25, Ryan: 'make him scarier, he looks goofy') no head bob: as he looks at you his head tips DOWN and
			-- a little to one side, eyes on you from under his brows - dead still - then it snaps up into the scream
			if REALISM then
				-- (R48) a predator studying you, not a frozen rig: the head tips down and to one side, then once, slowly,
				-- re-tilts to the other side (a person deciding), with a sub-degree drift that stops dead in the held
				-- breath. Never a bob. Gone as the scream takes the head (MartyAnim.Scream owns it after).
				local a=smooth((t-T_SMIRK)/.5)
				local re=quart((t-(T_SMIRK+.55))/(T_PULL+.1-T_SMIRK-.55))
				local live=a*(1-smooth((t-(T_SIL-.12))/.12))
				local dp=math.noise(t*.6,11)*1.6*live;local dy=math.noise(t*.6,12)*1.6*live
				local k=1-(Anim.CURVES and smooth((t-T_SCREAM+.08)/.3) or scream) -- (Dec 12) the study tilt hands over to the scream's head over .3 s
				hb.Transform=hb.Transform*CFrame.Angles(math.rad((-11*a+dp)*k),math.rad(dy*k),math.rad((6*a-10*re)*k))
			else
			local lookK=smooth((t-T_SMIRK)/.5)*(1-scream)
			hb.Transform=hb.Transform*CFrame.Angles(math.rad(-11*lookK),0,math.rad(6*lookK)) -- (Dec 4 c: the scream's head move is MartyAnim.Scream - no random per-frame jitter)
			end
		end
		-- his mouth: the smirk on his face; screaming it tears open into a dark mouth (lips only - no teeth)
		local mcf,mPos,mFace
		if rig then mcf,mPos,mFace=mouthFrame() end
		local smirk=smooth((t-T_SMIRK)/.5)
		-- the face: a hint of the snarl as he draws you in (lip curls, brows drop), then the scream TEARS open - a
		-- spring that overshoots and settles - and holds, trembling
		if rig then
			local st=t-T_SCREAM;local k
			if st<0 then k=.14*smooth((t-T_PULL)/.3)
			else
				local u=math.clamp(st/.16,0,1);local c1,c3=1.9,2.9
				k=1+c3*(u-1)^3+c1*(u-1)^2 -- (ease-out-back: overshoots ~8%, settles)
				k=.14+(k-.14)*(u>0 and 1 or 0)
				if u>=1 then k=1+.035*math.sin(st*29)+.02*math.noise(st*17,7) end
			end
			if rig.fp then
				-- (Nov 24 d) THE BLENDER TIMELINE (BW_MartyFACS_v2.blend, action MartyScreamAnim), pose for pose: a cold
				-- stare, a slow one-sided smirk, it curdles into the snarl (fangs just showing), the held breath - then the
				-- scream rips open (overshoots, settles) and holds, trembling. k is the scream spring from above.
				-- (Nov 25: no smirk any more - it read goofy) a cold, wide stare from the moment he has you; as he draws
				-- you in his brows crush down and his lip starts to lift off the fangs; then the scream
				local stare=smooth(t/.35);local sn=smooth((t-T_SMIRK)/.6)*.75+.25*smooth((t-T_PULL)/.3)
				-- (Dec 4 c, Ryan: 'make his mouth opening better - research how to make a proper animation') Utilities.MartyAnim.Scream:
				-- the held breath (brows crush, nose wrinkles, head tucks, chest lifts), then the jaw LEADS the drop, the lips
				-- stretch a beat later, cheeks / lids / brows after; one overshoot that settles; a living hold that pushes twice
				-- with his breath (with the two yells) and trembles
				Anim.Scream(rig,st,{stare=stare*(1-.5*sn),snarl=sn,keep={'RightUpperArm'}})
			elseif rig.fc and st<0 then
				-- (Nov 24 c, FACS face) a slow one-sided smirk while he holds you, then it curdles into the snarl
				local sn=smooth((t-T_PULL)/.3);local sm=smirk*(1-sn);local w={}
				for n,v in Rig.Expressions.smirk do w[n]=v*sm end
				for n,v in Rig.Expressions.snarl do w[n]=(w[n] or 0)+v*sn end
				Rig.Expr(rig,w)
			else
				Rig.Face(rig,math.max(0,k))
			end
			if dim then dim.FillTransparency=1-(.5*smooth(t/.7)+.22*scream) end
			if flashOn then if rig.fp then Rig.FaceMix(rig,{scream=1}) else pcall(Rig.Face,rig,1.08) end end
		end
		-- (a light just in front of his face, so the scream reads in the dark)
		if mouthLight and mPos then mouthLight.WorldPosition=mPos+mFace*1.3;mouthLight.Glow.Brightness=3*scream end
		if t>=T_SMIRK then once('smirk',function() Fear.Cue('exhale',{at=mPos,vol=.75,near=4,far=40,muffle=false,life=4}) end) end
		if t>T_SMIRK+.25 then once('groan',function() Fear.Cue('groan',{vol=.8,speed=.7,life=4,fadeAfter=2.2}) end) end
		if t>=T_PULL then once('pull',function() Fear.Cue('scrape',{vol=.5,speed=.8,life=3,fadeAfter=1.5}) end) end
		-- where you look from, and what you look at
		local eye=eyePos(dt)
		local target=headPos()
		if mPos then target=target:Lerp(mPos,smooth((t-T_SMIRK)/.5)) end
		if REALISM then
			local st=t-T_SCREAM
			-- (R48) whiplash: late in the lift your head swings up past his face, the hit-stop holds it there as his
			-- hand closes, then it settles back (one damped bump)
			local whip=t<T_GRIP and smooth((t-(T_GRIP-.12))/.12) or settle((t-T_GRIP-.05)/.18)
			if t<T_GRIP then
				-- the grip: hauled up, faster and faster (ease-in), to land hard on his hand
				local x=math.clamp(t/T_GRIP,0,1);local u=x*x
				local p=eye0.Position:Lerp(eye,u)
				local at=(eye0.Position+eye0.LookVector*4):Lerp(target,u)
				cf=CFrame.lookAt(p,at)*CFrame.Angles(math.rad(3.5)*whip,0,0)
				if t>T_GRIP-.05 then once('land',function() Fear.Threat('kill',1,6) end) end
			else
				-- the eye stays rigid on his grip (Ryan: his hand never rocks). On the pull it has a tell - it eases
				-- back and down a hair - then lags the yank a touch (critically damped spring, exact step) and the
				-- faces meet with a small jolt
				local antic=math.sin(math.clamp((t-T_PULL)/.16,0,1)*math.pi)
				local away=flat(eye-headPos());away=away.Magnitude>.05 and away.Unit or Vector3.zero
				local want=eye+(away*.06-Vector3.new(0,.03,0))*antic
				if not eyeSp then eyeSp=want;eyeV=Vector3.zero end
				do local w=30;local y=eyeSp-want;local tmp=(eyeV+y*w)*dt;local ex=math.exp(-w*dt);eyeV=(eyeV-tmp*w)*ex;eyeSp=want+(y+tmp)*ex end
				eye=eyeSp
				look=look and look:Lerp(target,1-math.exp(-dt*10)) or target
				local z=smoother(st/.2)
				-- the loom never stops coming; in the last .14 s his face surges at the lens and the black cuts in on it
				local surge=math.clamp((t-(T_BLACK-.14))/.14,0,1)
				local cd=1.55-.75*smooth(st/(T_BLACK-T_SCREAM))-.4*surge*surge
				local close=(mPos and mFace) and (mPos+mFace*cd) or eye
				eye=eye:Lerp(close,dolly*.38)
				-- the startle: at the first blast your head jerks BACK for ~80 ms before the loom carries you in
				local flinch=(mFace and st>=0) and mFace*(.15*math.sin(math.clamp(st/.16,0,1)*math.pi)) or Vector3.zero
				cf=CFrame.lookAt(eye:Lerp(close,z)+flinch,look)*CFrame.Angles(math.rad(3.5)*whip,0,math.rad(8*(1-z)))
				-- trauma: the grab's impact and the pull's jolt turn the view only (his grip stays put under it); the
				-- scream hits at full, settles to a heavy rumble and swells on his two breath pushes (MartyAnim.ScreamWeights
				-- .55 / 1.15 s, with the yells)
				local impact=t>=T_GRIP+.05 and .45*(1-math.clamp((t-T_GRIP-.05)/.25,0,1)) or 0
				local jolt=t>=T_PULL+.3 and .35*(1-math.clamp((t-T_PULL-.3)/.2,0,1)) or 0
				local scr=st>=0 and scream*math.min(1,.55+.45*math.exp(-st*2.5)+.25*push(st-.55)+.25*push(st-1.15)) or 0
				cf=cf*traumaShake(t,math.max(impact,jolt,scr,surge)*calmK,st<0)
			end
			-- the hit-stop: the frame his hand closes is held for .05 s (the pause reads as weight)
			if t>=T_GRIP and t<T_GRIP+.05 then hitCF=hitCF or cf;cf=hitCF end
		elseif t<T_GRIP then
			-- the grip: your view jerks up off the floor towards him
			local u=smoother(t/T_GRIP)
			local p=eye0.Position:Lerp(eye,u)
			local at=(eye0.Position+eye0.LookVector*4):Lerp(target,u)
			cf=CFrame.lookAt(p,at)*CFrame.Angles(math.sin(t*40)*.03*(1-u),0,0)
			if t>T_GRIP-.05 then once('land',function() Fear.Threat('kill',1,6) end) end
		else
			-- hanging there: you struggle (the view kicks and twists, less and less), always on his face
			-- (Nov 25, Ryan: 'his hand still moves like it rocks') the view rides his grip, so any sway made HIS HAND rock
			-- in front of you: now a short, small struggle that dies out in ~2 s - his hand stays dead still on your neck
			local fight=0 -- (Nov 26: no sway at all - his grip stays dead still)
			local k1=math.noise((t+sway)*5,1)*.03*fight;local k2=math.noise((t+sway)*4,2)*.025*fight
			look=look and look:Lerp(target,1-math.exp(-dt*10)) or target
			-- (Nov 23, Ryan: 'scream at you and the camera rumbles vastly') the scream yanks the view in to his face
			-- and the whole image rumbles - big, violent, rolling
			local z=smoother((t-T_SCREAM)/.2)
			local close=(mPos and mFace) and (mPos+mFace*(1.55-.75*smooth((t-T_SCREAM)/(T_BLACK-T_SCREAM)))) or eye -- (Dec 1: looming - it never stops coming at you)
			-- (Nov 26, Ryan: 'MORE SCARY') the stare: a slow dolly-zoom in on his face - the view creeps closer while the
			-- lens widens, so he stays the same size and the room stretches away behind him - then the scream
			eye=eye:Lerp(close,dolly*.38)
			local r=scream*(.75+1.4*math.exp(-math.max(0,t-T_SCREAM)*3)+.3*math.sin(t*9)) -- (Nov 24 b: a big hit that settles into a rumble)
			local jolt=Vector3.new(math.noise(t*24,1)*.22,math.noise(t*24,2)*.22,math.noise(t*24,3)*.12)*r
			cf=CFrame.lookAt(eye:Lerp(close,z)+Vector3.new(0,k1*(1-z),0)+jolt,look)*CFrame.Angles(k2*(1-z)+math.noise(t*19,4)*.09*r,k1*(1-z)+math.noise(t*19,5)*.09*r,math.rad(8*(1-z))+math.noise(t*15,6)*.2*r)
		end
		-- the sound
		if t<T_SIL then rumble.Volume=.42*smooth((t-.3)/.8);Fear.Threat('kill',1,1)
		else once('silence',function() Fear.Clear();rumble.Volume=0 end) end
		-- (Nov 25, Ryan: 'when he catches you he screams at you') in the dead silence, right before it: he drags in one
		-- sharp breath through his teeth, an inch from your face - then the scream
		if t>=T_SIL+(Anim.CURVES and .03 or .12) then once('inhale',function() Fear.Cue('suck',{vol=1.5,speed=.95,muffle=false,life=1.2,fadeAfter=.22,fadeTime=.12}) end) end
		if t>=T_SCREAM then once('scream',function()
			-- (Nov 23 d, Ryan: 'he should scream at me LOUDLY') a wall of it: both of his screams, one in each ear,
			-- the roar under them, and the full scare hit
			-- (Nov 24 b, Ryan: 'a screaming sound that's SCARY, not something stupid - exhilarating') one huge scream
			-- built from Pro Sound Effects (Roblox-licensed): a long creature scream pitched down to sound like a
			-- throat, a second take in each ear for width, a piercing shriek riding on top, the roar and a sub hit under it
			Fear.Scare(nil,1.8,'kill')
			Fear.Cue('kill',{id=Fear.POOLS.kill[1],vol=2.8,speed=.7,exact=true,life=3.5,muffle=false,fadeAfter=2.4,fadeTime=.6})
			Fear.Ear('kill',-1,{id=Fear.POOLS.kill[2],vol=2.1,speed=.62,exact=true,life=3.5,fadeAfter=2.4,fadeTime=.6})
			Fear.Ear('kill',1,{id=Fear.POOLS.kill[1],vol=2.1,speed=.66,exact=true,life=3.5,fadeAfter=2.4,fadeTime=.6})
			Fear.Cue('kill',{id=Fear.POOLS.kill[3],vol=1.3,speed=.82,exact=true,life=2.5,muffle=false})
			Fear.Cue('roar',{vol=2,speed=.5,life=3,muffle=false})
			local sub=Fear.Cue('whomp',{vol=2.4,speed=.32,exact=true,life=2.5,muffle=false}) -- (Nov 26) a deeper hit under it
			if sub then local eq=Instance.new('EqualizerSoundEffect');eq.LowGain=10;eq.MidGain=-6;eq.HighGain=-30;eq.Parent=sub end
			-- (Nov 25) HIS voice on top: a man's scream, pitched down to his throat, straight at you - and a second take
			-- as the first breaks, so it never drops out while his mouth is open
			local Y=Fear.POOLS.yell
			Fear.Cue('yell',{id=Y[1],vol=3,speed=.74,exact=true,life=2,muffle=false,fadeAfter=1.2,fadeTime=.3})
			task.delay(.55,function() if playing then track(function() Fear.Cue('yell',{id=Y[2],vol=2.6,speed=.7,exact=true,life=2,muffle=false,fadeAfter=1.1,fadeTime=.3}) end) end end)
			task.delay(1.15,function() if playing then track(function() Fear.Ear('yell',1,{id=Y[1],vol=1.6,speed=.66,exact=true,life=2,fadeAfter=.9,fadeTime=.4});Fear.Ear('yell',-1,{id=Y[3],vol=1.6,speed=.68,exact=true,life=2,fadeAfter=.9,fadeTime=.4}) end) end end)
		end) end
		-- the colour drains; then the dark (only his face, lit from below)
		local drain=smooth(t/.8)
		local dark=smooth((t-T_SCREAM)/.4)
		grade.Saturation=-1*drain
		grade.Contrast=.18*drain+.3*dark
		grade.Brightness=-.04*drain-.12*dark
		-- (R48) hypoxia blur: creeps in while he chokes you, gone for the clean held breath and the scream
		if blur then blur.Size=t<T_SIL and 2.5*smooth((t-.4)/1) or 0 end
		-- the grey glitch frames (see gl above)
		local glitching,tearing=false,(not REALISM) and t>=T_BLACK-.24 -- (R48: no freeze-tear - the black cuts in on motion)
		if t>=T_GRIP and t<T_BLACK then
			if t>=gl.nextAt then
				local sc=t>=T_SCREAM
				gl.untilT=t+(sc and (.04+math.random()*.09) or (.03+math.random()*.05))
				if sc then gl.nextAt=t+.12+math.random()*.3
				elseif t>=T_SIL-.15 then gl.nextAt=T_SCREAM+.06 -- (the held breath: nothing moves)
				else gl.nextAt=t+.4+math.random()*.85 end
				local a=sc and 1 or .55
				gl.off=Vector3.new((math.random()-.5)*.5*a,(math.random()-.5)*.3*a,0)
				gl.roll=math.rad((math.random()-.5)*16*a)
				gl.head=CFrame.Angles(math.rad((math.random()-.5)*34*a),math.rad((math.random()-.5)*40*a),math.rad((math.random()-.5)*28*a))
				-- (Dec 4 c: silent - no glitch frames)
			end
			glitching=tearing -- (Dec 4 c: no broken frames over the scream - only the freeze-tear at the very end)
		end
		if glitching then
			grade.Saturation=-1;grade.Contrast=grade.Contrast+.55;grade.Brightness=grade.Brightness+.015
			if dim then dim.FillColor=Color3.fromRGB(10,9,9);dim.FillTransparency=tearing and .35 or .55 end -- (Dec 4 c) dark, never grey
			if rig and gl.head then rig.bones.Head.Transform=rig.bones.Head.Transform*gl.head end
			Fear.Static(true,tearing and .7 or .35);gl.static=true
		else
			if dim then dim.FillColor=Color3.fromRGB(16,10,10) end
			if gl.static then gl.static=false;Fear.Static(false) end
		end
		if flashOn then once('flash',function() Fear.Cue('static',{vol=1,muffle=false,life=.4,fadeAfter=.08,fadeTime=.05}) end) end
		if tearing then once('tear',function() Fear.Cue('static',{vol=1.4,muffle=false,life=1,fadeAfter=.3,fadeTime=.1});Fear.Cue('elec',{vol=1.1,muffle=false,life=1}) end) end
		-- your heart through the hold, racing harder as he draws you in - and it STOPS with everything else in the breath
		if t<T_SIL then Fear.Beat(1.6+1.2*smooth((t-T_PULL)/.4)) end
		fov=fov0+(55-fov0)*smooth((t-.3)/.8)-(8*dark)
		do local w=math.min(80,math.deg(2*math.atan(math.tan(math.rad(fov)/2)/math.max(.5,1-dolly*.38))));fov=fov+(w-fov)*(1-dark) end
		if REALISM and t>=T_SCREAM then fov-=3*math.exp(-(t-T_SCREAM)*4) end -- (R48) a 3-degree punch-in on the blast that eases back
		-- (Nov 26 b, Ryan: 'a clean scream, not just switching with frames') no dropped black frames: one continuous shot
		if g and t<T_BLACK then g.Black.BackgroundTransparency=1 end
		if light then light.Brightness=1.6*dark end
		if rig then Rig.Eyes(rig,.35+.65*math.max(dolly,dark)) end
		if g then
			local pulse=0
			if REALISM and t<T_SIL then
				-- (R48) hypoxia: the edges close in with every heartbeat (lub-dub at the Fear.Beat rate)
				heartPh=(heartPh+dt*(1.6+1.2*smooth((t-T_PULL)/.4)))%1
				pulse=.06*smooth((t-.3)/.5)*(math.exp(-heartPh*9)+.6*(heartPh>.18 and math.exp(-(heartPh-.18)*9) or 0))
			end
			for _,e in g.Vignette:GetChildren() do if e:IsA('Frame') then e.BackgroundTransparency=math.clamp(1-(.45*drain+.5*dark)-pulse,0,1) end end
		end
		if t>=T_BLACK then
			once('black',function()
				if g then g.Black.BackgroundTransparency=0;g.Vignette.Visible=false end
				Fear.Static(false)
				if rig then rig.model:Destroy();rig=nil end
				if maw then maw.model:Destroy();maw=nil end
				if sm then sm.model:Destroy();sm=nil end
				if mouthLight then mouthLight:Destroy();mouthLight=nil end
				if REALISM then
					-- (R48) smash cut to silence: every sound the cut started stops dead with the picture (no fade)
					for _,s in cutSounds do if s.Parent then pcall(function() s:Stop();s:Destroy() end) end end
					table.clear(cutSounds)
					if blur then blur.Size=0 end
					rumble:Stop();rumble:Destroy()
				else
				Fear.FadeOut(rumble,.1)
				end
				-- (Dec 1) in the dark after the cut: one slow breath of his, right at your ear - he is still there
				task.delay(.55,function() pcall(Fear.Ear,'exhale',math.random()<.5 and -1 or 1,{vol=1.1,speed=.85,life=3,fadeAfter=1.6,fadeTime=.6}) end)
				-- (R48) then, muffled in the dark, you hit the floor
				if REALISM then task.delay(1,function() pcall(Fear.Cue,'impact',{vol=.5,speed=.6,life=3}) end) end
			end)
			-- (you come to on the floor, downed: SurvivalService takes it from here)
			if t>LEN+.4 then finish() end
			return
		end
		-- a broken frame jumps sideways and rolls; tearing at the end, the picture FREEZES on the last frame
		if tearing then gl.frozen=gl.frozen or cf;cf=gl.frozen*CFrame.new(gl.off*.6)*CFrame.Angles(0,0,gl.roll*.5)
		elseif glitching and gl.off then cf=cf*CFrame.new(gl.off)*CFrame.Angles(0,0,gl.roll) end
		cam.CFrame=cf;cam.FieldOfView=math.max(20,fov)
	end
	-- (R48) one error (a bone gone, a GUI destroyed) must never strand you in a Scriptable camera with input locked
	local warned=false
	RunService:BindToRenderStep(name,Enum.RenderPriority.Camera.Value+40,function(dt)
		local ok,err=pcall(step,dt)
		if not ok then
			if not warned then warned=true;warn('[MartyDeathCut] scene error, restoring: '..tostring(err)) end
			pcall(finish)
		end
	end)
end

return Cut
