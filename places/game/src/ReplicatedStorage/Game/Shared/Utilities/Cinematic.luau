--!nonstrict
-- R43: short camera cuts for every floor. Server: Cinematic.Play(floorModel, id) stamps CineId/CineAt on the
-- floor. Every client then plays the same shots in sync from that server time (late joiners join mid-shot,
-- anyone arriving after it ended skips it). The definitions live in Config.Cinematics[EncounterId][id].
--
-- A cut: fade to black, the shots (each a camera move between two marker parts), fade to black, your own eyes.
-- While it plays EHCinematic is set, so InputController locks movement and HudReveal hides the HUD.
-- Afterwards the view returns facing where it faced before (ControlLock.returnRot).
--
-- Shot fields (Config.Cinematics):
--   from, to   Ref names of camera marker parts (their CFrame is the camera pose; LookVector = where it looks)
--   lookAt     optional Ref name to keep the camera aimed at (overrides the markers' facing)
--   dur        seconds          ease  'Linear' | 'Sine' (default) | 'Quad'      fov  number or {from, to}
--   shake      studs of camera shake (default 0)        caption  text shown low on screen for this shot
--   sound      {id=, volume=, speed=} played when the shot starts
-- Cut fields: shots = {...}, letterbox = true/false (default true), fade = seconds (default .35).
local RunService=game:GetService('RunService')
local Players=game:GetService('Players')
local TweenService=game:GetService('TweenService')
local SoundService=game:GetService('SoundService')
local M={}
M.LEAD=.6 -- seconds between the server's call and the first frame (time for the stamp to replicate)

local function config()
	local ok,c=pcall(function()return require(game.ReplicatedStorage.Game.Shared.Config.Cinematics)end)
	return ok and c or {}
end

-- total length of a cut in seconds, fades included
function M.Length(def)
	local t=0;for _,s in def.shots do t+=s.dur or 3 end
	return t+2*(def.fade or .35)
end

-- server
function M.Play(model,id,lead)
	model:SetAttribute('CineId',id)
	model:SetAttribute('CineAt',workspace:GetServerTimeNow()+(lead or M.LEAD))
end

------------------------------------------------------------------------------------------- client
local Refs
local function find(floor,name)
	if type(name)~='string' then return nil end
	Refs=Refs or require(script.Parent.FloorRefs)
	local r=Refs.Find(floor,name)
	if r then return r end
	-- (Nov 29) any named part or model in the floor (a model stands for its bounding-box centre)
	local d=floor:FindFirstChild(name,true)
	if d and d:IsA('Model') then local cf=d:GetBoundingBox();return {CFrame=cf,Position=cf.Position} end
	return d
end
local function vec(t) return t and Vector3.new(t[1] or 0,t[2] or 0,t[3] or 0) or Vector3.zero end
local function lerp(a,b,k) return a+(b-a)*k end
local EASE={
	Linear=function(u)return u end,
	Sine=function(u)return .5-.5*math.cos(math.pi*u) end,
	Quad=function(u)return u<.5 and 2*u*u or 1-(-2*u+2)^2/2 end,
}
local playing=false

-- (Nov 21 d) the Cinematic ScreenGui ignores every safe-area inset (ScreenInsets None) and its bars/black overhang
-- the edges by a few pixels, so they cover the whole screen on phones (notch/rounded corners) and on PC
local function ui(player)
	local pg=player:FindFirstChild('PlayerGui')
	local gui=pg and pg:FindFirstChild('Cinematic')
	if not gui then return nil end
	return {gui=gui,black=gui:FindFirstChild('Black'),top=gui:FindFirstChild('BarTop'),bottom=gui:FindFirstChild('BarBottom'),caption=gui:FindFirstChild('Caption')}
end
local function tween(obj,t,props)
	if not obj then return end
	local tw=TweenService:Create(obj,TweenInfo.new(t,Enum.EasingStyle.Quart,Enum.EasingDirection.InOut),props);tw:Play();return tw
end

local function play(floor,def,at)
	if playing then return end
	local player=Players.LocalPlayer;local cam=workspace.CurrentCamera
	if not cam or not def or not def.shots or #def.shots==0 then return end
	local fade=def.fade or .35
	local total=M.Length(def)
	if workspace:GetServerTimeNow()>at+total-fade then return end -- already over
	-- resolve every shot first; a cut with a missing marker is skipped rather than played wrong
	local shots,t={},fade
	for _,s in def.shots do
		if s.orbit or s.anchor then
			-- (Nov 29) a shot round / relative to a part or model: no markers needed
			local an=find(floor,s.orbit or s.anchor)
			if not an then warn('[ElevatorHorror] cinematic anchor missing: '..tostring(s.orbit or s.anchor));return end
			table.insert(shots,{anchor=an.Position,t0=t,t1=t+(s.dur or 3),def=s})
		else
			local a,b=find(floor,s.from),find(floor,s.to or s.from)
			if not a or not b then warn('[ElevatorHorror] cinematic shot marker missing: '..tostring(s.from)..' / '..tostring(s.to));return end
			table.insert(shots,{a=a.CFrame,b=b.CFrame,look=find(floor,s.lookAt),t0=t,t1=t+(s.dur or 3),def=s})
		end
		t+=s.dur or 3
	end
	playing=true
	local u=ui(player)
	if u and u.gui then u.gui.Enabled=true end
	local Lock=require(script.Parent.ControlLock)
	local back=cam.CFrame.Rotation
	player:SetAttribute('EHCinematic',true)
	if u then
		if u.black then u.black.BackgroundTransparency=1;tween(u.black,fade,{BackgroundTransparency=0}) end
	end
	local function wait(to) local d=at+to-workspace:GetServerTimeNow();if d>0 then task.wait(d) end end
	wait(fade)
	pcall(function()player:RequestStreamAroundAsync(shots[1].a.Position,2)end)
	local fov0=cam.FieldOfView
	cam.CameraType=Enum.CameraType.Scriptable
	-- (Nov 29, Ryan: 'the reactor scene... it should have camera movement, AMAZING COLORING') a cut can carry its own
	-- grade: keyframes {t, sat, con, bri, tint, bloom} over the cut's time (from the first shot), plus depth of field
	local fx={}
	if def.grade then
		local Lighting=game:GetService('Lighting')
		fx.cc=Instance.new('ColorCorrectionEffect');fx.cc.Name='CineGrade';fx.cc.Parent=Lighting
		fx.bloom=Instance.new('BloomEffect');fx.bloom.Name='CineBloom';fx.bloom.Threshold=.82;fx.bloom.Size=28;fx.bloom.Intensity=0;fx.bloom.Parent=Lighting
		if def.dof then fx.dof=Instance.new('DepthOfFieldEffect');fx.dof.Name='CineDoF';fx.dof.FarIntensity=def.dof.far or .3;fx.dof.NearIntensity=def.dof.near or .15;fx.dof.InFocusRadius=def.dof.radius or 8;fx.dof.Parent=Lighting;fx.focus=find(floor,def.dof.focus) end
	end
	local function gradeAt(tt)
		local g=def.grade;local a,b=g[1],g[#g]
		for i=1,#g-1 do if tt>=g[i].t and tt<=g[i+1].t then a,b=g[i],g[i+1];break end end
		if tt<g[1].t then a,b=g[1],g[1] elseif tt>g[#g].t then a,b=g[#g],g[#g] end
		local k=b.t>a.t and math.clamp((tt-a.t)/(b.t-a.t),0,1) or 0;k=k*k*(3-2*k)
		local ta,tb=a.tint or {255,255,255},b.tint or {255,255,255}
		return lerp(a.sat or 0,b.sat or 0,k),lerp(a.con or 0,b.con or 0,k),lerp(a.bri or 0,b.bri or 0,k),Color3.fromRGB(lerp(ta[1],tb[1],k),lerp(ta[2],tb[2],k),lerp(ta[3],tb[3],k)),lerp(a.bloom or 0,b.bloom or 0,k)
	end
	-- (R50, Floor 1 endings) a shot can carry its own sky: the town at dawn is shown under these Lighting values,
	-- put back the moment the shot (or the cut) ends. sky = {clock, fogStart, fogEnd, fogColor, ambient, outdoor,
	-- brightness, exposure}, colours as {r,g,b}. Written every frame, so nothing else's lighting fights it.
	local Lighting=game:GetService('Lighting')
	local skySave
	local function applySky(sky)
		if sky then
			if not skySave then
				skySave={}
				for _,k in {'ClockTime','FogStart','FogEnd','FogColor','Ambient','OutdoorAmbient','Brightness','ExposureCompensation'} do skySave[k]=Lighting[k] end
			end
			local function c3(rgb,dflt) return rgb and Color3.fromRGB(rgb[1],rgb[2],rgb[3]) or dflt end
			Lighting.ClockTime=sky.clock or skySave.ClockTime;Lighting.FogStart=sky.fogStart or skySave.FogStart;Lighting.FogEnd=sky.fogEnd or skySave.FogEnd
			Lighting.FogColor=c3(sky.fogColor,skySave.FogColor);Lighting.Ambient=c3(sky.ambient,skySave.Ambient);Lighting.OutdoorAmbient=c3(sky.outdoor,skySave.OutdoorAmbient)
			Lighting.Brightness=sky.brightness or skySave.Brightness;Lighting.ExposureCompensation=sky.exposure or skySave.ExposureCompensation
		elseif skySave then
			for k,v in skySave do (Lighting::any)[k]=v end
			skySave=nil
		end
	end
	local started={}
	local name='BlackwaterCinematic'
	-- (R54) read the server's clock once: it is corrected in small steps, and read every frame those steps hitch the camera
	local clock0=os.clock()-(workspace:GetServerTimeNow()-at)
	RunService:BindToRenderStep(name,Enum.RenderPriority.Camera.Value+4,function()
		local now=os.clock()-clock0
		local s=shots[#shots]
		for _,x in shots do if now<x.t1 then s=x;break end end
		local d=s.def
		if not started[s] then
			started[s]=true
			if d.sound and d.sound.id then
				local snd=Instance.new('Sound');snd.SoundId=d.sound.id;snd.Volume=d.sound.volume or .5;snd.PlaybackSpeed=d.sound.speed or 1
				snd.Parent=SoundService;snd:Play();task.delay(math.max(3,(d.dur or 3)+2),function()snd:Destroy()end)
			end
			if u and u.caption then
				u.caption.Text=d.caption or '';u.caption.TextTransparency=1
				if d.caption then tween(u.caption,.6,{TextTransparency=0});task.delay(math.max(.8,(d.dur or 3)-1),function()tween(u.caption,.6,{TextTransparency=1})end) end
			end
		end
		local k=math.clamp((now-s.t0)/(s.t1-s.t0),0,1);k=(EASE[d.ease or 'Sine'] or EASE.Sine)(k)
		local cf
		if s.anchor and d.orbit then
			-- round the anchor: angle (deg), radius and height (y offset) all travel through the shot
			local an=math.rad(lerp(d.angle[1],d.angle[2],k));local r=lerp(d.radius[1],d.radius[2],k);local h=lerp(d.height[1],d.height[2],k)
			local p=s.anchor+Vector3.new(math.cos(an)*r,h,math.sin(an)*r)
			local lk=s.anchor+vec(d.lookOff)+Vector3.new(0,d.lookRise and lerp(0,d.lookRise,k) or 0,0)
			cf=CFrame.lookAt(p,lk)
			if d.roll then cf*=CFrame.Angles(0,0,math.rad(lerp(d.roll[1],d.roll[2],k))) end
		elseif s.anchor then
			local p=s.anchor+vec(d.fromOff):Lerp(vec(d.toOff),k)
			cf=CFrame.lookAt(p,s.anchor+vec(d.lookOff))
		else
			cf=s.a:Lerp(s.b,k)
			if s.look then cf=CFrame.lookAt(cf.Position,s.look.Position) end
		end
		-- handheld breath on every shot of a graded cut, and the jolts (e.g. the core catching)
		if def.grade then
			local n=os.clock()
			cf*=CFrame.Angles(math.noise(n*.6,7)*.004,math.noise(n*.6,8)*.005,0)
		end
		if def.jolts then
			for _,j in def.jolts do
				local dt=now-fade-j.t
				if dt>=0 and dt<(j.len or .6) then
					local a=(j.amp or .2)*(1-dt/(j.len or .6))^2;local n=os.clock()*30
					cf*=CFrame.new(math.noise(n,4)*a,math.noise(n,5)*a,0)*CFrame.Angles(math.noise(n,6)*a*.05,0,math.noise(n,9)*a*.08)
				end
			end
		end
		if fx.cc then
			local sat,con,bri,tint,bl=gradeAt(now-fade)
			fx.cc.Saturation=sat;fx.cc.Contrast=con;fx.cc.Brightness=bri;fx.cc.TintColor=tint;fx.bloom.Intensity=bl
			if fx.dof and fx.focus then fx.dof.FocusDistance=(fx.focus.Position-cf.Position).Magnitude end
		end
		if d.shake and d.shake>0 then
			local n=os.clock()*14
			cf*=CFrame.new(math.noise(n,1)*d.shake,math.noise(n,2)*d.shake,0)*CFrame.Angles(0,0,math.noise(n,3)*d.shake*.03)
		end
		cam.CFrame=cf
		applySky(d.sky)
		local fov=d.fov
		if type(fov)=='table' then cam.FieldOfView=fov[1]+(fov[2]-fov[1])*k elseif type(fov)=='number' then cam.FieldOfView=fov else cam.FieldOfView=60 end
	end)
	if u then
		local bars=def.letterbox~=false
		if bars then tween(u.top,.6,{Size=UDim2.new(1,8,.11,2)});tween(u.bottom,.6,{Size=UDim2.new(1,8,.11,2)}) end
		if u.black then tween(u.black,fade,{BackgroundTransparency=1}) end
	end
	wait(total-fade)
	if u then
		if u.black then tween(u.black,fade,{BackgroundTransparency=0}) end
		tween(u.top,fade,{Size=UDim2.new(1,8,0,0)});tween(u.bottom,fade,{Size=UDim2.new(1,8,0,0)})
	end
	task.wait(fade)
	RunService:UnbindFromRenderStep(name)
	applySky(nil)
	for _,k in {'cc','bloom','dof'} do if fx[k] then fx[k]:Destroy() end end -- (only the effects: fx.focus is the floor's own part)
	-- (Nov 25, Ryan: 'after the core reactor cutscene it zooms into your screen a bit after') the cut used to put back
	-- the FOV from when it started - 76 if you ran in sprinting - and the motion camera then eased that down to 70:
	-- a slow zoom-in right after the cut. You are standing still when it ends: hand back the standing FOV exactly.
	local okI,IC=pcall(require,game.ReplicatedStorage.Game.Shared.Config.ImmersionConfig)
	cam.FieldOfView=okI and IC.IdleFOV or fov0
	cam.CameraType=Enum.CameraType.Custom
	-- back in your own eyes, facing the way you faced before the cut
	Lock.returnRot=back
	player:SetAttribute('EHCinematic',nil)
	task.wait(.15)
	if u then
		if u.black then tween(u.black,fade,{BackgroundTransparency=1}) end
		if u.caption then u.caption.TextTransparency=1 end
	end
	playing=false
end

local started=false
function M.Start()
	if started or not RunService:IsClient() then return end
	started=true
	local seen=setmetatable({},{__mode='k'})
	task.spawn(function()
		while true do
			local runtime=workspace:FindFirstChild('Runtime')
			local env=runtime and runtime:FindFirstChild('DescentEnvironment')
			if env then
				for _,m in env:GetChildren() do
					if not seen[m] and m:GetAttribute('EncounterId') then
						seen[m]=true
						local last
						local function check()
							local at,id=m:GetAttribute('CineAt'),m:GetAttribute('CineId')
							if type(at)~='number' or type(id)~='string' or last==at then return end
							last=at
							local defs=config()[m:GetAttribute('EncounterId')]
							local def=defs and defs[id]
							if def then task.spawn(play,m,def,at) end
						end
						m:GetAttributeChangedSignal('CineAt'):Connect(check)
						check()
					end
				end
			end
			task.wait(.5)
		end
	end)
end

return M
