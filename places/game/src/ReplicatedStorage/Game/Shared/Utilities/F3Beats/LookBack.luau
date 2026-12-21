--!nonstrict
-- (Dec 20, f3abstract2) E4 LOOK BACK - you walk away from a step ladder or a drum dolly; when you look back, it has moved.
-- Client only, once a run (ledger f3a_lookback). Spots: 17_Anomalies.E.LookBack.SpotN {Prop = ObjectValue, Alt = target
-- pivot, clearance checked in Studio Dec 20}. The swap only happens while BOTH spots are behind you and out of view.
--   a 'moved'  it stands at the other spot (the original is gone)
--   b 'twice'  it is at the other spot AND still where it was
--   c 'facing' it is at the other spot, turned to face you (falls back to the Alt yaw if the turn would clip)
-- Collision stays honest on your screen: the hidden original stops colliding (your character is client-owned), and the
-- copy collides like the real prop. It goes back when you look away again and are 5+ studs from both spots (max 38 s, inside MaxBeatSeconds).
local Players=game:GetService('Players')
local B={id='lookback',kind='E',variants={'a','b','c'}}
local function flat(v)return Vector3.new(v.X,0,v.Z) end
local function spots(ctx)
	if ctx._spots then return ctx._spots end
	local f=ctx.find('LookBack');local t={}
	if f then for _,s in f:GetChildren() do
		local ov=s:FindFirstChild('Prop');local alt=s:FindFirstChild('Alt')
		if ov and ov.Value and ov.Value:IsA('Model') and ov.Value.Parent and alt then table.insert(t,{m=ov.Value,alt=alt}) end
	end end
	ctx._spots=t;return t
end
local function behind(ctx,pos)
	local cam=workspace.CurrentCamera;if not cam then return false end
	local d=flat(pos-cam.CFrame.Position);if d.Magnitude<.1 then return false end
	return flat(cam.CFrame.LookVector).Unit:Dot(d.Unit)<-.25
end
local function pick(ctx)
	local r=ctx.root();if not r then return end
	local v=flat(r.AssemblyLinearVelocity)
	for _,s in spots(ctx) do
		local p=s.m:GetPivot().Position;local a=s.alt.Position
		local dp,da=flat(p-r.Position).Magnitude,flat(a-r.Position).Magnitude
		if dp>8 and dp<24 and da>7 and math.abs(p.Y-r.Position.Y)<8 and behind(ctx,p) and behind(ctx,a)
			and (ctx.forced or v:Dot(flat(p-r.Position).Unit)<-3) then return s end -- (a debug run may stand still)
	end
end
function B.canRun(ctx)
	if ctx.stage()=='Lift' or not ctx.free() then return false end
	if ctx.player:GetAttribute('EHHiding')~=nil then return false end
	return pick(ctx)~=nil
end
local function clear(ctx,cf,size,ignore)
	local op=OverlapParams.new();op.FilterType=Enum.RaycastFilterType.Exclude;op.FilterDescendantsInstances=ignore
	for _,h in workspace:GetPartBoundsInBox(cf,size,op) do if h.CanCollide and h.Transparency<1 then return false end end
	return true
end
function B.run(ctx,variant)
	local s=pick(ctx);if not s then return false end;local DL=os.clock()+38 -- inside Config MaxBeatSeconds (40)
	local m=s.m;local pv=m:GetPivot();local cf,size=m:GetBoundingBox();local off=pv:ToObjectSpace(cf)
	local target=s.alt.CFrame
	if variant=='c' then
		local r=ctx.root()
		if r then
			local look=flat(r.Position-target.Position)
			if look.Magnitude>.5 then
				local yaw=CFrame.lookAt(target.Position,target.Position+look.Unit) -- the prop's front (-Z) toward you
				local test=(yaw*off)
				local ign={m};for _,p in Players:GetPlayers() do if p.Character then table.insert(ign,p.Character) end end
				if clear(ctx,test+Vector3.new(0,.15,0),size-Vector3.new(.3,.4,.3),ign) then target=yaw end
			end
		end
	end
	-- never put the copy on top of a player
	for _,p in Players:GetPlayers() do local h=p.Character and p.Character:FindFirstChild('HumanoidRootPart');if h and flat(h.Position-target.Position).Magnitude<4 then return false end end
	if not ctx.claim() then return false end
	local copy=m:Clone()
	for _,d in copy:GetDescendants() do if d:IsA('BaseScript') or d:IsA('Sound') or d:IsA('ProximityPrompt') then d:Destroy() elseif d:IsA('BasePart') then d.Anchored=true;d.CanTouch=false end end
	copy.Name=m.Name..'_F3E';copy:PivotTo(target);ctx.track(copy)
	local hidden={}
	local restore,over=ctx.guard(function()
		if copy.Parent then copy:Destroy() end
		local coll={};for p,v in hidden do if p.Parent then p.LocalTransparencyModifier=0;if p:IsA('BasePart') and v then table.insert(coll,p) end end end
		if #coll>0 then task.spawn(function() -- collision comes back only once you are not standing in it (max 30 s)
			local t=os.clock()
			repeat local r=ctx.root();local ok=true
				if r then for _,p in coll do if p.Parent and (p.Position-r.Position).Magnitude<5 then ok=false;break end end end
				if ok then break end;task.wait(.25)
			until os.clock()-t>30
			for _,p in coll do if p.Parent then p.CanCollide=true end end
		end) end
	end)
	if variant~='b' then
		for _,d in m:GetDescendants() do if d:IsA('BasePart') then hidden[d]=d.CanCollide;d.LocalTransparencyModifier=1;d.CanCollide=false elseif d:IsA('Decal') then hidden[d]=false;d.LocalTransparencyModifier=1 end end
	end
	copy.Parent=m.Parent
	local c0,c1=pv.Position,target.Position;local t0=os.clock();local seen=false;local away=nil
	while not over() and ctx.alive() and os.clock()<DL-6 do
		local r=ctx.root();if not r then break end
		if ctx.lookingAt(c1,.85) or ctx.lookingAt(c0,.85) then if not seen then seen=true;ctx.hook('lookback_seen') end;away=nil
		else
			local far=flat(r.Position-c0).Magnitude>5 and flat(r.Position-c1).Magnitude>5
			if (seen or os.clock()>DL-20) and far and not ctx.lookingAt(c1,.2) and not ctx.lookingAt(c0,.2) then away=away or os.clock();if os.clock()-away>1.5 then break end else away=nil end
		end
		task.wait(.15)
	end
	-- the hard stop still waits for you to be clear of both spots, so nothing pops back into you
	local w0=os.clock()
	while not over() and ctx.alive() and os.clock()<DL do
		local r=ctx.root();if not r or (flat(r.Position-c0).Magnitude>5 and flat(r.Position-c1).Magnitude>5) then break end
		task.wait(.2)
	end
	restore();return true
end
return B
