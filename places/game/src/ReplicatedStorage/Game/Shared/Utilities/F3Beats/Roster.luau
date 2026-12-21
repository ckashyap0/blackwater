--!nonstrict
-- (Dec 20, f3abstract2) E3 THE ROSTER - the 1974 letter board by the Concourse lockers (17_Anomalies.E.RosterBoard).
-- It reads like any shift board: date, four names, RELIEF and empty slots. Look at it, look away, look back:
--   a 'relief' your crew's names are under RELIEF
--   b 'swap'   your crew's names are where the 1974 names were, and the 1974 names are under RELIEF
--   c 'you'    the 1974 names are gone; only your own name is left, under RELIEF
-- Client only, once a run (ledger f3a_roster). Names = Roblox display names (already filtered), upper case, letters,
-- digits and spaces only, 12 chars max. It goes back to normal once you have looked away again. Text stays minimal.
local Players=game:GetService('Players')
local B={id='roster',kind='M',variants={'a','b','c'}}
local function board(ctx)local e=ctx.find('RosterBoard');return e and e:IsA('Model') and e or nil end
local function centre(m)local f=m:FindFirstChild('Felt');return f and f.Position or m:GetPivot().Position end
local function clean(n)n=string.upper(string.gsub(n or '','[^%w ]',''));n=string.gsub(n,'^%s+','');return string.sub(n,1,12) end
local function crew(ctx)
	local t={clean(ctx.player.DisplayName)}
	for _,p in Players:GetPlayers() do if p~=ctx.player and #t<4 then table.insert(t,clean(p.DisplayName)) end end
	return t
end
local function canSee(ctx,pos)
	local cam=workspace.CurrentCamera;if not cam then return false end
	local rp=RaycastParams.new();rp.FilterType=Enum.RaycastFilterType.Exclude;rp.FilterDescendantsInstances={ctx.player.Character}
	local o=cam.CFrame.Position;local h=workspace:Raycast(o,(pos-o)*.97,rp)
	return h==nil or (board(ctx) and h.Instance:IsDescendantOf(board(ctx)))
end
function B.canRun(ctx)
	if ctx.stage()=='Lift' then return false end
	local m=board(ctx);if not m then return false end
	local d=ctx.dist(centre(m));return d<18 and d>4
end
function B.run(ctx,variant)
	local m=board(ctx);local felt=m and m:FindFirstChild('Felt');local g=felt and felt:FindFirstChild('Letters')
	if not g then return false end
	local L={};for i=1,12 do L[i]=g:FindFirstChild(string.format('Line%02d',i));if not L[i] then return false end end
	local c=centre(m);local t0=os.clock();local T0=t0;local DL=T0+38 -- the whole beat stays inside Config MaxBeatSeconds (40)
	local function looking(dot)return ctx.dist(c)<22 and ctx.lookingAt(c,dot) and canSee(ctx,c) end
	-- 1) you read it as it is (it must be seen first, or nothing changes)
	while not looking(.93) do if not ctx.alive() or ctx.busy() or os.clock()-T0>14 or ctx.dist(c)>26 then return false end;task.wait(.15) end
	task.wait(1.2)
	-- 2) you look away
	t0=os.clock()
	while ctx.lookingAt(c,.45) do if not ctx.alive() or ctx.busy() or os.clock()-T0>24 or ctx.dist(c)>30 then return false end;task.wait(.15) end
	if not ctx.claim() then return false end
	local old={};for i=1,12 do old[i]=L[i].Text end
	local restore,over=ctx.guard(function()for i=1,12 do if L[i].Parent then L[i].Text=old[i] end end end)
	local names=crew(ctx)
	if variant=='a' then for i,n in names do L[8+i].Text=n end
	elseif variant=='b' then
		for i=3,6 do L[i].Text=names[i-2] or '' end
		for i=1,4 do L[8+i].Text=old[2+i] end
	else for i=3,6 do L[i].Text='' end;L[9].Text=names[1] end
	-- 3) you look back (up to 45 s), then 4) it goes back once you look away for 1.5 s (or walk off)
	t0=os.clock();local seen=false;local away=nil
	while not over() and ctx.alive() and os.clock()<DL do
		if looking(.9) then if not seen then seen=true;ctx.hook('roster_seen') end;away=nil
		elseif not ctx.lookingAt(c,.3) or ctx.dist(c)>30 then
			if seen or os.clock()>DL-8 then away=away or os.clock();if os.clock()-away>1.5 then break end end
		end
		task.wait(.15)
	end
	restore();return true
end
return B
