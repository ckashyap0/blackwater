--!nonstrict
-- (Dec 13, package A) FLOOR 3 ANOMALIES: tuning for Utilities.F3Anomalies (the hook director + beat runner).
-- Vault: Research/'Dec13 - Horror Research and Floor 3 Beat Map' (Part 4 'the hook clock', Part 6 solo vs crew).
-- Every number here is a design knob. Sounds are KEYS into Config.Level3.Sounds (licensed APM / ProSoundEffects
-- ids already in the game) or full rbxassetid strings that are already in the game. Nothing from the web.
return {
	Enabled=true,
	-- the hook clock: if nothing has hooked this screen for a gap, play the next filler (or, rarely, let it pass)
	Hook={
		Solo={Base=45,Lo=0,Hi=20},   -- you are the only player: 45-65 s (alone is scarier, and more boring)
		Crew={Base=55,Lo=-10,Hi=15}, -- 2+ players: 45-70 s (talking with friends is itself a hook)
		FirstAfter=70,   -- s after the floor's ActivatedAt before the clock starts counting
		PassChance=.2,   -- when a gap runs out: chance that nothing happens (the 'pass'), at most MaxPasses a run
		MaxPasses=1,
		AloneStuds=35,   -- crew: a filler prefers the moment you are this far from everyone (same test as X.Step)
		CrewWait=20,     -- crew: s a due filler waits for that moment before it plays anyway
		Retry=4,         -- s before trying again when a filler could not play right now (busy, critical, no spot)
	},
	Fillers={
		Max=1,           -- fillers per run, each one at most once per run
		Ids={'clank','door','lamp','chime','drips'}, -- F2..F6 (F3Beats.Fillers; R78: footprints out, they were plain boxes); order shuffled per run
	},
	-- (R79, Ryan: 'when Marty crawls this one time it's useless') a second crawling Marty far up on the wall and one in the filter bed. He crawls once a
	-- run now, round the tank (Utilities.F3Moves Wrap), and nowhere else
	Never={climber=true,swimmer=true},
	SkipChance=.5,      -- each star beat (not fillers, not beats with noSkip=true) sits this run out
	MaxBeatSeconds=40,   -- the runner's 'a beat is playing' lock never lasts longer than this
	Tick=.25,            -- s between runner polls (one Heartbeat, throttled)
	VariantWeights={},   -- optional per beat id, e.g. timeslip={a=2,b=1,c=1}; missing = equal weights
	Filler={
		footprints={Count=9,Stride=2.4,Life=30,Near=12,Far=45},
		clank={Sound='clunk',Speed=.55,Volume=.9,Near=45,Far=120},
		door={Creak='creak',Shut='clunk',Near=35,Far=95},
		lamp={Down=3,Hold=1.2,Up=3,To=.25,Near=40,Far=120},
		chime={Sound='click',Tones={.62,.5},Volume=.55,Bed='static',BedVolume=.05,Hiss=3.5},
		drips={Sound='drip',Volume=.45,Seconds=16,Stride=4.4},
	},
}
