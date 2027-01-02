--!nonstrict
-- (Dec 13, package C) A3 WATER WRONG - the Samples walk. Vault: Research/'Dec13 - Horror Research and Floor 3 Beat Map'
-- (Part 5, A3). Client only, once a run (ledger f3a_waterwrong), one variant per run per screen:
--   uphill  : a thin sheet of water runs UP the Grand Stair past your feet (bottom step first), then drains away upward
--   hang    : ceiling drips near you slow down while you stand still and HANG in the air after 1.5 s; walk and they fall
--   reflect : a hall puddle reflects the high bays that are DEAD as lit - only while you look down at it
-- Art: the floor's 17_Anomalies.C stand-ins (WaterSheet, Droplets, PuddleReflect), hidden (Transparency 1) until shown
-- here; each carries PendingFBX = the FBX to swap in once Ryan approves the upload (BW_F3_Anomalies_C.blend).
-- Safety: no flashes, slow fades only; anchored non-colliding parts; everything restored through ctx.guard.
local RunService=game:GetService('RunService')
local B={id='waterwrong',kind='E',variants={'uphill','hang','reflect'}}

local function smooth(u)u=math.clamp(u,0,1);return u*u*(3-2*u) end
local function art(ctx)local a=ctx.floor:FindFirstChild('17_Anomalies');return a and a:FindFirstChild('C') end
local function flat(v)return Vector3.new(v.X,0,v.Z) end

local function info(ctx) -- one scan per run
	if ctx._ww then return ctx._ww end
	local C=art(ctx);local w={sheet=nil,puddles={},plates={}}
	if C then
		local ws=C:FindFirstChild('WaterSheet')
		if ws then
			local parts={};for _,p in ws:GetChildren() do if p:IsA('BasePart') then table.insert(parts,p) end end
			table.sort(parts,function(a,b)return (a:GetAttribute('Order') or 0)<(b:GetAttribute('Order') or 0) end)
			local cf,sz=ws:GetBoundingBox();w.sheet={model=ws,parts=parts,cf=cf,size=sz}
		end
		for _,p in C:GetChildren() do if p.Name=='PuddleReflect' and p:IsA('BasePart') then table.insert(w.plates,p) end end
	end
	local spills=ctx.find('Spills')
	if spills then for _,p in spills:GetChildren() do if p.Name=='Puddle' and p:IsA('Model') then p=p:FindFirstChild('SpillBody') end;if p and p:IsA('BasePart') and (p.Name=='Puddle' or p.Name=='SpillBody') then table.insert(w.puddles,p) end end end
	ctx._ww=w;return w
end
local function nearSheet(ctx,r)
	local s=info(ctx).sheet;if not s then return false end
	local p=s.cf:PointToObjectSpace(r.Position);local h=s.size/2
	return math.abs(p.X)<h.X+8 and math.abs(p.Y)<h.Y+6 and math.abs(p.Z)<h.Z+10
end
local function nearest(list,pos,maxD)
	local best,bd=nil,maxD
	for _,p in list do local d=flat(p.Position-pos).Magnitude;if d<bd and math.abs(p.Position.Y-pos.Y)<8 then best,bd=p,d end end
	return best,bd
end

function B.canRun(ctx)
	if ctx.stage()~='Samples' then return false end
	local r=ctx.root();if not r then return false end
	local v=ctx.variant
	if v=='uphill' then return nearSheet(ctx,r)
	elseif v=='hang' then return (nearest(info(ctx).puddles,r.Position,30))~=nil
	else return (nearest(info(ctx).plates,r.Position,25))~=nil end
end

