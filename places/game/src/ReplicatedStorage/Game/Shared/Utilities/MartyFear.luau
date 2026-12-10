--!nonstrict
-- MARTY FEAR - the player's own body, and the floor around them (Nov 22 c rewrite).
-- (Ryan, Nov 22 c: 'the sound effects were sooo cringy - do similar sound effects to floor 5 and much more subtle';
-- 'the same sound effects were getting reused'; 'the white and red glitch was horrible - colours that FIT THE GAME';
-- 'it should be subtle and immersive the whole time')
-- So: no screams, no horror stingers, no red or white flashes. What frightens here is the BUILDING - the same
-- industrial sounds as Floor 5 (metal groaning, a tank booming somewhere, pipes, air letting go, a relay clunk), quiet,
-- placed in the world, never the same one twice in a row - and your own body (heartbeat, breath) under it.
-- Client only, this screen only. Used by Utilities.MartyFloor4, MartyF4Core and MartyDeathCut.
--   Fear.Threat(key, k, seconds)  how afraid you should be right now (0-1) from one source, for a while
--   Fear.Step(dt)                 every frame: the heartbeat (only once the threat is real) and breathing (chases)
--   Fear.Cue(pool, opts)          one sound from a pool, never the one just used: opts.at (Vector3 or Instance) puts it
--                                 in the world, opts.vol (0-1 scale), opts.speed; returns the Sound
--   Fear.Gasp(vol)                your breath catching (quiet)
--   Fear.Sting(k)                 a quick scare: the edges of the view close in a little, the colour drains for a
--                                 moment, one low sound from the building, the heart jumps. No flash, no static.
--   Fear.Jumpscare(opts)          (kept for old callers) a soft blackout: the view sinks to black, opts.onBlack(),
--                                 a breath, the black lifts. No face, no scream, no shake.
--   Fear.Static(on, amount)       the dark grey static bars (StarterGui.MartyJumpscare.Static) for a death scene
-- Sounds: Roblox's licensed Pro Sound Effects / APM library (plus Floor 5's own horror stinger, already in the game).
-- (Nov 23, Ryan: 'the noises were NOT scary make it like floor 5... I hate the like guitar music'; chase: 'pulse only...
-- when you see him it shouldnt be just silent... a loud sound and LOUD thumping breathing gasping') So: the APM
-- stingers and the chase music are GONE. A scare = Floor 5's palette (the stinger, a creature screech, a low metal
-- hit, a crackle) and every scare id gets its OWN combination (Fear.Scare(at,vol,id)). A chase = no melody: a low
-- thump that speeds up as he closes (Fear.Music now drives it), a loud hit the moment it starts, and you - loud
-- panting, gasps, your heart.
--   Fear.Scare(at, vol, id)       the sudden sound for scare `id` (its own stinger speed / screech take / hit)
local RunService=game:GetService('RunService')
local Players=game:GetService('Players')
local SoundService=game:GetService('SoundService')
local Lighting=game:GetService('Lighting')
local player=Players.LocalPlayer

local Fear={}

