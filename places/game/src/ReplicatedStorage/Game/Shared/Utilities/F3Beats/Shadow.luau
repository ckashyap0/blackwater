--!nonstrict
-- (Dec 20, f3abstract2) E1 YOUR SHADOW - under one lamp you suddenly have a shadow, and it is not right. Client only, once a
-- run (ledger f3a_shadow). Floor lamps cast no shadows (mobile), so normally you have none at all; this is the only one.
--   a 'wrong'  it points TOWARD the lamp (you walk at the lamp and your shadow walks ahead of you into the light)
--   b 'late'   it trails your feet by 0.8 s, so it takes one more step after you stop
--   c 'stays'  when you walk out of the light it stays where you stood, turned toward you, until you look away
-- Art: none. Flat native ellipses, on the VISIBLE floor top (y+.025, .04 thick: no coplanar faces, nothing sunk under grates), non-colliding, ctx.part.
-- Fades in/out over .8 s (no flash). Skips stairs/grates (needs a flat 7-stud floor). Never in a hunt/cut.
local RunService=game:GetService('RunService')
local B={id='shadow',kind='M',variants={'a','b','c'}}
local LAMP_R=9
local PIECES={ -- along (fraction of length), side (studs), width, length (fraction)
	{.17,-.3,.42,.34},{.17,.3,.42,.34},{.5,0,1.35,.36},{.5,-.92,.32,.38},{.5,.92,.32,.38},{.81,0,.85,.17}}
local function flat(v)return Vector3.new(v.X,0,v.Z) end
local function lamp(ctx)
	local r=ctx.root();if not r then return end
	local best,bd=nil,LAMP_R
	for _,l in ctx.lights() do
		local p=l.Parent
		if p and p.Parent and l.Enabled and l.Brightness>.2 then
			local dy=p.Position.Y-r.Position.Y
			if dy>3 and dy<22 then local d=flat(p.Position-r.Position).Magnitude;if d<bd then best,bd=p,d end end
		end
	end
	return best,bd
end
-- the VISIBLE floor top (grates/mats are often non-colliding overlays above the collision floor; ctx.floorY skips them)
local Players=game:GetService('Players')
local function surfY(ctx,pos)
	local ex={};for _,p in Players:GetPlayers() do if p.Character then table.insert(ex,p.Character) end end
	local rp=RaycastParams.new();rp.FilterType=Enum.RaycastFilterType.Exclude
	for _=1,4 do
		rp.FilterDescendantsInstances=ex
		local h=workspace:Raycast(pos+Vector3.new(0,3,0),Vector3.new(0,-30,0),rp);if not h then return nil end
		if h.Instance.Transparency<.95 then return h.Position.Y end
		table.insert(ex,h.Instance)
	end
end
local function look()local c=workspace.CurrentCamera;return c and flat(c.CFrame.LookVector) or Vector3.zAxis end
local function flatFloor(ctx,pos,dir,len)
	local y0=surfY(ctx,pos);if not y0 then return nil end
	for k=1,3 do local y=surfY(ctx,pos+dir*(len*k/3));if not y or math.abs(y-y0)>.12 then return nil end end
	return y0
end
function B.canRun(ctx)
	if ctx.stage()=='Lift' or not ctx.free() then return false end
	local r=ctx.root();if not r then return false end
	local L,d=lamp(ctx);if not L then return false end
	local toL=flat(L.Position-r.Position);if toL.Magnitude<.5 then return false end
	local lv=look();local dot=lv.Unit:Dot(toL.Unit)
	local v=ctx.variant
	if v=='a' then if not(dot>.5 and d>3) then return false end
	elseif v=='b' then if dot>-.2 then return false end end
	local dir=(v=='a') and toL.Unit or -toL.Unit
	return flatFloor(ctx,r.Position,dir,7)~=nil
end

