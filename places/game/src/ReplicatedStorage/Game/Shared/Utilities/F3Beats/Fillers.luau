--!nonstrict
-- (Dec 13, package A) THE SIX HOOK-CLOCK FILLERS (F1-F6). Small, missable, never a scare: the 1974 shift leaking
-- through when nothing else has happened for a while. Played only by Utilities.F3Anomalies' hook clock, each once a
-- run, at most 4 a run (Config.F3Anomalies). Interface: F3Beats._README. Sounds: Config.Level3.Sounds keys only
-- (licensed ids already in the game). No flashes: the lamp is one slow fade down and up (~0.1 Hz). No voice, no UI.
local Cfg=require(game.ReplicatedStorage.Game.Shared.Config.F3Anomalies)
local F=Cfg.Filler
local function flat(v)return Vector3.new(v.X,0,v.Z) end
local function unit(v)return v.Magnitude>1e-3 and v.Unit or Vector3.zAxis end
-- a far spot: a room anchor (07_Audio Tone_*) or a door part between near and far studs, preferring ones not in view
local function farSpot(ctx,near,far,list)
	local r=ctx.root();if not r then return nil end
	local best,bs=nil,-math.huge
	for _,p in list or ctx.anchors() do
		if p.Parent then
			local pos=p.Position;local d=(pos-r.Position).Magnitude
			if d>=near and d<=far then
				local s=ctx.rng:NextNumber()-(ctx.lookingAt(pos,.6) and .5 or 0)
				if s>bs then bs=s;best=pos end
			end
		end
	end
	if not best then -- nothing in range: a point behind you at mid range
		local cam=workspace.CurrentCamera;local back=cam and -flat(cam.CFrame.LookVector) or Vector3.xAxis
		best=r.Position+unit(back)*((near+far)/2)+Vector3.new(0,6,0)
	end
	return best
end
local function walking(ctx,min)local r=ctx.root();return r~=nil and flat(r.AssemblyLinearVelocity).Magnitude>(min or 7) end