-- (all Pro Sound Effects unless noted; the floor-5 set and their neighbours in the library)
local POOLS={
	groan={  -- the structure moving: long, low metal groans and twisting creaks
		'rbxassetid://9116638811','rbxassetid://9116638410','rbxassetid://9116638731','rbxassetid://9116637570',
		'rbxassetid://9116637317','rbxassetid://9116637008','rbxassetid://9116637795','rbxassetid://9116636395',
		'rbxassetid://9125667610','rbxassetid://9125667565'},
	impact={ -- something heavy somewhere else in the plant: a tank booming, hollow bangs
		'rbxassetid://9116887596','rbxassetid://9114204396','rbxassetid://9114204165','rbxassetid://9120188288'},
	creak={'rbxassetid://9116799448','rbxassetid://9116795409','rbxassetid://9114495280','rbxassetid://9114494583','rbxassetid://9116770610'}, -- (Nov 30 b: + PSE 'Floor Creaks Short Med Wood Creaks 10/13', 'Metal Popping Constant Muffled Buckling 8')
	clunk={'rbxassetid://9114533169'},
	hiss={'rbxassetid://9116496074'},
	water={'rbxassetid://9113603652','rbxassetid://9125741935'},
	drip={'rbxassetid://9120519525','rbxassetid://9120519909','rbxassetid://9114175929'},
	exhale={ -- him, close: a slow exhale, never a voice
		'rbxassetid://9113586909','rbxassetid://9113586144','rbxassetid://9120494464'},
	fall={'rbxassetid://9113471779'}, -- a body hitting the floor (you)
	rumble={'rbxassetid://9112795571','rbxassetid://9112795463','rbxassetid://9112795583'}, -- hollow, foreboding beds (loops)
	-- (Nov 22 d, Ryan: 'MUCH MORE SFX - unique, unsettling and fitting')
	elec={'rbxassetid://9116275998','rbxassetid://9116279560','rbxassetid://9116276051','rbxassetid://9116278051'}, -- lamps arcing
	static={'rbxassetid://9117060042','rbxassetid://9119583974'},
	scrape={'rbxassetid://9125685549','rbxassetid://9125685612','rbxassetid://9125685522','rbxassetid://9116893799',
		'rbxassetid://9116893519','rbxassetid://9116893787'}, -- metal dragged on concrete, somewhere
	rattle={'rbxassetid://9125434858','rbxassetid://9113755181','rbxassetid://9125434836','rbxassetid://9113763590','rbxassetid://9113763639'},
	growl={'rbxassetid://9113973119','rbxassetid://9113971433'}, -- him running: a deep, breathy rasp (pitched down)
	roar={'rbxassetid://9113985596'}, -- his mouth opening: animal + rusted gate, pitched right down (not a scream)
	suck={'rbxassetid://9039693361','rbxassetid://9039693523'}, -- APM suck-outs: into the dark
	crack={'rbxassetid://9113542363','rbxassetid://9113546532'}, -- dry bone cracks (his jaw)
	pant={'rbxassetid://9125573322','rbxassetid://9125573009','rbxassetid://9125572450','rbxassetid://9125572759','rbxassetid://9120658787'}, -- you, running for it
	-- (Nov 23) the Floor 5 palette. Checked: PSE / APM (Roblox-licensed) except `sting`, which is Floor 5's own
	shriek={'rbxassetid://9113988323','rbxassetid://9113987782','rbxassetid://9113988331','rbxassetid://9113988071',
		'rbxassetid://9113988191'}, -- PSE 'Creature Vocal Pterodactyl Death Shriek', pitched DOWN
	screech={'rbxassetid://9125474229','rbxassetid://9125474235','rbxassetid://9125474238','rbxassetid://9125474239',
		'rbxassetid://9125474505','rbxassetid://9125474511','rbxassetid://9125474518','rbxassetid://9125474519',
		'rbxassetid://9125474560','rbxassetid://9125474863','rbxassetid://9125474864','rbxassetid://9125474866',
		'rbxassetid://9125474878','rbxassetid://9125475139','rbxassetid://9125475142','rbxassetid://9125475148'}, -- PSE 'Creature Screech Pterodactyl Vocals Screams 1-17' (Floor 5 uses no. 1)
	sting={'rbxassetid://130018094603454'}, -- Floor 5's horror stinger (Utilities.MartyFlash / MartyPeek)
	metal={'rbxassetid://9120188288','rbxassetid://9116887596','rbxassetid://9114204396'}, -- low metal hits (Floor 5's first)
	thump={'rbxassetid://9113551901','rbxassetid://9113551773'}, -- PSE 'Boom Thump Rattling Impacts': the chase pulse
	knock={'rbxassetid://9120918417','rbxassetid://9120918534','rbxassetid://9120918492'}, -- PSE 'Wood Knock... Door'
	scream={'rbxassetid://9125478014','rbxassetid://9113987655'}, -- PSE spider screech / huge groan screech (his scream)
	whoosh={'rbxassetid://9039693361','rbxassetid://9039693523'}, -- APM suck-out swells, played fast: a rush of air past you
	-- (Nov 23 b) his neck: PSE 'Bone Cracks' 10, 15, 16, 18, 23, 29 (dry cracks; nothing is ever shown)
	crunch={'rbxassetid://9113542363','rbxassetid://9113542645','rbxassetid://9113542694','rbxassetid://9113542746',
		'rbxassetid://9113542856','rbxassetid://9113546532'},
	whomp={'rbxassetid://9119872797','rbxassetid://9119874551'}, -- PSE 'Synth Whomps' (low thud): the heart, and the floor of every hit
	-- (Nov 24 b) his scream in the death scene: PSE 'Creature Screech Pterodactyl Vocals Screams' 10 and 8 (long takes,
	-- pitched down they read as a huge throat) and 'Creature Scream Piercing Pain Female 5' (the shriek on top)
	kill={'rbxassetid://9125474863','rbxassetid://9125474518','rbxassetid://9113985971'},
	-- (Nov 24 c, Ryan: 'add him whispering to himself during the chase') PSE 'Eerie Whispering Eerie Reverberant Demon'
	-- 2, 4, 3, 7 (the long takes are played from a random point, a few seconds at a time)
	whisper={'rbxassetid://9114228524','rbxassetid://9114228578','rbxassetid://9114228525','rbxassetid://9114228691'},
	-- (Nov 25, Ryan: 'he doesn't scream') a MAN's scream on top of the creature one, so it is HIM screaming at you:
	-- PSE 'Male Scream Short Yelling Bursts' 16, 10, 4 (pitched down in MartyDeathCut)
	yell={'rbxassetid://9125652949','rbxassetid://9125652666','rbxassetid://9125652443'},
}
-- how loud each pool plays at vol=1 (they are mixed to sit UNDER the game, not on top of it)
local LEVEL={groan=.45,impact=.38,creak=.35,clunk=.4,hiss=.25,water=.3,drip=.35,exhale=.55,fall=.55,rumble=.3,
	elec=.4,static=.22,scrape=.35,rattle=.35,growl=.5,roar=.6,suck=.7,crack=.6,pant=.8,shriek=.75,whoosh=.6,
	screech=.85,sting=.9,metal=.7,thump=.9,knock=.75,scream=1,crunch=1,whomp=.9,kill=1,whisper=.9,yell=1}
local LOUD={exhale=1,fall=1,pant=1,suck=1,crack=1,shriek=1,whoosh=1,screech=1,sting=1,metal=1,thump=1,knock=1,scream=1,elec=1,crunch=1,whomp=1,static=1,kill=1,whisper=1,yell=1} -- (never muffled)
-- every random pitch in the game's hits sits in 0.92-1.08 (Nov 23, Ryan)
local function rnd() return .92+math.random()*.16 end
Fear.Pitch=rnd
local ID={
	heart='rbxassetid://9043365842',   -- APM "HEARTBEAT 02 96BPM" (60 s loop) - played quiet and low
	breath='rbxassetid://9114555699',  -- PSE "Gasp Trouble Breathing 3"
	gasp1='rbxassetid://9125572450',   -- PSE "Gasps ... Frightened 8"
	gasp2='rbxassetid://9125572759',
	static='rbxassetid://9117060042',  -- PSE static burst (radio)
}
for k,v in POOLS do ID[k]=v[1] end
Fear.ID=ID
Fear.POOLS=POOLS

local lastPick={}
local function pick(pool)
	local list=POOLS[pool];if not list then return nil end
	if #list==1 then return list[1] end
	local recent=lastPick[pool] or {}
	local choices={}
	for _,id in list do if not table.find(recent,id) then table.insert(choices,id) end end
	if #choices==0 then choices=list end
	local id=choices[math.random(1,#choices)]
	table.insert(recent,1,id);while #recent>math.min(3,#list-1) do table.remove(recent) end
	lastPick[pool]=recent
	return id
end

function Fear.Cue(pool,opts)
	opts=opts or {}
	local id=opts.id or pick(pool);if not id then return nil end
	local s=Instance.new('Sound');s.SoundId=id;s:SetAttribute('Fear',true)
	s.Volume=(LEVEL[pool] or .4)*(opts.vol or 1)
	s.PlaybackSpeed=(opts.speed or 1)*(opts.exact and 1 or rnd())
	if opts.startAt then s.TimePosition=opts.startAt end
	local at=opts.at;local holder=nil
	if typeof(at)=='Vector3' then
		holder=Instance.new('Attachment');holder.WorldPosition=at;holder.Parent=workspace.Terrain;s.Parent=holder
	elseif typeof(at)=='Instance' then s.Parent=at
	else s.Parent=SoundService end
	if s.Parent~=SoundService then s.RollOffMode=Enum.RollOffMode.InverseTapered;s.RollOffMinDistance=opts.near or 8;s.RollOffMaxDistance=opts.far or 120 end
	-- the building is far away and around corners: take the top off it
	if opts.muffle~=false and not LOUD[pool] then local eq=Instance.new('EqualizerSoundEffect');eq.HighGain=-9;eq.MidGain=-2;eq.LowGain=2;eq.Parent=s end
	s:Play()
	local life=opts.life or 7
	-- (long library takes are faded out, never cut off)
	task.delay(opts.fadeAfter or math.max(.5,life-1.6),function() Fear.FadeOut(s,opts.fadeTime or 1.4) end)
	task.delay(life+.2,function() if holder then holder:Destroy() end;if s.Parent then s:Destroy() end end)
	return s
end
-- (Nov 23 b, research: 'a jump scare is only as good as the quiet before it') SILENCE FIRST: the plant's ambient beds
-- (every looped Sound in SoundService that is not ours) drop to `level` for `sec` seconds, then come back slowly
local ducked={}
function Fear.Duck(sec,level)
	level=level or .12
	for _,s in SoundService:GetDescendants() do
		if s:IsA('Sound') and s.Looped and not s:GetAttribute('Fear') and not ducked[s] then
			local base=s.Volume;ducked[s]=base
			task.spawn(function()
				for i=1,8 do if not s.Parent then break end;s.Volume=base*(1-(1-level)*i/8);task.wait(.03) end
				task.wait(sec)
				for i=1,40 do if not s.Parent then break end;s.Volume=base*(level+(1-level)*i/40);task.wait(.03) end
				if s.Parent then s.Volume=base end;ducked[s]=nil
			end)
		end
	end
end
-- (Nov 23 b, Ryan: 'make it a really good experience for headphone users') a sound held at one of YOUR ears: it
-- rides on the camera (side -1 left, 1 right, 0 behind your head) for its whole life, so with headphones it is
-- right there in that ear whichever way you turn
function Fear.Ear(pool,side,opts)
	opts=opts or {}
	local cam=workspace.CurrentCamera;if not cam then return nil end
	local holder=Instance.new('Attachment');holder.Parent=workspace.Terrain
	local off=Vector3.new((side or 0)*.85,-.05,(side==0 and .7 or .12))
	holder.WorldPosition=cam.CFrame*off
	opts.at=holder;opts.near=opts.near or 1.2;opts.far=opts.far or 14;opts.muffle=false
	local s=Fear.Cue(pool,opts)
	local conn;conn=game:GetService('RunService').RenderStepped:Connect(function()
		if not holder.Parent or not s or not s.Parent then conn:Disconnect();if holder.Parent then holder:Destroy() end;return end
		local c=workspace.CurrentCamera;if c then holder.WorldPosition=c.CFrame*off end
	end)
	task.delay((opts.life or 7)+.3,function() if holder.Parent then holder:Destroy() end end)
	return s
end
function Fear.FadeOut(s,t)
	task.spawn(function() local v=s.Volume;local n=math.max(1,math.floor(t/.03));for i=1,n do if not s.Parent then return end;s.Volume=v*(1-i/n);task.wait(.03) end;if s.Parent then s:Destroy() end end)
end

local function gui()
	local pg=player and player:FindFirstChild('PlayerGui');return pg and pg:FindFirstChild('MartyJumpscare')
end
-- one colour grade of our own, only while a scare is on screen
local grade=nil
local function setGrade(sat,contrast,bright)
	if math.abs(sat)<.005 and math.abs(contrast)<.005 and math.abs(bright)<.005 then
		if grade then grade:Destroy();grade=nil end
		return
	end
	if not grade then grade=Instance.new('ColorCorrectionEffect');grade.Name='MartyFearGrade';grade.Parent=Lighting end
	grade.Saturation=sat;grade.Contrast=contrast;grade.Brightness=bright
end

------------------------------------------------------------------ the body: heartbeat + breathing
local threats={}
local heart,breath=nil,nil
local heartK,breathK=0,0
-- (Nov 23 b, Ryan: 'your heart should THUMP') the heart is no longer a quiet loop: every beat is a lub-dub of two low
-- PSE whomps, bass-heavy and dead centre (inside your head on headphones), 70 bpm calm -> 160 bpm terrified.
-- Fear.Beat(k) makes it jump (a scare): an instant beat and a racing heart that slows back down over a few seconds.
local heartT,beatBoost=0,0
local function thump(v,speed)
	local s=Instance.new('Sound');s.SoundId=POOLS.whomp[1];s.Volume=v;s.PlaybackSpeed=speed*(.98+math.random()*.04);s:SetAttribute('Fear',true)
	local eq=Instance.new('EqualizerSoundEffect');eq.LowGain=8;eq.MidGain=-4;eq.HighGain=-18;eq.Parent=s
	s.Parent=SoundService;s:Play();task.delay(1.6,function() s:Destroy() end)
end
function Fear.Beat(k) beatBoost=math.max(beatBoost,math.clamp((k or 1)/2.4,0,1));heartT=0 end
local pulse=nil -- the current Sting's screen pulse
function Fear.Threat(key,k,seconds)
	local cur=threats[key]
	if cur and cur.k>k and os.clock()<cur.untilT then return end
	threats[key]={k=math.clamp(k,0,1),untilT=os.clock()+(seconds or .25)}
end
-- the chase: Fear.Music(k,seconds) keeps it up (k = how close he is, 0..1). (Nov 23, Ryan: 'pulse only... a loud sound
-- and LOUD thumping breathing gasping... make it obvious that you're getting chased') No melody: the moment a chase
-- starts, one loud hit and a gasp; then a low THUMP that comes faster and harder as he closes (1.0 s apart far off,
-- 0.38 s right behind you), and your own panting and heart (Fear.Step) loud on top
local music={k=0,want=0,untilT=0,beatT=0,on=false}
local punch -- (the view kick, below Fear.Scare)
function Fear.Music(k,seconds)
	if os.clock()>music.untilT or k>music.want then music.want=math.clamp(k,0,1) end
	music.untilT=os.clock()+(seconds or .4)
end
local function musicStep(dt)
	local want=os.clock()<music.untilT and music.want or 0
	music.k+=(want-music.k)*(1-math.exp(-dt*(want>music.k and 4 or .9)))
	if want>.05 and not music.on then
		-- it starts: you KNOW
		music.on=true;music.beatT=.35
		-- (Nov 23 d: louder) the chase hit
		Fear.Duck(.8,.05)
		Fear.Cue('sting',{vol=1.9,speed=.9,muffle=false,life=4,fadeAfter=2.5,fadeTime=.8})
		Fear.Cue('metal',{vol=1.8,speed=.8,muffle=false,life=4})
		Fear.Cue('whomp',{vol=2.2,speed=.45,life=2.5,exact=true})
		-- (Dec 1, Ryan: 'when he runs at you there's a weird FOV change - just keep the sound') no view punch here any more
	elseif music.k<.02 and want<=0 then music.on=false end
	if music.on then
		music.beatT-=dt
		if music.beatT<=0 then
			music.beatT=1-.62*music.k
			Fear.Cue('thump',{vol=.8+.8*music.k,speed=.62+.12*music.k,muffle=false,life=2})
		end
		Fear.Threat('pulse',.85+.15*music.k,.5)
	end
end
-- the SUDDEN sound a scare lands with, in Floor 5's palette. Each scare id has its OWN sound: a different screech
-- take, the stinger at a different pitch, a different hit under it - so no two scares in a run sound alike.
local SIG={ -- id = {screech take, stinger speed, metal hit, screech speed}
	door={1,1,1,.8},sweep={7,.86,2,.62},footsync={11,.94,3,.7},distract={4,1.06,1,.9},routine={14,.8,2,.58},
	mimic={9,1.12,3,.75},behind={16,.9,1,.66},peek={2,.98,2,.85},strobe={13,.84,3,.6},lamps={6,1.02,1,.72},
	drum={10,.92,2,.8},approach={12,.88,3,.68},neck={5,.96,1,.64},chase={8,.9,1,.7},kill={15,.78,2,.55}}
local sigN=0
-- (Nov 23 d, Ryan: 'it isn't SCARY - LOUDER SOUNDS, MORE IMPACT') research (Doors / The Mimic / film sound):
-- the hit has to be the loudest thing in the whole game by a wide margin, it lands out of near-silence, it is
-- WIDE (sound in both ears, not one point) and it has a body-felt low end. So every scare now: everything else
-- drops away for a beat, the screech is doubled (a second take a fifth lower), the stinger and metal are much
-- louder, a deep sub-drop sits under it, and the view punches in (a hard FOV kick, out of cutscenes)
local GAIN=2.1
punch=function(k)
	if player:GetAttribute('EHCinematic') or Fear.punching then return end
	local cam=workspace.CurrentCamera;if not cam then return end
	Fear.punching=true
	local f0=cam.FieldOfView;local t0=os.clock();local name='MartyPunch'
	RunService:BindToRenderStep(name,Enum.RenderPriority.Camera.Value+60,function()
		local t=os.clock()-t0
		if t>.55 or player:GetAttribute('EHCinematic') then RunService:UnbindFromRenderStep(name);cam.FieldOfView=f0;Fear.punching=false;return end
		local u=t<.04 and t/.04 or 1-((t-.04)/.51)^.6
		cam.FieldOfView=f0-14*k*u
	end)
end
-- (Nov 25 f, Ryan: 'I like the sounds and visuals but try to be a bit abstract and different sounds') the hit is no
-- longer the same recipe every time: the stinger and the low whomp stay (the bit that works), and the middle of it is
-- one of four ABSTRACT treatments of the same licensed sounds, cycled so two scares in a row never sound alike:
--   dive     a tape-stop: a screech that pitches down and dies, like a machine losing power
--   stutter  a noise burst chopped into a stuttering gate, a broken signal
--   cluster  three detuned takes of one screech beating against each other through a fast tremolo
--   rush     a reversed-feeling swell of air sucked past your ears into a dull metal hit
local absN=0
local function fx(s,class,props) if not s then return end;local e=Instance.new(class);for k,v in props do e[k]=v end;e.Parent=s end
local function abstract(at,vol,s1)
	absN=absN%4+1
	if absN==1 then
		local d=Fear.Cue('screech',{id=POOLS.screech[s1],at=at,vol=vol,speed=1.1,exact=true,near=14,far=160,life=2.4,fadeAfter=1.4,fadeTime=.6})
		fx(d,'DistortionSoundEffect',{Level=.35})
		if d then task.spawn(function() local t0=os.clock();while d.Parent and os.clock()-t0<1.6 do local u=(os.clock()-t0)/1.6;d.PlaybackSpeed=1.1*(1-u)^1.6+.08;task.wait() end end) end
		Fear.Ear('rumble',0,{vol=.8*vol,speed=.5,exact=true,life=2.5,fadeAfter=1.2,fadeTime=1})
	elseif absN==2 then
		local n=Fear.Cue('static',{vol=1.4*vol,speed=.7,exact=true,life=1.6,fadeAfter=1,fadeTime=.5})
		fx(n,'PitchShiftSoundEffect',{Octave=.6})
		if n then task.spawn(function() local base=n.Volume;local t0=os.clock();while n.Parent and os.clock()-t0<1 do n.Volume=(math.random()<.55) and base or 0;task.wait(.025+math.random()*.04) end;if n.Parent then n.Volume=base end end) end
		Fear.Cue('screech',{id=POOLS.screech[s1],at=at,vol=.6*vol,speed=.55,exact=true,near=14,far=160,life=2,fadeAfter=1,fadeTime=.5})
	elseif absN==3 then
		for i,sp in {.74,.79,.37} do
			local c=Fear.Ear('screech',i==1 and -1 or i==2 and 1 or 0,{id=POOLS.screech[s1],vol=(i==3 and .9 or .65)*vol,speed=sp,exact=true,life=2.6,fadeAfter=1.5,fadeTime=.8})
			fx(c,'TremoloSoundEffect',{Depth=.85,Frequency=11+i*3.5,Duty=.5})
		end
	else
		Fear.Cue('suck',{vol=1.4*vol,speed=1.5,exact=true,muffle=false,life=1.4,fadeAfter=.6,fadeTime=.4})
		local r=Fear.Ear('whoosh',0,{vol=vol,speed=.45,exact=true,life=2,fadeAfter=1,fadeTime=.6})
		fx(r,'ReverbSoundEffect',{DecayTime=4,WetLevel=-2,DryLevel=-6,Density=1,Diffusion=1})
		Fear.Cue('screech',{id=POOLS.screech[s1],at=at,vol=.55*vol,speed=1.35,exact=true,near=14,far=160,life=1.5,fadeAfter=.7,fadeTime=.5})
	end
end
-- (Dec 4 c, Ryan: 'ONLY have the gasping noises for intense events, not when you're normally doing things') your
-- breathing / panting / gasps are heard ONLY during a real chase (Fear.Music on) or for a few seconds after a scare
local intenseUntil=0
function Fear.Intense() return music.on or os.clock()<intenseUntil end
function Fear.Scare(at,vol,id)
	intenseUntil=os.clock()+5
	vol=(vol or 1)*GAIN
	local s=SIG[id or '']
	if not s then sigN=sigN%#POOLS.screech+1;s={sigN,.95,sigN%#POOLS.metal+1,.75} end
	Fear.Duck(1.2,.05)
	Fear.Cue('sting',{vol=vol,speed=s[2],muffle=false,life=4,fadeAfter=2.6,fadeTime=.8})
	pcall(abstract,at,vol,s[1])
	Fear.Cue('metal',{id=POOLS.metal[s[3]],vol=.7*vol,speed=.65,muffle=false,life=3})
	local sub=Fear.Cue('whomp',{vol=1.3*vol,speed=.42,life=2.5,exact=true})
	if sub then local eq=Instance.new('EqualizerSoundEffect');eq.LowGain=10;eq.MidGain=-2;eq.HighGain=-20;eq.Parent=sub end
	Fear.Cue('whomp',{vol=vol,speed=.6,life=2})
	Fear.Beat(2.4) -- (the heart jumps)
	Fear.Sting(1,{silent=true,len=2})
	pcall(punch,math.clamp((vol/GAIN)/1.4,.5,1.2))
end
function Fear.Step(dt)
	pcall(musicStep,dt)
	local want=0
	for key,t in threats do if os.clock()>t.untilT then threats[key]=nil elseif t.k>want then want=t.k end end
	local rate=want>heartK and 1.6 or .3
	heartK+=(want-heartK)*(1-math.exp(-dt*rate))
	local bw=want>.8 and (want-.8)/.2 or 0
	breathK+=(bw-breathK)*(1-math.exp(-dt*(bw>breathK and 2 or .5)))
	-- (Nov 22 c) only heard once it matters, and always quiet: it sits under the room, you feel it more than hear it
	local hk=math.max(heartK,beatBoost)
	beatBoost=math.max(0,beatBoost-dt*.22)
	if hk>.25 then
		heartT-=dt
		if heartT<=0 then
			heartT=60/(70+90*hk)
			local v=(music.on and 1.2 or .85)*math.clamp((hk-.25)/.55,.35,1)
			thump(v,.56)
			task.delay(.2-.07*hk,function() thump(v*.62,.64) end)
		end
	else heartT=math.min(heartT,.3) end
	if heart then heart:Destroy();heart=nil end
	if Fear.Intense() and (breathK>.05 or music.on) then
		if not breath then breath=Instance.new('Sound');breath.SoundId=ID.breath;breath.Looped=true;breath.Volume=0;breath.Parent=SoundService;breath:Play() end
		breath.Volume=(music.on and .45 or .18)*breathK
		breath.PlaybackSpeed=1+.12*breathK
	elseif breath then breath:Destroy();breath=nil end
	-- (Nov 22 d, Ryan: 'when the player sees him: gasping more, sprinting breathing, huffing, puffing') while you are
	-- truly afraid and SPRINTING, your own panting comes in breath after breath (never the same take twice running)
	local sprinting=player and player:GetAttribute('EHSprinting')==true
	if Fear.Intense() and want>.6 then
		Fear.panT=(Fear.panT or 0)-dt
		if Fear.panT<=0 then Fear.pantAt=os.clock();Fear.panT=3.5+math.random()*2.5;Fear.Cue('pant',{vol=.65+.45*want,speed=1.05,life=4,fadeAfter=1.6,fadeTime=.6}) end
	else Fear.panT=math.min(Fear.panT or 0,.4) end
	-- the Sting's pulse: the view narrows and the colour drains, then it all eases back
	local g=gui()
	if pulse then
		local t=os.clock()-pulse.t0
		local u=t<.12 and t/.12 or math.max(0,1-(t-.12)/pulse.len)
		u=u*u*(3-2*u)*pulse.k
		setGrade(-.55*u,.12*u,-.05*u)
		if g then g.Enabled=true;g.Vignette.Visible=u>.01;for _,e in g.Vignette:GetChildren() do if e:IsA('Frame') then e.BackgroundTransparency=1-.75*u end end end
		if t>.12+pulse.len then pulse=nil;setGrade(0,0,0);if g then g.Vignette.Visible=false;if not g.Black.Visible or g.Black.BackgroundTransparency>.99 then g.Enabled=false end end end
	end
end
function Fear.Gasp(vol)
	-- (Nov 30 b, Ryan: 'remove it when he randomly gasps for air your character - unnecessary noise') no more gasps
	if true then return end
	local s=Instance.new('Sound');s.SoundId=math.random()<.5 and ID.gasp1 or ID.gasp2;s.Volume=.35*(vol or 1);s.PlaybackSpeed=rnd()
	s.Parent=SoundService;s:Play();task.delay(3,function()s:Destroy()end)
end
function Fear.Clear()
	threats={};music.untilT=0;music.want=0;music.on=false;music.k=0
	if heart then heart:Destroy();heart=nil end
	if breath then breath:Destroy();breath=nil end
	heartK,breathK=0,0
	pulse=nil;setGrade(0,0,0)
end

------------------------------------------------------------------ a quick scare (subtle)
local lastSting=0
function Fear.Sting(k,opts)
	k=k or 1;opts=opts or {}
	pulse={t0=os.clock(),k=math.clamp(k,0,1),len=opts.len or 1.3}
	-- one low sound from the building, somewhere near (never the same as the last one)
	if not opts.silent and os.clock()-lastSting>1.5 then
		lastSting=os.clock()
		Fear.Cue(opts.pool or (math.random()<.55 and 'groan' or 'impact'),{at=opts.at,vol=.85*k,speed=.85,near=10,far=140,fadeAfter=2.5,fadeTime=1.5})
	end
	Fear.Threat('sting',.7*k,3)
end

------------------------------------------------------------------ the dark grey static (death scenes only)
function Fear.Static(on,amount)
	local g=gui();local st=g and g:FindFirstChild('Static');if not st then return end
	if on then g.Enabled=true end
	st.Visible=on;if not on then return end
	for _,b in st:GetChildren() do
		if b:IsA('Frame') then
			local show=math.random()<(amount or .4)
			b.Visible=show
			if show then
				b.Position=UDim2.new(0,-4+math.random(-30,30),math.random(),0)
				b.Size=UDim2.new(1,8,0,math.random(1,math.floor(4+14*(amount or .4))))
				b.BackgroundTransparency=.45+math.random()*.45
			end
		end
	end
end

------------------------------------------------------------------ a soft blackout (replaces the old face-jumpscare)
local busy=false
function Fear.Jumpscare(opts)
	if busy then return end
	busy=true
	opts=opts or {}
	local fall,hold=opts.dur or .45,opts.hold or 1
	local g=gui()
	Fear.Cue('exhale',{vol=.7,muffle=false,life=5})
	Fear.Threat('catch',1,6)
	if g then g.Enabled=true;g.Black.Visible=true;g.Black.BackgroundTransparency=1 end
	local t0=os.clock();local blacked=false
	local conn;conn=RunService.RenderStepped:Connect(function()
		local t=os.clock()-t0
		if t<fall then
			local u=t/fall;u=u*u
			if g then g.Black.BackgroundTransparency=1-u end
		elseif not blacked then
			blacked=true
			if g then g.Black.BackgroundTransparency=0 end
			Fear.Cue('impact',{vol=.5,speed=.7,life=6})
			if opts.onBlack then task.spawn(opts.onBlack) end
			task.delay(.6,function() Fear.Gasp(.8) end)
		elseif t>fall+hold then
			local u=math.clamp((t-fall-hold)/1.4,0,1)
			if g then g.Black.BackgroundTransparency=u*u*(3-2*u) end
			if u>=1 then conn:Disconnect();if g then g.Enabled=false end;busy=false end
		end
	end)
end

function Fear.Busy() return busy end

return Fear