function B.run(ctx,variant)
	local r=ctx.root();local L=lamp(ctx);if not r or not L then return false end
	if not ctx.claim() then return false end
	local parts={}
	for i,pc in PIECES do
		local p=ctx.part({Name='F3Shadow'..i,Color=Color3.new(0,0,0),Material=Enum.Material.SmoothPlastic,Transparency=1,Size=Vector3.new(pc[3],.04,1),Parent=workspace})
		local m=Instance.new('SpecialMesh');m.MeshType=Enum.MeshType.Sphere;m.Parent=p
		parts[i]=p
	end
	local hist={};local alpha=0;local mode='follow';local stayAt,stayY=nil,nil;local t0=os.clock();local seen=false;local away=nil
	local function draw(P,dir,len,a)
		local side=dir:Cross(Vector3.yAxis)
		for i,pc in PIECES do
			local p=parts[i];local c=P+dir*(len*pc[1])+side*pc[2]
			p.Size=Vector3.new(pc[3],.04,math.max(.3,len*pc[4]))
			p.CFrame=CFrame.lookAt(c,c+dir)
			p.Transparency=1-(.5*a)
		end
	end
	local restore,over=ctx.guard(function()RunService:UnbindFromRenderStep('F3E_Shadow');for _,p in parts do if p.Parent then p.Transparency=1 end end end)
	local endAt=nil
	RunService:BindToRenderStep('F3E_Shadow',Enum.RenderPriority.Camera.Value+3,function(dt)
		local rr=ctx.root();if not rr or not L.Parent then endAt=endAt or os.clock() return end
		local now=os.clock()
		table.insert(hist,{now,rr.Position});while #hist>2 and now-hist[1][1]>1.2 do table.remove(hist,1) end
		local pos=rr.Position
		if variant=='b' then for _,h in hist do if now-h[1]<=.8 then pos=h[2];break end end end
		local toL=flat(L.Position-pos);local dist=toL.Magnitude
		if mode=='follow' and dist>LAMP_R+2 then
			if variant=='c' and alpha>.5 then mode='stay';stayAt=hist[#hist] and (hist[#hist][2]) or pos;stayAt=stayAt-flat(rr.AssemblyLinearVelocity)*.35 else endAt=endAt or now end
		end
		if mode=='stay' then pos=stayAt end
		local P=Vector3.new(pos.X,0,pos.Z)
		local y=surfY(ctx,Vector3.new(pos.X,rr.Position.Y,pos.Z));if mode=='stay' then stayY=stayY or y;y=stayY end
		if not y then endAt=endAt or now;return end
		local dir
		if mode=='stay' then dir=flat(rr.Position-pos);dir=dir.Magnitude>.1 and dir.Unit or -toL.Unit -- lies toward you
		elseif variant=='a' then dir=toL.Magnitude>.1 and toL.Unit or look().Unit
		else dir=toL.Magnitude>.1 and -toL.Unit or -look().Unit end
		local h=math.max(3,L.Position.Y-y)
		local len=math.clamp(5.2*(1+math.max(0,dist-1)/h*.5),4.5,7.5)
		-- (Dec 20 f3list) never past an edge (it hung off the scaffold): the tip must lie on the same floor; else it shortens, else it fades
		do local fit=nil
			for _,f in {1,.8,.6} do local tip=Vector3.new(P.X,y,P.Z)+dir*(len*f*.95);local ty=surfY(ctx,Vector3.new(tip.X,y+3,tip.Z));if ty and math.abs(ty-y)<=.12 then fit=f;break end end
			if fit then len*=fit else endAt=endAt or now end
		end
		-- c: once it stays, it ends when you have looked at it and then away for 1.2 s
		if mode=='stay' then
			local c=P+Vector3.new(0,y,0)+dir*(len*.5)
			if ctx.lookingAt(c,.75) then seen=true;away=nil elseif seen then away=away or now;if now-away>1.2 then endAt=endAt or now end end
		end
		if endAt or now-t0>16 then alpha=math.max(0,alpha-dt/.8) else alpha=math.min(1,alpha+dt/.8) end
		draw(Vector3.new(P.X,y+.025,P.Z),dir,len,alpha)
	end)
	while not over() and ctx.alive() and not ctx.busy() do
		if (endAt or os.clock()-t0>16) and alpha<=0 then break end
		task.wait(.1)
	end
	restore();return true
end
function B.cleanup(ctx)pcall(function()RunService:UnbindFromRenderStep('F3E_Shadow')end) end
return B
