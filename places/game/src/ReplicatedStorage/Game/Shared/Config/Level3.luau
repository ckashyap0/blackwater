--!strict
-- LEVEL 3: THE CHEMICAL PLANT (Dec 5 rebuild). Shared by Level3Floor (server), MartyF3 (server),
-- FiltrationController + MartyF3Client (client). Vault: "Floor 3 Rebuild Plan (Dec 5)".
-- Story: outside a chase Marty is the crew's shift supervisor and may be seen and heard (Dec 21 R53, Chinmay). The other
-- briefings come from the plant's old operator tapes. He lives in the roof trusses, comes to noise, and hunts twice.
-- (Dec 9, R45) One Floor 3: this Chemical Plant plus the best of R44 (owner's picks). Six jobs: Dosing, Samples,
-- Beds + Filter 4 (+ the Power blackout it causes), Vent, Bypass. Tanks and Pumps are scenery now.
-- Marty meets the crew on the landing as the normal man (TalkSets L3A, the passage opens on his warning about the
-- light) and laughs off what they saw on Floor 4. Then he is in the roof (MartyF3), unseen until a chase, and he is
-- behind the booth glass, still the ordinary man, when the bypass opens.
-- Black water (Floors.BlackWaterReach): it runs to light. The dosing valve teaches it (a work lamp draws the film
-- off), the hall breakers walkway has it in the blackout. Marty at the booth glass when the bypass opens,
-- then the payoff cut: the filter beds turn black and the hall lights die from the back.
local Freeze=require(script.Parent.Parent.Utilities.TableUtil).DeepFreeze
return Freeze({
	-- (R45c playtest) Vent moved up beside the dosing room: the fumes it clears come from there, and it cut a double-back
	Stages={'Arrival','Dosing','Vent','Samples','Beds','Filter4','Power','Bypass','Lift'},
	KeyItemId='BW3BypassKey',KeySocketId='BW3BypassSocket',KeyKind='BypassKey',
	-- (Dec 20 f3list) objective lines cut down to short shift-sheet wording (old lines: BW_ScriptBackups.Level3_Dec20f3list)
	-- (R59, Chinmay) sentence case, as on Floors 5 and 4: no place or object names in capitals. Prompt labels keep theirs
	Text={
		-- (R78, Dec 27, Ryan: 'make the objectives easier, guide the player more') each line now says the one thing to do next, in plain
		-- words. Nothing at all until the shift scene is over: the bar fades in with the first real one.
		-- (Dec 25, Ryan: 'make the objective text simple, stop switching objectives so fast, group things and just move the
		-- white outlines') ONE plain line for each part of the floor. It never changes inside a part; only the outlines move.
		Arrival='',
		Dose='Set the chemical pump',
		Dosing='Shut the leaking valve',Vent='Start the fan',
		Samples='Fill both water samples',Scope='Test the samples in the lab',Analysing='Wait by the machine',
		Board='Read the filter board',Beds='Shut the filters in order',Filter4='Shut filter 4',
		Power='Reset the four breakers',
		Bypass='Get the key and work the pump upstairs',Key='Get the bypass key',Pump1='Work the pump upstairs',
		Socket='Take the key down the hatch',Wheel='Turn the wheel',Out='Climb back up',
		Lift="Get to the lift. Don't let him see you",
		-- prompt labels. (Dec 25, Ryan: no bars) every step just works: no needle to wait for, nothing kicks back
		ValveTurn='TURN VALVE (%d/%d)',FanPrime='PRIME (%d/%d)',FanStart='START FAN',Heave='HEAVE (%d/%d)',Pump='PUMP (%d/%d)',WheelTurn='TURN (%d/%d)',
		RoofWarning='Something is on the roof. Get into a locker or out of its sight', -- (R60 A11) his first warning of a run
		RoomWarning='He is in the room. Run or hide',
		NoPressure="It won't move. Pump the header on the upper walkway.",
		NeedSamples='You need both samples first.',
		HeardVoice='He heard you',VoiceTip='He can hear your microphone. Keep your voice down', -- (R79)
		WrongBed="Wrong filter. Start again from the board.",
		Chute="Put the bottle in the lab chute",HandsFull="Take this one to the lab first",
	},
	-- (R79) YOUR VOICE. Only for players who use Roblox voice chat. Loud = Rms over Loud and over LoudTimes your own normal talking (so a hot
	-- microphone is not punished), held for Hold seconds. Hear = studs he hears it from, {loud, shouting}; Enough = how much of it (1 loud, 2 shout)
	-- inside Forget seconds brings him when he is away; Rest = then not again for this long; Locker = this close he finds the locker you shout in
	Voice={Loud=.085,LoudTimes=1.9,Shout=.17,ShoutTimes=3,Hold=.22,Every=1.6,Hear={62,115},Enough=4,Forget=14,Rest=70,Locker=40,
		Stages={Samples=true,Beds=true,Filter4=true,Power=true,Bypass=true}},
	Holds={Sample=.35,Analyse=1,Bed=1.6,Key=.5,Socket=.8,Lamp=.4,Step=.3,Breaker=.8},
	-- (Dec 11 tasks) StepHold jobs (Floors.StepHold): each step is a Holds.Step hold (+ InteractionService's .5 s).
	-- (Dec 25, Ryan) no gauges and no timing: the machine itself shows how far it is.
	Step={
		Dosing={Turns=3,SpinDeg=90},
		Fan={Strokes=3},
		Filter4={Heaves=4,SpinDeg=90},
		Header={Strokes=3},
		Wheel={Hold=2.4,Turns=3,SpinDeg=120},
		Bed={SpinDeg=180},
	},
	-- InteractionService job modes: Crank turns, Pump strokes
	Work={DosingValve=2,F4Wheel=4,FanPrime=14,BypassWheel=3,Header=20,Breaker=1.2},
	Header={WheelNeeds=60,Decay=1.1,PumpGap={min=.32,max=1.25}},
	Analyse={Seconds=12,Range=16},
	-- (R45 playtest) taps in use: hall west (1) and hall east (2). Tap 3 in the pump house was a long detour.
	Samples={Taps={1,2}},
	Beds={Running={1,2,3,5,6}},
	-- the floor's own fog (FiltrationController): dark and long so the lit beds read across the hall
	-- (Dec 11 vfx) closer, cooler fog; a floor grade and wetter specular applied by FiltrationController while on the floor
	-- (brief asked 12/140; 140 hid the hall dust beams past ~60 studs, and the owner wants them seen from far away)
	-- (Dec 20 shaders) fog 12,15,15 -> 16,18,16: the near-black fog banded on long dark gradients and swallowed far objectives;
	-- grade contrast .22 -> .15 (station base is now .115) and saturation -.2 -> -.14 (the old grade crushed the darks and greyed the sodium lamps); tint
	-- 236,242,238 (cool mint) -> 241,242,233 (neutral sage, the 1974 sodium/sage palette); specular .25 -> .18 (less sky glare on
	-- the bed water and metal). Old values: FogColor 12,15,15, Contrast .22, Saturation -.2, Tint 236,242,238, Spec .25.
	Lighting={FogStart=16,FogEnd=190,FogColor=Color3.fromRGB(16,18,16),EnvironmentSpecularScale=.18,
		Grade={Contrast=.15,Saturation=-.14,TintColor=Color3.fromRGB(241,242,233)},
		-- safe flicker: dips to Low (never black) at most 8 Hz, bursts at most .6 s, at least 8 s apart (steady with EHReduceMotion)
		-- (Dec 13 D, photosensitivity / WCAG 2.3.1) was Hz=6 Low=.35: now 2 Hz (one soft dip per burst, <=3 flashes/s) and a
		-- gentle dip to 75% brightness, never black. Keep Hz<=3 and Low>=.7.
		Flicker={Hz=2,Burst=.5,Gap=8,Low=.75},
		Sparks={Emit=12,Flash=.1,MinGap=4}},
	-- the dosing room fumes thin once the extract fan runs
	Fumes={FanSpinUp=3,ThinSeconds=12,HallThin=.45,
		-- (R45) read by BlackWaterReach / BlackWaterController (the film's haze; this floor has no stamina fume zone)
		Stamina=18,Haze=.8,HazeEmpty=1,RiseSeconds=1.5,ClearSeconds=3,EmptySpeed=.7,CoughMin=3,CoughMax=5},
	-- (R45, from R44) THE LIGHT RULE (BlackWaterReach). Distances in studs, speeds in studs per second. Black water
	-- creeps toward the nearest lit torch and puts it out inside Snuff; lamps tagged BWLure draw it first.
	Light={
		Snuffs=false, -- (Dec 25, Ryan) nothing ever puts a torch out
		Films=false, -- (Dec 25) no film over the valve, the Filter 4 wheel or the hatch: nothing in the way of a job
		Step=.2,SenseHead=45,SensePath=30,Creep=3,Linger=2,Retreat=1.5,
		Return=1.2,LureSeconds=3,LureSense=80,Cover=3,
		DosingWakeDelay=1,DosingShowSeconds=15,
		DosingRest=1,DosingCover=11,WorkLampSeconds=10,
		-- (R45b) Filter 4's overflow: how fast it runs out over the wheel, how long the sump lamp holds it
		OverflowSpeed=5,SumpLampSeconds=10,
		-- (R45c) the hatch film in the bypass job
		HatchSpeed=1.5,HatchLampSeconds=12,
		Snuff=6,SnuffHeight=6,SnuffSeconds=.8,ClearDistance=14,ClearSeconds=6,
		FilmStamina=15,FilmHaze=.6,FilmSpeed=.8,
		RippleParts=12,RipplePartsTouch=6,RippleRange=40,RippleRangeTouch=20,
	},
	-- (R45) the arrival: Marty leaves the landing once the talk is over, nobody can see him and nobody is this close
	-- (R53) after LeaveNearAfter he also goes with someone near, still only unseen: one idle player must not cancel the roof Marty
	-- (Dec 25, Ryan: 'we need much more scares') the ambient scare director (MartyF3Client): ShowMarty = he may be seen
	-- outside a chase (on the roof too), MartyMax = beats that show him, Max = beats a floor, Picks of the pool, Quiet after each.
	-- (Dec 25) the hatch ladder (Floors.Glide): seconds for the whole climb; authored floor heights and the top target's height
	Ladder={Seconds=3.1,TopFloor=-292.5,BottomFloor=-306.5,TopAt=-291.4},
	Scares={ShowMarty=true,MartyMax=1,Max=3,Picks=4,Quiet={60,95}},
	-- (Dec 25, Ryan) Marty=false: he does not stand on the landing. The passage opens ShiftSeconds after the floor starts,
	-- when the old shift has gone (Utilities.F3OldShift). true = the Dec 21 landing talk again.
	-- (Dec 25, Ryan: 'terrifying') his hunts on this floor: how many a run, the first one no sooner than this after the start
	Hunts={Max=4,After=45,Last=1.6,Wait={1,5},Mid={11,24}}, -- (R84) Wait: seconds between a finished job and HIDE; Mid: seconds into a job. -- Last: he is back this long after the bypass is done (R78)
	Arrival={Marty=false,ShiftSeconds=3.6,LeaveDistance=25,LeaveAfter=4,LeaveNearAfter=60,OpenAtLine=8},
	-- (R45) the payoff cut plays once the grey face is over and the crew is out of the chamber (or after this long)
	Payoff={After=8},
	-- the operator tapes (job briefings). One sentence each, plain and calm, no names of real people.
	-- (R45 playtest) the analyser's result after the samples run: what is wrong with the water
	AnalyserResult={who='Lab Analyser',text='Unknown matter. It matches a sample from 1974.'},
	Tape={
		-- (R45 playtest) dated 1974, so "the new lad, Marty" is the man the crew just met on the landing: he has not aged.
		-- (Dec 5 b) the story runs through the plant's OLD operator tapes. Years ago a new hire called Marty worked
		-- this floor; the tapes drift from routine to him, up in the roof, to nobody having seen him since.
		T1={who='Shift Tape, 1974',text="Fourth of March, 1974. Morning shift."},
	},
	-- (Dec 11) SHIFT CHANGE, the Floor 3 hook (Utilities.F3ShiftChange). Delay/Seconds: the black water's run to the stairs.
	ShiftChange={
		On=false, -- (R78, Ryan: 'don't have the black water flood yet on Floor 3, that will come, just not now')
		Delay=2,Seconds=18, -- (Dec 12 QA: was 5/40, it played out behind the crew)
	},
	-- (Dec 5 b) Marty no longer speaks over the radio on this floor (he changed). Kept empty for shared readers.
	Marty={},
	-- (kept for shared modules that still read them: RadioLine, KnockSignal, MartyGrey)
	-- (Dec 22 R59) ordinary Marty behind the glass; his stand is 1.45 studs under the booth floor so the window frames his face (the sill hides his legs)
	Grey={Figure=true,Delay=4.5,Hold=1.4,LineAt=3,Dark=.3,Empty=1.2,End=3,EyesAt=3.2,CompleteAfter=45,
		-- (R47) his one line, caption only (static from the booth, no radio box)
		Line={Text="It's open. Go back up to the lift.",Seconds=3.2}},
	Knock={Gap=.38,Pause=1.1,Sound='rbxassetid://9116642648',Speed=.8,Volume=.5},
	-- (R45) Stands.C = the grey face's mark behind the booth glass in the bypass chamber (MartyGrey)
	Stands={C='MartyMarker_L3Booth'},
	-- (R45) set pieces (client: SetPieceController). The floor stamps Beat_<name>.
	Beats={
		ClearWaterTurns={
			{fx='Tint',refs={'BedWater1','BedWater2','BedWater3','BedWater4','BedWater5','BedWater6'},color=Color3.fromRGB(9,10,10),reflectance=0,seconds=5,at=1.2,keep=true},
			{fx='Burst',refs={'BedWater2','BedWater5'},kind='Mist',seconds=8,at=1},
			{fx='Sound',ref='BedWater2',sound='Gurgle',volume=.7,speed=.6,life=8,at=.8},
		},
		LightsDie={
			{fx='Lights',refs={'HB1','HB2','HB3','HB4','HB5','HB6','HB7','HB8','HB9','HB10','HB11','HB12','HB13','HB14','HB15','HB16','HB17','HB18','HB19','HB20','HB21','HB22','HB23','HB24','StairLamp'},order='distance',from='StairLamp',on=false,gap=.25,sparks=true,keep=true},
			{fx='Shake',amp=.15,seconds=4},
		},
		-- (Dec 11 tasks) StepHold cues: a good step, and every refused one (sounds from Sounds below)
		StepValve={{fx='Sound',ref='DosingValve',sound='rbxassetid://9116799448',volume=.6,speed=1.05,life=2}},
		ValveKick={{fx='Burst',ref='DosingValve',kind='Steam',seconds=.8},{fx='Sound',ref='DosingValve',sound='rbxassetid://9119380766',volume=.9,speed=1,life=3}},
		StepFan={{fx='Sound',ref='FanStarter',sound='rbxassetid://9119630180',volume=.6,speed=1,life=2}},
		FanMisfire={{fx='Burst',ref='FanStarter',kind='Sparks',seconds=.25},{fx='Sound',ref='FanStarter',sound='rbxassetid://9114533169',volume=1,speed=.7,life=3},{fx='Shake',ref='FanStarter',amp=.25,seconds=.5}},
		StepHeave={{fx='Sound',ref='F4Wheel',sound='rbxassetid://9116799448',volume=.7,speed=.8,life=2}},
		F4Clang={{fx='Burst',ref='F4Wheel',kind='Spray',seconds=.6},{fx='Sound',ref='F4Wheel',sound='rbxassetid://9114533169',volume=1,speed=.55,life=3},{fx='Shake',ref='F4Wheel',amp=.2,seconds=.4}},
		StepPump={{fx='Sound',ref='HeaderPump',sound='rbxassetid://9119630180',volume=.6,speed=.9,life=2}},
		HeaderRelief={{fx='Burst',ref='HeaderPump',kind='Steam',seconds=1.2},{fx='Sound',ref='HeaderPump',sound='rbxassetid://9119380766',volume=1,speed=.8,life=3}},
		StepWheel={{fx='Sound',ref='BypassWheel',sound='rbxassetid://9116799448',volume=.7,speed=.9,life=2}},
		BedWrong={{fx='Sound',ref='BedBoard',sound='rbxassetid://9114533169',volume=1,speed=.5,life=3},{fx='Shake',ref='BedBoard',amp=.15,seconds=.4}},
	},
	-- (Dec 11 sound pass) every id here is ProSoundEffects/APMOfficial-licensed. heart = PSE Synth Whomps 8 (was an
	-- unknown uploader), crackle = PSE Quick Electrical Bursts 52, bulb = PSE Light Bulb Buzz 1 (was empty). Room tones:
	-- Level3.07_Audio (SoundService.BW_Ambience, ducked by BW_Marty). Original F3 set waiting to upload: Assets/Audio/F3.
	Sounds={
		click='rbxassetid://9118026602',clunk='rbxassetid://9114533169',creak='rbxassetid://9116799448',lever='rbxassetid://9119630180',
		drip='rbxassetid://9120519525',motor='rbxassetid://9112889325',fan='rbxassetid://9114776167',drone='rbxassetid://9112839813',
		static='rbxassetid://9117060042',torchOn='rbxassetid://9116283749',torchOff='rbxassetid://9116283546',heart='rbxassetid://9119872797',
		crawl='rbxassetid://9113597625', -- (Dec 27: was a clip of lapping water; the black water itself still laps: `lap`) clothes dragged over a floor
		gasp='rbxassetid://9114555843',
		squelch='rbxassetid://9118023324',crackle='rbxassetid://9116279339',lap='rbxassetid://9120570661',fizz='rbxassetid://9119380766',
		cough='rbxassetid://9116457892',bulb='rbxassetid://9112823811',scour='rbxassetid://9125741935',lurePop='rbxassetid://9114592817',
		-- (Dec 13 D) STAND-INS (licensed ids already in this table) until the owner uploads the original set in
		-- Assets/Audio/F3 (file names in PendingAudio below): tick = click, dripRev = lap, rain = scour, plantRun = drone
		tick='rbxassetid://9118026602',dripRev='rbxassetid://9120570661',rain='rbxassetid://9125741935',plantRun='rbxassetid://9112839813',
	},
	-- (Dec 13 D) the original audio waiting for upload (Assets/Audio/F3). Swap the Sounds ids above once uploaded.
	PendingAudio={tick='BW3_F3_ClockTick.ogg',dripRev='BW3_F3_DripReversed.ogg',rain='BW3_F3_RoofRain.ogg',plantRun='BW3_F3_PlantRunning.ogg',
		chime='BW3_F3_PAChime.ogg'}, -- chime: for the F5 filler (Config.F3Anomalies.Filler.chime; it plays 'click' tones until then)
	-- (Dec 13 D) L1: the 1974 shift-log pages (Floors.F3LogPages). 3 of the 8 lie on the floor each run (LogAnchors),
	-- read in the paper reader (never the radio); every page found is saved for the player (all 8 = the long-term set).
	LogPages={
		Title='Shift log, 4 March 1974',Author='Morning shift',
		Pages={
			{at='06:05',text='Clocks on this floor lose ten minutes a shift. Nobody can find out why.'},
			{at='06:20',text='Bed water came up clean this morning. Cleaner than the tap.'},
			{at='06:40',text='Hung my hat on the rail at six. It was wet when I came back for it.'},
			{at='06:55',text='Marty counted seven filters on the board. There are six.'},
			{at='07:05',text='The extract fan was turning when I got in. Nobody had started it.'},
			{at='07:15',text='If the hall goes dark, listen. The plant keeps running.'},
			{at='07:25',text='Walked the same corridor twice this morning. The foreman laughed.'},
			{at='07:38',text="Shift change is at 7:40. Don't be down here for it."},
		},
	},
})
