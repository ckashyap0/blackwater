--!strict
-- LEVEL 3: THE CHEMICAL PLANT (Dec 5 rebuild). Shared by Level3Floor (server), MartyF3 (server),
-- FiltrationController + MartyF3Client (client). Vault: "Floor 3 Rebuild Plan (Dec 5)".
-- Story: after Floor 4 Marty is never seen as the normal man again. The briefings come from the plant's old
-- operator tapes. He lives in the roof trusses, comes to noise, and hunts twice.
-- Nine jobs (Dec 5 b, the longest floor): Dosing, Samples, Beds, Filter 4, Power (the overflow trips the hall:
-- reset 4 breakers in the dark, Floor 4's idea), Vent, Tanks (shut 3 bulk tank outlets, Floor 5's valves),
-- Pumps (restart the 3 pit pumps down the yellow stair), Bypass. Then the lift.
local Freeze=require(script.Parent.Parent.Utilities.TableUtil).DeepFreeze
return Freeze({
	Stages={'Arrival','Dosing','Samples','Beds','Filter4','Power','Vent','Tanks','Pumps','Bypass','Lift'},
	KeyItemId='BW3BypassKey',KeySocketId='BW3BypassSocket',KeyKind='BypassKey',
	Text={
		Arrival='Listen to the tape',
		Dosing='Shut the dosing valve in the DOSING ROOM',
		Samples='Take a water sample at each SAMPLE TAP (%d/3)',
		SamplesLab='Run the samples in the LAB analyser',
		Analysing='Stay at the analyser (%d%%)',
		Beds='Shut the FILTERS in the order on the FILTER ORDER BOARD (%d/5)',
		Filter4='FILTER 4 is overflowing. Shut its wheel by hand',
		Vent='Start the extract fan in the FAN ROOM',
		VentPump='Prime the fan (keep pumping, %d%%)',
		KeyOnHook='Take the bypass key from the MEZZANINE',
		KeyDown='Take the key down the BYPASS HATCH to the stand',
		KeyIn='Put the key in the bypass stand',
		Wheel='Turn the bypass wheel (%d/3)',
		Header='Keep the header pressure up at the MEZZANINE console (%d%%)',
		Lift='Get back to the lift (stairs up, LEVEL 3 landing)',
		Power='The hall lost power. Reset the breakers at MOTOR CONTROL (%d/4)',
		Tanks='Shut the outlet valve on each tank at the TANK FARM (%d/3)',
		Pumps='Start the pumps in the PUMP PIT in order 1, 2, 3 (%d/3)',
		WrongPump='Not that one. Start them in order, one to three.',
		WrongBed='Not that one. Check the board.',
		NoPressure="It won't move. Someone has to pump the header.",
		TapDone='This tap is done.',
		NeedSamples='You need all three samples first.',
	},
	Holds={Sample=1.2,Analyse=1,Bed=1.6,Key=.5,Socket=.8,Pump=2.6},
	-- InteractionService job modes: Crank turns, Pump strokes
	Work={DosingValve=2,F4Wheel=4,FanPrime=14,BypassWheel=3,Header=20,Breaker=1.2,TankValve=2.5},
	Header={WheelNeeds=60,Decay=1.1,PumpGap={min=.32,max=1.25}},
	Analyse={Seconds=14,Range=16},
	Beds={Running={1,2,3,5,6}},
	-- the floor's own fog (FiltrationController): dark and long so the lit beds read across the hall
	Lighting={FogStart=30,FogEnd=230,FogColor=Color3.fromRGB(6,8,8)},
	-- the dosing room fumes thin once the extract fan runs
	Fumes={FanSpinUp=3,ThinSeconds=12,HallThin=.45},
	-- the operator tapes (job briefings). One sentence each, plain and calm, no names of real people.
	Tape={
		-- (Dec 5 b) the story runs through the plant's OLD operator tapes. Years ago a new hire called Marty worked
		-- this floor; the tapes drift from routine to him, up in the roof, to nobody having seen him since.
		T1={who='Shift Tape',text="Morning shift. Dosing valve first, it's in the room on your left."},
		T2={who='Shift Tape',text="Then the water samples, three taps. Run them in the lab."},
		T3={who='Shift Tape',text="Shut the filters in the order on the board. The new lad, Marty, wrote it out."},
		T4={who='Shift Tape',text="If four overflows, the wheel's on its stand. Marty keeps saying he hears something in the roof."},
		TP={who='Shift Tape',text="If four floods the trench the hall trips. Breakers are on the cabinets. Don't wait in the dark."},
		T5={who='Shift Tape',text="Start the extract fan. If Marty's up on the trusses again, don't shout. Just leave him be."},
		TK={who='Shift Tape',text="Bund alarm means an outlet's weeping. Shut all three. Marty used to do the bund. He stopped going near it."},
		TU={who='Shift Tape',text="Pit pumps next, one to three. Mind the stair. He said something sits in the pit and listens."},
		T6={who='Shift Tape',text="Bypass last, key's on the mezzanine. Nobody's seen Marty on shift since Tuesday."},
		T7={who='Shift Tape',text="That's the shift. Lift's back the way you came. If anything knocks on the roof, keep going."},
	},
	-- (Dec 5 b) Marty no longer speaks over the radio on this floor (he changed). Kept empty for shared readers.
	Marty={},
	-- (kept for shared modules that still read them: RadioLine, KnockSignal, MartyGrey)
	Grey={Delay=2.7,Hold=4,LineAt=3,Dark=.3,Empty=1.2,End=8,EyesAt=3.2,CompleteAfter=45},
	Knock={Gap=.38,Pause=1.1,Sound='rbxassetid://9116642648',Speed=.8,Volume=.5},
	Stands={},
	Sounds={
		click='rbxassetid://9118026602',clunk='rbxassetid://9114533169',creak='rbxassetid://9116799448',lever='rbxassetid://9119630180',
		drip='rbxassetid://9120519525',motor='rbxassetid://9112889325',fan='rbxassetid://9114776167',drone='rbxassetid://9112839813',
		static='rbxassetid://9117060042',torchOn='rbxassetid://9116283749',torchOff='rbxassetid://9116283546',heart='rbxassetid://176554627',
		crawl='rbxassetid://9120570661',gasp='rbxassetid://9114555843',
		squelch='rbxassetid://9118023324',crackle='rbxassetid://87751901232664',lap='rbxassetid://9120570661',fizz='rbxassetid://9119380766',
		cough='rbxassetid://9116457892',bulb='',scour='rbxassetid://9125741935',lurePop='rbxassetid://9114592817',
	},
})
