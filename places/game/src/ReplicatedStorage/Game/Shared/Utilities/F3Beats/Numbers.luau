--!nonstrict
-- (Dec 13, package C) A5 WRONG NUMBERS - the Filter4 walk. Vault: Research/'Dec13 - Horror Research and Floor 3 Beat Map'
-- (Part 5, A5). Client only, once a run (ledger f3a_numbers). Client-side text swaps on EXISTING signs that always revert:
--   a : the FILTER 4 zone sign reads FILTER 3 - it puts itself right when you are within 20 studs (the job names
--       Filter 4, so it must never mislead for long), or once you have looked at it and away, or after 25 s
--   b : the FILTER 6 zone sign reads FILTER 7 for one look; the next time you look, it is back
--   c : the FILTER SHUT ORDER board has one extra line at the bottom (a blank chalk dash), gone on the next look
-- A swap is only made while the sign is NOT on your screen. No art, no sound. Text written back only if nobody else
-- changed it meanwhile.
local B={id='numbers',kind='E',variants={'a','b','c'}}
local FROM={a='FILTER 4',b='FILTER 6'};local TO={a='FILTER 3',b='FILTER 7'}

local function zoneLabels(ctx,text)
	local wf=ctx.find('Wayfinding');local out,part={},nil
	if wf then for _,d in wf:GetDescendants() do
		if d:IsA('TextLabel') and d.Text==text then local p=d:FindFirstAncestorWhichIsA('BasePart');if p then part=part or p;table.insert(out,d) end end
	end end
	return out,part
end
local function inHall(ctx,r)
	local it=ctx.floor:FindFirstChild('04_Interactables');local s=it and it:FindFirstChild('BedStand4');return s and s:IsA('BasePart') and r.Position.Y<s.Position.Y+7
end
function B.canRun(ctx)
	if ctx.stage()~='Filter4' then return false end
	local at=ctx.attr('StageAt');if type(at)=='number' and ctx.now()-at>45 then return false end
	local r=ctx.root();return r~=nil and inHall(ctx,r)
end

local function onScreen(ctx,pos,dot)return ctx.lookingAt(pos,dot or .8) end
function B.run(ctx,v)
	local r=ctx.root();if not r then return false end
	local labels,target={},nil
	local board,row
	if v=='c' then
		local it=ctx.floor:FindFirstChild('04_Interactables');local bb=it and it:FindFirstChild('BedBoard') -- (the board PART, not 06_Props.Hall.BedBoard)
		local list=bb and bb:FindFirstChild('BoardGui');list=list and list:FindFirstChild('List')
		local last=list and list:FindFirstChild('Row5');if not last or not last:IsA('TextLabel') then return false end
		board,target=list,bb
		if onScreen(ctx,target.Position,.6) then return false end
		if not ctx.claim() then return false end
		row=ctx.track(last:Clone());row.Name='Row6';row.Text='6.  -';row.LayoutOrder=last.LayoutOrder+1;row.Parent=list
	else
		labels,target=zoneLabels(ctx,FROM[v]);if #labels==0 or not target then return false end
		if onScreen(ctx,target.Position,.6) then return false end
		if v=='a' and ctx.dist(target.Position)<30 then return false end
		if not ctx.claim() then return false end
		for _,l in labels do l.Text=TO[v] end
		ctx._numSwap={labels=labels,from=FROM[v],to=TO[v]} -- (cleanup puts back only these labels, never the real FILTER 3/7)
	end
	local restore,over=ctx.guard(function()
		if row then row:Destroy() end
		for _,l in labels do if l.Parent and l.Text==TO[v] then l.Text=FROM[v] end end
	end)
	-- one look: seen for 0.6 s, then off screen for 0.3 s -> back. (a) also rights itself at 20 studs.
	local seen,away=0,0;local t0=os.clock();local last=t0
	while not over() and ctx.alive() do
		local t=os.clock();local dt=t-last;last=t
		if t-t0>(v=='a' and 25 or 40) then break end
		if v=='a' and ctx.dist(target.Position)<20 then break end
		if onScreen(ctx,target.Position,.85) and ctx.dist(target.Position)<110 then seen+=dt;away=0 elseif seen>.6 then away+=dt end
		if away>.3 then break end
		task.wait(.1)
	end
	-- put it back only while it is off screen (never change in front of you), at most 10 s more
	local w0=os.clock()
	while not over() and onScreen(ctx,target.Position,.6) and os.clock()-w0<10 and not (v=='a' and ctx.dist(target.Position)<20) do task.wait(.1) end
	restore();return true
end
function B.cleanup(ctx)
	local it=ctx.floor:FindFirstChild('04_Interactables');local bb=it and it:FindFirstChild('BedBoard')
	local list=bb and bb:FindFirstChild('BoardGui');list=list and list:FindFirstChild('List')
	local r6=list and list:FindFirstChild('Row6');if r6 then r6:Destroy() end
	local s=ctx._numSwap
	if s then for _,l in s.labels do if l.Parent and l.Text==s.to then l.Text=s.from end end end
end
return B