------------------------------------------------------------------ uphill: the sheet climbs the stair, holds, drains upward
local function uphill(ctx)
	local s=info(ctx).sheet;if not s or #s.parts==0 then return false end
	if not ctx.claim() then return false end
	local parts=s.parts
	local restore,over=ctx.guard(function()for _,p in parts do if p.Parent then p.Transparency=1 end end end)
	local lap=ctx.sound('lap',s.cf.Position,0,.6,12);if lap then lap.Looped=true end -- (the reversed drip once Ryan uploads it)
	local n=#parts;local STEP,FADE=.13,.35
	local climb=n*STEP+FADE;local hold=1.1;local drain=n*.09+.35
	local t0=os.clock()
	while not over() and ctx.alive() and not ctx.busy() do
		local t=os.clock()-t0;if t>climb+hold+drain then break end
		for i,p in parts do
			local show=smooth((t-(i-1)*STEP)/FADE)*(1-smooth((t-climb-hold-(i-1)*.09)/.35))
			p.Transparency=1-(1-(p:GetAttribute('ShowT') or .3))*show
		end
		if lap then lap.Volume=.32*smooth(t/1.2)*(1-smooth((t-climb-hold)/drain)) end
		task.wait()
	end
	if lap then lap:Destroy() end
	restore();return true
end

