--!nonstrict
-- (Dec 20, f3abstract2) E2 THE FAR END - for a few seconds the far end of the room you are walking down does not get closer.
-- Client only, once a run (ledger f3a_recede). A dolly-zoom: the camera FOV opens slowly while you walk, so the far wall
-- shrinks away as you approach it; then it eases back. No teleport, no layout change, nothing moves in the world.
--   a 'away'   FOV +20 over 3.5 s while you walk, hold, ease back over 3 s
--   b 'door'   the same, and at the far end a door creaks and closes softly
--   c 'closer' you stop, and the far end slides toward you (FOV -12 over 2.5 s), then eases back
-- Safety: skipped entirely with Reduce Motion. Additive on top of the other FOV users (ImmersionController, MartyFear):
-- it removes exactly what it added each frame (MartyFear's pattern), so nothing drifts. Never in a hunt/cut/job.
local RunService=game:GetService('RunService')
local Players=game:GetService('Players')
local B={id='recede',kind='E',variants={'a','b','c'},weights={a=2,b=2,c=1}}
local FAR=55
local function smooth(u)u=math.clamp(u,0,1);return u*u*(3-2*u) end
local function flat(v)return Vector3.new(v.X,0,v.Z) end
local function farHit(ctx)
	local cam=workspace.CurrentCamera;local r=ctx.root();if not cam or not r then return end
	local lv=cam.CFrame.LookVector;if math.abs(lv.Y)>.35 then return end
	local rp=RaycastParams.new();rp.FilterType=Enum.RaycastFilterType.Exclude
	local ex={};for _,p in Players:GetPlayers() do if p.Character then table.insert(ex,p.Character) end end;rp.FilterDescendantsInstances=ex
	local o=cam.CFrame.Position;local d=flat(lv).Unit
	local h=workspace:Raycast(o,d*160,rp)
	if not h or (h.Position-o).Magnitude<FAR then return end
	return h
end
function B.canRun(ctx)
	if ctx.reduced() or ctx.stage()=='Lift' or not ctx.free() then return false end
	if ctx.player:GetAttribute('EHActiveInteraction')~=nil or ctx.player:GetAttribute('EHHiding')~=nil then return false end
	local r=ctx.root();local cam=workspace.CurrentCamera;if not r or not cam then return false end
	if ctx.variant~='c' then
		local v=flat(r.AssemblyLinearVelocity);if v:Dot(flat(cam.CFrame.LookVector).Unit)<6 then return false end
	end
	return farHit(ctx)~=nil
end
function B.run(ctx,variant)
	local cam=workspace.CurrentCamera;if not cam then return false end
	local h0=farHit(ctx);if not h0 then return false end
	if variant=='c' then -- wait (max 8 s) until you stop, still looking down the long view
		local t0=os.clock()
		while true do
			if not ctx.alive() or ctx.busy() or os.clock()-t0>8 then return false end
			local r=ctx.root();if not r then return false end
			if flat(r.AssemblyLinearVelocity).Magnitude<1 then task.wait(.6);h0=farHit(ctx);if h0 and r and flat(r.AssemblyLinearVelocity).Magnitude<1 then break end end
			task.wait(.15)
		end
	end
	if not ctx.claim() then return false end
	local amp=(variant=='c') and -12 or 20
	local up=(variant=='c') and 2.5 or 3.5;local hold=1.5;local down=3
	local applied,out=0,nil;local t0=os.clock();local stopped=false
	local restore,over=ctx.guard(function()
		RunService:UnbindFromRenderStep('F3E_RecedeUndo');RunService:UnbindFromRenderStep('F3E_Recede')
		local c=workspace.CurrentCamera;if c and out and math.abs(c.FieldOfView-out)<1e-3 then c.FieldOfView-=applied end;applied=0
	end)
	RunService:BindToRenderStep('F3E_RecedeUndo',Enum.RenderPriority.First.Value,function()
		local c=workspace.CurrentCamera;if c and out and math.abs(c.FieldOfView-out)<1e-3 then c.FieldOfView-=applied end;applied=0;out=nil
	end)
	RunService:BindToRenderStep('F3E_Recede',Enum.RenderPriority.Last.Value,function()
		local c=workspace.CurrentCamera;if not c then return end
		local t=os.clock()-t0;local k
		if t<up then k=smooth(t/up) elseif t<up+hold then k=1 else k=1-smooth((t-up-hold)/down) end
		if variant~='c' and t<up then -- only while you keep walking: if you stop, it eases back early
			local r=ctx.root();if r and flat(r.AssemblyLinearVelocity).Magnitude<2 and not stopped then stopped=true;t0=os.clock()-(up+hold)-(1-k)*down end
		end
		local base=c.FieldOfView;local nv=math.clamp(base+amp*math.max(0,k),20,110);c.FieldOfView=nv;applied=nv-base;out=nv
	end)
	if variant=='b' then
		local at=h0.Position+h0.Normal*1.5
		task.delay(up*.7,function()
			if over() then return end
			local k=ctx.sound('creak',at,.35,.5,5);if k then k.RollOffMinDistance=30;k.RollOffMaxDistance=220 end
			task.delay(1.8,function()if over() then return end;local s=ctx.sound('clunk',at,.3,.7,4);if s then s.RollOffMinDistance=30;s.RollOffMaxDistance=220 end end)
		end)
	end
	while not over() and ctx.alive() and not ctx.busy() and os.clock()-t0<up+hold+down+.1 do task.wait(.1) end
	restore();return true
end
function B.cleanup(ctx)
	pcall(function()RunService:UnbindFromRenderStep('F3E_RecedeUndo')end)
	pcall(function()RunService:UnbindFromRenderStep('F3E_Recede')end)
end
return B
