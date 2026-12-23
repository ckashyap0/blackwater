--!nonstrict
-- (Dec 13, package C) A7 TIME SLIP - the hero beat (Bypass, mezzanine or hall floor). Vault: Research/'Dec13 - Horror Research and Floor 3
-- Beat Map' (Part 5, A7). Client only, guaranteed once per player (noSkip; ledger f3a_timeslip).
-- You stand at the mezzanine rail looking out over the hall: every sound sinks to 10% over 1 s, then over ONE 0.6 s fade
-- the hall IS the 4 March 1974 morning shift for ~11 s, and it ends on ONE blink (0.25 s to black, 0.25 s back = a single
-- flash, far under 3 a second). After it the bed water is darker than before for a while.
--   hall    : every high bay lit warm (the dead ones too), a warm grade, clear green-blue bed water, no black film, plant hum
--   workers : the same, plus four faceless grey 1974 shift silhouettes at the bed stands, facing the boards (NOT Marty:
--             flat grey stand-ins, no face, no injury; gone after the blink)
--   water   : only the water - the beds full, clear and shining; everything else stays as it is
-- Reduced motion (EHReduceMotion/Flashing): no blink, a 1.5 s cross-fade back instead.
-- Never fights other systems: a light/sound someone else changes mid-slip is left to them (the MartyF3Client guard
-- rule); never runs with HallPower 0; a hunt, cut or death restores at once. Fog is owned by FiltrationController, so
-- the slip lifts the room with its own ColorCorrection instead of touching Lighting fog.
-- Art: 17_Anomalies.C.Workers1974 + C.BedClean (stand-ins, PendingFBX = BW3_Worker1974A/B, BW3_BedWaterClean),
-- StarterGui.F3SlipBlink.Blink (authored frame).
local Lighting=game:GetService('Lighting')
local SoundService=game:GetService('SoundService')
local B={id='timeslip',kind='E',variants={'hall','workers','water'},noSkip=true}

local function smooth(u)u=math.clamp(u,0,1);return u*u*(3-2*u) end
local function art(ctx)local a=ctx.floor:FindFirstChild('17_Anomalies');return a and a:FindFirstChild('C') end
local WARM=Color3.fromRGB(255,224,178)

local function onMezz(ctx)
	local e=ctx.find('MezzEdge');local r=ctx.root();if not e or not r then return false end
	local p=e.CFrame:PointToObjectSpace(r.Position)
	return math.abs(p.X)<e.Size.X/2 and p.Z>-12 and p.Z<1.5 and p.Y>-1 and p.Y<9,e
end
-- (R60 A12) someone who never climbs the mezzanine: HALL_WAIT s on the hall floor, HATCH_CLEAR studs or more from the hatch
local HALL_WAIT,HATCH_CLEAR=6,25
local function onHall(ctx)
	local h=ctx.find('HatchLadderTarget');local r=ctx.root();if not h or not r then return false end
	local d=r.Position-h.Position -- the hall floor lies 7.5 over the ladder's anchor, the mezzanine 19 over it
	return d.Y>8.5 and d.Y<14 and math.abs(d.X)<150 and math.abs(d.Z)<150 and Vector3.new(d.X,0,d.Z).Magnitude>=HATCH_CLEAR
end
function B.canRun(ctx)
	if ctx.stage()~='Bypass' or ctx.attr('HallPower')==0 then return false end
	local on,e=onMezz(ctx)
	if on or not onHall(ctx) then ctx._hallT=nil else ctx._hallT=ctx._hallT or os.clock() end
	if not on then ctx._mezzT=nil;return ctx._hallT~=nil and os.clock()-ctx._hallT>=HALL_WAIT end
	ctx._mezzT=ctx._mezzT or os.clock()
	local cam=workspace.CurrentCamera;if not cam then return false end
	local lv=cam.CFrame.LookVector;local f=Vector3.new(lv.X,0,lv.Z)
	local out=e.CFrame.LookVector;out=Vector3.new(out.X,0,out.Z).Unit
	-- looking out over the hall, or (fallback) 15 s on the mezzanine (the key is up here)
	return (f.Magnitude>.2 and f.Unit:Dot(out)>.7) or os.clock()-ctx._mezzT>15
