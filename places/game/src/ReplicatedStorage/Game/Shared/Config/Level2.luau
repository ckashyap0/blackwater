--!strict
-- LEVEL 2: THE CLEARWELL (design: vault Floors/Floor 2.md). Read by Floors.Level2Floor (server) and, once wired,
-- the client set-piece code (SetPieceController plays Beats by EncounterId).
-- The clearwell is the last stop before the city: a pillared tank hall that holds the finished water, the chlorine
-- room that keeps it safe, the high-lift pumps that push it up the trunk main, and the outlet penstock that fills
-- the main. (Floor 1 owns the moment the water reaches town: its main valve. Floor 2 ends with the main primed black.)
-- Story: after Floor 3 Marty is never met in person. On this floor he is "Control", a calm voice on the radio that
-- gives the crew every job. Each job is real maintenance, and each one moves the black water closer to town:
-- drain the tank, isolate the chlorine, start the pumps, open the outlet. The crew finds out at the outlet.
-- Black water keeps Floor 3's light rule (Floors.BlackWaterReach still reads Config.Level3.Light for its numbers).
local Freeze = require(script.Parent.Parent.Utilities.TableUtil).DeepFreeze
-- (R49) the clearwell surface is cut round the two mirror patches: a tint turns every piece
local SURFACES = {
	"ClearwellSurface",
	"ClearwellSurfaceS",
	"ClearwellSurfaceM1",
	"ClearwellSurfaceM2",
	"ClearwellSurfaceM3",
	"ClearwellPatch1",
	"ClearwellPatch2",
}
return Freeze({
	Stages = { "Arrival", "Drain", "Chlorine", "Pumps", "Flood", "Outlet", "Lift" },
	-- (R49) the floor's own fog and grade while you are on it (Controllers.ClearwellController); the station's values
	-- come back when the floor is gone. Cold and green-grey: water and tile, not Floor 3's chemical ochre.
	Lighting = {
		FogStart = 12,
		FogEnd = 150,
		FogColor = Color3.fromRGB(10, 14, 15),
		EnvironmentSpecularScale = 0.2,
		Grade = { Contrast = 0.2, Saturation = -0.25, TintColor = Color3.fromRGB(228, 240, 240) },
		Fade = 1.5, -- seconds to ease in and out
	},
	Text = {
		Arrival = "Wait for Control on the radio",
		Drain = "Open both DRAIN VALVES on the gallery (%d/2)",
		DrainWait = "The clearwell is draining (%d%%)",
		HallFilm = "Black water near. Switch on a PILLAR LAMP",
		Chlorine = "Shut the CYLINDER VALVES in the CHLORINE ROOM (%d/2)",
		ChlorineLever = "Pull the CHLORINATOR lever",
		Pumps = "Start the PUMPS in the PUMP CARD order (%d/3)",
		Flood = "Get up to the GALLERY",
		Outlet = "Turn both OUTLET WHEELS together (%d/%d, %d/%d)",
		OutletSolo = "Turn the OUTLET WHEELS (%d/%d, %d/%d)",
		Lift = "Get back to the lift and press GO DOWN",
		-- StepHold prompt labels and refusals (toasts)
		DrainTurn = "TURN (%d/%d)",
		DrainWait2 = "WAIT - AIR LOCK",
		AirLock = "The valve gulped air. Wait for the gauge to settle.",
		Prime = "PRIME (%d/%d)",
		Start = "START",
		Misfire = "Misfire! Press START while the needle is in the green.",
		PumpTrip = "Wrong order! The pumps tripped. Check the pump card.",
		WheelTurn = "TURN (%d/%d)",
		Unwound = "The other wheel is not held. This one slipped back.",
		UnderFilm = "It won't move. The black water is on it.",
		Done = "This one is done.",
	},
	Holds = { Lamp = 0.4, Cylinder = 1.2, Step = 0.3 },
	Step = {
		-- the two drain valves: Turns turns each; each turn throws the needle up (air lock) and it settles over Settle s
		Drain = { Turns = 3, Settle = 1.8, RedAt = 0.5, SpinDeg = 90 },
		-- the chlorinator isolator: one long pull
		Lever = { Steps = 1 },
		-- each high-lift pump: Strokes primer strokes, then START while the sweeping needle is in Window
		Pump = { Strokes = 2, Sweep = 2.2, Window = { 0.62, 0.92 }, Grace = 0.25 },
		-- the outlet penstock: two wheels, Turns each. With 2+ crew a wheel slips back one turn if the other wheel has
		-- not been turned by SOMEONE ELSE in the last Together seconds, while 2+ live crew stand on the gallery. After
		-- Fallback s in the stage the rule lifts, so an idle or missing player never locks the floor.
		Outlet = { Turns = 4, Together = 6, Fallback = 45, SpinDeg = 120 },
	},
	-- the clearwell level (Floors.RisingWater, folder Ref 'Clearwell'). Stage heights live on the folder's Stages
	-- attribute ("7;0;2.5;5;8"): 1 full, 2 drained, 3-5 the refill. FailRise sits just under the gallery deck.
	Water = {
		DrainSeconds = 16,
		RefillDelay = 4,
		-- THE COUNT: each refill step can call the level (count), put out a wave of hall lamps behind the crew
		-- (lamps = a beat name) and, once, name whoever is furthest from the gallery (name = true)
		Refill = {
			{ stage = 3, seconds = 14, count = "Count1", lamps = "LampsWave1" },
			{ stage = 4, seconds = 16, count = "Count2", lamps = "LampsWave2", name = true },
			{ stage = 5, seconds = 18, count = "Count3" },
		},
	},
	-- THE MIRROR: once a crew member has stood Stand s at the rail (MirrorZone) or after Fallback s, a drip pulls eyes
	-- to the water (CueLead s before) and the still tank's reflection of the gallery shows one figure too many
	Mirror = { Stand = 1.5, Fallback = 20, CueLead = 1, ShowFor = 2.4 },
	-- THE RECKONING: everyone is on the gallery; Control speaks after LineAt s; the floor moves on after Hold s
	Reckoning = { LineAt = 2.5, Hold = 6, ShowAt = 1.2, ShowFor = 4.8 },
	-- the pillar lamps hold the hall film this long (the rest of the light rule is Config.Level3.Light)
	Light = { LampSeconds = 12 },
	-- the gallery: when every live crew member is inside GalleryZone during the refill the Flood stage is over
	Gallery = { Grace = 1 },
	-- Marty: one sighting between the pillars once the tank is drained; he goes when seen for SeenFor s, or after Max s
	Sighting = { After = 6, SeenFor = 1.2, Max = 40 },
	-- the payoff: the outlet opens, the cut shows the TRUNK MAIN needle climb to PRIMED and the clearwell turn black
	Payoff = { After = 2, LiftAfter = 7 },
	-- the radio. "Control" is Marty: calm, polite, never named. Each line is under 120 characters, plain words.
	Control = {
		C1 = {
			who = "Control",
			text = "Control to clearwell crew. Marty asked me to see you through. He's gone up for his tea.",
		},
		C2 = {
			who = "Control",
			text = "Drain valves, both ends of the gallery. Bring her down so you can walk it.",
		},
		C3 = {
			who = "Control",
			text = "Chlorine's leaking in there. Shut the cylinders and pull the lever. I'll restart it after.",
		},
		C4 = {
			who = "Control",
			text = "Good. High-lift pumps next. Go by the card, and don't rush the primer.",
		},
		C5 = {
			who = "Control",
			text = "That's not me. Get up top. Now.",
		},
		C6 = {
			who = "Control",
			text = "Last job. Two wheels, two of you. Then the main's full and you can go home.",
		},
		C7 = { who = "Control", text = "Good work. Everybody trusts Marty." },
		-- THE COUNT (refill) and THE RECKONING (everyone on the gallery)
		Count1 = { who = "Control", text = "Ankle deep." },
		Count2 = { who = "Control", text = "Knees. The lamps are going behind you. Keep moving." },
		Count3 = { who = "Control", text = "Waist. Nearly up." },
		Last = { who = "Control", text = "%s. You're the last one down there." },
		LastSolo = { who = "Control", text = "%s. Nobody's coming back for you." },
		Count = { who = "Control", text = "Look down. Count yourselves. Now count again." },
		-- refusal and stall lines (once each)
		Stall = { who = "Control", text = "Take your time. The water's not going anywhere." }, -- after a pump trip
		Chlor = { who = "Control", text = "Ignore the notice. That's old paperwork." },
		-- the chlorine room goes dark while the crew is in it (beat ChlorDark): something moves in the corner
		Dark = { who = "Control", text = "Lights'll be the leak. Keep going." },
	},
	-- the old plant notices answer him (papers, read on the walls)
	Paper = {
		P1 = {
			title = "CHLORINE ROOM - NOTICE, 1962",
			text = "Chlorinator NOT to be isolated while in supply. No verbal permits. Works Engineer, 1962.",
		},
		P2 = {
			title = "SHIFT LOG, 3 MARCH 1962",
			text = "3:12. Control rang down for the outlet. Nobody was in Control. Jim opened it anyway.",
		},
		P3 = {
			title = "PUMP CARD",
			text = "Start order is set each shift by the duty engineer. If the card is blank, do not start.",
		},
		-- (Floor 1 points back to this: the setup for its choice) in a locker in the chlorine room
		P4 = {
			title = "NOTE IN A LOCKER, M. VOSS, 1962",
			text = "It can't turn a valve. It needs us to. Don't finish the job.",
		},
	},
	-- set pieces (client: SetPieceController). The floor stamps Beat_<name>.
	Beats = {
		-- the reflection under the gallery holds one extra figure (ReflectMarty: a mirrored Marty under the
		-- surface below the gallery). The server puts it in the world for Mirror.ShowFor s; this beat is its sound.
		Mirror = {
			{
				fx = "Sound",
				ref = "ClearwellSurface",
				sound = "rbxassetid://9117060042",
				volume = 0.35,
				speed = 0.6,
				life = 3,
			},
		},
		-- the hall lamps die in two waves from the inlet toward the gallery, behind the crew
		LampsWave1 = {
			{
				fx = "Lights",
				folder = "HallLampsNorth",
				on = false,
				order = "distance",
				from = "InletMouth",
				gap = 0.5,
				sparks = true,
				keep = true,
			},
		},
		LampsWave2 = {
			{
				fx = "Lights",
				folder = "HallLampsSouth",
				on = false,
				order = "distance",
				from = "InletMouth",
				gap = 0.4,
				sparks = true,
				keep = true,
			},
		},
		-- the surface goes still and black; its reflection of the gallery shows the crew and one more behind them
		MirrorCue = {
			{
				fx = "Sound",
				ref = "ClearwellSurface",
				sound = "rbxassetid://9120519525",
				volume = 0.8,
				speed = 0.9,
				life = 3,
			},
		},
		Reckoning = {
			{ fx = "Lights", refs = { "GalleryLampFar" }, on = false, at = 4.5 },
			{ fx = "Lights", refs = { "GalleryLampFar" }, on = true, at = 5.3 },
			{
				fx = "Sound",
				ref = "GalleryLampFar",
				sound = "rbxassetid://9118026602",
				volume = 0.6,
				speed = 0.8,
				life = 2,
				at = 4.5,
			},
			{
				fx = "Tint",
				refs = SURFACES,
				color = Color3.fromRGB(28, 40, 40),
				reflectance = 0.12, -- (R49) above ~.2 the sky shows blue in a dark hall
				seconds = 2.5,
				keep = true,
			},
			{
				fx = "Sound",
				ref = "ClearwellSurface",
				sound = "rbxassetid://9120570661",
				volume = 0.5,
				speed = 0.5,
				life = 6,
			},
		},
		DrainStart = {
			{ fx = "Sound", ref = "DrainValveA", sound = "Gurgle", volume = 0.8, speed = 0.7, life = 10 },
			{ fx = "Sound", ref = "DrainValveB", sound = "Gurgle", volume = 0.8, speed = 0.65, life = 10 },
		},
		ChlorDark = {
			{ fx = "Lights", refs = { "ChlorLamp1", "ChlorLamp2" }, on = false, gap = 0.3 }, -- no keep: a late joiner must not replay it after ChlorineOff
			{
				fx = "Sound",
				ref = "ChlorCorner",
				sound = "rbxassetid://9118023324",
				volume = 0.7,
				speed = 0.7,
				life = 3,
				at = 1.2,
			},
			{
				fx = "Sound",
				ref = "ChlorCorner",
				sound = "rbxassetid://9120570661",
				volume = 0.5,
				speed = 0.6,
				life = 4,
				at = 2.4,
			},
		},
		ChlorineOff = {
			{ fx = "Lights", refs = { "ChlorLamp1", "ChlorLamp2" }, on = true, gap = 0.6, keep = true },
			{ fx = "Burst", ref = "ChlorLever", kind = "Steam", seconds = 1.5 },
		},
		PumpTrip = {
			{ fx = "Burst", ref = "PumpCard", kind = "Sparks", seconds = 0.3 },
			{
				fx = "Shake",
				amp = 0.15,
				seconds = 0.5,
			},
		},
		PumpsOn = {
			{ fx = "Shake", amp = 0.12, seconds = 3 },
			{ fx = "Sound", ref = "HighLift2", sound = "Rumble", volume = 0.8, speed = 0.8, life = 12, loop = true },
		},
		InletOpens = {
			{ fx = "Burst", refs = { "InletMouth" }, kind = "Spray", seconds = 10 },
			{ fx = "Sound", ref = "InletMouth", sound = "Roar", volume = 1, speed = 0.8, life = 40, loop = true },
			{
				fx = "Beacons",
				refs = { "HallBeacon1", "HallBeacon2", "HallBeacon3", "HallBeacon4" },
				on = true,
				keep = true,
			},
		},
		MainPrimed = {
			{
				fx = "Tint",
				refs = SURFACES,
				color = Color3.fromRGB(9, 10, 10),
				reflectance = 0,
				seconds = 6,
				at = 1,
				keep = true,
			},
			{ fx = "Sound", ref = "OutletGauge", sound = "Alarm", volume = 0.5, speed = 0.7, life = 6, at = 2 },
		},
	},
	Sounds = {
		click = "rbxassetid://9118026602",
		clunk = "rbxassetid://9114533169",
		creak = "rbxassetid://9116799448",
		static = "rbxassetid://9117060042",
		lap = "rbxassetid://9120570661",
	},
})
