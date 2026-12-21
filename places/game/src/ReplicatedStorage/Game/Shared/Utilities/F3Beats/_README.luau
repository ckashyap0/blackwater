--!nonstrict
--[[ F3Beats: HOW TO PLUG A BEAT INTO THE FLOOR 3 RUNNER (Dec 13, package A)
Vault: Research/'Dec13 - Horror Research and Floor 3 Beat Map' (Parts 4, 5, 8).
The runner is Utilities.F3Anomalies (client, started from MartyF3Client M.Start). It requires every ModuleScript
in this folder whose name does not start with '_' (this one is skipped). Tuning: Config.F3Anomalies.

A MODULE RETURNS ONE BEAT TABLE, OR A LIST OF THEM ({beatA, beatB}):
  {
    id       = 'timeslip',          -- unique. Ledger id is 'f3a_'..id (ScareLedger.Plan lists the planned ones)
    kind     = 'E',                 -- hook kind: S scare, M mystery, E environment, G goal, R reward, Q rest
    variants = {'a','b','c'},       -- optional. One is picked per run per screen (seed = ActivatedAt + UserId)
    weights  = {a=2,b=1,c=1},       -- optional (Config.F3Anomalies.VariantWeights[id] wins)
    noSkip   = true,                -- optional. Otherwise 15% of runs this beat sits out (Config SkipChance)
    ledger   = false,               -- optional. false = do not ask ScareLedger.Ready (spacing) before run
    canRun   = function(ctx) return ctx.stage()=='Bypass' end, -- polled ~4x/s while nothing else is playing:
                                    --   keep it CHEAP (attributes, one distance check). Errors count as false.
    run      = function(ctx, variant) ... end,
        -- Runs in its own thread. Call ctx.claim() the moment you COMMIT (that takes the ledger id, once per run,
        -- and counts as a hook). Then either yield until done, or return a number = seconds it keeps playing.
        -- Return false/nil WITHOUT claiming = 'could not play right now' (it will be offered again later).
        -- Return truthy without claiming = the runner claims for you.
    cleanup  = function(ctx) end,   -- optional. Must be safe to call any time, more than once. Called when the
                                    -- beat ends and when it is aborted (hunt, cut, death, leaving the floor).
    Start    = function(ctx) end,   -- optional, for THREADS (clocks, hats): called once per run when the floor is
                                    -- active, in its own thread. Use ctx.claim('clocks_b') etc. for each part,
                                    -- loop while ctx.alive(). A Start-only module (no run) is never polled.
    filler   = true,                -- only for hook-clock fillers (F3Beats.Fillers); never polled, never a scare
  }
Only ONE polled beat plays at a time on a screen. While a beat plays, the hook clock waits.

CTX (one per beat per run; every helper is client-side and cheap):
  ctx.floor, ctx.player, ctx.id, ctx.variant, ctx.seed, ctx.rng (Random, per beat), ctx.forced (debug run)
  ctx.config (Config.F3Anomalies), ctx.L3 (Config.Level3), ctx.getFloor()
  ctx.alive()            -> false once this run/floor ended or the beat was aborted: check it in every loop
  ctx.wait(s)            -> yields s seconds; returns false early if aborted or ctx.busy() (then stop)
  ctx.busy()             -> a hunt/search/drop/telegraph, a camera cut, or you are down
  ctx.critical()         -> ScareLedger.Critical (a job is >=85% done) ;  ctx.free() = not busy and not critical
  ctx.stage(), ctx.attr(name) (floor attribute), ctx.now() (server time), ctx.reduced() (EHReduceMotion/Flashing)
  ctx.claim(subId?)      -> ScareLedger.Take('f3a_'..(subId or id)); true once per run. Counts as a hook.
  ctx.ready(subId?)      -> ScareLedger.Ready (spacing + Critical) without claiming
  ctx.hook(tag?)         -> record a hook (no scare) ; ctx.sinceHook() -> s since the last hook of ANY kind
  ctx.guard(fn)          -> restore, over : restore runs once, at your end or on abort (MartyF3Client pattern)
  ctx.track(inst)        -> inst, destroyed on cleanup/abort
  ctx.part(props)        -> a tracked, Anchored, CanCollide/CanQuery/CanTouch=false, CastShadow=false Part
  ctx.sound(key, at, vol, speed, life) -> key = Config.Level3.Sounds key or an in-game rbxassetid; at = Instance,
                            Vector3 (spatial point) or nil (2D). +-8% pitch. Licensed ids only, never web audio.
  ctx.atPoint(pos, life), ctx.root(), ctx.head(), ctx.lookingAt(pos, dot), ctx.alone(studs), ctx.floorY(pos),
  ctx.dist(pos)
  ctx.lights()           -> cached list of Light instances on the floor (parent is a BasePart)
  ctx.anchors()          -> cached room anchor parts (07_Audio Tone_* parts), good far-away sound spots
  ctx.find(name)         -> cached recursive FindFirstChild on the floor
  ctx.log(...)           -> prints '[F3A] ...' in Studio only
Other systems can count a hook with require(Utilities.F3Anomalies).Hook('page') or ScareLedger.Hook(id).

RULES (team): no flashes > 3 Hz, light changes <= 1 Hz; respect ctx.reduced(); no new ParticleEmitters; anchored
non-colliding parts only; restore everything you touch through ctx.guard; never edit Level3Floor/Filtration*/
F3ShiftChange/MartyF3 - read their floor attributes instead. No radio lines, PA voice lines or radio UI (Dec 13).
Community Standards always: no gore, no web assets, no brands, no real names.

DEBUG (Studio only): set the player attribute EHF3Beat (from the server command bar or execute_luau Server):
  'timeslip|b'  force a beat + variant now (skips ledger, skip roll and canRun; busy still aborts it)
  'clock'       make the hook clock due now        'status'  print the run state (seed, picks, skips, hooks)
  e.g. game.Players:GetPlayers()[1]:SetAttribute('EHF3Beat','clank')
  Set it back to nil between two identical commands (the client never clears it). A forced run does not use up
  the beat or its ledger id, so the real run still gets it.
]]
return {}
