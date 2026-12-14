--!strict
-- R43: camera cuts per floor (EncounterId -> cut id -> cut). Played by Utilities.Cinematic; started on the server
-- with Cinematic.Play(floorModel, id). Marker parts are invisible parts in the floor's authoring model with a
-- Ref attribute; their CFrame is the camera pose. Keep cuts short (3-8 s): the player loses control meanwhile.
local Freeze=require(script.Parent.Parent.Utilities.TableUtil).DeepFreeze
-- (R50) the town at sunrise, for Floor 1's end cuts (Utilities.Cinematic applies a shot's sky, then puts it back)
local DAWN={clock=6.25,fogStart=40,fogEnd=1100,fogColor={196,188,182},ambient={78,74,72},outdoor={128,120,116},brightness=1.4,exposure=-.1}
return Freeze({
	-- (R43 phase 4) the core restart: a slow push in on the core as it comes back on, then a wide of the room
	Level4={
		-- (Nov 29, Ryan: 'improve the reactor scene - it's a bit simplistic... camera movement, AMAZING COLORING')
		--   1  the console: a slow push in as the terminal flips ONLINE (cold, drained, dark)
		--   2  down at the foot of the core, circling low and looking up as it CATCHES (2.0 s): a jolt, a cyan surge of
		--      light and bloom, the colour flooding back
		--   3  the crane back and up to the whole room, the grade settling warm as the room's lights come up
		-- (shots round the core need no markers: orbit = the MainCore model's centre; angles in degrees round it)
		CoreRestart={letterbox=true,shots={
			{anchor='RebootScreen',fromOff={3.5,-1.2,9.5},toOff={1.4,-.6,5.4},lookOff={0,0,0},dur=1.6,ease='Sine',fov={50,44}},
			{orbit='MainCore',angle={225,290},radius={10.5,9.5},height={-5.5,-4.8},lookOff={0,2,0},lookRise=3,roll={-3,2},dur=3.2,ease='Sine',fov={40,34}},
			{orbit='MainCore',angle={300,335},radius={12,13.5},height={-1,7},lookOff={0,-1,0},dur=2.6,ease='Sine',fov={56,64}},
		},
		jolts={{t=2.0,amp=.28,len=.75}},
		dof={focus='MainCore',far=.35,near=.1,radius=9},
		-- the grade: dead cold blue -> a white-hot flash as it catches -> teal shadows with the room's warm lamps (amber)
		-- glowing through - the film 'teal and orange' look - settling slowly
		grade={
			{t=0,sat=-.6,con=.22,bri=-.08,tint={160,180,215},bloom=.1},
			{t=1.9,sat=-.62,con=.24,bri=-.09,tint={155,175,212},bloom=.1},
			{t=2.02,sat=-.2,con=.1,bri=.28,tint={238,246,255},bloom=1.6},
			{t=2.6,sat=.12,con=.34,bri=.04,tint={198,228,232},bloom=.7},
			{t=7.4,sat=.02,con=.24,bri=-.01,tint={214,226,226},bloom=.3},
		}},
	},
	-- (Floor 2 design, branch claude/floor2) the Clearwell. Markers CamFloodA/B, CamMainA/B in Level2.12_Cameras.
	Level2={
		-- the pumps run and the inlet opens by itself: the black water pours into the drained pillar hall
		Flood={letterbox=true,shots={
			{from='CamFloodA',to='CamFloodB',dur=4,ease='Quad',fov={60,52},shake=.1},
		}},
		-- the outlet opens: the TRUNK MAIN needle climbs to PRIMED, then wide over the clearwell as it turns black
		MainPrimed={letterbox=true,shots={
			{from='CamMainA',to='CamMainB',dur=5.6,ease='Sine',fov={50,62},caption='TRUNK MAIN   PRIMED'},
		}},
	},
	-- (Floor 1 + ending, design vault Floors/Floor 1.md; markers in Level1.12_Cameras, see tasks/Floor1_build_sheet.md)
	-- The town is shown ONLY in EndingA / EndingB (owner rule: the town reveal belongs to the Floor 1 ending).
	-- Floors.Level1Floor times its steps from these with Cinematic.Length, so edit lengths here only.
	Level1={
		-- Marty at the main valve, ankle deep in black water. Three lines, the cough, every pipe knocking.
		Reveal={letterbox=true,shots={
			{from='CamRevealA',to='CamRevealB',dur=4.2,ease='Sine',fov={52,46},caption='Last valve, rookies. Then you can all go home.'},
			{from='CamRevealC',to='CamRevealD',dur=4.4,ease='Linear',fov={38,34},caption='Sorry. Been down here a while.'},
			{from='CamRevealE',to='CamRevealF',dur=4.2,ease='Sine',fov={58,62},shake=.06,caption='Open it. Everyone up there is thirsty.'},
		},
		jolts={{t=8.8,amp=.12,len=.6}},
		grade={
			{t=0,sat=-.35,con=.18,bri=-.06,tint={190,200,205},bloom=.05},
			{t=12.8,sat=-.45,con=.22,bri=-.08,tint={180,192,200},bloom=.05},
		}},
		-- ending A, part 1: the wheels open. Down the main to the town, the sight glass goes black; the pod wakes.
		ValveA={letterbox=true,shots={
			{from='CamMainA',to='CamMainB',dur=4,ease='Quad',fov={50,40},shake=.08},
			{from='CamPodA',to='CamPodB',dur=3.2,ease='Sine',fov={56,50}},
		}},
		-- ending A, part 2: the pod rises; sunrise over the works and the town; a kitchen tap runs black.
		EndingA={letterbox=true,fade=.6,shots={
			{from='CamShaftA',to='CamShaftB',dur=3.4,ease='Quad',fov={60,66},shake=.1,caption='Good work, rookies. See you tomorrow.',sound={id='rbxassetid://9120549625',volume=.5,speed=.8}},
			{sky=DAWN,from='CamTownA',to='CamTownB',dur=6.5,ease='Sine',fov={48,42},caption='Blackwater. 6:12 a.m.'},
			{from='CamBoardA',to='CamBoardB',dur=2.6,ease='Linear',fov={44,40}}, -- (critic panel) the TODAY sheet, their names, the tall man at the back
			{sky=DAWN,from='CamTapA',to='CamTapB',dur=5.5,ease='Linear',fov={40,36},caption='Work order complete.'},
		},
		grade={
			{t=0,sat=-.3,con=.2,bri=-.05,tint={190,200,210},bloom=.1},
			{t=3.4,sat=.08,con=.12,bri=.06,tint={255,226,196},bloom=.45},
			{t=9.9,sat=-.05,con=.18,bri=0,tint={235,228,220},bloom=.2},
			{t=18,sat=-.15,con=.2,bri=-.02,tint={225,225,222},bloom=.15},
		}},
		-- ending B: dawn at the surface. The gate stands open, a new crew's van pulls in, and Marty is behind the gate.
		-- Then the town, and the same kitchen tap running clear.
		EndingB={letterbox=true,fade=.6,shots={
			{sky=DAWN,from='CamDawnA',to='CamDawnB',dur=5,ease='Sine',fov={55,50},caption='Blackwater. 6:12 a.m.'},
			{sky=DAWN,from='CamGateA',to='CamGateB',dur=4.2,ease='Linear',fov={40,34},caption='Rookies. Good.'},
			{sky=DAWN,from='CamTownA',to='CamTownB',dur=5,ease='Sine',fov={48,42}},
			{sky=DAWN,from='CamTapA',to='CamTapB',dur=4.5,ease='Linear',fov={40,36},caption='Work order not completed.'},
		},
		grade={
			{t=0,sat=.05,con=.12,bri=.05,tint={255,228,200},bloom=.4},
			{t=9.2,sat=-.2,con=.2,bri=-.03,tint={200,206,214},bloom=.15},
			{t=18.7,sat=0,con=.14,bri=.02,tint={240,236,228},bloom=.2},
		}},
	},
	Level3={
		-- (Dec 5 rebuild) the doors open on the concourse: a slow push out over the grand stair into the filter hall
		Arrival={letterbox=true,shots={
			{from='CamArrivalA',to='CamArrivalB',dur=5,ease='Sine',fov={55,64},caption='LEVEL 3   CHEMICAL PLANT'},
		}},
		-- Filter 4's wheel is shut: its bed drains and the hall goes quiet
		Filter4={letterbox=true,shots={
			{from='CamF4A',to='CamF4B',dur=4,ease='Quad',fov={60,50},shake=.08},
		}},
		-- the primer catches: the extract fan in the fan room spins up
		FanStart={letterbox=true,shots={
			{from='CamFanA',to='CamFanB',dur=3.6,ease='Sine',fov={58,48},shake=.15},
		}},
		-- (R45) the payoff: from the mezzanine over the filter beds, then low over bed 2, as the water turns black
		Payoff={letterbox=true,shots={
			{from='CamPayA',to='CamPayA',dur=3.2,ease='Linear',fov={58,52}},
			{from='CamPayB',to='CamPayB',dur=3,ease='Linear',fov={50,44}},
		}},
	},
})
