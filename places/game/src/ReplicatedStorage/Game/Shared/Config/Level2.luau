--!strict
-- LEVEL 2: THE CLEARWELL (R101, Ryan 2026-12-29, built from nothing; the older version is ServerStorage.BackupR101).
-- The underground tank where the town's clean water waits. One idea runs through the whole floor: HE IS IN THE WATER.
-- You only see him in the reflections: the full tank, then the pans in the drained floor. He hears feet, not hands,
-- so when he is under you, you stand still. At the end he comes up out of it.
local Freeze = require(script.Parent.Parent.Utilities.TableUtil).DeepFreeze
return Freeze({
	Stages = { "Arrival", "Drain", "Pillars", "Chlorine", "Pumps", "Climb", "Outlet", "Door", "Lift" },
	-- one line for each part and it never changes inside it (Ryan's rule since Dec 25)
	Text = {
		Arrival = "Answer the intercom",
		Drain = "Open both drain valves",
		Pillars = "Go down and switch on the four pillar lamps",
		Chlorine = "Shut off the leaking chlorine",
		Pumps = "Start the pumps in the order on the card",
		Climb = "The tank is filling. Get back up the stairs",
		Outlet = "Turn both outlet wheels together",
		OutletSolo = "Turn both outlet wheels",
		Door = "Turn the wheel and open the flood door",
		Lift = "Get to the lift before the water does",
	},
	Control = { -- the voice on the intercom. Twice on the whole floor
		C1 = "Clearwell crew. Drain the tank, then go down and work the list.",
		C2 = "If you see somebody in the water, stand still until he has gone.",
	},
	Hold = { Answer = 0.8, Turn = 0.7, Switch = 0.8, Valve = 1.2, Lever = 1.4, Pump = 1, Outlet = 3, Door = 0.9 },
	DrainTurns = 3,
	DoorTurns = 4,
	Cylinders = 5,
	Pumps = 4,
	-- it fills slowly to your chest (Slow seconds), then the rest comes at once (Fast seconds)
	Water = { Full = 14, DrainSeconds = 14, RefillDelay = 2.5, Chest = 4.6, SlowSeconds = 64, FastSeconds = 22 },
	Washed = 4.4, -- water this far over your feet carries you back up to the gallery (nobody is hurt)
	-- the walker in the reflection (Floors.MartyF2)
	Walker = {
		First = 7, -- seconds on the tank floor before he is there at all
		Grace = 16, -- seconds on the tank floor before he can take anybody
		Walk = 5.2, -- his real walk (Floor 4): any faster and his feet skate
		Hurry = 9.5, -- studs a second, when somebody near him is moving
		Hear = 42, -- he turns toward feet this close
		Reach = 5, -- moving this close to him is a catch...
		Slack = 0.55, -- ...after this many seconds of it (time to stop)
		Linger = 3, -- how long he waits under somebody who stands still
		Leave = 11, -- then he walks off for this long
		After = 26, -- and is gone this long after a catch
	},
	ChlorDark = 9, -- seconds the lights are out after the lever
	-- (R102) THE FLOOD. The water goes black, the flood door shuts, the tank comes up over the gallery. Seconds and studs a second
	Flood = {
		Shut = 1.2, -- the door drops this long after the wheels
		Swell = 5, -- up to the gallery's floor
		Rate = 0.4, -- then this fast (over your head about 17 s after the wheels)
		Top = 28.4,
		Front = 15, -- how fast it runs down the corridor once the door is open
		Air = 7.5, -- seconds of breath
		Gasp = 2.5, -- times faster back in air
		Slow = 0.42, -- of your speed lost in water up to your chest
	},
	Rise = { First = 4, After = 2.6, Speed = 5.6, Reach = 4.2 }, -- his head comes up; he walks once the door is open
	Lighting = {
		FogStart = 14,
		FogEnd = 290,
		FogColor = Color3.fromRGB(9, 13, 14),
		EnvironmentSpecularScale = 0.15,
		Ambient = Color3.fromRGB(46, 53, 55),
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
	},
})
