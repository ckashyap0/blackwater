--!nonstrict
-- SCARE LEDGER (Nov 23, Ryan: 'everything shall be unique bro we still have 3 more floors after this... you can repeat
-- like rarely'). Every high-impact scare in the game is used ONCE per run, on this screen. Each floor's scare module asks
-- Ledger.Take(id) before it plays one, and only plays it if it gets true. The plan below says which floor OWNS which
-- idea from Ryan's list of 20, so later floors (3, 2, 1) get their own and never re-run Floor 4's.
local Ledger={}
local used={}

-- id -> the floor that owns it (the number is Ryan's list)
Ledger.Plan={
	-- Floor 4 (Nov 23 b: FOUR a run, high impact, he never runs at you - vault 'Jumpscare Plan (Nov 23)')
	door='F4',       -- 7/8 the Server Room door: head down from the top, cracks round 180, yanked away
	behind='F4',     -- 3  breathing in one ear while you work; turn round
	behind5='F5',    -- 3b (Dec 5, Ryan) the same on Floor 5, once
	neck='F4',       -- 6  the core doorway: cracking his neck -> head crunch and gone
	flicker='F4',    -- 5  the core lamps fail; closer every flash; his face (from Ryan's reference video)
	-- reserved for the floors still to come (never with him running at you)
	shoulder='F3',   -- 1  shoulder peeker
	reflect='F3',    -- 4  reflected figure
	window='F3',     -- 10 window watcher
	scream='F3',     -- 12 sudden scream at a door/corner
	crawl='F3',      -- 17 crawl or scuttle
	sweep='F3',      -- 5b flashlight sweep (slow-burn: he is just there in the beam)
	-- (Dec 11) Floor 3 abstract beats (MartyF3Client director, ledger ids f3_<id>); cut on F3 (dormant): shoulder/peek,
	-- scream, window, crawl, fingers, stairs, duct, fan, dust, drum, rattle, table, arrival
	f3_breathe='F3', -- lamps breathing in step
	f3_late='F3',    -- your own footsteps a beat late; one more after you stop
	f3_knock='F3',   -- silence drop, one knock above you
	f3_lie='F3',     -- the objective lies once
	footsync='F2',   -- 14 footstep sync (they stop right behind you - nothing when you turn... until later)
	npc='F2',        -- 9  blends-in NPC
	whisper='F2',    -- 11 fake-out whisper
	midsentence='F2',-- 13 mid-sentence cut
	stare='F1',      -- 16 uncanny stare
	ambush='F1',     -- 20 early ambush
	alarm='F1',      -- 15 false alarm
}
function Ledger.Used(id) return used[id]~=nil end
-- claim a scare: true the first time, false ever after (this run, this screen)
function Ledger.Take(id) if used[id] then return false end;used[id]=os.clock();return true end
function Ledger.Count() local n=0;for _ in used do n+=1 end;return n end
return Ledger
