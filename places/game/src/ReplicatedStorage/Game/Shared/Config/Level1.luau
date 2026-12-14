--!strict
-- LEVEL 1: THE MAIN VALVE (design: vault Floors/Floor 1.md, build sheet: repo tasks/Floor1_build_sheet.md).
-- The last floor. Marty is not on the landing: he has left the crew. They drain the flooded landing, power the
-- escape pod's feed in the dark gallery (black water runs to light, as on Floor 3), and find him at the main valve,
-- standing in black water. He coughs. Then the crew chooses:
--   A  Complete the work order: two players turn the two valve wheels together. The town's water turns black and
--      the escape pod powers up. An easy ride out. The "good" ending that is the bad one.
--   B  Break it: one player pulls the main isolator. The plant floods. The crew climbs out through the overflow
--      shaft while the water rises behind them. The hard way out, and the right thing to do.
-- Both end with a camera cut that shows the town, the only time the game ever shows it, then the run ends through
-- ElevatorService's normal Escape (results screen, LOBBY button, floor pay + escape bonus) plus an ending bonus.
local Freeze = require(script.Parent.Parent.Utilities.TableUtil).DeepFreeze

return Freeze({
	-- the stage machine (Floors.Level1Floor). Pod and Climb are the two ends: only one of them is ever played.
	Stages = { 'Arrival', 'Drain', 'Power', 'Valve', 'Choice', 'Pod', 'Climb', 'Ending' },

	-- task bar text (short; the radio keeps the story beats)
	Text = {
		Arrival = 'Find the main valve',
		Drain = 'Start the sump pumps  %d/2',
		Power = 'Restore the escape pod feed  %d/2',
		Valve = 'Go to the main valve',
		Reveal = '',
		-- (critic panel) neutral: the bar never tells the crew which way is right; the warnings are in the world
		Choice = 'Main valve',
		ChoiceOne = 'Main valve  %d/2',
		ValveFilm = 'The water is on the wheels. Light the valve lamp',
		Pod = 'Get in the escape pod',
		Climb = 'Climb out through the overflow shaft',
		Ending = '',
	},

	-- RisingWater stages for the Flood folder (heights above its starting surface, studs). The folder's own
	-- attributes Stages/FailRise win if they are set in Studio; these are the defaults the floor writes.
	Flood = {
		Stages = '0;1.2;2.6;5;8;11.5;15',
		Start = 3, -- the landing is knee deep when the doors open
		Drained = 2, -- after the sump pumps: ankle deep
		Gone = 1, -- ending A: the main takes the water away
		FailRise = 13.5, -- ending B: the climb's push-back line
		Drain = 6, -- stamina per second while wading
		Slow = 0.75,
		-- ending B: how the flood climbs the overflow shaft (stage, seconds to reach it, seconds held there)
		Climb = { { 4, 6, 8 }, { 5, 10, 10 }, { 6, 12, 12 }, { 7, 14, 999 } },
		PushBackDrop = 1, -- after a push-back the water falls back this many stages
		-- after this many push-backs the water stops climbing (a slow crew never loops forever)
		MaxPushBacks = 2,
		-- the choice has a clock: the water in the valve hall rises a stage every `every` seconds, to these stages
		-- (knee, then chest deep; it never reaches the push-back line here)
		ChoiceRise = { every = 30, stages = { 3, 4 } },
	},

	Work = {
		SumpPump = 2.5, -- hold seconds
		PodFeed = 3,
		Wheel = 3,
		Isolator = 3, -- (critic panel) as long as one wheel: a race both sides can lose
		ValveLamp = 1,
	},

	Choice = {
		-- with 2+ crew both wheels must finish within this many seconds of each other; a lone wheel resets after it
		SyncWindow = 8,
		-- 1 player alive: the wheels can be turned one after the other (no window)
		SoloNoWindow = true,
		-- the isolator is locked for this long after the reveal so nobody breaks it during Marty's lines by accident
		IsolatorLockSeconds = 3,
	},

	Valve = {
		-- the reveal plays when every living crew member is inside ValveHallZone, or this long after the first one is
		WaitForCrew = 25,
	},

	Escape = {
		-- the end cut plays when every living crew member is in the end zone (PodZone / ShaftExitZone), or this long
		-- after the first one got there (stragglers are carried by the cut: nobody is left behind)
		WaitForCrew = 20,
	},

	-- coins on top of ElevatorService's Floor 1 pay (35) and escape bonus (40); once per run, escaped crew only.
	-- [UNCLEAR] owner question 3 in the design doc. 0 pays nothing.
	EndingBonus = { A = 0, B = 25 },

	-- (Ryan, Dec 6: Marty does not talk over the radio; he speaks in scenes. His lines are captions in the cuts.)
	-- every line is one sentence. who = the speaker shown on the radio box; Captions play inside camera cuts.
	Radio = {
		-- the doors open on an empty landing: the first floor where Marty is not waiting
		Empty = { who = 'Radio', text = '...' },
		-- in a player's own name (the voice copies what it has heard). %s = that player's DisplayName
		Mimic = { who = '%s', text = "Marty? You said you'd be here." },
		-- after ending B starts, in a player's name again
		Leave = { who = '%s', text = "Don't leave me down here." },
	},

	-- the last operator tape (Floor 3's 1974 tapes), on the reel machine by the crew board. It plays once the
	-- choice opens. It pays off Floor 3's 'new lad, Marty' and Floor 4/2's 1962 record: he has always been new.
	Tapes = {
		{ at = 6, who = 'Shift Tape, 1974', text = "Marty's down at the main valve. Says it's his first day." },
		{ at = 12, who = 'Shift Tape, 1974', text = 'It was his first day in sixty-two, as well.' },
		{ at = 19, who = 'Shift Tape, 1974', text = "If you're hearing this, don't open it." },
	},

	-- the crew board in the valve hall: three old crew sheets (1962, 1974, 1996: the same tall man at the back of
	-- every photo, unaged) and a fresh one, TODAY, that the server fills with the crew's names when the floor opens
	CrewBoard = { Title = 'NEW CREW  -  TODAY', Max = 4 },

	-- after the reveal, Marty stays at the valve while anyone looks at him. Once nobody has seen him for this long
	-- he is gone, and he is never seen down here again (the owner arc: he abandons them on Floor 1)
	MartyLeave = { Unseen = 2.5, NotBefore = 4 },

	-- the reveal cut's captions (Config.Cinematics.Level1.Reveal shows them, in this order)
	Reveal = {
		'Last valve, rookies. Then you can all go home.',
		'Sorry. Been down here a while.',
		'Open it. Everyone up there is thirsty.',
	},

	EndingCards = {
		-- (critic panel) plain words at the end; the joke names stay for the badges
		A = { title = 'Work order complete.', line = "The town's water runs black.", badge = 'Employee of the Month' },
		B = { title = 'Work order not completed.', line = "The town's water stays clean.", badge = 'Fired on Day One' },
	},

	-- the black water in the pod feed gallery (Floors.BlackWaterReach; tuning shared with Floor 3's Config.Light)
	-- Zone Valve: the film that climbs the two wheels during the choice; the VALVE LAMP (lure ValveLure) draws it off
	Reaches = { Gallery = true, Valve = true },
	-- how close a film head must be to a wheel to cover it (studs)
	WheelCover = 3.5,

	-- client effects per beat (SetPieceController reads Config.<EncounterId>.Beats). Sound keys: Config.FX.Sounds.
	Beats = {
		-- the sump pumps take the landing down
		PumpsOn = {
			-- something deep in the plant knocks back, once, as the pumps catch
			{
				fx = 'Sound',
				ref = 'DeepKnock',
				sound = 'rbxassetid://9116642648',
				volume = 0.6,
				speed = 0.6,
				life = 3,
				at = 2.5,
			},
			{ fx = 'Sound', ref = 'SumpPump1', sound = 'Gurgle', volume = 0.8, speed = 0.7, life = 6 },
			{ fx = 'Sound', ref = 'SumpPump2', sound = 'Gurgle', volume = 0.8, speed = 0.65, life = 6, at = 0.4 },
		},
		-- the pod feed is live: the valve hall lights come up from the landing end
		PowerUp = {
			{
				fx = 'Lights',
				refs = { 'VH1', 'VH2', 'VH3', 'VH4', 'VH5', 'VH6', 'PodLamp' },
				order = 'distance',
				from = 'VH1',
				on = true,
				gap = 0.3,
				keep = true,
			},
			{ fx = 'Sound', ref = 'PodLamp', sound = 'Hiss', volume = 0.5, speed = 0.8, life = 3 },
		},
		-- the reveal: every pipe knocks at once, black runs off his chin
		-- the reveal's second shot: he coughs, black runs off his chin, and the face is the grey one from Floor 3's
		-- booth glass, in full light now. He stays grey: he has stopped pretending.
		Cough = {
			{ fx = 'Hide', refs = { 'MartyStand' }, keep = true },
			{ fx = 'Show', refs = { 'MartyGrey' }, keep = true },
			{ fx = 'Burst', ref = 'MartyMouth', kind = 'Drip', seconds = 7 },
			{ fx = 'Sound', ref = 'MartyMouth', sound = 'Gurgle', volume = 0.5, speed = 1.3, life = 3 },
		},
		-- every pipe in the hall knocks at once: three, a pause, three (the signal since Floor 5)
		Knocks = {
			-- (Floor 2's Mirror paid off) in the wide shot the black pool reflects the crew and one more:
			-- Marty in his normal clothes, just behind them (the same figure as F2's ReflectMarty)
			{ fx = 'Show', refs = { 'PoolReflect' } },
			{ fx = 'Shake', amp = 0.12, seconds = 1.2 },
			{
				fx = 'Sound',
				ref = 'PipeKnock1',
				sound = 'rbxassetid://9116642648',
				volume = 0.7,
				speed = 0.8,
				life = 3,
			},
			{
				fx = 'Sound',
				ref = 'PipeKnock2',
				sound = 'rbxassetid://9116642648',
				volume = 0.7,
				speed = 0.75,
				life = 3,
				at = 0.38,
			},
			{
				fx = 'Sound',
				ref = 'PipeKnock3',
				sound = 'rbxassetid://9116642648',
				volume = 0.7,
				speed = 0.8,
				life = 3,
				at = 0.76,
			},
			{
				fx = 'Sound',
				ref = 'PipeKnock1',
				sound = 'rbxassetid://9116642648',
				volume = 0.7,
				speed = 0.8,
				life = 3,
				at = 1.86,
			},
			{
				fx = 'Sound',
				ref = 'PipeKnock2',
				sound = 'rbxassetid://9116642648',
				volume = 0.7,
				speed = 0.75,
				life = 3,
				at = 2.24,
			},
			{
				fx = 'Sound',
				ref = 'PipeKnock3',
				sound = 'rbxassetid://9116642648',
				volume = 0.7,
				speed = 0.8,
				life = 3,
				at = 2.62,
			},
		},
		-- ending A: the knocks run away up the town main, fainter each time (the water leaving for town)
		MainSurge = {
			{
				fx = 'Sound',
				ref = 'MainKnock1',
				sound = 'rbxassetid://9116642648',
				volume = 0.8,
				speed = 0.7,
				life = 3,
			},
			{
				fx = 'Sound',
				ref = 'MainKnock2',
				sound = 'rbxassetid://9116642648',
				volume = 0.5,
				speed = 0.7,
				life = 3,
				at = 1.1,
			},
			{
				fx = 'Sound',
				ref = 'MainKnock3',
				sound = 'rbxassetid://9116642648',
				volume = 0.3,
				speed = 0.7,
				life = 3,
				at = 2.2,
			},
		},
		-- ending A: the wheels open, the main to the town runs black, the pod hums
		ValveOpen = {
			{
				fx = 'Tint',
				refs = { 'MainSightGlass', 'ValvePool' },
				color = Color3.fromRGB(9, 10, 10),
				reflectance = 0,
				seconds = 4,
				keep = true,
			},
			{ fx = 'Sound', ref = 'MainValve', sound = 'Roar', volume = 0.9, speed = 0.6, life = 10 },
			{ fx = 'Show', refs = { 'PodGlow' }, keep = true },
		},
		-- ending B: the isolator is pulled. Alarm, red beacons, the hall lights die, Marty is gone
		FloodStart = {
			{ fx = 'Sound', ref = 'Isolator', sound = 'Alarm', volume = 0.8, speed = 0.7, loop = true, life = 120 },
			{ fx = 'Beacons', refs = { 'Beacon1', 'Beacon2', 'Beacon3', 'Beacon4' }, seconds = 120 },
			{
				fx = 'Lights',
				refs = { 'VH6', 'VH5', 'VH4', 'VH3', 'VH2', 'VH1', 'PodLamp' },
				order = 'distance',
				from = 'Isolator',
				on = false,
				gap = 0.2,
				sparks = true,
				keep = true,
			},
			{ fx = 'Shake', amp = 0.18, seconds = 2 },
		},
		-- just before an end cut: the town set (13_Town, hidden all floor) shows, and the kitchen tap's stream
		-- takes the ending's colour. Hidden again never: the floor is gone a moment after the cut.
		-- on arrival: the end-cut props stay unseen until their ending (the town itself is sealed away, out of sight)
		TownHide = {
			{
				fx = 'Hide',
				refs = { 'TapStream', 'NewCrewVan', 'GateMarty', 'PodGlow', 'MartyGrey', 'PoolReflect' },
				keep = true,
			},
			-- the valve hall is dark until the pod feed is live (PowerUp brings these up); quiet: no flicker, no pop
			{
				fx = 'Lights',
				refs = { 'VH1', 'VH2', 'VH3', 'VH4', 'VH5', 'VH6', 'PodLamp' },
				on = false,
				gap = 0,
				quiet = true,
				keep = true,
			},
		},
		-- the reflection is gone when the cut hands the room back
		ReflectGone = {
			{ fx = 'Hide', refs = { 'PoolReflect' }, keep = true },
		},
		TownA = {
			{ fx = 'Show', refs = { 'TownSet', 'TapStream' }, keep = true },
			{
				fx = 'Tint',
				refs = { 'TapStream', 'TapBasin' },
				color = Color3.fromRGB(10, 11, 11),
				reflectance = 0,
				seconds = 0.1,
				keep = true,
			},
		},
		TownB = {
			{ fx = 'Show', refs = { 'TownSet', 'TapStream', 'NewCrewVan', 'GateMarty' }, keep = true },
			{
				fx = 'Tint',
				refs = { 'TapStream' },
				color = Color3.fromRGB(196, 214, 222),
				reflectance = 0.15,
				seconds = 0.1,
				keep = true,
			},
		},
	},

	-- dev check limits
	MaxLine = 90,
})