end

function B.run(ctx,variant)
	if ctx.attr('HallPower')==0 then return false end
	local C=art(ctx);if not C then return false end
	if not ctx.claim() then return false end
	local player=ctx.player
	local blink=player:FindFirstChild('PlayerGui');blink=blink and blink:FindFirstChild('F3SlipBlink');blink=blink and blink:FindFirstChild('Blink')
	local doHall=variant~='water';local doMen=variant=='workers'
	-- what we touch (each entry remembers the value it found and the value we last wrote)
	local snd,lit,lens,film={}, {}, {}, {}
	local function grab(root)for _,s in root:GetDescendants() do
		if s:IsA('Sound') and s.Playing and s.Looped and s.Volume>0 and not (player.Character and s:IsDescendantOf(player.Character)) then table.insert(snd,{s=s,v=s.Volume,w=s.Volume}) end
	end end
	grab(ctx.floor);grab(SoundService)
	if doHall then
		for _,l in ctx.lights() do local p=l.Parent
			if p and p.Name=='HBLight' and l:IsA('SpotLight') then
				table.insert(lit,{l=l,en=l.Enabled,b=l.Enabled and l.Brightness or 0,b0=l.Brightness,c=l.Color,we=l.Enabled,wb=l.Brightness,wc=l.Color})
				local m=p.Parent;local lp=m and m:FindFirstChild('F3HighBay__Lamp')
				if lp and lp:IsA('BasePart') then table.insert(lens,{p=lp,m=lp.Material,c=lp.Color}) end
			end
		end
	end
	local bw=ctx.find('07_BlackWater')
	if bw then for _,d in bw:GetDescendants() do if d:IsA('BasePart') or d:IsA('Texture') or d:IsA('Decal') then table.insert(film,{d=d,v=d.LocalTransparencyModifier,w=d.LocalTransparencyModifier}) end end end
	local beds={};local bc=C:FindFirstChild('BedClean')
	if bc then for _,p in bc:GetChildren() do if p:IsA('BasePart') then table.insert(beds,{p=p,c=p.Color,st=p:GetAttribute('ShowT') or .45,r=p.Reflectance}) end end end
	local men={};local wk=C:FindFirstChild('Workers1974')
	if doMen and wk then for _,d in wk:GetDescendants() do if d:IsA('BasePart') then table.insert(men,d) end end end
	local cc=ctx.track(Instance.new('ColorCorrectionEffect'));cc.Name='F3C_TimeSlip';cc.Enabled=doHall;cc.Parent=Lighting
	local hum1=ctx.sound('drone',nil,0,.9,40);local hum2=ctx.sound('motor',nil,0,.7,40)
	for _,h in {hum1,hum2} do if h then h.Looped=true end end

	local function setSound(k)for _,e in snd do if not e.skip and e.s.Parent then
		if math.abs(e.s.Volume-e.w)>1e-3 then e.skip=true else e.w=e.v*k;e.s.Volume=e.w end end end end
	local function setSlip(k) -- 0 = now, 1 = 1974
		-- (Dec 20 playtest) Enabled, Brightness and Color are owned separately: the lighting tiers rewrite Brightness, and a
		-- shared skip left the dead bays switched ON after the slip. Whatever someone else writes is left to them.
		for _,e in lit do local l=e.l;if l.Parent then
			if not e.skipE then if l.Enabled~=e.we then e.skipE=true else e.we=e.en or k>0;l.Enabled=e.we end end
			if not e.skipB then if math.abs(l.Brightness-e.wb)>1e-3 then e.skipB=true else e.wb=e.b+(1.3-e.b)*k;l.Brightness=e.wb end end
			if not e.skipC then if l.Color~=e.wc then e.skipC=true else e.wc=e.c:Lerp(WARM,k);l.Color=e.wc end end
		end end
		for _,e in lens do if e.p.Parent then if k>.5 then e.p.Material=Enum.Material.Neon;e.p.Color=e.c:Lerp(WARM,1) else e.p.Material=e.m;e.p.Color=e.c end end end
		cc.TintColor=Color3.new(1,1,1):Lerp(Color3.fromRGB(255,238,214),k);cc.Brightness=.05*k;cc.Contrast=.06*k;cc.Saturation=.14*k
		for _,e in film do if not e.skip and e.d.Parent then
			if math.abs(e.d.LocalTransparencyModifier-e.w)>1e-3 then e.skip=true else e.w=e.v+(1-e.v)*k;e.d.LocalTransparencyModifier=e.w end
		end end
		for _,e in beds do if e.p.Parent then e.p.Color=e.c;e.p.Reflectance=e.r;e.p.Transparency=1-(1-e.st)*k end end
		for _,p in men do if p.Parent then p.Transparency=1-(1-(p:GetAttribute('ShowT') or 0))*k end end
		if hum1 then hum1.Volume=.16*k end;if hum2 then hum2.Volume=.09*k end
	end
	local function dark(k) -- after the blink: the water is darker than before
		for _,e in beds do if e.p.Parent then e.p.Color=Color3.fromRGB(6,9,9);e.p.Reflectance=.08;e.p.Transparency=1-.5*k end end
	end
	local restore,over=ctx.guard(function()
		setSlip(0);setSound(1);dark(0)
		for _,e in beds do if e.p.Parent then e.p.Transparency=1;e.p.Color=e.c;e.p.Reflectance=e.r end end
		for _,p in men do if p.Parent then p.Transparency=1 end end
		for _,e in lit do if e.l.Parent then
			if not e.skipE then e.l.Enabled=e.en end;if not e.skipB then e.l.Brightness=e.b0 end;if not e.skipC then e.l.Color=e.c end
		end end
		if blink and blink.Parent then blink.BackgroundTransparency=1 end
		for _,h in {hum1,hum2} do if h then h:Destroy() end end
		cc:Destroy()
	end)
	local function bad()return over() or not ctx.alive() or ctx.busy() or ctx.attr('HallPower')==0 end
	local function ramp(f,a,b,sec)local t0=os.clock();while os.clock()-t0<sec do if bad() then return false end;f(a+(b-a)*smooth((os.clock()-t0)/sec));task.wait() end;f(b);return true end
	local function hold(sec)local t0=os.clock();while os.clock()-t0<sec do if bad() then return false end;task.wait(.05) end;return true end
	local ok=ramp(setSound,1,.1,1) and ramp(setSlip,0,1,.6) and hold(11)
	if ok then
		if ctx.reduced() or not blink then
			ramp(setSlip,1,0,1.5)
		else -- ONE blink: 0.25 s down to black, swap, 0.25 s back up
			local t0=os.clock();while os.clock()-t0<.25 and not over() do blink.BackgroundTransparency=1-smooth((os.clock()-t0)/.25);task.wait() end
			blink.BackgroundTransparency=0;setSlip(0);for _,p in men do p.Transparency=1 end;dark(1)
			ctx.sound('crackle',nil,.15,1,3)
			t0=os.clock();while os.clock()-t0<.25 and not over() do blink.BackgroundTransparency=smooth((os.clock()-t0)/.25);task.wait() end
			blink.BackgroundTransparency=1
		end
		ramp(setSound,.1,1,1.5)
		dark(1)
		hold(14);ramp(dark,1,0,3)
	end
	restore();return true
end
function B.cleanup(ctx)
	local C=art(ctx)
	if C then for _,n in {'Workers1974','BedClean'} do local f=C:FindFirstChild(n);if f then for _,d in f:GetDescendants() do if d:IsA('BasePart') then d.Transparency=1 end end end end end
	local g=ctx.player:FindFirstChild('PlayerGui');g=g and g:FindFirstChild('F3SlipBlink');g=g and g:FindFirstChild('Blink');if g then g.BackgroundTransparency=1 end
end
return B