------------------------------------------------------------------ hang: drips that wait for you to move
local function hang(ctx)
	local C=art(ctx);local tpl=C and C:FindFirstChild('Droplets');local r=ctx.root();local cam=workspace.CurrentCamera
	if not tpl or not r or not cam then return false end
	local rp=RaycastParams.new();rp.FilterType=Enum.RaycastFilterType.Exclude;rp.FilterDescendantsInstances={ctx.player.Character,C}
	local look=flat(cam.CFrame.LookVector);look=look.Magnitude>.05 and look.Unit or Vector3.zAxis
	local side=look:Cross(Vector3.yAxis)
	local baseY=r.Position.Y-3
	local drops={};local srcs=tpl:GetChildren()
	for _=1,24 do
		if #drops>=8 then break end
		local x0=r.Position+look*ctx.rng:NextNumber(3,9)+side*ctx.rng:NextNumber(-5,5)
		local up=workspace:Raycast(x0,Vector3.new(0,48,0),rp)
		local dn=workspace:Raycast(x0+Vector3.new(0,1,0),Vector3.new(0,-8,0),rp)
		if up and dn and up.Position.Y-dn.Position.Y>7 and math.abs(dn.Position.Y-baseY)<2.5 then
			local src=srcs[(#drops%#srcs)+1]
			if src and src:IsA('BasePart') then
				local d=ctx.track(src:Clone());d.Transparency=1
				table.insert(drops,{p=d,x=x0.X,z=x0.Z,top=up.Position.Y-.3,bot=dn.Position.Y+d.Size.Y/2,y=up.Position.Y-.3,v=0,
					delay=ctx.rng:NextNumber(0,1.4),st=src:GetAttribute('ShowT') or .25})
				d.CFrame=CFrame.new(x0.X,up.Position.Y-.3,x0.Z);d.Parent=workspace
			end
		end
	end
	if #drops<4 or not ctx.claim() then for _,d in drops do d.p:Destroy() end;return false end
	local restore,over=ctx.guard(function()for _,d in drops do d.p:Destroy() end end)
	local ts,still,dripAt=1,0,0
	local t0=os.clock();local last=t0
	while not over() and ctx.alive() and not ctx.busy() do
		local t=os.clock();local dt=math.min(t-last,1/20);last=t
		if t-t0>12 then break end
		local rr=ctx.root();if not rr then break end
		local sp=flat(rr.AssemblyLinearVelocity).Magnitude
		if sp<1 then still+=dt else still=0 end
		local want=sp>=1 and 1 or math.max(0,1-still/1.5) -- slows while you are still, hangs after 1.5 s
		ts+=(want-ts)*math.min(1,dt*(want>ts and 10 or 3))
		local fadeOut=1-smooth((t-t0-11.4)/.6)
		for _,d in drops do
			local age=t-t0-d.delay
			if age>0 then
				d.v=math.min(d.v+40*dt*ts,28);d.y-=d.v*dt*ts
				if d.y<=d.bot then
					if t-dripAt>.3 and (Vector3.new(d.x,d.bot,d.z)-rr.Position).Magnitude<25 then dripAt=t;ctx.sound('drip',Vector3.new(d.x,d.bot,d.z),.22,1,3) end
					d.y=d.top;d.v=0
				end
				d.p.CFrame=CFrame.new(d.x,d.y,d.z)
				d.p.Transparency=1-(1-d.st)*smooth(age/.3)*fadeOut
			end
		end
		task.wait()
	end
	restore();return true
end

------------------------------------------------------------------ reflect: the puddle shows the hall's dead lamps lit
local function reflect(ctx)
	local r=ctx.root();if not r then return false end
	local plate=nearest(info(ctx).plates,r.Position,25);if not plate then return false end
	local gui=plate:FindFirstChild('Reflect');local pool=gui and gui:FindFirstChild('Pool');local glowT=pool and pool:FindFirstChild('Glow')
	if not glowT then return false end
	local topY=plate.Position.Y+plate.Size.Y/2
	local lamps={}
	for _,l in ctx.lights() do
		local p=l.Parent
		if p and p.Name=='HBLight' and l:IsA('SpotLight') and flat(p.Position-plate.Position).Magnitude<80 then
			if not l.Enabled or l.Brightness<=.05 then table.insert(lamps,{pos=p.Position}) end -- dead up there: lit down here
		end
	end
	if #lamps==0 or not ctx.claim() then return false end
	local made={}
	for _,e in lamps do local g=glowT:Clone();g.Visible=false;g.Parent=pool;e.g=g;table.insert(made,g) end
	local step
	local restore,over=ctx.guard(function()
		if step then step:Disconnect() end
		for _,g in made do g:Destroy() end
		if pool.Parent then pool.GroupTransparency=1 end;if gui.Parent then gui.Enabled=false end
	end)
	gui.Enabled=true;pool.GroupTransparency=1
	step=RunService.RenderStepped:Connect(function()
		local cam=workspace.CurrentCamera;if not cam or over() then return end
		local E=cam.CFrame.Position;if E.Y<=topY+.2 then return end
		for _,e in lamps do
			local Lm=Vector3.new(e.pos.X,2*topY-e.pos.Y,e.pos.Z) -- the lamp mirrored in the water plane
			local k=(E.Y-topY)/(E.Y-Lm.Y);local P=E+(Lm-E)*k
			local lp=plate.CFrame:PointToObjectSpace(P)
			-- (Dec 20 playtest) a true mirror point for a lamp 40 studs off lands far outside a 2-4 stud puddle, so keep the
			-- true DIRECTION (it moves right as you move) and squeeze the distance into the pool like a wide-angle mirror
			local d=Vector2.new(lp.X,lp.Z);local m=d.Magnitude
			local rr=.42*(1-math.exp(-m/6));local dir=m>1e-3 and d/m or Vector2.zero
			local u,v=.5+dir.X*rr,.5+dir.Y*rr
			local s=.26-.12*(rr/.42)
			e.g.Size=UDim2.fromScale(s,s);e.g.Position=UDim2.fromScale(u,v)
			e.g.Visible=true
		end
	end)
	local vis,seen=0,0;local t0=os.clock();local last=t0
	while not over() and ctx.alive() and not ctx.busy() do
		local t=os.clock();local dt=t-last;last=t
		if t-t0>30 or seen>9 then break end
		local cam=workspace.CurrentCamera
		local down=cam and ctx.lookingAt(plate.Position,.9) and (cam.CFrame.Position-plate.Position).Magnitude<22
		vis+=((down and 1 or 0)-vis)*math.min(1,dt*2.5)
		if down then seen+=dt end
		pool.GroupTransparency=1-vis
		task.wait()
	end
	local f0=os.clock();local v0=1-pool.GroupTransparency
	while not over() and os.clock()-f0<.6 do pool.GroupTransparency=1-v0*(1-smooth((os.clock()-f0)/.6));task.wait() end
	restore();return true
end

function B.run(ctx,variant)
	if variant=='uphill' then return uphill(ctx)
	elseif variant=='hang' then return hang(ctx)
	else return reflect(ctx) end
end
function B.cleanup(ctx)
	local C=art(ctx);if not C then return end
	local ws=C:FindFirstChild('WaterSheet');if ws then for _,p in ws:GetChildren() do if p:IsA('BasePart') then p.Transparency=1 end end end
	for _,p in C:GetChildren() do if p.Name=='PuddleReflect' then local g=p:FindFirstChild('Reflect');if g then g.Enabled=false end end end
end
return B
