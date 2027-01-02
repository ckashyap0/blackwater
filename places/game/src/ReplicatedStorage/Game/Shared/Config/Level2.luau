--!strict
-- LEVEL 2: THE CLEARWELL (R101, Ryan 2026-12-29, built from nothing; the older version is ServerStorage.BackupR101).
-- The underground reservoir where the town's clean water waits. One idea runs through the whole floor: HE IS IN THE WATER.
-- (R104, Ryan: 'his scares are stupid, I can just freely do it') he is a real threat now: he comes up out of the pools, each one
-- closer, and then he runs you down on all fours. You run until he goes back under, or get up the stairs or into a side room.
local Freeze = require(script.Parent.Parent.Utilities.TableUtil).DeepFreeze
-- (R106) the grid of pools: x, z of the ones that were filled in, and of those with something standing in them. The builder leaves the first out,
-- Marty comes up out of neither
local Filled = {
	["-120,-136"] = true,
	["-120,-208"] = true,
	["-72,-112"] = true,
	["-96,-184"] = true,
	["-48,-232"] = true,
	["-72,-256"] = true,
	["-96,-280"] = true,
	["-48,-136"] = true,
	["-120,-256"] = true,
	["-24,-112"] = true,
	["24,-136"] = true,
	["-24,-232"] = true,
	["24,-256"] = true,
	["24,-160"] = true,
	["72,-88"] = true,
	["120,-112"] = true,
	["72,-160"] = true,
	["120,-184"] = true,
	["96,-208"] = true,
	["48,-232"] = true,
	["120,-256"] = true,
	["96,-256"] = true,
	["72,-208"] = true,
	["120,-280"] = true,
}
local NoPool = table.clone(Filled)
NoPool["96,-136"], NoPool["48,-112"] = true, true -- (the overflow tower, the big main)
return Freeze({
	Filled = Filled,
	NoPool = NoPool,
	-- what stands on the tank floor besides the pillars: x, z, how wide (Marty runs round it)
	Stands = { { 96, -136, 4.6 }, { 96, -256, 7.5 }, { 48, -112, 3.6 }, { -72.6, -124, 5 }, { 108, -224, 3.4 }, { 132, -176, 3.4 } },
	Stages = { "Arrival", "Drain", "Pillars", "Cracks", "Chlorine", "Breakers", "Intake", "Samples", "Pumps", "Climb", "Outlet", "Door", "Lift" },
	-- one line for each part and it never changes inside it (Ryan's rule since Dec 25)
	Text = {
		Arrival = "Answer the intercom",
		Drain = "Open both drain valves",
		Pillars = "Go down and switch on the four pillar lamps",
		Cracks = "Get clamps from the rack and fit them on the three split pillars",
		Breakers = "Wind down the three sluice gates in the end wall",
		Intake = "Winch the blockage out of the intake",
		Samples = "Get the clean bottles, take three water samples, then test them",
		Chlorine = "Shut off the leaking chlorine",
		Pumps = "Start the pumps in the order on the card",
		Climb = "The tank is filling. Get back up the stairs",
		Outlet = "Turn both outlet wheels together",
		OutletSolo = "Turn both outlet wheels",
		Door = "Turn the wheel and open the flood door",
		Lift = "Get to the lift before the water does",
	},
	Control = { -- the voice on the intercom. Three times on the whole floor
		C1 = "Clearwell crew. Drain the tank, then go down and work the list.",
		C2 = "Something is living in that water. If it comes out, run.",
		C3 = "That is not water. Start the pumps and get out of there.",
	},
	Hold = { Answer = 0.8, Turn = 0.7, Switch = 0.8, Valve = 1.2, Lever = 1.4, Pump = 1, Clamp = 1, Winch = 1, Take = 0.6, Sample = 1.6, Test = 2, Outlet = 3, Door = 0.9 },
	DrainTurns = 3,
	DoorTurns = 4,
	Cylinders = 5,
	Pumps = 4,
	Cracks = 3,
	ClampTurns = 3,
	SwitchSteps = 2, -- a pillar lamp: unlock the switch, then throw it
	GateSteps = 4, -- a sluice gate: the pin (or the missing wheel), then three winds. (The stage is still called Breakers inside)
	SampleSteps = 2, -- a sample: fill the bottle, then stop it and take it
	TestSteps = 3, -- the test: tubes, drops, read the colour
	WinchTurns = 4,
	Breakers = 3,
	Samples = 3,
	-- it fills slowly to your chest (Slow seconds), then the rest comes at once (Fast seconds)
	Water = { Full = 14, DrainSeconds = 14, RefillDelay = 2.5, Chest = 4.6, SlowSeconds = 64, FastSeconds = 22 },
	Washed = 4.4, -- water this far over your feet carries you back up to the gallery (nobody is hurt)
	-- HIS HUNT (Floors.MartyF2). Your walk is 12, your sprint 18 with about five seconds in it: walking gets you caught
	Hunt = {
		Max = 2, -- on one floor (R108: one from the roof, one from under the water)
		Gap = 42, -- seconds from the end of one to the start of the next
		First = 12, -- seconds on the tank floor before the first
		Pops = { 74, 52, 33 }, -- he comes up this far from you, three times
		PopGap = 1.75, -- seconds from one to the next (he is up for PopUp of them)
		PopUp = 1.05,
		Gather = 0.34, -- (R107) at the rim: hands down, coiled
		Leap = 0.88, -- .. off it, through the air and down (from the start), then he runs
		Coil = 0.32, -- the pounce: he sinks onto his hands first
		Fly = 0.44, -- .. and is in the air this long
		Pin = 2.35, -- (R109) he has you on your back this long: the whole scare, from the fall to the black
		PinRoar = 1.36, -- .. and roars here
		PinDown = 2.3, -- then this long in the dark before you hit the floor
		Speed = 17,
		Seconds = 8.5,
		Turn = 3.6, -- radians a second: he overshoots a corner you take
		Reach = 4.3,
		Slam = 1.4,
		-- (R108) hunt 1, from the roof
		Drops = 2, -- he comes down on you this often
		RoofSeconds = 22, -- and gives up after this in any case
		Warn = 0.62, -- over you, coiled: joints, dust. This is when you move
		Drop = 0.52, -- the fall
		Under = 3.3, -- this close to where he lands and he has you
		-- hunt 2, from under the water
		Flood = 2.05, -- how far it comes up
		Fill = 5, -- in this many seconds
		Wake = 12.5, -- how fast the wake is (wading: walk 8.4, sprint 12.6)
		Boil = 0.75, -- it boils where he is about to come up
		Grab = 3.2,
		Bursts = 4,
		After = 30, -- gone this long after a catch
	},
	ChlorDark = 9, -- seconds the lights are out after the lever
	-- (R102) THE FLOOD. The water goes black, the flood door shuts, the tank comes up over the gallery. Seconds and studs a second
	Flood = {
		Shut = 1.2, -- the door drops this long after the wheels
		Swell = 5, -- up to the gallery's floor
		Rate = 0.4, -- then this fast (over your head about 17 s after the wheels)
		Top = 28.4,
		Front = 24, -- how fast it runs down the corridor once the door is open (you cannot outrun it: Utilities.FloodSurge)
		Hall = 2.7, -- how deep it stands in the lift hall in the end
		Fill = 3.4, -- and this many seconds later it stands level, from the door to the lift
		Carry = 21, -- and how fast it carries you
		Mouth = 30, -- it draws you in from this far
		Air = 7.5, -- seconds of breath
		Gasp = 2.5, -- times faster back in air
		Slow = 0.42, -- of your speed lost in water up to your chest
	},
	Rise = { First = 4, After = 2.6, Speed = 9, Reach = 4.2 }, -- his head comes up; he sets off once the door is open
	Lighting = {
		FogStart = 8,
		FogEnd = 215,
		FogColor = Color3.fromRGB(7, 11, 12),
		EnvironmentSpecularScale = 0.15,
		Ambient = Color3.fromRGB(31, 37, 39), -- (R108: was 46, 53, 55)
		Lamps = { Night = 0.6, Hall = 0.78, Break = 0.75, Gallery = 0.82, Pump = 0.85 }, -- how much of each kind of lamp is left
		Grade = { Contrast = 0.18, Saturation = -0.22, TintColor = Color3.fromRGB(230, 240, 238) },
		Fade = 1.5,
	},
	-- set pieces (client: SetPieceController, stamped as Beat_<name>)
	Beats = {
		DrainStart = {
			{ fx = "Sound", ref = "ClearwellSurface", sound = "Gurgle", volume = 0.9, speed = 0.55, life = 12 },
		},
		PumpOn = { { fx = "Shake", amp = 0.06, seconds = 0.8 } },
		DoorShut = {
			{ fx = "Sound", ref = "FloodWheel", sound = "Burst", volume = 1, speed = 0.6, life = 4 },
			{ fx = "Shake", amp = 0.12, seconds = 0.7 },
		},
		DoorOpen = {
			{ fx = "Sound", ref = "FloodWheel", sound = "Roar", volume = 1, speed = 0.9, life = 14 },
			{ fx = "Shake", amp = 0.1, seconds = 2 },
		},
		InletOpens = {
			{ fx = "Burst", refs = { "InletMouth", "InletMouth2" }, kind = "Spray", seconds = 82 },
			{ fx = "Sound", ref = "InletMouth", sound = "Roar", volume = 1, speed = 0.8, life = 84, loop = true },
			{ fx = "Shake", amp = 0.1, seconds = 2 },
		},
	},
	Sounds = {
		drip = "rbxassetid://9120519525",
		lap = "rbxassetid://9120570661",
		click = "rbxassetid://9118026602",
		clunk = "rbxassetid://9114533169",
		creak = "rbxassetid://9116799448", -- (the one on Floor 3's doors)
		splash = "rbxassetid://9114081779", -- Pro Sound Effects: something very heavy, stepping in water
		smash = "rbxassetid://9114592817",
	},
})
