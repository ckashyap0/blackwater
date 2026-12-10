--!strict
-- LEVEL 3: THE CHEMICAL PLANT (Dec 5 rebuild). Shared by Level3Floor (server), MartyF3 (server),
-- FiltrationController + MartyF3Client (client). Vault: "Floor 3 Rebuild Plan (Dec 5)".
-- Story: after Floor 4 Marty is never seen as the normal man again. The briefings come from the plant's old
-- operator tapes. He lives in the roof trusses, comes to noise, and hunts twice.
-- (Dec 9, R45) One Floor 3: this Chemical Plant plus the best of R44 (owner's picks). Six jobs: Dosing, Samples,
-- Beds + Filter 4 (+ the Power blackout it causes), Vent, Bypass. Tanks and Pumps are scenery now.
-- Marty meets the crew on the landing as the normal man one last time (TalkSets L3A, the passage opens when the
-- talk is over) and laughs off what they saw on Floor 4; after that he only exists in the roof (MartyF3).
-- Black water (Floors.BlackWaterReach): it runs to light. The dosing valve teaches it (a work lamp draws the film
-- off), the hall breakers walkway has it in the blackout. The grey face at the booth glass when the bypass opens,
-- then the payoff cut: the filter beds turn black and the hall lights die from the back.
local Freeze=require(script.Parent.Parent.Utilities.TableUtil).DeepFreeze
return Freeze({
	-- (R45c playtest) Vent moved up beside the dosing room: the fumes it clears come from there, and it cut a double-back
	Stages={'Arrival','Dosing','Vent','Samples','Beds','Filter4','Power','Bypass','Lift'},
	KeyItemId='BW3BypassKey',KeySocketId='BW3BypassSocket',KeyKind='BypassKey',
	Text={
		Arrival='Talk to Marty',
		DosingFilm='Black water is on the valve. Flip the WORK LAMP switch by the door to draw it off',
		Dosing='Shut the dosing valve in the DOSING ROOM',
		DosingGo='The lamp is pulling the black water off. Shut the valve now',
		Samples='Take a water sample at each SAMPLE TAP, west and east side rooms of the hall (%d/%d)',
		SamplesLab='Run the samples at the analyser in the LAB, by the landing',
		Analysing='Stay at the analyser (%d%%)',
		Beds='Shut the FILTERS in the order on the FILTER ORDER BOARD (%d/5)',
		Filter4='FILTER 4 is overflowing. Shut its wheel by hand',
		Filter4Film='Black water is on the Filter 4 wheel. Switch on the SUMP LAMP on the tank wall to draw it off',
		Filter4Go='The sump lamp is pulling the black water off. Shut the wheel now',
		Vent='Start the extract fan in the FAN ROOM, past the dosing room',
		HatchFilm='Black water at the hatch: the HATCH LAMP draws it off',
		KeyOnHook='Take the bypass key from the MEZZANINE',
		KeyDown='Take the key down the BYPASS HATCH to the stand',
		KeyDropped='Pick up the dropped bypass key and take it down the BYPASS HATCH',
		KeyIn='Put the key in the bypass stand',
		Wheel='Turn the bypass wheel (%d/3)',
		Header='Keep the header pressure up at the MEZZANINE console (%d%%)',
		Lift='Get back to the lift (stairs up to the landing) and press GO DOWN',
		BypassOpen='The bypass is open. Climb back out of the chamber',
		Power='The hall lost power. Reset the breakers at MOTOR CONTROL (%d/4)',
		WrongBed='Not that one. Check the board.',
		NoPressure="It won't move. Someone has to pump the header.",
		TapDone='This tap is done.',
		NeedSamples='You need both samples first.',
		UnderFilm="It won't turn. The black water is on it.",
	},
	Holds={Sample=1.2,Analyse=1,Bed=1.6,Key=.5,Socket=.8,Lamp=.4},
	-- InteractionService job modes: Crank turns, Pump strokes
	Work={DosingValve=2,F4Wheel=4,FanPrime=14,BypassWheel=3,Header=20,Breaker=1.2},
	Header={WheelNeeds=60,Decay=1.1,PumpGap={min=.32,max=1.25}},
	Analyse={Seconds=14,Range=16},
	-- (R45 playtest) taps in use: hall west (1) and hall east (2). Tap 3 in the pump house was a long detour.
	Samples={Taps={1,2}},
	Beds={Running={1,2,3,5,6}},
	-- the floor's own fog (FiltrationController): dark and long so the lit beds read across the hall
	Lighting={FogStart=30,FogEnd=230,FogColor=Color3.fromRGB(6,8,8)},
	-- the dosing room fumes thin once the extract fan runs
	Fumes={FanSpinUp=3,ThinSeconds=12,HallThin=.45,
		-- (R45) read by BlackWaterReach / BlackWaterController (the film's haze; this floor has no stamina fume zone)
		Stamina=18,Haze=.8,HazeEmpty=1,RiseSeconds=1.5,ClearSeconds=3,EmptySpeed=.7,CoughMin=3,CoughMax=5},
	-- (R45, from R44) THE LIGHT RULE (BlackWaterReach). Distances in studs, speeds in studs per second. Black water
	-- creeps toward the nearest lit torch and puts it out inside Snuff; lamps tagged BWLure draw it first.
	Light={
		Step=.2,SenseHead=45,SensePath=30,Creep=3,Linger=2,Retreat=1.5,
		Return=1.2,LureSeconds=3,LureSense=80,Cover=3,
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
	Arrival={LeaveDistance=25,LeaveAfter=4,OpenAtLine=7},
	-- (R45) the payoff cut plays once the grey face is over and the crew is out of the chamber (or after this long)
	Payoff={After=8},
	-- the operator tapes (job briefings). One sentence each, plain and calm, no names of real people.
	-- (R45 playtest) the analyser's result after the samples run: what is wrong with the water
	AnalyserResult={who='Lab Analyser',text='Result: unknown organic matter. It matches a sample on file from 1974.'},
	Tape={
		-- (R45 playtest) dated 1974, so "the new lad, Marty" is the man the crew just met on the landing: he has not aged.
		-- (Dec 5 b) the story runs through the plant's OLD operator tapes. Years ago a new hire called Marty worked
		-- this floor; the tapes drift from routine to him, up in the roof, to nobody having seen him since.
		T1={who='Shift Tape, 1974',text="Morning shift, fourth of March 1974. Dosing valve first, it's in the room on your left."},
		T5={who='Shift Tape, 1974',text="Then start the extract fan, past the dosing room. The fumes off that drum get in your head."},
		T2={who='Shift Tape, 1974',text="Next, the water samples, both taps down in the hall. Run them in the lab."},
		T3={who='Shift Tape, 1974',text="Shut the filters in the order on the board. The new lad, Marty, wrote it out."},
		T4={who='Shift Tape, 1974',text="If four overflows, the wheel's on its stand. Marty keeps saying he hears something in the roof."},
		TP={who='Shift Tape, 1974',text="If four floods, the hall trips. Breakers are on the cabinets. If Marty's up on the trusses, don't shout."},
		T6={who='Shift Tape, 1974',text="Bypass last, key's on the mezzanine. Nobody's seen Marty on shift since Tuesday."},
		T7={who='Shift Tape, 1974',text="That's the shift. Lift's back the way you came. If anything knocks on the roof, keep going."},
	},
	-- (Dec 5 b) Marty no longer speaks over the radio on this floor (he changed). Kept empty for shared readers.
	Marty={},
	-- (kept for shared modules that still read them: RadioLine, KnockSignal, MartyGrey)
	Grey={Delay=2.7,Hold=4,LineAt=3,Dark=.3,Empty=1.2,End=8,EyesAt=3.2,CompleteAfter=45},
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
	},
	Sounds={
		click='rbxassetid://9118026602',clunk='rbxassetid://9114533169',creak='rbxassetid://9116799448',lever='rbxassetid://9119630180',
		drip='rbxassetid://9120519525',motor='rbxassetid://9112889325',fan='rbxassetid://9114776167',drone='rbxassetid://9112839813',
		static='rbxassetid://9117060042',torchOn='rbxassetid://9116283749',torchOff='rbxassetid://9116283546',heart='rbxassetid://176554627',
		crawl='rbxassetid://9120570661',gasp='rbxassetid://9114555843',
		squelch='rbxassetid://9118023324',crackle='rbxassetid://87751901232664',lap='rbxassetid://9120570661',fizz='rbxassetid://9119380766',
		cough='rbxassetid://9116457892',bulb='',scour='rbxassetid://9125741935',lurePop='rbxassetid://9114592817',
	},
})
