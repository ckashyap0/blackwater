--!nonstrict
-- (Dec 13, package A) F3 ANOMALIES: the Floor 3 hook director + beat runner (client, presentation only).
-- Vault: Research/'Dec13 - Horror Research and Floor 3 Beat Map' (Part 4 'Two Shifts', the hook clock; Part 8 pkg A).
-- * Loads every beat in Utilities.F3Beats (interface: F3Beats._README). Per run per screen it picks one variant per
--   beat (seed = floor ActivatedAt + UserId, so crewmates differ) and rolls the 15% 'sits this run out' skip.
-- * Polls beats (one Heartbeat, throttled) and plays at most one at a time, never in a hunt, a cut, or while a job
--   is nearly done; everything is claimed through ScareLedger ('f3a_<id>', once per run, its spacing rules).
-- * THE HOOK CLOCK: it notes every hook on this screen (a stage change, a cut, a ledger scare/note, a beat, a page or
--   coin, Marty's telegraph, the payoff stamps). If none lands for 55 s (crew, -10/+15) or 45 s (solo, +0/+20) it
--   lets one gap pass with nothing, or plays the next of six small NON-scare fillers (F3Beats.Fillers), each once a
--   run, at most 4 a run. Crew: a filler prefers the moment you are 35+ studs from everyone.
-- No UI, no radio/PA voice lines, no flashes (light changes are slow fades), cheap on mobile.
-- Debug (Studio): player attribute EHF3Beat = '<id>|<variant>' | 'clock' | 'status' (see F3Beats._README).
local Players=game:GetService('Players')
local RunService=game:GetService('RunService')
local SoundService=game:GetService('SoundService')
local Debris=game:GetService('Debris')
local Shared=game.ReplicatedStorage.Game.Shared
local Cfg=require(Shared.Config.F3Anomalies)
local L3=require(Shared.Config.Level3)
local okL,Ledger=pcall(require,Shared.Utilities.ScareLedger)
local player=Players.LocalPlayer
local STUDIO=RunService:IsStudio()
local M={}

local beats,order,loadErrors={}, {}, {}
local R=nil   -- the current run (one floor activation); nil when not on Floor 3
local started=false

local function log(...)if STUDIO then print('[F3A]',...) end end
local function now()return workspace:GetServerTimeNow() end
local function hash(s)local h=5381;for i=1,#s do h=(h*33+string.byte(s,i))%2147483647 end;return h end
local function soundId(key)
	if type(key)~='string' then return nil end
	if string.sub(key,1,13)=='rbxassetid://' then return key end
	return L3.Sounds and L3.Sounds[key]
end
local function rootPart()return player.Character and player.Character:FindFirstChild('HumanoidRootPart') end
local function busy(floor)
	local st=floor:GetAttribute('MF3State')
	return st=='Hunt' or st=='Search' or st=='Kill' or st=='Closet' or st=='Drop' or st=='Telegraph' or player:GetAttribute('EHCinematic')~=nil or player:GetAttribute('EHF3Scene')~=nil
		or (player:GetAttribute('EHLifeState') or 'Alive')~='Alive'
end
local function critical()if okL then local ok,c=pcall(Ledger.Critical,player);return ok and c==true end;return false end

------------------------------------------------------------------ loading
local function addBeat(def,src)
	if type(def)~='table' or type(def.id)~='string' then table.insert(loadErrors,src..': a beat with no id');return end
	if beats[def.id] then table.insert(loadErrors,src..': duplicate id '..def.id);return end
	if type(def.run)~='function' and type(def.Start)~='function' then table.insert(loadErrors,src..': '..def.id..' has no run or Start');return end
	def._src=src;beats[def.id]=def;table.insert(order,def.id)
end
local function loadAll()
	beats,order,loadErrors={}, {}, {}
	local folder=Shared.Utilities:FindFirstChild('F3Beats');if not folder then return end
	for _,m in folder:GetChildren() do
		if m:IsA('ModuleScript') and string.sub(m.Name,1,1)~='_' then
			local ok,res=pcall(require,m)
			if not ok then table.insert(loadErrors,m.Name..': '..tostring(res))
			elseif type(res)=='table' and res.id==nil and #res>0 then for _,d in res do addBeat(d,m.Name) end
			else addBeat(res,m.Name) end
		end
	end
	table.sort(order)
	for _,e in loadErrors do warn('[ElevatorHorror] F3 anomalies: '..e) end
end

------------------------------------------------------------------ hooks
local function rollGap()
	local solo=#Players:GetPlayers()<=1
	local g=solo and Cfg.Hook.Solo or Cfg.Hook.Crew
	R.solo=solo;R.gap=g.Base+R.rng:NextNumber(g.Lo,g.Hi);R.dueAt=nil
end
local function markHook(tag)
	if not R then return end
	if okL and Ledger.Hook then pcall(Ledger.Hook,'f3a:'..tostring(tag)) end
	R.hookAt=os.clock();R.ledgerT=R.hookAt;R.hookTag=tag;R.hooks+=1;rollGap()
end
-- every source the beat map counts as a hook (read only: floor + player attributes, the ledger, coins)
local FLOOR_KEYS={'StageAt','MF3TeleAt','MetMartyAt','MartyLeftAt','ExtractFanAt','F4SurgeAt','PowerCutAt','BypassOpenAt',
	'GreyFaceAt','Beat_ClearWaterTurns','Beat_LightsDie'}
local PLAYER_KEYS={'EHRadioAt','EHCinematic','EHMF3Scare','EHMartyKillAt'}
local function scanHooks(floor)
	for _,k in FLOOR_KEYS do local v=floor:GetAttribute(k);if v~=R.seen[k] then R.seen[k]=v;if v~=nil then markHook(k) end end end
	for _,k in PLAYER_KEYS do local v=player:GetAttribute(k);if v~=R.seen[k] then R.seen[k]=v;if v~=nil then markHook(k) end end end
	if okL and Ledger.LastHook then local t,id=Ledger.LastHook() -- a hook from elsewhere (a director scare, a page)
		if t and t>(R.ledgerT or -math.huge)+.01 then R.ledgerT=t;if t>R.hookAt then R.hookAt=t;R.hookTag=id;R.hooks+=1;rollGap() end end end
end

------------------------------------------------------------------ ctx (one per beat per run)
local function scanFloor(floor)
	if R.scan then return R.scan end
	local s={lights={},anchors={},found={}}
	for _,d in floor:GetDescendants() do
		if d:IsA('Light') then if d.Parent and d.Parent:IsA('BasePart') then table.insert(s.lights,d) end
		elseif d:IsA('BasePart') and string.sub(d.Name,1,5)=='Tone_' then table.insert(s.anchors,d)
		elseif d:IsA('BasePart') and d.Parent and string.sub(d.Parent.Name,1,5)=='Tone_' then table.insert(s.anchors,d) end
	end
	R.scan=s;return s
end
local function makeCtx(def,variant,forced)
	local run=R;local floor=run.floor
	local ctx={id=def.id,variant=variant,forced=forced==true,floor=floor,player=player,seed=run.seed,
		rng=Random.new((run.seed+hash(def.id)+(forced and math.random(1,1e6) or 0))%2147483647),
		config=Cfg,L3=L3,Ledger=okL and Ledger or nil,_restore={},_tracked={},_dead=false,claimed=false}
	function ctx.getFloor()return run.getFloor() end
	function ctx.alive()return not ctx._dead and R==run and floor.Parent~=nil end
	function ctx.busy()return busy(floor) end
	function ctx.critical()return critical() end
	function ctx.free()return not busy(floor) and not critical() end
	function ctx.wait(s)local t0=os.clock();repeat task.wait(math.min(.1,s));if not ctx.alive() or busy(floor) then return false end until os.clock()-t0>=s;return true end
	function ctx.stage()return floor:GetAttribute('Stage') end
	function ctx.attr(n)return floor:GetAttribute(n) end
	ctx.now=now
	function ctx.reduced()return player:GetAttribute('EHReduceMotion')==true or player:GetAttribute('EHReduceFlashing')==true end
	function ctx.claim(sub)
		local lid='f3a_'..(sub or def.id)
		local ok=forced or not okL or Ledger.Take(lid)
		if ok then if not sub then ctx.claimed=true end;markHook(sub or def.id);log('claim',lid,variant and ('variant '..variant) or '') end
		return ok
	end
	function ctx.ready(sub)if forced or not okL then return true end;return (Ledger.Ready('f3a_'..(sub or def.id),player)) end
	function ctx.hook(tag)markHook(tag or def.id) end
	function ctx.sinceHook()return os.clock()-(run.hookAt or os.clock()) end
	function ctx.guard(fn)
		local done=false;local r
		r=function()if done then return end;done=true;pcall(fn);local i=table.find(ctx._restore,r);if i then table.remove(ctx._restore,i) end end
		table.insert(ctx._restore,r);return r,function()return done or not ctx.alive() end
	end
	function ctx.track(inst)table.insert(ctx._tracked,inst);return inst end
	function ctx.part(props)
		local p=Instance.new('Part');p.Anchored=true;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false;p.CastShadow=false
		p.TopSurface=Enum.SurfaceType.Smooth;p.BottomSurface=Enum.SurfaceType.Smooth
		for k,v in props or {} do if k~='Parent' then p[k]=v end end
		p.Parent=(props and props.Parent) or workspace;return ctx.track(p)
	end
	function ctx.atPoint(pos,life)local a=Instance.new('Attachment');a.WorldPosition=pos;a.Parent=workspace.Terrain;Debris:AddItem(a,life or 8);return a end
	function ctx.sound(key,at,vol,speed,life)
		local id=soundId(key);if not id then return nil end
		local s=Instance.new('Sound');s.SoundId=id;s.Volume=vol or .5;s.PlaybackSpeed=(speed or 1)*(.92+math.random()*.16)
		s.RollOffMinDistance=10;s.RollOffMaxDistance=160
		if typeof(at)=='Vector3' then at=ctx.atPoint(at,(life or 6)+1) end
		s.Parent=at or SoundService;s:Play();Debris:AddItem(s,life or 6);return s
	end
	ctx.root=rootPart
	function ctx.head()return player.Character and player.Character:FindFirstChild('Head') end
	function ctx.lookingAt(pos,dot)local c=workspace.CurrentCamera;if not c then return false end;local d=pos-c.CFrame.Position;return d.Magnitude>.1 and c.CFrame.LookVector:Dot(d.Unit)>(dot or .95) end
	function ctx.dist(pos)local r=rootPart();return r and (r.Position-pos).Magnitude or math.huge end
	function ctx.alone(studs)
		local r=rootPart();if not r then return true end
		for _,p in Players:GetPlayers() do local h=p~=player and p.Character and p.Character:FindFirstChild('HumanoidRootPart');if h and (h.Position-r.Position).Magnitude<(studs or Cfg.Hook.AloneStuds) then return false end end
		return true
	end
	function ctx.floorY(pos)
		local rp=RaycastParams.new();rp.FilterType=Enum.RaycastFilterType.Exclude;rp.FilterDescendantsInstances={player.Character};rp.RespectCanCollide=true
		local h=workspace:Raycast(pos+Vector3.new(0,3,0),Vector3.new(0,-30,0),rp);return h and h.Position.Y,h
	end
	function ctx.lights()return scanFloor(floor).lights end
	function ctx.anchors()return scanFloor(floor).anchors end
	function ctx.find(name)local s=scanFloor(floor);local v=s.found[name];if v==nil or not v.Parent then v=floor:FindFirstChild(name,true);s.found[name]=v end;return v end
	function ctx.log(...)log(def.id,...) end
	return ctx
end
local function finish(ctx)
	if not ctx or ctx._finished then return end;ctx._finished=true
	local def=beats[ctx.id]
	if def and def.cleanup then local ok,e=pcall(def.cleanup,ctx);if not ok then warn('[ElevatorHorror] F3 beat '..ctx.id..' cleanup: '..tostring(e)) end end
	for i=#ctx._restore,1,-1 do local r=ctx._restore[i];if r then r() end end
	for _,i in ctx._tracked do pcall(function()i:Destroy() end) end;ctx._tracked={}
end
local function abort(ctx)if ctx and not ctx._finished then ctx._dead=true;finish(ctx);log('abort',ctx.id) end end

------------------------------------------------------------------ playing a beat
local Pace=require(script.Parent.F3Pacing)
local function play(def,variant,forced)
	local token
	if not forced then
		token=Pace.Begin(R.floor,def.id)
		if not token then return end
	end
	local ctx=makeCtx(def,variant,forced)
	local run=R
	run.running=ctx;run.lockUntil=os.clock()+Cfg.MaxBeatSeconds
	task.spawn(function()
		local ok,res=pcall(def.run,ctx,variant)
		if not ok then warn('[ElevatorHorror] F3 beat '..def.id..': '..tostring(res));res=false end
		if res and not ctx.claimed and not forced then ctx.claim() end
		if (res or ctx.claimed) and not forced then run.done[def.id]=true;if def.filler then run.fillers+=1 end end -- a debug run never uses up a beat
		local hold=(type(res)=='number' and res>0) and math.min(res,Cfg.MaxBeatSeconds) or 0
		if hold>0 and ctx.alive() then ctx.wait(hold) end
		Pace.Finish(token,res or ctx.claimed)
		if run.running==ctx then run.running=nil end
		finish(ctx)
		if not (res or ctx.claimed) and def.filler then run.retryAt=os.clock()+Cfg.Hook.Retry end
	end)
	return ctx
end
local function pickVariant(def,rng)
	local v=def.variants;if type(v)~='table' or #v==0 then return nil end
	local w=(Cfg.VariantWeights and Cfg.VariantWeights[def.id]) or def.weights or {}
	local total=0;for _,k in v do total+=(w[k] or 1) end
	local x=rng:NextNumber()*total
	for _,k in v do x-=(w[k] or 1);if x<=0 then return k end end
	return v[#v]
end

------------------------------------------------------------------ a run
local function newRun(floor,getFloor,act)
	R={floor=floor,getFloor=getFloor,act=act,seed=(math.floor(act*1000)+player.UserId)%2147483647,done={},skip={},variant={},
		seen={},probe={},hooks=0,fillers=0,passes=0,running=nil,threads={},retryAt=0,clockOn=false}
	R.rng=Random.new(R.seed)
	for _,k in FLOOR_KEYS do R.seen[k]=floor:GetAttribute(k) end
	for _,k in PLAYER_KEYS do R.seen[k]=player:GetAttribute(k) end
	R.hookAt=os.clock();rollGap()
	R.ledgerT=okL and Ledger.LastHook and (Ledger.LastHook()) or -math.huge
	-- per run per screen: variants + skips (each beat its own stream, so adding a beat never reshuffles the others)
	for _,id in order do
		local def=beats[id];local rng=Random.new((R.seed+hash(id))%2147483647)
		R.variant[id]=pickVariant(def,rng)
		if not def.filler and not def.noSkip and def.run and rng:NextNumber()<(Cfg.SkipChance or 0) then R.skip[id]=true end
		if Cfg.Never and Cfg.Never[id] then R.skip[id]=true end
	end
	-- the filler order for this run
	local fo={};for _,id in Cfg.Fillers.Ids do if beats[id] and beats[id].filler then table.insert(fo,id) end end
	-- (R78: only the ones named in Fillers.Ids. One taken off that list used to be added again here)
	local fr=Random.new((R.seed+7)%2147483647);for i=#fo,2,-1 do local j=fr:NextInteger(1,i);fo[i],fo[j]=fo[j],fo[i] end
	R.fillerOrder=fo
	-- threads (Start)
	local run=R
	for _,id in order do local def=beats[id]
		if type(def.Start)=='function' and not R.skip[id] then
			local ctx=makeCtx(def,R.variant[id]);table.insert(R.threads,ctx)
			task.spawn(function()local ok,e=pcall(def.Start,ctx);if not ok and R==run then warn('[ElevatorHorror] F3 thread '..id..': '..tostring(e)) end end)
		end
	end
	local sk={};for id in R.skip do table.insert(sk,id) end
	log(('run seed %d, %d beats, fillers %s, skipped {%s}'):format(R.seed,#order,table.concat(fo,','),table.concat(sk,',')))
end
local function endRun()
	if not R then return end
	local run=R
	abort(run.running);for _,c in run.threads do abort(c) end
	R=nil
end

local function probe(id)
	local c=R.probe[id];if not c then c=makeCtx(beats[id],R.variant[id]);R.probe[id]=c end;return c
end
local function stepBeats(floor)
	if R.running then return end
	for _,id in order do
		local def=beats[id]
		if def.run and not def.filler and not R.done[id] and not R.skip[id] then
			local ok,can=true,true;if def.canRun then ok,can=pcall(def.canRun,probe(id)) end
			if ok and can then
				if def.ledger==false or not okL or Ledger.Ready('f3a_'..id,player) then play(def,R.variant[id]);return end
			end
		end
	end
end
local function stepClock(floor)
	local H=Cfg.Hook
	if not R.clockOn then
		if now()-R.act<H.FirstAfter then return end
		R.clockOn=true;markHook('clock-start');return
	end
	if R.fillers>=Cfg.Fillers.Max or R.running then return end
	if os.clock()-R.hookAt<R.gap or os.clock()<R.retryAt then return end
	if busy(floor) or critical() then R.retryAt=os.clock()+H.Retry;return end
	if not R.dueAt then
		R.dueAt=os.clock()
		if R.passes<H.MaxPasses and R.rng:NextNumber()<H.PassChance then
			R.passes+=1;log(('pass (gap %.0f s, nothing happens)'):format(R.gap));markHook('pass');return
		end
	end
	if not R.solo and os.clock()-R.dueAt<H.CrewWait then
		local r=rootPart()
		local alone=true
		if r then for _,p in Players:GetPlayers() do local h=p~=player and p.Character and p.Character:FindFirstChild('HumanoidRootPart');if h and (h.Position-r.Position).Magnitude<H.AloneStuds then alone=false break end end end
		if not alone then return end
	end
	for _,id in R.fillerOrder do
		local def=beats[id]
		if def and not R.done[id] then
			local ok,can=true,true;if def.canRun then ok,can=pcall(def.canRun,probe(id)) end
			if ok and can and (not okL or Ledger.Ready('f3a_'..id,player)) then
				log(('filler %s after %.0f s without a hook (gap %.0f, %s)'):format(id,os.clock()-R.hookAt,R.gap,R.solo and 'solo' or 'crew'))
				play(def,R.variant[id]);return
			end
		end
	end
	R.retryAt=os.clock()+H.Retry
end

------------------------------------------------------------------ debug (Studio)
local function status()
	if not R then return 'F3A: not on Floor 3' end
	local t={((R.clockOn and '' or '(clock not started) ')..'F3A seed %d | hooks %d, last %s %.0f s ago, gap %.0f | fillers %d/%d, passes %d | running %s'):format(
		R.seed,R.hooks,tostring(R.hookTag),os.clock()-R.hookAt,R.gap,R.fillers,Cfg.Fillers.Max,R.passes,R.running and R.running.id or '-')}
	for _,id in order do table.insert(t,('  %s%s v=%s%s%s'):format(id,beats[id].filler and ' (filler)' or '',tostring(R.variant[id]),R.skip[id] and ' SKIP' or '',R.done[id] and ' done' or '')) end
	for _,e in loadErrors do table.insert(t,'  load error: '..e) end
	return table.concat(t,'\n')
end
M.Status=status
local function onDebug()
	local v=player:GetAttribute('EHF3Beat');if type(v)~='string' or v=='' then return end
	if not STUDIO then return end -- (set it back to nil between two identical commands; the client never clears it)
	if v=='status' then print(status()) return end
	if not R then warn('[F3A] debug: not on Floor 3 (or the floor is not active yet)') return end
	if v=='clock' then R.clockOn=true;R.hookAt=os.clock()-R.gap-1;R.retryAt=0;R.dueAt=os.clock()-999;log('debug: hook clock due now') return end
	local id,var=string.match(v,'^([%w_]+)|?([%w_]*)$')
	local def=id and beats[id]
	if not def or not def.run then warn('[F3A] debug: no beat '..tostring(id)) return end
	if R.running then abort(R.running);R.running=nil end
	log('debug: forcing',id,var~='' and var or tostring(R.variant[id]))
	play(def,var~='' and var or R.variant[id],true)
end

------------------------------------------------------------------ start (called once from MartyF3Client.M.Start)
function M.Start(getFloor,scope)
	if started or not Cfg.Enabled then return end;started=true
	loadAll()
	local acc=0
	scope:Add(RunService.Heartbeat:Connect(function(dt)
		acc+=dt;if acc<(Cfg.Tick or .25) then return end;acc=0
		local ok,err=pcall(function()
			local floor=getFloor()
			if not floor then if R then endRun() end return end
			local act=floor:GetAttribute('ActivatedAt')
			if type(act)~='number' then if R then endRun() end return end
			if R and (R.floor~=floor or R.act~=act) then endRun() end
			if not R then newRun(floor,getFloor,act) end
			scanHooks(floor)
			if R.running and busy(floor) then abort(R.running);R.running=nil end
			if R.running and os.clock()>R.lockUntil then R.running=nil end
			Pace.Observe(floor)
			if busy(floor) or not Pace.Ready(floor) then return end
			stepBeats(floor)
			if not R.running and Pace.Ready(floor) then stepClock(floor) end
		end)
		if not ok and not M.warned then M.warned=true;warn('[ElevatorHorror] F3 anomalies: '..tostring(err)) end
	end))
	scope:Add(player:GetAttributeChangedSignal('EHF3Beat'):Connect(function()pcall(onDebug) end))
	-- a coin from a stash counts as a hook (CoinPop's authored sound plays on every coin)
	task.spawn(function()
		local gui=player:WaitForChild('PlayerGui',10);local cp=gui and gui:WaitForChild('CoinPop',10);local s=cp and cp:FindFirstChild('CoinSound',true)
		if s and s:IsA('Sound') then scope:Add(s.Played:Connect(function()if R then markHook('coin') end end)) end
	end)
	scope:Add(function()endRun();started=false end)
end
M.Hook=function(tag)markHook(tag) end -- other systems may count a hook (a page picked up, etc.)
return M
