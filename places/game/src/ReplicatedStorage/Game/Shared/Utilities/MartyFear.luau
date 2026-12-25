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
-- (Dec 12, R48) REALISM: the body reacts like a startled person, not a camera. No FOV kick: a small flinch (head dips
-- ~2 deg, a hair back, a 2.5 deg narrowing), scaled by how close he is and whether you SAW him; unseen, a small
-- involuntary turn toward where it came from and a heart that takes longer to settle. Your hands stiffen for a moment
-- (mouse look slows, then eases back), the world goes dull at the loudest scares (ambient beds lose their top end) and
-- at high fear the edges of the view darken a little on each heartbeat. Reduced motion keeps everything but the camera.
-- false = the Dec 11 behaviour, line for line.
local REALISM=true
local RunService=game:GetService('RunService')
local Players=game:GetService('Players')
local SoundService=game:GetService('SoundService')
local Lighting=game:GetService('Lighting')
local player=Players.LocalPlayer

local Fear={}
local Pulse=require(script.Parent.FearPulse)

-- (all Pro Sound Effects unless noted; the floor-5 set and their neighbours in the library)
local POOLS={
	-- (Dec 23 e1: no more 'rock sounds'. Out: music stingers, synth hits, drum-like tanks, grit, crunch and rubble. See vault, sounds Dec 23)
	groan={'rbxassetid://9116638811','rbxassetid://9116638410','rbxassetid://9116638731','rbxassetid://9116637570','rbxassetid://9116637317','rbxassetid://9116637008','rbxassetid://9116637795','rbxassetid://9116877916','rbxassetid://9116878304'},
	-- steel hatch, lift door, file cabinet, hull panel, steel door, a far echoing bang
	impact={'rbxassetid://9116642612','rbxassetid://9114304068','rbxassetid://9125668193','rbxassetid://9116523708','rbxassetid://9119632603','rbxassetid://9114225758'},
	creak={'rbxassetid://9116799448','rbxassetid://9116604192','rbxassetid://9116604318','rbxassetid://9120839364','rbxassetid://9120838740','rbxassetid://9116604303'}, -- (Nov 30 b: + PSE 'Floor Creaks Short Med Wood Creaks 10/13', 'Metal Popping Constant Muffled Buckling 8')
	clunk={'rbxassetid://9114533169','rbxassetid://9116642648','rbxassetid://9116643292'},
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
	-- sheet metal bending under water, a lid dragged on steel (no concrete)
	scrape={'rbxassetid://9126148043','rbxassetid://9126147889','rbxassetid://9126148805','rbxassetid://9116822056','rbxassetid://9116822048'}, -- metal dragged on concrete, somewhere
	rattle={'rbxassetid://9125434858','rbxassetid://9113755181','rbxassetid://9125434836','rbxassetid://9113763590','rbxassetid://9113763639'},
	-- a man growling (a lion slowed down was a rock slide)
	growl={'rbxassetid://9114624343','rbxassetid://9114624510','rbxassetid://9114624507','rbxassetid://9114624768','rbxassetid://9114624779','rbxassetid://9113985445'}, -- him running: a deep, breathy rasp (pitched down)
	roar={'rbxassetid://9113985596','rbxassetid://9113985604','rbxassetid://9113985717','rbxassetid://9113985598'}, -- his mouth opening: animal + rusted gate, pitched right down (not a scream)
	-- air drawn in, not music. MartyCatch plays no. 1 from 1.95 s: keep it a long take
	suck={'rbxassetid://9113436640','rbxassetid://9125807311','rbxassetid://9125807237','rbxassetid://9125807054','rbxassetid://9125807040'}, -- APM suck-outs: into the dark
	-- rope and cord under strain: a neck being turned, with nothing gritty in it
	crack={'rbxassetid://9118714577','rbxassetid://9118714980','rbxassetid://9118709226'}, -- dry bone cracks (his jaw)
	pant={'rbxassetid://9125573322','rbxassetid://9125573009','rbxassetid://9125572450','rbxassetid://9125572759','rbxassetid://9120658787'}, -- you, running for it
	-- (Nov 23) the Floor 5 palette. Checked: PSE / APM (Roblox-licensed) except `sting`, which is Floor 5's own
	shriek={'rbxassetid://9113988323','rbxassetid://9113987782','rbxassetid://9113988331','rbxassetid://9113988071',
		'rbxassetid://9113988191'}, -- PSE 'Creature Vocal Pterodactyl Death Shriek', pitched DOWN
	screech={'rbxassetid://9125474229','rbxassetid://9125474235','rbxassetid://9125474238','rbxassetid://9125474239',
		'rbxassetid://9125474505','rbxassetid://9125474511','rbxassetid://9125474518','rbxassetid://9125474519',
		'rbxassetid://9125474560','rbxassetid://9125474863','rbxassetid://9125474864','rbxassetid://9125474866',
		'rbxassetid://9125474878','rbxassetid://9125475139','rbxassetid://9125475142','rbxassetid://9125475148'}, -- PSE 'Creature Screech Pterodactyl Vocals Screams 1-17' (Floor 5 uses no. 1)
	-- a hiss, a snarl, bending metal (was a music stinger)
	sting={'rbxassetid://9113991846','rbxassetid://9113983544','rbxassetid://9126149124','rbxassetid://9125471800','rbxassetid://9113983665'}, -- (Dec 20 f5verify) APMOfficial 'Beautiful Horror - Stinger 1' (was a non-vetted upload)
	-- locker, metal door, bed rail, cabinet, steel door (scares use 1-3 by number)
	metal={'rbxassetid://9126003568','rbxassetid://9120371080','rbxassetid://9125370141','rbxassetid://9125667612','rbxassetid://9119632615'}, -- low metal hits (Floor 5's first)
	-- dull body weight on wood, a seat, a door
	thump={'rbxassetid://9120885468','rbxassetid://9126267420','rbxassetid://9113523963','rbxassetid://9113525391'}, -- PSE 'Boom Thump Rattling Impacts': the chase pulse
	knock={'rbxassetid://9120918417','rbxassetid://9120918534','rbxassetid://9120918492'}, -- PSE 'Wood Knock... Door'
	scream={'rbxassetid://9125478014','rbxassetid://9113987655'}, -- PSE spider screech / huge groan screech (his scream)
	-- a fast breathing rush of air
	whoosh={'rbxassetid://9113080188','rbxassetid://9113080102','rbxassetid://9113080104','rbxassetid://9126228631','rbxassetid://9126228457'}, -- APM suck-out swells, played fast: a rush of air past you
	-- (Nov 23 b) his neck: PSE 'Bone Cracks' 10, 15, 16, 18, 23, 29 (dry cracks; nothing is ever shown)
	-- (MartyCatch uses 2, 4 and 6 by number)
	crunch={'rbxassetid://9118714577','rbxassetid://9118723089','rbxassetid://9118714980','rbxassetid://9118709226','rbxassetid://9118714780','rbxassetid://9118722980'},
	-- soft body hits, not synth
	whomp={'rbxassetid://9113518281','rbxassetid://9113518286','rbxassetid://9113518397','rbxassetid://9113525643'}, -- PSE 'Synth Whomps' (low thud): the heart, and the floor of every hit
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
-- (Dec 23 e1) measured from each clip's waveform: where the hit starts (library takes open with silence) and a level trim, so
-- every take of a pool lands on time and about as loud as the next
local START={[9116638811]=.6,[9116638410]=1,[9116638731]=.6,[9116637570]=1.4,[9116637317]=.8,[9116637008]=.34,[9116637795]=.66,
	[9116877916]=.7,[9116878304]=.14,[9116642612]=.08,[9114304068]=.24,[9125668193]=.12,[9116523708]=.05,[9119632603]=.4,[9114225758]=.28,
	[9116604318]=.03,[9120839364]=.2,[9120838740]=.2,[9116604303]=.06,[9114533169]=.9,[9116642648]=.08,[9116643292]=.08,
	[9126148043]=.32,[9126147889]=.4,[9126148805]=.34,[9116822056]=.12,[9116822048]=.26,[9114624343]=.2,[9114624507]=.26,
	[9114624768]=.14,[9114624779]=.16,[9113985445]=.5,[9113436640]=3,[9125807311]=.55,[9125807237]=.62,[9125807054]=.72,[9125807040]=.55,
	[9118714577]=.03,[9118714980]=.15,[9118714780]=.48,[9118723089]=.14,[9113983544]=.16,[9126149124]=.56,[9113983665]=.38,
	[9126003568]=.46,[9120371080]=.1,[9125370141]=.14,[9125667612]=.18,[9119632615]=.38,[9113523963]=.06,[9113525391]=.08,
	[9113525643]=.08,[9113080188]=.55,[9113080102]=.44,[9113080104]=.5,[9126228631]=.44,[9126228457]=.4}
local TRIM={[9116637570]=2.6,[9116637317]=4,[9116637008]=3,[9116637795]=3,[9116877916]=2.6,[9116878304]=2,[9114304068]=1.25,[9119632603]=2,
	[9114225758]=1.4,[9116799448]=.8,[9116604192]=2,[9116604318]=4,[9120839364]=4,[9120838740]=4,[9116604303]=4,[9114533169]=3,
	[9116642648]=.45,[9116643292]=.4,[9116822056]=1.5,[9114624343]=.7,[9114624510]=.6,[9114624507]=.65,[9114624768]=.65,[9114624779]=.85,
	[9113985604]=.8,[9113985717]=.65,[9113985598]=.95,[9125807311]=.8,[9125807237]=.7,[9125807054]=.9,
	[9118714577]=.35,[9118714980]=.7,[9118709226]=2,[9118714780]=.4,[9118722980]=.7,[9118723089]=.65,
	[9113991846]=.68,[9113983544]=.64,[9126149124]=.74,[9125471800]=1.2,[9113983665]=1.4,
	[9126003568]=.74,[9120371080]=1.2,[9125370141]=.77,[9125667612]=.93,[9119632615]=1.3,
	[9120885468]=.88,[9126267420]=1.3,[9113523963]=.51,[9113525391]=.61,[9113518281]=.62,[9113518286]=.65,[9113518397]=.76,[9113525643]=.5,
	[9113080188]=.87,[9113080102]=.87,[9113080104]=.87,[9126228631]=.55,[9126228457]=.6}
local function num(id) return tonumber(string.match(id,'%d+')) end
local LOUD={exhale=1,fall=1,pant=1,suck=1,crack=1,shriek=1,whoosh=1,screech=1,sting=1,metal=1,thump=1,knock=1,scream=1,elec=1,crunch=1,whomp=1,static=1,kill=1,whisper=1,yell=1} -- (never muffled)
-- every random pitch in the game's hits sits in 0.92-1.08 (Nov 23, Ryan)
local function rnd() return .92+math.random()*.16 end
Fear.Pitch=rnd
local ID={
	beat='rbxassetid://9119872797',    -- (Dec 25) THE heartbeat: the one clip every heart in the game uses (LiftScene, MartyPeek, the downed screen)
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
local usedAt={}
local function pick(pool)
	local list=POOLS[pool];if not list then return nil end
	if #list==1 then return list[1] end
	local recent=lastPick[pool] or {}
	local choices={}
	local now=os.clock()
	for _,id in list do if now-(usedAt[id] or -math.huge)>60 then table.insert(choices,id) end end
	if #choices==0 then
	for _,id in list do if not table.find(recent,id) then table.insert(choices,id) end end
	end
	if #choices==0 then choices=list end
	local id=choices[math.random(1,#choices)]
	table.insert(recent,1,id);while #recent>math.min(3,#list-1) do table.remove(recent) end
	lastPick[pool]=recent;usedAt[id]=now
	return id
end

function Fear.Cue(pool,opts)
	opts=opts or {}
	local id=opts.id or pick(pool);if not id then return nil end
	local s=Instance.new('Sound');s.SoundId=id;s:SetAttribute('Fear',true)
	s.Volume=(LEVEL[pool] or .4)*(opts.vol or 1)*(TRIM[num(id)] or 1)
	s.PlaybackSpeed=(opts.speed or 1)*(opts.exact and 1 or rnd())
	s.TimePosition=opts.startAt or START[num(id)] or 0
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
			-- (R48) at the deepest hush (a scare, not the plant's routine quiet) the bed loses its top end too: your ears shut
			-- the world out and your own heart stays clear. Ours, named, gone when the bed is back.
			if REALISM and level<=.15 then
				task.spawn(function()
					local eq=Instance.new('EqualizerSoundEffect');eq.Name='MartyFearMuffle';eq.HighGain=-10;eq.MidGain=-3;eq.LowGain=0;eq.Parent=s
					for i=1,8 do if not s.Parent then break end;s.Volume=base*(1-(1-level)*i/8);task.wait(.03) end
					task.wait(sec)
					for i=1,40 do
						if not s.Parent then break end
						local u=i/40;s.Volume=base*(level+(1-level)*u)
						if eq.Parent then eq.HighGain=-10*(1-u);eq.MidGain=-3*(1-u) end
						task.wait(.03)
					end
					eq:Destroy()
					if s.Parent then s.Volume=base end;ducked[s]=nil
				end)
				continue
			end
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
local dreadUntil=0 -- (R48) after an unseen scare the racing heart settles more slowly
local throb,vigShown=0,false -- (R48) the view's edges darkening on each heartbeat at high fear
local function thump(v,speed)
	local s=Instance.new('Sound');s.SoundId=ID.beat;s.Volume=v*.9;s.PlaybackSpeed=speed*(.98+math.random()*.04);s:SetAttribute('Fear',true)
	local eq=Instance.new('EqualizerSoundEffect');eq.LowGain=8;eq.MidGain=-4;eq.HighGain=-18;eq.Parent=s
	s.Parent=SoundService;s:Play();task.delay(1.6,function() s:Destroy() end)
end
Fear.Thump=thump -- (Dec 25: the downed screen beats with the same heart)
-- (R48) called every frame by the death cut: only a fresh call (none in the last .5 s) restarts the beat at once,
-- repeats just raise the pulse, so it never makes a heartbeat sound per frame
local lastBeatCall=-math.huge
function Fear.Beat(k) beatBoost=math.max(beatBoost,math.clamp((k or 1)/2.4,0,1));if os.clock()-lastBeatCall>.5 then heartT=0 end;lastBeatCall=os.clock() end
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
local Foley=require(script.Parent.MartyFoley)
local punch -- (the view kick, below Fear.Scare)
function Fear.Music(k,seconds)
	if os.clock()>music.untilT or k>music.want then music.want=math.clamp(k,0,1) end
	music.untilT=os.clock()+(seconds or .4)
end
-- (Dec 25, Ryan: 'the chase: too many noises at once. Quiet, no breathing from you, just loud thumps in time with his steps')
-- QUIET: Utilities.MartyFloor4 plays none of its chase layers; Fear.Quiet(s) keeps your own heart, breath and panting silent
Fear.QUIET=true
Fear._quietUntil=0
function Fear.Quiet(seconds) Fear._quietUntil=os.clock()+(seconds or .4) end
local function musicStep(dt)
	local want=os.clock()<music.untilT and music.want or 0
	music.k+=(want-music.k)*(1-math.exp(-dt*(want>music.k and 4 or .9)))
	if want>.05 and not music.on then
		-- it starts: you KNOW
		music.on=true;music.beatT=.35
		-- (Nov 23 d: louder) the chase hit
		Fear.Duck(.8,.05)
  if Foley.Active() then
   if Foley.Hit() and not Foley.Play("Startle",nil,.76) then
    Fear.Cue("metal",{id="rbxassetid://9120371080",startAt=.1,speed=.94,vol=1.1,life=1.5,fadeAfter=.42,fadeTime=.7})
   end
  else
		Fear.Cue('sting',{vol=1.9,speed=.9,muffle=false,life=4,fadeAfter=2.5,fadeTime=.8})
		Fear.Cue('metal',{vol=1.8,speed=.8,muffle=false,life=4})
		Fear.Cue('whomp',{vol=2.2,speed=.45,life=2.5,exact=true})
  end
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
------------------------------------------------------------------ (R48) the startled body (REALISM only)
-- A startle is a reflex in stages: the head ducks and the shoulders come up in under a tenth of a second, you hold
-- for a beat, then you come back slowly; if you did not see what made the sound, you turn a little toward it. The
-- offsets are tiny and live only for the frame they are drawn in: added after every other camera script
-- (Camera+9: after Immersion, CameraController, SetPieceFX, MartyChaseFx, MartyFloor4) and taken off at the start of
-- the next frame, so nothing else ever reads them back (and ImmersionController's FOV easing never sees ours).
local UIS=game:GetService('UserInputService')
local FLINCH={pitch=math.rad(2.2),back=.12,fov=2.5,yaw=math.rad(2),attack=.08,hold=.12,release=.7,yawAttack=.18,yawHold=.1,yawRelease=1}
local flinches={} -- {t0, k, yaw}
local body={bound=false,idleSince=0,base=nil,out=nil,fovApplied=0,fovOut=nil}
local function quartOut(u) return 1-(1-u)^4 end
local function quartInOut(u) if u<.5 then return 8*u^4 end;return 1-(-2*u+2)^4/2 end
local function envelope(t,a,h,r)
	if t<0 then return 0 end
	if t<a then return quartOut(t/a) end
	if t<a+h then return 1 end
	local u=(t-a-h)/r;if u>=1 then return 0 end
	return 1-quartInOut(u)
end
local function reducedMotion()
	if player:GetAttribute('EHReduceMotion')==true then return true end
	local ok,pref=pcall(function() return game:GetService('GuiService').ReducedMotionEnabled end)
	return ok and pref==true
end
local function bodyUndo()
	local cam=workspace.CurrentCamera;if not cam then body.base=nil;body.out=nil;body.fovApplied=0;body.fovOut=nil;return end
	-- only take back what is still ours: if another undo (SetPieceFX's) already put the camera back further, leave it
	if body.base and body.out then
		local c=cam.CFrame
		if (c.Position-body.out.Position).Magnitude<1e-3 and c.LookVector:Dot(body.out.LookVector)>.99999 then cam.CFrame=body.base end
	end
	if body.fovOut and math.abs(cam.FieldOfView-body.fovOut)<1e-3 then cam.FieldOfView-=body.fovApplied end
	body.base=nil;body.out=nil;body.fovApplied=0;body.fovOut=nil
end
local function bodyStep()
	local cam=workspace.CurrentCamera
	local now=os.clock()
	if not cam or cam.CameraType~=Enum.CameraType.Custom or player:GetAttribute('EHCinematic') or reducedMotion() then table.clear(flinches) end
	local pitch,yaw,back,fov=0,0,0,0
	for i=#flinches,1,-1 do
		local f=flinches[i];local t=now-f.t0
		if t>FLINCH.attack+FLINCH.hold+FLINCH.release and t>FLINCH.yawAttack+FLINCH.yawHold+FLINCH.yawRelease then table.remove(flinches,i)
		else
			local e=envelope(t,FLINCH.attack,FLINCH.hold,FLINCH.release)*f.k
			pitch-=FLINCH.pitch*e;back+=FLINCH.back*e;fov-=FLINCH.fov*e
			if f.yaw~=0 then yaw+=f.yaw*envelope(t,FLINCH.yawAttack,FLINCH.yawHold,FLINCH.yawRelease) end
		end
	end
	pitch=math.max(pitch,-FLINCH.pitch*1.4);back=math.min(back,FLINCH.back*1.4);fov=math.max(fov,-FLINCH.fov*1.4);yaw=math.clamp(yaw,-FLINCH.yaw,FLINCH.yaw)
	if #flinches==0 then
		if now-body.idleSince>2 then
			body.bound=false
			RunService:UnbindFromRenderStep('MartyFearBody');RunService:UnbindFromRenderStep('MartyFearUndo')
		end
		return
	end
	body.idleSince=now
	if math.abs(pitch)<1e-4 and math.abs(yaw)<1e-4 and back<1e-4 and math.abs(fov)<1e-3 then return end
	body.base=cam.CFrame
	cam.CFrame=cam.CFrame*CFrame.new(0,0,back)*CFrame.Angles(0,yaw,0)*CFrame.Angles(pitch,0,0) -- (no roll)
	body.out=cam.CFrame
	if math.abs(fov)>=1e-3 then cam.FieldOfView+=fov;body.fovApplied=fov;body.fovOut=cam.FieldOfView end
end
local function bindBody()
	body.idleSince=os.clock()
	if body.bound then return end
	body.bound=true
	RunService:BindToRenderStep('MartyFearUndo',Enum.RenderPriority.First.Value,function() pcall(bodyUndo) end)
	RunService:BindToRenderStep('MartyFearBody',Enum.RenderPriority.Camera.Value+9,function() local ok=pcall(bodyStep);if not ok then table.clear(flinches) end end)
end
-- where the scare came from: (closeness 0..1, seen, horizontal angle off your nose in radians, + = to your right)
local function sense(at)
	if typeof(at)=='Instance' then
		if at:IsA('Attachment') then at=at.WorldPosition elseif at:IsA('BasePart') then at=at.Position else at=nil end
	end
	local cam=workspace.CurrentCamera
	if typeof(at)~='Vector3' or not cam then return 1,true,0 end -- (no place given: in your face, as before)
	local cf=cam.CFrame;local to=at-cf.Position;local d=to.Magnitude
	local near=math.clamp(1-(d-10)/35,0,1)
	local seen=false
	if d<.5 then seen=true
	elseif cf.LookVector:Dot(to.Unit)>math.cos(math.rad(35)) then
		local rp=RaycastParams.new();rp.FilterType=Enum.RaycastFilterType.Exclude
		rp.FilterDescendantsInstances={player.Character}
		local hit=workspace:Raycast(cf.Position,to,rp)
		seen=(not hit) or (hit.Position-cf.Position).Magnitude>=d-3 -- (his own body around the head counts as seeing him)
	end
	local lp=cf:PointToObjectSpace(at)
	return near,seen,math.atan2(lp.X,-lp.Z)
end
local function flinch(k,at)
	if player:GetAttribute('EHCinematic') then return end
	local near,seen,ang=sense(at)
	local i=math.clamp((k or 1)*near*(seen and 1 or .6),0,1.2)
	if i<.05 then return end
	local yaw=0
	if not seen and math.abs(ang)>math.rad(5) then yaw=-math.sign(ang)*FLINCH.yaw*math.clamp(math.abs(ang)/math.rad(60),0,1)*math.min(1,i/.6) end
	table.insert(flinches,{t0=os.clock(),k=i,yaw=yaw})
	bindBody()
end
-- the freeze: for a moment your hands do not answer (mouse look slows to about half, then eases back). One saved value
-- for any number of overlapping scares; always given back (end of the ease, Fear.Clear, a cut starting, a watchdog).
local stiff={saved=nil,t0=0,k=0,conn=nil}
local function stiffRelease()
	if stiff.conn then stiff.conn:Disconnect();stiff.conn=nil end
	if stiff.saved then local v=stiff.saved;stiff.saved=nil;pcall(function() UIS.MouseDeltaSensitivity=v end) end
	stiff.k=0
end
local function stiffDepth(t) if t<.3 then return 1 end;local u=(t-.3)/.8;if u>=1 then return 0 end;return 1-quartInOut(u) end
local function freeze(i)
	if i<.05 or player:GetAttribute('EHCinematic') then return end
	if not stiff.saved then
		local ok,v=pcall(function() return UIS.MouseDeltaSensitivity end);if not ok then return end
		stiff.saved=v
	end
	stiff.k=math.max(math.clamp(i,0,1),stiff.k*stiffDepth(os.clock()-stiff.t0));stiff.t0=os.clock()
	if not stiff.conn then
		stiff.conn=RunService.RenderStepped:Connect(function()
			local t=os.clock()-stiff.t0
			if t>=1.1 or player:GetAttribute('EHCinematic') or not stiff.saved then stiffRelease();return end
			local v=stiff.saved*(1-.45*stiff.k*stiffDepth(t))
			pcall(function() UIS.MouseDeltaSensitivity=v end)
		end)
	end
	local mine=stiff.t0
	task.delay(2.2,function() if stiff.saved and stiff.t0==mine then stiffRelease() end end)
end
punch=function(k)
	if REALISM then return flinch(k,nil) end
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
		fx(d,'EqualizerSoundEffect',{HighGain=-4,MidGain=0,LowGain=2})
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
	Pulse.Kick(math.clamp(vol/GAIN,.4,1)*.9)
 if Foley.Active() then
  if Foley.Hit() then
   local close=id=="peek" or id=="behind" or id=="neck"
   local scrape=id=="door" or id=="drum"
   local k=math.clamp(vol/GAIN,.55,1.25)
   local kind=close and "Whisper" or scrape and "Scratch" or "Startle"
   if not Foley.Play(kind,at,k*(close and .46 or .73)) then
    if close then
     Fear.Cue("whisper",{at=at,vol=.54*k,speed=.98,near=12,life=2,fadeAfter=.94,fadeTime=.55})
    else
     Fear.Cue("metal",{id=scrape and "rbxassetid://9126149124" or "rbxassetid://9120371080",startAt=scrape and .56 or .1,at=at,vol=1.15*k,near=14,speed=scrape and .88 or .97,life=2,fadeAfter=scrape and .86 or .28,fadeTime=.6})
    end
   end
  end
 else
	Fear.Cue('sting',{vol=vol,speed=s[2],muffle=false,life=4,fadeAfter=2.6,fadeTime=.8})
	pcall(abstract,at,vol,s[1])
	Fear.Cue('metal',{id=POOLS.metal[s[3]],vol=.7*vol,speed=.65,muffle=false,life=3})
	local sub=Fear.Cue('whomp',{vol=1.3*vol,speed=.42,life=2.5,exact=true})
	if sub then local eq=Instance.new('EqualizerSoundEffect');eq.LowGain=10;eq.MidGain=-2;eq.HighGain=-20;eq.Parent=sub end
	Fear.Cue('whomp',{vol=vol,speed=.6,life=2})
 end
	if REALISM then
		-- (R48) seen and close: the full jolt. Unseen or far: less of a jolt, a longer, slower dread
		local k=math.clamp((vol/GAIN)/1.4,.5,1.2)
		local ok,near,seen=pcall(sense,at);if not ok then near,seen=1,true end
		local i=near*(seen and 1 or .6)
		if not seen then dreadUntil=os.clock()+8 end
		Fear.Beat(1.4+1*i)
		Fear.Sting(.65+.35*math.max(i,near*.6),{silent=true,len=2.6-.6*i})
		pcall(flinch,k,at)
		pcall(freeze,math.min(1,k*i))
		return
	end
	Fear.Beat(2.4) -- (the heart jumps)
	Fear.Sting(1,{silent=true,len=2})
	pcall(punch,math.clamp((vol/GAIN)/1.4,.5,1.2))
end
function Fear.Step(dt)
	if REALISM then dt=math.clamp(dt or 0,0,1/30) end
	pcall(musicStep,dt)
	local want=0
	for key,t in threats do if os.clock()>t.untilT then threats[key]=nil elseif t.k>want then want=t.k end end
	local rate=want>heartK and 1.6 or .3
	heartK+=(want-heartK)*(1-math.exp(-dt*rate))
	local bw=want>.8 and (want-.8)/.2 or 0
	breathK+=(bw-breathK)*(1-math.exp(-dt*(bw>breathK and 2 or .5)))
	-- (Nov 22 c) only heard once it matters, and always quiet: it sits under the room, you feel it more than hear it
	local hk=math.max(heartK,beatBoost)
	beatBoost=math.max(0,beatBoost-dt*((REALISM and os.clock()<dreadUntil) and .13 or .22))
	local quiet=os.clock()<Fear._quietUntil or Pulse.On() -- (Dec 25) Utilities.FearPulse has the heart then
	if hk>.25 and not quiet then
		heartT-=dt
		if heartT<=0 then
			heartT=60/(70+90*hk)
			local v=(music.on and 1.2 or .85)*math.clamp((hk-.25)/.55,.35,1)
			thump(v,.56)
			task.delay(.2-.07*hk,function() thump(v*.62,.48);if REALISM then throb=math.max(throb,.6) end end)
			if REALISM then throb=1 end
		end
	else heartT=math.min(heartT,.3) end
	if heart then heart:Destroy();heart=nil end
	if not quiet and Fear.Intense() and (breathK>.05 or music.on) then
		if not breath then breath=Instance.new('Sound');breath.SoundId=ID.breath;breath.Looped=true;breath.Volume=0;breath.Parent=SoundService;breath:Play() end
		breath.Volume=(music.on and .45 or .18)*breathK
		breath.PlaybackSpeed=1+.12*breathK
	elseif breath then breath:Destroy();breath=nil end
	-- (Nov 22 d, Ryan: 'when the player sees him: gasping more, sprinting breathing, huffing, puffing') while you are
	-- truly afraid and SPRINTING, your own panting comes in breath after breath (never the same take twice running)
	local sprinting=player and player:GetAttribute('EHSprinting')==true
	if not quiet and Fear.Intense() and want>.6 then
		Fear.panT=(Fear.panT or 0)-dt
		if Fear.panT<=0 then Fear.pantAt=os.clock();Fear.panT=3.5+math.random()*2.5;Fear.Cue('pant',{vol=.65+.45*want,speed=1.05,life=4,fadeAfter=1.6,fadeTime=.6}) end
	else Fear.panT=math.min(Fear.panT or 0,.4) end
	-- the Sting's pulse: the view narrows and the colour drains, then it all eases back
	local g=gui()
	if REALISM then
		-- (R48) same pulse; and at high fear the edges close in a few percent on every lub-dub (never during a cut:
		-- MartyDeathCut drives this vignette itself)
		local pu=0
		if pulse then
			local t=os.clock()-pulse.t0
			local u=t<.12 and t/.12 or math.max(0,1-(t-.12)/pulse.len)
			u=u*u*(3-2*u)*pulse.k
			setGrade(-.55*u,.12*u,-.05*u);pu=u
			if t>.12+pulse.len then pulse=nil;pu=0;setGrade(0,0,0) end
		end
		throb*=math.exp(-dt*12)
		local tunnel=player:GetAttribute('EHCinematic') and 0 or math.clamp((hk-.6)/.4,0,1)
		local a=math.min(.85,.75*pu+(.05+.1*throb)*tunnel)
		if player:GetAttribute('EHCinematic') then -- (R48) a camera cut (the death cut) owns the vignette: leave it alone
		elseif a>.01 then
			vigShown=true
			if g then g.Enabled=true;g.Vignette.Visible=true;for _,e in g.Vignette:GetChildren() do if e:IsA('Frame') then e.BackgroundTransparency=1-a end end end
		elseif vigShown then
			vigShown=false
			if g then
				g.Vignette.Visible=false
				local st=g:FindFirstChild('Static')
				if (not g.Black.Visible or g.Black.BackgroundTransparency>.99) and not (st and st.Visible) then g.Enabled=false end
			end
		end
		return
	end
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
	if REALISM then
		table.clear(flinches);pcall(stiffRelease);throb=0;dreadUntil=0
		if vigShown then vigShown=false;local g=gui();if g then g.Vignette.Visible=false end end
	end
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
	-- (Dec 17 martymech) photosensitivity: however often callers ask, a new static burst/pattern at most every .34 s
	-- (<= 3 a second); turning it off always works
	if on then local t=os.clock();if t-(Fear._staticAt or 0)<.34 then return end;Fear._staticAt=t end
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