local B={}
------------------------------------------------------------------ F1 footprints: a wet trail on dry floor, leading away
B[1]={id='footprints',kind='E',filler=true,
	canRun=function(ctx)return ctx.root()~=nil and ctx.attr('HallPower')~=0 end,
	run=function(ctx)
		local c=F.footprints;local r=ctx.root();local cam=workspace.CurrentCamera;if not r or not cam then return false end
		-- it starts where you are NOT looking (you find it when you turn), and leads further away
		local look=unit(flat(cam.CFrame.LookVector))
		local side=ctx.rng:NextNumber()<.5 and -1 or 1
		local toStart=unit(-look+Vector3.new(-look.Z,0,look.X)*side*ctx.rng:NextNumber(.2,.9))
		local start=r.Position+toStart*ctx.rng:NextNumber(c.Near,math.min(c.Far,c.Near+14))
		local dir=unit(toStart+Vector3.new(ctx.rng:NextNumber(-.4,.4),0,ctx.rng:NextNumber(-.4,.4)))
		local right=Vector3.new(-dir.Z,0,dir.X)
		local parts={}
		for i=0,c.Count-1 do
			local p=start+dir*(i*c.Stride)+right*((i%2==0) and .35 or -.35)
			local y,hit=ctx.floorY(p)
			if not y or not hit then break end
			local inst=hit.Instance
			if hit.Material==Enum.Material.Water or string.find(string.lower(inst.Name),'water',1,true) then break end
			if math.abs(y-(r.Position.Y-3))>6 then break end -- stay on this level (a stair or hatch down ends the trail)
			local at=Vector3.new(p.X,y+.03,p.Z)
			local f=Instance.new('Part');f.Anchored=true;f.CanCollide=false;f.CanQuery=false;f.CanTouch=false;f.CastShadow=false
			f.Size=Vector3.new(.45,.04,1);f.CFrame=CFrame.lookAt(at,at+dir);f.Color=Color3.fromRGB(18,20,21);f.Material=Enum.Material.SmoothPlastic
			f.Reflectance=.28;f.Transparency=.35;f.Name='F3AFootprint';f.Parent=workspace
			table.insert(parts,f)
		end
		if #parts<4 or not ctx.claim() then for _,p in parts do p:Destroy() end;return false end
		-- they dry out on their own (not tied to the runner lock): a slow fade, then gone
		task.delay(c.Life,function()
			local t0=os.clock()
			while os.clock()-t0<4 do local u=(os.clock()-t0)/4;for _,p in parts do if p.Parent then p.Transparency=.35+.65*u end end;task.wait(.1) end
			for _,p in parts do p:Destroy() end
		end)
		ctx.log(#parts..' prints')
		return 2
	end}
------------------------------------------------------------------ F2 clank: one heavy valve clank from a room nobody is in
B[2]={id='clank',kind='E',filler=true,
	canRun=function(ctx)return ctx.root()~=nil end,
	run=function(ctx)
		local c=F.clank;local at=farSpot(ctx,c.Near,c.Far);if not at or not ctx.claim() then return false end
		local s=ctx.sound(c.Sound,at,c.Volume,c.Speed,5);if s then s.RollOffMinDistance=30;s.RollOffMaxDistance=220 end
		task.delay(.35,function()local e=ctx.sound('creak',at,.25,.5,4);if e then e.RollOffMinDistance=30;e.RollOffMaxDistance=220 end end) -- the pipe rings on
		return 3
	end}
------------------------------------------------------------------ F3 door: a far door or hatch lid closing slowly by itself (soft, no slam)
B[3]={id='door',kind='E',filler=true,
	canRun=function(ctx)return ctx.root()~=nil end,
	run=function(ctx)
		local c=F.door;local doors={}
		for _,d in ctx.floor:GetDescendants() do -- once: this filler runs at most once a run
			if d:IsA('BasePart') then local n=string.lower(d.Name);if string.find(n,'door',1,true) or string.find(n,'hatch',1,true) then table.insert(doors,d) end end
		end
		local at=farSpot(ctx,c.Near,c.Far,#doors>0 and doors or nil);if not at or not ctx.claim() then return false end
		local k=ctx.sound(c.Creak,at,.35,.45,5);if k then k.RollOffMinDistance=25;k.RollOffMaxDistance=200 end
		task.delay(2.1,function()local s=ctx.sound(c.Shut,at,.3,.7,4);if s then s.RollOffMinDistance=25;s.RollOffMaxDistance=200 end end)
		return 4
	end}
------------------------------------------------------------------ F4 lamp: one far high-bay lamp dims over 3 s, back over 3 s (no flicker)
B[4]={id='lamp',kind='E',filler=true,
	canRun=function(ctx)return ctx.root()~=nil and ctx.attr('HallPower')~=0 end,
	run=function(ctx)
		local c=F.lamp;local r=ctx.root();if not r then return false end
		local pick,bs=nil,-math.huge
		for _,l in ctx.lights() do
			if l.Parent and l.Enabled and l.Brightness>0 then
				local d=(l.Parent.Position-r.Position).Magnitude
				if d>=c.Near and d<=c.Far then local s=ctx.rng:NextNumber()+(ctx.lookingAt(l.Parent.Position,.5) and 1 or 0);if s>bs then bs=s;pick=l end end
			end
		end
		if not pick or not ctx.claim() then return false end
		local b0=pick.Brightness;local w=b0;local skip=false
		-- put it back only if nobody else (a blackout, the director) changed it meanwhile
		local restore,over=ctx.guard(function()if not skip and pick.Parent and math.abs(pick.Brightness-w)<1e-3 then pick.Brightness=b0 end end)
		local function set(k)if skip or not pick.Parent then return end;if math.abs(pick.Brightness-w)>1e-3 then skip=true return end;w=b0*k;pick.Brightness=w end
		local function ramp(a,b,sec)local t0=os.clock();while not over() and os.clock()-t0<sec do local u=(os.clock()-t0)/sec;set(a+(b-a)*(.5-.5*math.cos(u*math.pi)));task.wait() end end
		ramp(1,c.To,c.Down);if not over() then ctx.wait(c.Hold) end;ramp(c.To,1,c.Up)
		restore();return true
	end}
------------------------------------------------------------------ F5 chime: the PA opens, two tones, a breath of hiss, then nothing (no voice)
B[5]={id='chime',kind='M',filler=true,
	canRun=function(ctx)return ctx.root()~=nil and ctx.attr('HallPower')~=0 end,
	run=function(ctx)
		local c=F.chime;if not ctx.claim() then return false end
		local bed=ctx.sound(c.Bed,nil,0,1,c.Hiss+3);if bed then bed.Looped=true;ctx.track(bed) end
		local t0=os.clock();while os.clock()-t0<.4 and bed and ctx.alive() do bed.Volume=c.BedVolume*(os.clock()-t0)/.4;task.wait() end
		for _,p in c.Tones do if not ctx.alive() then break end;local s=ctx.sound(c.Sound,nil,c.Volume,p,3);if s then s.PlaybackSpeed=p end;task.wait(.55) end
		ctx.wait(c.Hiss)
		if bed then bed:Destroy() end
		if ctx.alive() then ctx.sound('click',nil,.2,.8,1) end -- the PA closes. Nobody spoke.
		return true
	end}
------------------------------------------------------------------ F6 drips: a drip in time with your footsteps, until you stop
B[6]={id='drips',kind='E',filler=true,
	canRun=function(ctx)return walking(ctx,7) end,
	run=function(ctx)
		local c=F.drips;if not walking(ctx,7) or not ctx.claim() then return false end
		local r=ctx.root();local last=r.Position;local acc=0;local t0=os.clock();local still=nil
		while ctx.alive() and os.clock()-t0<c.Seconds do
			if ctx.busy() then break end
			r=ctx.root();if not r then break end
			local d=flat(r.Position-last).Magnitude;last=r.Position
			if flat(r.AssemblyLinearVelocity).Magnitude>3 then
				still=nil;acc+=d
				if acc>=c.Stride then acc=0
					local back=unit(flat(r.CFrame.LookVector))
					ctx.sound(c.Sound,r.Position-back*3+Vector3.new(0,5,0),c.Volume,1,2) -- just behind and above you
				end
			else
				still=still or os.clock();if os.clock()-still>.25 then break end -- you stopped: so does it
			end
			task.wait()
		end
		return true
	end}
return B
