--!nonstrict
-- SCARE LEDGER (Nov 23, Ryan: 'everything shall be unique bro we still have 3 more floors after this... you can repeat
-- like rarely'). Every high-impact scare in the game is used ONCE per run, on this screen. Each floor's scare module asks
-- Ledger.Take(id) before it plays one, and only plays it if it gets true. The plan below says which floor OWNS which
-- idea from Ryan's list of 20, so later floors (3, 2, 1) get their own and never re-run Floor 4's.
local Ledger={}
local used={}
-- (Dec 12, R48) pacing on top of the once-per-run rule. REALISM=false: Ready() is just 'not Used', nothing else changes.
-- Take/Used/Count/Plan keep their exact behaviour; Take only records WHEN a scare ran so Ready() can space them out.
local REALISM=true
local Players=game:GetService('Players')
local lastAny,lastJump,beganAt=-math.huge,-math.huge,nil
local tension,tensionAt=0,os.clock()
local lastHook,lastHookId=-math.huge,nil -- (Dec 13 A) the last hook of ANY kind on this screen (F3Anomalies' hook clock)
local HALF_LIFE=40     -- s: tension halves this fast with no scares (relief after a peak)
local GAP_DREAD=25     -- s since ANY scare before a glimpse
local GAP_JUMP=90      -- s since the last JUMP before another jump
local MAX_TENSION=.45  -- a jump waits until the screen has calmed below this
local GRACE_JUMP=60    -- s after Ledger.Begin() before the first jump
local CRITICAL_AT=.85  -- job progress where a scare would only cost the player the task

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
	-- (Dec 13, pkg A) Floor 3 'Two Shifts' anomalies (Utilities.F3Anomalies + F3Beats.*, ledger ids f3a_<id>; dread)
	f3a_hats='F3',f3a_plant='F3',f3a_water='F3',f3a_clocks='F3',f3a_numbers='F3',f3a_roomtone='F3',
	f3a_timeslip='F3',f3a_loop='F3',f3a_pages='F3',
	f3a_laugh='F3',f3a_hum='F3', -- (Dec 14 voice) F3Beats.MartyVoice: his quiet laugh from above, his hum (dread)
	-- the hook-clock fillers (kind 'hook': once a run, never counted as a scare)
	f3a_footprints='F3',f3a_clank='F3',f3a_door='F3',f3a_lamp='F3',f3a_chime='F3',f3a_drips='F3',
	footsync='F2',   -- 14 footstep sync (they stop right behind you - nothing when you turn... until later)
	npc='F2',        -- 9  blends-in NPC
	whisper='F2',    -- 11 fake-out whisper
	midsentence='F2',-- 13 mid-sentence cut
	stare='F1',      -- 16 uncanny stare
	ambush='F1',     -- 20 early ambush
	alarm='F1',      -- 15 false alarm
}
-- (R48) jump = a shock aimed at you; dread = a glimpse or a wrong detail. Unknown ids count as dread.
Ledger.Kind={door='jump',neck='jump',flicker='jump',scream='jump',behind='jump',behind5='jump',f4_job='jump',ambush='jump',alarm='jump'}
Ledger.Weight={jump=1,dread=.35}
-- (Dec 13 A) 'hook' = a small non-scare filler: once a run, no tension, does not start the gap before the next scare
for _,id in {'f3a_footprints','f3a_clank','f3a_door','f3a_lamp','f3a_chime','f3a_drips'} do Ledger.Kind[id]='hook' end
Ledger.Weight.hook=0
local function kindOf(id) return Ledger.Kind[id] or 'dread' end
local function decayed(now) return tension*.5^((now-tensionAt)/HALF_LIFE) end
-- pacing bookkeeping for a scare that just played (Take calls it; Note is for scares with no ledger claim)
local function stamp(id)
	local now=os.clock();local k=kindOf(id)
	tension=math.min(1,decayed(now)+(Ledger.Weight[k] or .35));tensionAt=now
	if k~='hook' then lastAny=now end;if k=='jump' then lastJump=now end
end
function Ledger.Used(id) return used[id]~=nil end
-- claim a scare: true the first time, false ever after (this run, this screen)
function Ledger.Take(id) if used[id] then return false end;used[id]=os.clock();lastHook,lastHookId=used[id],id;if REALISM then stamp(id) end;return true end
function Ledger.Count() local n=0;for _ in used do n+=1 end;return n end

-- 0..1, how wound up this screen is right now (decays on its own, computed on demand: no loop)
function Ledger.Tension() return decayed(os.clock()) end
-- optional: the floor has started (gives the first jump a grace period)
function Ledger.Begin() beganAt=os.clock() end
function Ledger.Note(id) lastHook,lastHookId=os.clock(),id;if REALISM then stamp(id) end end
-- (Dec 13 A) hooks of any kind (a scare, a beat, a page, a coin): Hook records one with no pacing cost;
-- LastHook() -> os.clock() of the last one (or -inf), its id. Take and Note record one too.
function Ledger.Hook(id) lastHook,lastHookId=os.clock(),id end
function Ledger.LastHook() return lastHook,lastHookId end

-- the target a player is working on, found once per interaction id and cached (only on the current floor)
local targets=setmetatable({},{__mode='v'})
local function targetOf(id)
	local t=targets[id];if t and t.Parent then return t end
	local env=workspace:FindFirstChild('Runtime');env=env and env:FindFirstChild('DescentEnvironment')
	if not env then return nil end
	for _,d in env:GetDescendants() do if d:GetAttribute('EHInteractionId')==id then targets[id]=d;return d end end
	return nil
end
-- true when a scare now would land on a moment that matters more: a camera cut, a downed player, or a job nearly done
function Ledger.Critical(player)
	player=player or Players.LocalPlayer
	if not player then return false end
	if player:GetAttribute('EHCinematic') then return true end
	if (player:GetAttribute('EHLifeState') or 'Alive')~='Alive' then return true end
	local id=player:GetAttribute('EHActiveInteraction')
	if id==nil or player:GetAttribute('EHInteractionState')~='Holding' then return false end
	local dur,st=player:GetAttribute('EHInteractionDuration'),player:GetAttribute('EHInteractionStarted')
	if type(dur)=='number' and dur>0 and type(st)=='number' then return (workspace:GetServerTimeNow()-st)/dur>=CRITICAL_AT end
	local ok,t=pcall(targetOf,id)
	local f=ok and t and t:GetAttribute('EHWorkProgress')
	return type(f)=='number' and f>=CRITICAL_AT
end
-- may this scare play now? (bool, reason). Does not claim it: call Take after, or use TakeIfReady.
function Ledger.Ready(id,player)
	if used[id] then return false,'used' end
	if not REALISM then return true end
	local now=os.clock()
	if Ledger.Critical(player) then return false,'critical' end
	if now-lastAny<GAP_DREAD then return false,'gap' end
	if kindOf(id)=='jump' then
		if now-lastJump<GAP_JUMP then return false,'jumpgap' end
		if decayed(now)>=MAX_TENSION then return false,'tension' end
		if beganAt and now-beganAt<GRACE_JUMP then return false,'grace' end
	end
	return true
end
function Ledger.TakeIfReady(id,player) if not Ledger.Ready(id,player) then return false end;return Ledger.Take(id) end
-- a copy of list in an order of its own for this player (same every call), so two players on one floor get different
-- first beats. REALISM=false or no player: the list as given.
function Ledger.Order(list,player)
	local out=table.clone(list)
	player=player or Players.LocalPlayer
	if not REALISM or not player then return out end
	local r=Random.new(player.UserId+#out)
	for i=#out,2,-1 do local j=r:NextInteger(1,i);out[i],out[j]=out[j],out[i] end
	return out
end
return Ledger
