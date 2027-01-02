--!nonstrict
-- MARTY'S CATCH, Floor 4 (Dec 22 m, Ryan: 'when he catches you it doesn't look scary at all. I need him to ROAR and do
-- something people would actually scream at'). Client only, the caught player's own screen. Utilities.MartyDeathCut plays
-- it on Floor 4; every other floor keeps the older cut. The total length and the moment control returns are the older
-- cut's (LEN 4.5 = the server's KILL_SECONDS). NO GORE: nothing touches you, he just takes you into the dark.
--   0.00  he has you: one dull hit, then every sound in the game stops dead; your view is wrenched round to him
--   0.22  the room has gone out. Nothing left but black
--   0.24  his face, far too close, lit from under, smiling. He doesn't move. His eyes are on you
--   0.35  his head begins to lean over, the smile widens
--   roar-0.46  CRACK: the head drops the rest of the way over, past where a neck stops. Then dead still
--   roar-0.14  a sip of breath
--   roar  (1.30 / 1.48 / 1.66; a later catch can also be .98) the jaw drops, the head whips up and forward on a stretched neck and he ROARS into the lens
--   roar+0.35  the light dies on him, shadow pours up over his face, the shake builds again
--   roar+1.12  his open mouth comes over you
--   roar+1.32  hard cut: black, silence
--   +0.60  one breath, at one ear          4.50  you hit the floor (the server's drop)
--   then   the black STAYS until the server has decided and the screen that belongs there is ready under it (the death
--          screen / the EXTRA LIFE card / your view from the floor), and lifts straight into it (REVEAL). From the grab to
--          that moment the room is never seen again, whatever happens on the way (see the black part of step)
-- The room is left behind on the first black (nobody can see it change): he and the camera stand in a small black box
-- far above the floor, so no wall, locker or crewmate behind you can ever be in the shot or cut through it.
-- Every value is a function of the scene time alone (no springs, no per-frame randomness), so it plays the same at any
-- frame rate. Three things change from catch to catch: the side he leans, how long he is still, which voice leads.
local RS=game:GetService('ReplicatedStorage')
local RunService=game:GetService('RunService')
local Players=game:GetService('Players')
local Lighting=game:GetService('Lighting')
local SoundService=game:GetService('SoundService')
local Rig=require(RS.Game.Shared.Utilities.MartyRig)
local Anim=require(RS.Game.Shared.Utilities.MartyAnim)
local Fear=require(RS.Game.Shared.Utilities.MartyFear)
local Poses=require(RS.Game.Shared.Config.MartyF4Poses)

local LEN=4.5            -- = GameServer.Floors.MartyFloor4 KILL_SECONDS
local T_DARK=.55         -- (R112) his hold becomes the first frame of the scene, the room has gone, and everything moves to the box
local ROAR_AT={.98,1.30,1.48,1.66} -- (the first is only used when he has already caught you once)
local ROAR_LEN=1.32
local CRACK=.46          -- seconds before the roar
local STAGE_UP=700       -- studs above the catch
local LOUD=1             -- master level of the whole cut
local REVEAL=.35         -- the fade from black into the right screen
local PATIENCE=5         -- seconds past the server's drop the black waits for an answer before it lets go anyway

local Catch={}
local d=math.rad
local V=Vector3.new
local function sat(u) return math.clamp(u,0,1) end
local function smooth(u) u=sat(u);return u*u*(3-2*u) end
local function smoother(u) u=sat(u);return u*u*u*(u*(u*6-15)+10) end
local function mix(a,b,u) return a+(b-a)*u end
local function n2(t,s) return math.clamp(math.noise(t*8,s)*1.5+math.noise(t*17,s+30)*.7,-1,1) end

-- where a bone is right now, worked out along its parents (R112: the engine's own answer can be a frame late, and on the frame we move him that shows)
local function at(b)
	local cf=b.CFrame*b.Transform;local p=b.Parent
	while p and p:IsA('Bone') do cf=p.CFrame*p.Transform*cf;p=p.Parent end
	return p.CFrame*cf
end
------------------------------------------------------------------ him, in the box
local FACE={Jaw='jaw',LowerTeeth='jaw',LowerLipL='lowlip',LowerLipR='lowlip',UpperLipL='lip',UpperLipR='lip',
	LipCornerL='lip',LipCornerR='lip',UpperTeeth='lip',CheekL='cheek',CheekR='cheek',NoseL='cheek',NoseR='cheek',
	BrowInnerL='brow',BrowInnerR='brow',BrowOuterL='brow',BrowOuterR='brow',LidUpperL='lid',LidUpperR='lid',LidLowerL='lid',LidLowerR='lid'}
local ID=CFrame.identity

-- Catch.Scene(feet, var): builds him standing at feet. var = {side=1 or -1, roar=seconds, lead=1..3}
function Catch.Scene(feet,var)
	local rig=Rig.Build(feet,Poses.Poses);if not rig then return nil end
	if not (rig.fp and rig.fp.poses.roar and rig.fp.poses.grin and rig.tf.Stand) then rig.model:Destroy();return nil end
	local S={rig=rig,feet=feet,var=var,T_ROAR=var.roar,T_BLACK=var.roar+(var.rl or ROAR_LEN),RL=var.rl or ROAR_LEN,GROW=var.rl and .7 or .12,DARK=var.dark or T_DARK,LEN=var.len or LEN}
	rig.model.Name='MartyDeathCut_' -- (the floor's own code leaves this name alone)
	-- (his lash cards tear into loose black flecks this close, once his brows and lids move)
	local cards=rig.model:FindFirstChild('FaceCards');if cards then cards.Transparency=1 end
	S.body={};for _,n in {'Skin','Outfit'} do local p=rig.model:FindFirstChild(n);local s=p and p:FindFirstChildOfClass('SurfaceAppearance');if s then S.body[s]=s.Color end end
	-- where his eyes and mouth are on his head at rest
	local hr=rig.bones.Head.WorldCFrame
	local function onHead(a,b) return hr:PointToObjectSpace((rig.bones[a].WorldPosition+rig.bones[b].WorldPosition)/2) end
	S.eyeL=onHead('EyeL','EyeR')
	S.mouthL=onHead('LipCornerL','LipCornerR')
	S.eyeFwd={};for _,n in {'EyeL','EyeR'} do S.eyeFwd[n]=rig.bones[n].WorldCFrame:VectorToObjectSpace(feet.LookVector) end
	local box=Instance.new('Model');box.Name='MartyDeathCut_Box';S.box=box
	local function part(size,cf,tr)
		local p=Instance.new('Part');p.Anchored=true;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false;p.CastShadow=tr==0
		p.Material=Enum.Material.SmoothPlastic;p.Color=Color3.new(0,0,0);p.Transparency=tr;p.Size=size;p.CFrame=cf;p.Parent=box
		return p
	end
	local anchor=part(V(.2,.2,.2),feet*CFrame.new(0,6,0),1)
	local function light(name,color,range)
		local at=Instance.new('Attachment');at.Name=name;at.Parent=anchor
		local l=Instance.new('PointLight');l.Color=color;l.Range=range;l.Brightness=0;l.Shadows=false;l.Parent=at
		return at,l
	end
	S.keyAt,S.key=light('Key',Color3.fromRGB(226,224,212),5)
	S.key.Shadows=false -- (R110, Ryan: 'the pixelated shadow that sometimes appears when Marty scares you') this lamp is half a stud from his face: its shadow map was a grid of squares on it
	S.rimAt,S.rim=light('Rim',Color3.fromRGB(150,166,176),5)
	-- the dark at the back of his mouth, riding the jaw, so nothing behind it shows between the teeth
	S.floor=part(V(.25,.32,.06),feet,0);S.floor.Name='MouthFloor';S.floor.CastShadow=false;S.floor.Material=Enum.Material.Neon -- (R112: black that no lamp can light; it showed as a grey plate between his teeth)
	S.floorL=rig.bones.Jaw.WorldCFrame:ToObjectSpace(feet*CFrame.new(0,6.64,-.45))
	-- the shadow that pours up off him
	local src=part(V(1.5,.3,.3),feet*CFrame.new(0,5.6,-.6),1);S.src=src
	local e=Instance.new('ParticleEmitter');e.Name='Bleed';e.Texture='rbxasset://textures/particles/smoke_main.dds'
	e.Color=ColorSequence.new(Color3.new(0,0,0));e.LightEmission=0;e.LightInfluence=0;e.Enabled=false;e.Rate=24
	e.Shape=Enum.ParticleEmitterShape.Box;e.ShapeStyle=Enum.ParticleEmitterShapeStyle.Volume;e.EmissionDirection=Enum.NormalId.Top
	e.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.35),NumberSequenceKeypoint.new(1,1.1)})
	e.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.25,.35),NumberSequenceKeypoint.new(1,1)})
	e.Lifetime=NumberRange.new(.35,.6);e.Speed=NumberRange.new(1.6,2.8);e.SpreadAngle=Vector2.new(24,24)
	e.Rotation=NumberRange.new(0,360);e.RotSpeed=NumberRange.new(-70,70);e.Drag=1;e.Parent=src
	S.bleed=e
	S.piv=feet:Inverse()*rig.model:GetPivot()
	function S.Place(f) rig.model:PivotTo(f*S.piv);S.feet=f;anchor.CFrame=f*CFrame.new(0,6,0) end
	-- up into the box: he, the lights and six black walls, at f
	function S.Enter(f)
		S.Place(f)
		local c=f*CFrame.new(0,5,-1)
		for _,a in {V(1,0,0),V(0,1,0),V(0,0,1)} do for _,s in {-1,1} do part(V(14,14,14)-a*13,c*CFrame.new(a*s*7),0) end end
	end
	return setmetatable(S,{__index=Catch})
end

-- his face at scene time: the smile (grin), then the roar, each face group on its own Blender curve (the jaw first)
function Catch:_face(grin,st,strain)
	local rig=self.rig;local fp=rig.fp;local w=Anim.ScreamWeights(math.min(st,.9))
	local head=at(rig.bones.Head)
	local world={};local F=fp.poses
	for _,n in fp.order do
		local c=fp.rest[n];local g=FACE[n]
		local k=g and sat((w[g] or 0)/1.07) or 0
		if g=='jaw' or g=='lowlip' then k=math.min(k*(1+strain),1.06) end
		if F.stare[n] then c=c*ID:Lerp(F.stare[n],sat(1-k)) end
		if F.grin[n] and grin>0 then c=c*ID:Lerp(F.grin[n],sat(grin)*sat(1-k)) end
		if F.roar[n] and k>0 then c=c*ID:Lerp(F.roar[n],k) end
		local want=head*c;local b=rig.bones[n];local par=b.Parent
		local pw=(par and par:IsA('Bone')) and (world[par.Name] or at(par)) or par.CFrame
		if n=='LowerTeeth' and k>0 then want=want+(head.LookVector*.01-head.UpVector*.03)*k end -- (down onto the lip: no gap in front of them)
		b.Transform=(pw*b.CFrame):Inverse()*want;world[n]=want
	end
	self.floor.CFrame=world.Jaw*self.floorL;self.floor.Transparency=st>0 and 0 or 1
	-- the dark takes his body as he roars, only the face is left (it also hides the top edge of his neck skin, which would
	-- show inside a mouth this wide, and the name patch on his shirt)
	local dk=smooth((st-.01)/.14);for s,c in self.body do s.Color=c:Lerp(Color3.new(0,0,0),dk) end
end
-- both eyes on the lens, whatever his head does (never more than the lids allow)
function Catch:_eyes(eye)
	for n,fwd in self.eyeFwd do
		local b=self.rig.bones[n];b.Transform=ID
		local cf=at(b)
		local to=cf:VectorToObjectSpace((eye-cf.Position).Unit)
		local ax=fwd:Cross(to);local ang=math.asin(math.clamp(ax.Magnitude,0,1))
		if ang>.001 then b.Transform=CFrame.fromAxisAngle(ax.Unit,math.min(ang,d(13))) end
	end
end

-- pose him and return the shot at t: camera CFrame, FOV, state. aspect = viewport width / height; calm = shake scale
function Catch:At(t,aspect,calm)
	local rig,feet,side=self.rig,self.feet,self.var.side
	local st=t-self.T_ROAR
	local tc=self.T_ROAR-CRACK
	calm=calm or 1
	-- how far into it he is, and the surge over the lens at the very end
	local go1=smoother(st/.15);local go=go1+.08*math.sin(math.pi*sat((st-.1)/.24)) -- (go: with one small overshoot)
	local surge=smoother((st-(self.RL-.2))/.2)
	-- the shake: a full hit, down to a rumble, up again to the end
	local tr=st<=0 and 0 or go1*(.34+.66*math.exp(-st*3.2)+.42*smooth((st-.7)/.55))
	-- body: bent down to you; the chest drives in on the roar
	for n,cf in rig.tf.Stand do rig.bones[n].Transform=cf end
	local breath=smooth((st+.14)/.12)*(1-go1)
	Rig.Nudge(rig,'UpperTorso',Rig.Rot(rig,'UpperTorso','X',d(-14+4*breath-7*go+n2(t,3)*1.2*tr)))
	-- head: a slow lean, then the crack takes it to 50 degrees in a tenth of a second; the roar whips it up straight
	local lean=9*smooth((t-.35)/math.max(.3,tc-.35))
	local crack=smoother((t-tc)/.13)
	local settle=3*smooth((t-tc-.1)/.25)
	local roll=(lean+38*crack+settle)*(1-go1)-7*go
	local pitch=mix(17,29,go)-2.5*breath+n2(t,7)*2.2*tr
	local yaw=n2(t,11)*2.6*tr-3*side*crack*(1-go1)
	local neck=.36*go+.05*crack*(1-go1)+.12*surge
	local hb=rig.bones.Head;local ax=rig.axes.Head
	hb.Transform=hb.Transform*CFrame.new(-ax.Z*neck+ax.Y*(.1*go+.06*crack*(1-go1)))
		*Rig.Rot(rig,'Head','Z',d(side*roll+n2(t,15)*3*tr))*Rig.Rot(rig,'Head','Y',d(yaw))*Rig.Rot(rig,'Head','X',d(pitch))
	self:_face(.55+.45*smooth((t-.4)/math.max(.3,tc-.4)),st,.06*n2(t,19)*tr+.06*surge)
	-- the lens
	local H=at(hb)
	local eyes,mouth=H*self.eyeL,H*self.mouthL
	local out,up,right=feet.LookVector,feet.UpVector,feet.RightVector
	local mid=eyes:Lerp(mouth,mix(.42,.5,go1)+.28*surge)-up*(.1*go1)
	local fov=mix(mix(58,54,smooth(t/self.T_ROAR)),77,go1)-9*smooth((st-.15)/.9)*go1
	local tan=math.tan(d(fov)/2)
	-- fill: how much of the picture his face takes (its height on a wide screen, its width on an upright one)
	local fill=mix(mix(.86,1.06,smooth((t-self.DARK)/(self.T_ROAR-self.DARK))),1.36,go1)+self.GROW*smooth(st/self.RL)
	local faceH,faceW=mix(1.1,1.42,go1),.92
	local dist=math.max(faceH/(2*tan*fill),faceW/(2*tan*aspect*fill*1.08))
	dist=math.max(mix(dist,.56,surge),.56)
	local eye=mid+out*dist-up*((.2+.1*go1)*dist)+right*(side*.1*dist)
	local a=tr*tr*calm
	local cf=CFrame.lookAt(eye,mid,up)*CFrame.Angles(d(3.2)*n2(t*.8,21)*a,d(3.2)*n2(t*.8,22)*a,d(5)*n2(t*.6,23)*a-d(side*5*crack*(1-go1)))
	self:_eyes(eye)
	-- light: from under his chin; it flares as he opens up, then dies on him
	local come=self.flow and smooth(t/(self.DARK*.6)) or smooth((t-self.DARK-.02)/.12) -- (R112: lit from the moment he has you, so the scene opens on his face, not on black)
	local die=1-.5*smooth((st-.3)/.8)
	self.keyAt.WorldPosition=mid+out*mix(.62,.6,go1)-up*mix(.8,.85,go1)+right*(side*mix(.95,.3,go1))
	self.key.Brightness=come*mix(1.2,2.8,go1)*die -- (judged in Play: the floor's own grade darkens it)
	self.rimAt.WorldPosition=mid-out*.9+up*.75-right*(side*1.05)
	self.rim.Brightness=come*mix(.6,1,go1)*(1-.5*smooth((st-.3)/.8))
	self.src.CFrame=CFrame.new(mouth-up*.55+out*.1)*feet.Rotation
	self.bleed.Enabled=st>.12 and t<self.T_BLACK
	Rig.Eyes(rig,0)
	return cf,fov,{st=st,tr=tr,go=go1,surge=surge,die=die,dist=dist}
end
function Catch:Destroy() if self.rig then self.rig.model:Destroy();self.rig=nil end;self.box:Destroy() end

------------------------------------------------------------------ sound
-- everything of ours goes through one bus with a limiter, so the layers can stack without clipping
local P=Fear.POOLS
-- Dec 23 catch only. The shared pools for the rest of the plant change independently.
local catchMix={kill={'rbxassetid://9125474863','rbxassetid://9125474518','rbxassetid://9113985971'},
yell={'rbxassetid://9125652949','rbxassetid://9125652666','rbxassetid://9125652443'},
growl={'rbxassetid://9113973119','rbxassetid://9113971433'},
roar={'rbxassetid://9113985596'},
whomp={'rbxassetid://9119872797','rbxassetid://9119874551'},
metal={'rbxassetid://9120188288','rbxassetid://9116887596','rbxassetid://9114204396'},}
local Noise=require(script.Parent.MartyNoise)
local function newBus()
	local g=Instance.new('SoundGroup');g.Name='MartyCatchBus';g.Volume=LOUD
	local c=Instance.new('CompressorSoundEffect');c.Threshold=-9;c.Ratio=20;c.Attack=.002;c.Release=.12;c.GainMakeup=0;c.Parent=g
	g.Parent=SoundService
	return g
end
local function play(bus,list,id,vol,speed,o)
	o=o or {}
	local s=Instance.new('Sound');s.Name='MartyCatch';s:SetAttribute('Fear',true);s.SoundId=id;s.Volume=vol;s.PlaybackSpeed=speed;s.SoundGroup=bus
	if o.dist then local q=Instance.new('DistortionSoundEffect');q.Level=o.dist;q.Priority=1;q.Parent=s end
	if o.low or o.mid or o.high then local q=Instance.new('EqualizerSoundEffect');q.LowGain=o.low or 0;q.MidGain=o.mid or 0;q.HighGain=o.high or 0;q.Parent=s end
	if o.pan then -- at one ear: it rides on the camera
		local off=V(o.pan*.8,-.05,.1);local a=Instance.new('Attachment');a.Name='MartyCatchEar';a.Parent=workspace.Terrain
		a.WorldPosition=workspace.CurrentCamera.CFrame*off;s.RollOffMode=Enum.RollOffMode.InverseTapered;s.RollOffMinDistance=2;s.RollOffMaxDistance=30;s.Parent=a
		table.insert(list,{s=s,a=a,off=off})
	else s.Parent=SoundService;table.insert(list,{s=s}) end
	if o.from then s.TimePosition=o.from end
	s:Play()
	if o.from then s.TimePosition=o.from end -- (most library takes open with silence: start on the sound itself)
	if o.len then local out=math.min(.3,o.len*.4);task.delay(o.len-out,function() Noise.FadeOut(s,out) end) end -- (R111: down to nothing, never cut)
	return s
end
local function stopAll(list,t)
	t=t or .4
	for _,e in list do Noise.FadeOut(e.s,t);if e.a then game:GetService('Debris'):AddItem(e.a,t+.2) end end;table.clear(list)
end
-- the roar: a throat (two takes a hair apart, one in each ear, so they beat against each other), a man's voice, a low
-- body and a sub hit. lead = the one that is out in front this time
local function roarSound(bus,list,lead)
	local function lv(i) return lead==i and 1.35 or .8 end
	local p=.97+math.random()*.06
	play(bus,list,catchMix.kill[1],1.9*lv(1),.68*p,{dist=.25,low=3,from=.44})
	play(bus,list,catchMix.kill[2],1.3*lv(1),.63*p,{pan=-1,dist=.2,from=.44})
	play(bus,list,catchMix.kill[1],1.3*lv(1),.655*p,{pan=1,dist=.2,from=.46})
	play(bus,list,catchMix.yell[1],2*lv(2),.70*p,{dist=.35,low=4,high=-3})
	play(bus,list,catchMix.yell[3],1.5*lv(2),.60*p,{dist=.3,low=5,high=-4})
	play(bus,list,catchMix.roar[1],1.7*lv(3),.55*p,{low=4})
	play(bus,list,catchMix.growl[2],1.6*lv(3),.62*p,{dist=.45,low=5})
	play(bus,list,catchMix.whomp[1],2.4,.34,{low=10,mid=-6,high=-30})
	play(bus,list,catchMix.metal[2],.7,.6,{high=-4})
end
-- he empties his lungs at you as his mouth comes over the lens
local function roarSwell(bus,list)
	play(bus,list,catchMix.kill[2],2.2,.74,{dist=.35,low=3,from=.46})
	play(bus,list,catchMix.yell[2],2.2,.66,{dist=.35,low=4,high=-3})
	play(bus,list,catchMix.whomp[2],1.6,.4,{low=10,mid=-6,high=-30})
end
-- ready before he ever catches you
if RunService:IsClient() then task.spawn(function()
	local t={}
	for _,id in {catchMix.kill[1],catchMix.kill[2],catchMix.yell[1],catchMix.yell[2],catchMix.yell[3],catchMix.roar[1],catchMix.growl[2],catchMix.whomp[1],catchMix.whomp[2],catchMix.metal[2],P.thump[1],P.thump[2],P.crunch[2],P.crunch[4],P.crunch[6],P.suck[1],P.exhale[3]} do
		local s=Instance.new('Sound');s.SoundId=id;table.insert(t,s)
	end
	pcall(function() game:GetService('ContentProvider'):PreloadAsync(t) end)
	for _,s in t do s:Destroy() end
end) end

------------------------------------------------------------------ the scene, on your screen
-- (Dec 22 n) worked out from the catch's own time stamp, so the crew watching see him roar on the same beat as the one he has
local seenCatch={} -- [user id]={at,n,i,side}: his last catch of each player, counted on every screen
function Catch.Vary(uid,killAt)
	local c=seenCatch[uid];if c and c.at==killAt then return c end
	c=c or {n=0,i=0};seenCatch[uid]=c;c.n+=1;c.at=killAt
	local ms=math.floor(killAt*1000);local first=c.n>1 and 1 or 2;local span=#ROAR_AT-first+1
	local i=first+ms%span;if i==c.i then i=first+(i-first+1)%span end
	c.i=i;c.roar=ROAR_AT[i];c.side=c.side and -c.side or (ms%2==0 and 1 or -1);c.lead=ms%3+1
	return c
end
-- stood up again after a catch: the card (or the death screen) already lifts from black, so the eyelids do not open a
-- second time underneath it
local lidsOff=nil
function Catch._OneFade(player,pg)
	if lidsOff then lidsOff:Disconnect() end
	lidsOff=player:GetAttributeChangedSignal('EHReturnSerial'):Connect(function()
		lidsOff:Disconnect();lidsOff=nil
		local sp=pg and pg:FindFirstChild('SurvivalPresentation');local lids=sp and sp:FindFirstChild('Lids');if not lids then return end
		lids.Visible=false;task.delay(2.4,function() lids.Visible=true end) -- (their opening is 2.0 s)
	end)
end
-- (R109) his roar by itself, for a floor that shows the face in its own way. It dies away over the last third of a second, it is not cut
function Catch.Roar(seconds)
	local b,l=newBus(),{}
	roarSound(b,l,math.random(1,3))
	task.delay(math.max(seconds-.45,.2),function() roarSwell(b,l) end)
	task.delay(seconds,function()
		game:GetService('TweenService'):Create(b,TweenInfo.new(.35),{Volume=0}):Play()
		task.delay(.4,function() stopAll(l);game:GetService('Debris'):AddItem(b,.6) end)
	end)
end
local playing=false
local nextCatch=nil -- {killAt, feet}: caught again before the last one had ended
function Catch.Busy() return playing end

-- feet = where he stands. true = the scene has started; false = it can't be built (the caller plays the older cut)
-- (Dec 27) opts, Floor 3's own quick catch: roar, len (= the floor's KILL_SECONDS), dark (when the room goes), mono = black, white and
-- grey, from = the bones he comes from (Rig.Snapshot): he gets up off the floor in front of you and his hands take you (see lead)
function Catch.Play(killAt,feet,opts)
	if playing then if killAt~=playing then nextCatch={killAt,feet,opts} end;return true end
	if RunService:IsStudio() and workspace:GetAttribute('BWDebugWatchCatch') then return true end -- (Studio only: see a catch as a team mate does)
	local player=Players.LocalPlayer;local cam=workspace.CurrentCamera
	local char=player and player.Character
	if not (cam and char) then return false end
	-- (R109) opts.black: the floor has played its own ending in one shot and the screen is shut already. Nothing here but the dark, one breath, and the floor
	local shut=opts~=nil and opts.black==true
	if shut then opts=table.clone(opts);opts.roar,opts.rl,opts.dark=-1,.5,.01 end
	local vk=Catch.Vary(player.UserId,killAt);local var={side=vk.side,roar=opts and opts.roar or vk.roar,lead=vk.lead,len=opts and opts.len,rl=opts and opts.rl,dark=opts and opts.dark}
	local mono=opts~=nil and opts.mono==true
	local Mono=require(script.Parent.F3Mono) :: any
	local from=opts and opts.from
	-- (R112, Ryan: 'take the first frame of the black thing and make an animation to end up at that frame every time Marty catches you') no cut any more. See FLOW
	-- below. opts.source = the Marty who has you (his model, as he stands there now) or a function that gives it; opts.hand() = called once, when he has been copied:
	-- the floor's own scene lets go of him, and may give back a light part of its own that goes down with the room; opts.grey = the picture is grey already (0..1)
	local Grab=require(script.Parent.GrabCut) :: any
	local jcut=opts and opts.jcut or .15
	local ok,S=pcall(Catch.Scene,feet,var)
	if not ok or not S then warn('[MartyCatch] not built: '..tostring(S));return false end
	S.flow=not shut
	playing=killAt
	player:SetAttribute('EHCinematic',true) -- controls locked, HUD away
	player:SetAttribute('EHTorchDipAt',os.clock())
	local pg=player:FindFirstChild('PlayerGui');local g=pg and pg:FindFirstChild('MartyJumpscare')
	if g then
		g.Enabled=true;g.Black.Visible=true;g.Black.BackgroundTransparency=shut and 0 or 1;g.Flash.BackgroundTransparency=1;g.Vignette.Visible=true
		for _,e in g.Vignette:GetChildren() do if e:IsA('Frame') then e.BackgroundTransparency=1 end end
	end
	local calm=1
	do local o,p=pcall(function() return game:GetService('GuiService').ReducedMotionEnabled end);if player:GetAttribute('EHReduceMotion')==true or (o and p==true) then calm=.35 end end
	local fov0,eye0=cam.FieldOfView,cam.CFrame
	cam.CameraType=Enum.CameraType.Scriptable
	local stood=char:FindFirstChild('HumanoidRootPart') and char.HumanoidRootPart.CFrame
	-- (the news of the catch arrives a moment late: the scene starts at its first frame all the same and has caught up with
	-- the server's clock a second later, so the wrench never begins part-way round)
	local late=math.clamp(workspace:GetServerTimeNow()-killAt,0,.6)
	-- (R74, seen on video: for one frame a second Marty stood upright in front of the one who had you, because a rig that has only just
	-- arrived is drawn once in its rest pose.) He is not shown until his first pose is on him; until then the other one still is.
	local unseen,steps={},0
	for _,p in S.rig.model:GetDescendants() do if p:IsA('BasePart') or p:IsA('Decal') then unseen[p]=p.LocalTransparencyModifier;p.LocalTransparencyModifier=1 end end
	S.rig.model.Parent=workspace;S.box.Parent=workspace
	-- off your screen: you, what you hold, his other copies, every other GUI
	local hid,guisOff={},{}
	local function hide(x)
		local function one(p) if (p:IsA('BasePart') or p:IsA('Decal')) and p.LocalTransparencyModifier~=1 then if hid[p]==nil then hid[p]=p.LocalTransparencyModifier end;p.LocalTransparencyModifier=1 end end
		one(x);for _,p in x:GetDescendants() do one(p) end
	end
	local function clearView(room)
		if room then
			hide(char)
			for _,x in workspace:GetChildren() do if x:IsA('Model') and x.Name:sub(1,5)=='Marty' and x.Name:sub(1,14)~='MartyDeathCut_' then hide(x) end end
		end
		for _,x in cam:GetChildren() do if x:IsA('Model') or x:IsA('BasePart') or x:IsA('Folder') then hide(x) end end
		if pg then for _,x in pg:GetChildren() do if x:IsA('ScreenGui') and x~=g and x.Name~='HorrorFx' and x.Enabled then x.Enabled=false;guisOff[x]=true end end end
	end
	local function showAgain() for p,v in hid do if p.Parent then p.LocalTransparencyModifier=v end end;table.clear(hid) end
	local function guisBack() for x in guisOff do if x.Parent then x.Enabled=true end end;table.clear(guisOff) end
	-- the picture
	local grade=Instance.new('ColorCorrectionEffect');grade.Name='MartyDeathGrade';grade.Parent=Lighting
	local fx={};for _,x in cam:GetChildren() do if x:IsA('PostEffect') and x.Enabled then x.Enabled=false;table.insert(fx,x) end end
	local atmos,fogSave,litSave={},nil,{}
	local lit={Ambient=Color3.fromRGB(10,10,11),OutdoorAmbient=Color3.fromRGB(10,10,11),Brightness=0}
	-- k = how much of the room's light has gone (1 = the box). since = seconds in the box
	local litNow={}
	local function boxLight(k,since)
		-- (if the floor changes its own light meanwhile, that newer value is what we go down from, and what comes back)
		for n,v in lit do
			if litSave[n]==nil or Lighting[n]~=litNow[n] then litSave[n]=Lighting[n] end
			local a=litSave[n];if type(v)=='number' then Lighting[n]=mix(a,v,k) else Lighting[n]=a:Lerp(v,k) end;litNow[n]=Lighting[n]
		end
		if k<1 then return end
		if not fogSave then
			fogSave={FogStart=Lighting.FogStart,FogEnd=Lighting.FogEnd,FogColor=Lighting.FogColor}
			for _,x in Lighting:GetChildren() do if x:IsA('Atmosphere') then table.insert(atmos,x);x.Parent=nil end end
		end
		Lighting.FogColor=Color3.new(0,0,0);Lighting.FogStart=1.2;Lighting.FogEnd=S.flow and mix(60,5,smooth((since or 1)/.4)^.25) or 5
	end
	local function roomLight()
		if fogSave then for k,v in fogSave do Lighting[k]=v end;fogSave=nil end
		for k,v in litSave do if Lighting[k]==litNow[k] then Lighting[k]=v end end;table.clear(litSave);table.clear(litNow)
		for _,x in atmos do x.Parent=Lighting end;table.clear(atmos)
	end
	-- the silence: every sound in the game is shut (an equalizer on each, so nobody's volume is touched), and any that
	-- starts while he has you is born shut
	local bus,list,after,mutes,conns=newBus(),{},{},{},{}
	local hushing=true -- (R112) what is sounding now goes down in a fifth of a second, it is not switched off
	local function mute(s)
		if s:IsA('Sound') and s.Name~='MartyCatch' then
			local q=Instance.new('EqualizerSoundEffect');q.Name='MartyCatchMute';local v=hushing and 0 or -80;q.LowGain=v;q.MidGain=v;q.HighGain=v;q.Priority=100;q.Parent=s;table.insert(mutes,q)
		end
	end
	Fear.Clear()
	local okQ,all=pcall(function() return workspace:QueryDescendants('Sound') end)
	if okQ then for _,s in all do if s.IsPlaying then mute(s) end end end
	for _,s in SoundService:GetDescendants() do mute(s) end
	hushing=false
	local hushT,hushN=os.clock(),#mutes
	local function hushStep() if not hushT then return end;local u=sat((os.clock()-hushT)/.22);local v=-80*u*u;for i=1,hushN do local q=mutes[i];if q and q.Parent then q.LowGain=v;q.MidGain=v;q.HighGain=v end end;if u>=1 then hushT=nil end end
	table.insert(conns,SoundService.DescendantAdded:Connect(mute))
	table.insert(conns,workspace.Terrain.DescendantAdded:Connect(mute))
	if not shut then play(bus,list,P.whomp[2],2,.5,{low=8,high=-20});play(bus,list,P.thump[1],1.1,.8,{high=-8}) end

	local name='BlackwaterMartyCatch'
	local done,inBox=false,false
	local eat,extra,extra0=nil,nil,0 -- (Utilities.DarkClose; a light of the floor's own scene that goes down with the room)
	local blackAt,endAt,freeAt,fadeAt=nil,nil,nil,nil
	-- back to your own eyes, still under the black: control, camera and lens are home before anything is shown
	local function letGo()
		if freeAt then return end;freeAt=os.clock()
		local okI,IC=pcall(require,RS.Game.Shared.Config.ImmersionConfig)
		cam.FieldOfView=okI and IC.IdleFOV or fov0
		if player:GetAttribute('EHLifeState')~='Dead' then cam.CameraType=Enum.CameraType.Custom end
		player:SetAttribute('EHCinematic',nil)
	end
	local soundOn=false
	local function soundBack(sec) -- the world comes back up with the picture, it is not switched on
		if soundOn then return end;soundOn=true;hushT=nil
		for _,c in conns do c:Disconnect() end;table.clear(conns)
		local t0=os.clock();local c;c=RunService.Heartbeat:Connect(function()
			local u=sat((os.clock()-t0)/sec);local db=-80*(1-u)^3
			for _,q in mutes do q.LowGain=db;q.MidGain=db;q.HighGain=db end
			if u>=1 then c:Disconnect();for _,q in mutes do q:Destroy() end;table.clear(mutes) end
		end)
	end
	local function clean()
		Grab.Blur(0);if eat then eat:Done();eat=nil end;if extra then extra:Destroy();extra=nil end
		pcall(roomLight);pcall(function() if S.rig then S:Destroy() end end)
		if grade.Parent then grade:Destroy() end
		for _,x in fx do if x.Parent then x.Enabled=true end end;table.clear(fx)
		pcall(showAgain);pcall(guisBack)
	end
	local function finish(quick)
		if done then return end;done=true
		RunService:UnbindFromRenderStep(name)
		clean();stopAll(list);letGo()
		soundBack(.8)
		-- (R110) the lids are not held back any more: they are the one thing that plays when you come back (SurvivalController:_EyesOpen)
		task.delay(2,function() stopAll(after);game:GetService('Debris'):AddItem(bus,.6) end) -- (the floor hit rings out)
		if g then g.Vignette.Visible=false;if not quick then g.Black.BackgroundTransparency=1;g.Enabled=false end end
		playing=false
		local n=nextCatch;nextCatch=nil
		if n and workspace:GetServerTimeNow()-n[1]<2 then Catch.Play(n[1],n[2],n[3]) end
	end
	-- the server puts you down where his hand was: if that is inside something, back to the spot you were standing on
	local function clearSpot()
		local c=player.Character;local root=c==char and c:FindFirstChild('HumanoidRootPart')
		if not root or root.Anchored or not stood then return end
		local op=OverlapParams.new();op.FilterType=Enum.RaycastFilterType.Exclude;op.RespectCanCollide=true
		local ex={};for _,o in Players:GetPlayers() do if o.Character then table.insert(ex,o.Character) end end;op.FilterDescendantsInstances=ex
		local function free(p) return #workspace:GetPartBoundsInBox(CFrame.new(p+V(0,.3,0)),V(1.8,3.2,1.8),op)==0 end
		if not free(root.Position) and free(stood.Position) then root.AssemblyLinearVelocity=Vector3.zero;c:PivotTo(stood) end
	end
	-- is the screen that belongs here ready under the black? 'fade' = lift into it, 'cut' = it is black itself: just go
	local function ready()
		local life=player:GetAttribute('EHLifeState')
		local card=pg and pg:FindFirstChild('LifeNotice');local offer=pg and pg:FindFirstChild('ReviveOffer')
		if card and card.Enabled and card.Black.BackgroundTransparency<.02 then return 'cut' end
		if life=='Dead' then
			if player:GetAttribute('EHReviveHold') then return nil end -- (being stood up again: its own card is on the way)
			return offer and offer.Enabled and (offer.Panel.Visible or offer.Spectate.Visible) and 'fade' or nil
		end
		-- down on the floor, or let go: your own eyes, once they are where they belong
		if not freeAt then letGo();return nil end
		if os.clock()-freeAt<.12 then return nil end
		if not fadeAt then pcall(clearSpot) end
		if life=='Downed' then
			local h=player.Character and player.Character:FindFirstChildOfClass('Humanoid')
			if h and h.CameraOffset.Y>-2.35 and os.clock()-freeAt<1.4 then return nil end -- (the view is still sinking to the floor)
		elseif os.clock()-freeAt<.3 then return nil end
		return 'fade'
	end
	local fired={}
	local function once(k,fn) if not fired[k] then fired[k]=true;fn() end end
	local function vig(k) if g then for _,e in g.Vignette:GetChildren() do if e:IsA('Frame') then e.BackgroundTransparency=1-sat(k) end end end end
	local tc=S.T_ROAR-CRACK
	-- FLOW (R112). One movement from the hold you are in to the first frame of the scene. That frame is known: S:At(DARK) is his pose, his face, the lens and the
	-- lamps. So: he is copied, bone for bone, from the Marty who has you, whatever he was doing (running, kneeling at a table, in the air off a ladder). The scene is
	-- set up round HIS head, where it is. Then his body goes from that pose to the scene's first pose, your eyes go from where they were to the scene's first
	-- shot, both hands come up to either side of your face, the room's lights die and the dark closes in behind him (DarkClose). At DARK everything is already
	-- exactly what the scene opens on, so moving up into the box cannot be seen: no black frame, no smear, no cut.
	local DELAY={LowerTorso=0,UpperTorso=.06,LeftUpperArm=.05,LeftLowerArm=.07,LeftHand=.08,RightUpperArm=.03,RightLowerArm=.05,RightHand=.06,Head=.1}
	local D=S.DARK
	local hands,goal,pose0,piv0
	local function source() local s=opts and opts.source;if type(s)=='function' then local o,r=pcall(s);s=o and r or nil end;return typeof(s)=='Instance' and s.Parent and s or nil end
	-- as he is now. Asked again on the first three frames, while his copy is still unseen, so the change-over is from his very last frame
	local function copy(aspect)
		local m=source()
		local mine=S.rig.bones.Head:FindFirstAncestorWhichIsA('BasePart')
		local his=m and m:FindFirstChild(mine.Name,true)
		S.Place(feet)
		if his and his:IsA('BasePart') then
			pose0={};local hb
			for _,b in his:GetDescendants() do if b:IsA('Bone') then pose0[b.Name]=b.Transform;if b.Name=='Head' then hb=b end end end
			if not hb then pose0=nil else
				piv0=his.CFrame*(mine.CFrame:Inverse()*S.rig.model:GetPivot())
				local head=at(hb).Position
				local to=(eye0.Position-head)*V(1,0,1);local far=to.Magnitude
				local dir=far>.3 and to.Unit or feet.LookVector
				-- where his head is in the scene's first frame, seen from his feet
				S:At(D,aspect,0)
				local rel=S.feet:PointToObjectSpace(at(S.rig.bones.Head).Position)
				-- he comes at you a third of the way, your eyes do the rest
				local want=head+dir*(math.clamp(far-1.8,0,4)*.33);want=V(want.X,mix(head.Y,eye0.Position.Y+.25,.3),want.Z)
				local face=CFrame.lookAlong(V(),dir)
				goal=face+(want-face*rel)
			end
		end
		goal=goal or feet
	end
	local function flow(t,aspect)
		local u=sat(t/D)
		S.Place(goal)
		local cf,fov=S:At(t,aspect,calm)
		local hb=S.rig.bones.Head
		local rest=at(hb)*S.eyeL
		if pose0 then
			S.rig.model:PivotTo(piv0:Lerp(goal*S.piv,smoother(u/.9)))
			for n,cf0 in pose0 do local b=S.rig.bones[n];if b then b.Transform=cf0:Lerp(b.Transform,smoother((t-(DELAY[n] or .04))/(D-.12))) end end
		end
		local face=at(hb)*S.eyeL
		-- your eyes: round to him first, then in, slow and then all at once
		local pull=smoother((u-.06)/.94)
		local turn=smoother(u/.68) -- (from behind you it is half a turn: it starts slowly and ends slowly)
		local eye=eye0.Position:Lerp(cf.Position,pull)
		local look=(face-eye).Magnitude>.2 and CFrame.lookAt(eye,face).Rotation or cf.Rotation
		local rot=eye0.Rotation:Lerp(look,turn):Lerp(cf.Rotation,smooth((u-.45)/.55))
		local sh=math.sin(math.pi*u)*calm;local s=t*15;local jerk=math.exp(-t*15)*smooth(t/.03)*calm*(1-u)
		cam.CFrame=CFrame.new(eye)*rot*CFrame.Angles(d(-3*jerk+1.7*sh*math.noise(s,3)),d(1.7*sh*math.noise(s,9)),d(var.side*(7*sh+4*jerk)+2*sh*math.noise(s,15)))
		cam.FieldOfView=mix(fov0,fov,pull)
		S:_eyes(eye:Lerp(cf.Position,smooth(u)))
		-- the lamps go with his face
		S.keyAt.WorldPosition+=face-rest;S.rimAt.WorldPosition+=face-rest;S.key.Range=mix(9,5,smooth(u))
		Grab.Blur(5*math.sin(math.pi*sat((u-.25)/.7)))
		-- the room goes
		if not eat then eat=require(script.Parent.DarkClose).New(goal.LookVector) end
		eat:Step(u,face,eye)
		boxLight(smooth((u-.1)/.8)*.999)
		if extra then local l=extra:FindFirstChildWhichIsA('Light');if l then l.Brightness=extra0*(1-smooth(u/.9)) end end
		local k=smooth(u/.8)
		if mono then Mono.Set(math.max(opts.grey or 0,k),.1*(opts.grey or 0)*(1-k)) end
		grade.Saturation=mono and 0 or -.72*k;grade.Contrast=(mono and 0 or .16)*k;grade.Brightness=-.02*k;vig(.55*k)
	end
	-- both his hands, one either side of your face: up as you are pulled in, and off you again once it is dark
	local function hold(t)
		local g=smooth((t-.1)/.2)*(1-smooth((t-D-.05)/.4));if g<.001 then return end
		if not hands then hands=require(RS.Game.Shared.Utilities.F3Figure).Wrap(S.rig.bones,S.rig.model) end
		local out,right,eye=S.feet.LookVector,S.feet.RightVector,cam.CFrame.Position
		for name,k in {Left=-1,Right=1} do
			hands:Arm(name,eye+right*(k*.72)-V(0,.6,0)+out*.16,(V(0,-1,0)+right*(k*.9)).Unit,(out+V(0,.35,0)).Unit,g,right*-k)
		end
	end
	local function step()
		local t=workspace:GetServerTimeNow()-killAt
		local held=RunService:IsStudio() and workspace:GetAttribute('BWDebugCutT') -- (Studio only: hold one moment for a picture)
		held=type(held)=='number' and held or nil;if held then t=held end
		local st=workspace:GetServerTimeNow()-killAt
		if not held then t=t-late*(1-smooth((t-late)/1)) end
		t=math.max(t,0)
		if not endAt and player:GetAttribute('EHMartyKillAt')~=killAt then endAt=os.clock() end
		-- (let go early - he left, the floor ended, a new body: straight to black, and out the same way)
		if blackAt or t>=S.T_BLACK or (endAt and st<S.LEN) or player.Character~=char then
			once('black',function()
				blackAt=os.clock()
				if g then g.Enabled=true;g.Black.Visible=true;g.Black.BackgroundTransparency=0;vig(0) end
				stopAll(list);clean()
				if not g then grade=Instance.new('ColorCorrectionEffect');grade.Name='MartyDeathGrade';grade.Brightness=-1;grade.Parent=Lighting end
			end)
			if not fadeAt then
				if g then g.Enabled=true;g.Black.Visible=true;g.Black.BackgroundTransparency=0 end -- (nobody else opens it)
				if not freeAt and player:GetAttribute('EHLifeState')~='Dead' then
					local h=player.Character and player.Character:FindFirstChild('Head')
					if h then cam.CameraType=Enum.CameraType.Scriptable;cam.CFrame=CFrame.new(h.Position)*CFrame.lookAt(V(),feet.LookVector*-1).Rotation end
				end
			end
			if os.clock()-blackAt>=.6 and not endAt then once('breath',function() play(bus,after,P.exhale[3],9,.92,{pan=math.random()<.5 and -1 or 1,high=3,from=2.1,len=2.8}) end) end
			if st>=S.LEN and player.Character==char then once('floor',function() play(bus,after,P.whomp[1],1.6,.55,{low=6,high=-24});play(bus,after,P.thump[2],.5,.6,{high=-14}) end) end
			if nextCatch then finish(true);return end
			if not fadeAt then
				if not endAt and st<S.LEN+PATIENCE then return end
				local how=ready()
				if not how and st<S.LEN+PATIENCE+3 and os.clock()-(endAt or blackAt)<PATIENCE then return end
				fadeAt=os.clock();letGo();soundBack(how=='cut' and 1.6 or .9)
				if how=='cut' then finish();return end
			end
			local u=(os.clock()-fadeAt)/REVEAL
			if g then g.Black.BackgroundTransparency=smooth(u) end
			if u>=1 then finish() end
			return
		end
		local vp=cam.ViewportSize;local aspect=math.clamp(vp.X/math.max(1,vp.Y),.4,2.4)
		steps+=1
		if steps<=3 and not shut then copy(aspect) end
		if steps==3 then
			for p,v in unseen do p.LocalTransparencyModifier=v end;table.clear(unseen)
			if opts and opts.hand then local o,l=pcall(opts.hand);if o and typeof(l)=='Instance' then extra=l;local x=l:FindFirstChildWhichIsA('Light');extra0=x and x.Brightness or 0 elseif not o then warn('[MartyCatch] hand: '..tostring(l)) end end
			local m=source();if m then hide(m) end
		end
		if steps>=3 then clearView(not inBox) end
		hushStep()
		if not shut and mono and t>=S.T_ROAR-jcut then once('roar',function() stopAll(list,.15);roarSound(bus,list,var.lead) end) end
		if t<S.DARK and not shut then once('grabFx',function() require(script.Parent.HorrorFx).Grab() end);flow(t,aspect);hold(t) return end
		if not inBox then
			inBox=os.clock();S.key.Range=5;S.Enter((goal or feet)+V(0,STAGE_UP,0));showAgain()
			if eat then eat:Done();eat=nil end;if extra then extra:Destroy();extra=nil end
		end -- (the picture is the same on both sides of this line)
		boxLight(1,os.clock()-inBox)
		local cf,fov,x=S:At(t,aspect,calm)
		cam.CFrame=cf;cam.FieldOfView=fov
		if mono then Mono.Set(1,0) end;grade.Saturation=mono and 0 or -.72-.13*x.go;grade.Contrast=(mono and 0 or .16)+.1*x.go;grade.Brightness=-.02-.05*(1-x.die)
		vig(.55*(1-x.go)+x.go*(.35+.5*(1-x.die)))
		for _,e in list do if e.a then e.a.WorldPosition=cf*e.off end end
		Grab.Blur(0)
		if not shut then hold(t) end
		-- sound
		if not fired.roar then once('hush',function() stopAll(list,.15) end) end
		if mono then fired.tick=true;fired.crack=true;fired.breathIn=true end
		if t>=tc-.34 then once('tick',function() play(bus,list,P.crunch[4],.5,1.15,{pan=-var.side,low=-6}) end) end
		if t>=tc then once('crack',function() play(bus,list,P.crunch[6],2,.8,{pan=var.side,low=4});play(bus,list,P.crunch[2],1.6,.72,{low=5}) end) end
		if t>=S.T_ROAR-.16 then once('breathIn',function() play(bus,list,P.suck[1],.55,1.3,{high=3,from=1.95,len=.16}) end) end
		if t>=S.T_ROAR then once('roar',function() roarSound(bus,list,var.lead) end) end
		if t>=S.T_ROAR+S.RL-.58 then once('swell',function() roarSwell(bus,list) end) end
	end
	-- (one error must never leave you locked in a Scriptable camera)
	RunService:BindToRenderStep(name,Enum.RenderPriority.Camera.Value+40,function()
		local o,err=pcall(step)
		if not o and not done then warn('[MartyCatch] scene error, restoring: '..tostring(err));pcall(finish) end
	end)
	return true
end

------------------------------------------------------------------ the one he holds, on every screen
-- while he has somebody by the neck nothing pushes them and they push nothing (props, crew, doors); their own collisions
-- are put back the moment he lets go. Local to each screen, like the hold itself (Utilities.ClientMotion).
if RunService:IsClient() then
	local held={} -- [player]={c=character, was={[part]=CanCollide}}
	local function drop(p) local h=held[p];if not h then return end;held[p]=nil;for x,v in h.was do if x.Parent then x.CanCollide=v end end end
	RunService.PreSimulation:Connect(function()
		for _,p in Players:GetPlayers() do
			local c=p.Character
			if c and p:GetAttribute('EHMartyHeldAt')~=nil then
				local h=held[p];if h and h.c~=c then drop(p);h=nil end
				if not h then h={c=c,was={}};held[p]=h end
				for _,x in c:GetChildren() do if x:IsA('BasePart') and x.CanCollide then h.was[x]=true;x.CanCollide=false end end
			elseif held[p] then drop(p) end
		end
	end)
	-- a team mate being taken, as you see it: the floor steps him to the spot his hand needs in one frame and turns the
	-- one he holds round to him in one frame. Here both glide there while the arm comes up (.3 s, the lift).
	local GLIDE=.3
	local me=Players.LocalPlayer
	local function watched(p) return p~=me or (RunService:IsStudio() and workspace:GetAttribute('BWDebugWatchCatch')==true) end
	local facing,turn={},{}
	RunService:BindToRenderStep('BlackwaterHeldTurn',Enum.RenderPriority.Camera.Value-4,function() -- (just after ClientMotion)
		for _,p in Players:GetPlayers() do
			local at=p:GetAttribute('EHMartyHeldAt');local root=p.Character and p.Character:FindFirstChild('HumanoidRootPart')
			if type(at)=='number' and root and watched(p) then
				if turn[p]==nil then turn[p]={from=facing[p] or root.CFrame.Rotation,t0=os.clock()} end
				local u=(os.clock()-turn[p].t0)/GLIDE
				if u<1 then root.CFrame=CFrame.new(root.Position)*turn[p].from:Lerp(root.CFrame.Rotation,smooth(u)) end
			else turn[p]=nil;facing[p]=root and root.CFrame.Rotation or nil end
		end
	end)
	local last,off,t0,seen=nil,nil,0,nil
	RunService:BindToRenderStep('BlackwaterHoldStep',Enum.RenderPriority.Camera.Value+9,function() -- (just after the floor has placed him)
		local m=workspace:FindFirstChild('MartyF4Local');if not m then last=nil;off=nil;return end
		local at=nil;for _,p in Players:GetPlayers() do local v=p:GetAttribute('EHMartyHeldAt');if type(v)=='number' and watched(p) then at=v end end
		local cf=m:GetPivot()
		if at and at~=seen then seen=at;if last and (last.Position-cf.Position).Magnitude<7 then off=cf:Inverse()*last;t0=os.clock() end end
		if off then
			local u=(os.clock()-t0)/GLIDE
			if u>=1 then off=nil else cf=cf*ID:Lerp(off,1-smooth(u));m:PivotTo(cf) end
		end
		last=cf
	end)
	-- THE HOLD (Dec 22 n, Ryan: 'to other players make sure the guy is holding the player up from the ground'): he has them
	-- by the collar at the end of his arm, feet FEET_UP off the floor whatever size they are; his hand is really there (the
	-- arm is solved to their neck each frame), they swing from it, he tips his head at them, leans in and roars on the same
	-- beat as their own screen. Drawn over the floor's own pose, on every screen but the one he holds. It only poses the two
	-- bodies that are there: no parts, nothing to leave behind. HOLD=false = the floor's plain pose.
	local HOLD=true
	local FEET_UP=1.25           -- studs of air under their feet
	local NECK={1.18,3}          -- where he holds them: to his right, ahead (studs, his feet frame)
	local GRIP=.62               -- his wrist to the middle of their neck
	local DROP=8/60              -- = ClientMotion.DROP
	local don,H=nil,nil
	local Order=require(RS.Game.Shared.Config.MartyPeekPoses).Order
	local function donor()
		if don then return don end
		local r=Rig.Build(CFrame.new(0,-400,0),Poses.Poses);if not r then return nil end
		don={tf=r.tf,axes=r.axes,fp=r.fp,off=r.feet:Inverse()*r.base};r.model:Destroy();return don
	end
	local function swing(from,to)
		local ax=from:Cross(to);local m=ax.Magnitude;if m<1e-6 then return CFrame.identity end
		return CFrame.fromAxisAngle(ax/m,math.atan2(m,from:Dot(to)))
	end
	-- turn a bone about its own joint by a world rotation
	local function turnBone(b,q) local W=b.TransformedWorldCFrame;b.Transform=b.Transform*(W:Inverse()*CFrame.new(W.Position)*q*CFrame.new(-W.Position)*W) end
	local function reach(rig,T,w)
		local U,L,Ha=rig.bones.RightUpperArm,rig.bones.RightLowerArm,rig.bones.RightHand
		local Sp,E,W=U.TransformedWorldCFrame.Position,L.TransformedWorldCFrame.Position,Ha.TransformedWorldCFrame.Position
		T=W:Lerp(T,w)
		local a,b=(E-Sp).Magnitude,(W-E).Magnitude;local to=T-Sp;local dist=math.clamp(to.Magnitude,math.abs(a-b)+.05,(a+b)*.995)
		local dir=to.Unit;local pole=(E-Sp)-dir*(E-Sp):Dot(dir);pole=pole.Magnitude>1e-3 and pole.Unit or -Vector3.yAxis
		local x=(a*a-b*b+dist*dist)/(2*dist);local h=math.sqrt(math.max(0,a*a-x*x))
		local E2=Sp+dir*x+pole*h;local W2=Sp+dir*dist
		local keep=Ha.TransformedWorldCFrame.Rotation
		turnBone(U,swing(E-Sp,E2-Sp))
		local Lp=L.TransformedWorldCFrame.Position;local Wp=Ha.TransformedWorldCFrame.Position
		turnBone(L,swing(Wp-Lp,W2-Lp))
		local now=Ha.TransformedWorldCFrame.Rotation;turnBone(Ha,keep*now:Inverse())
	end
	local function neckOf(c)
		local ut=c:FindFirstChild('UpperTorso') or c:FindFirstChild('Torso');local hd=c:FindFirstChild('Head')
		local at=ut and ut:FindFirstChild('NeckRigAttachment') or ut and ut:FindFirstChild('NeckAttachment') or hd and hd:FindFirstChild('NeckRigAttachment')
		if at then return at.WorldPosition end
		return hd and hd.Position-hd.CFrame.UpVector*hd.Size.Y*.55 or nil
	end
	-- the whole picture at time t. feet = where he stands, live = where the floor has the body this frame
	function Catch.PoseHold(rig,feet,char,t,var,st0)
		local root=char:FindFirstChild('HumanoidRootPart');local hum=char:FindFirstChildOfClass('Humanoid');local neck=neckOf(char)
		if not (root and neck) then return end
		local st=t-var.roar;local tc=var.roar-CRACK
		local go=smoother(st/.15)*(1-smooth((st-(var.rl or ROAR_LEN))/.4))
		local out=sat((t-(var.len or LEN))/DROP)                    -- he lets go
		local w=smooth(t/.28)*(1-smooth(out))
		local k=smooth((t-1.15)/.3)
		-- him
		for _,n in Order do local b=rig.bones[n];local p=rig.tf.Hold1[n]:Lerp(rig.tf.Hold2[n],k);b.Transform=(st0 and t<.28) and st0[n]:Lerp(p,smooth(t/.28)) or p end
		Rig.Nudge(rig,'UpperTorso',Rig.Rot(rig,'UpperTorso','X',d((-9*go+4*smooth((st+.3)/.2)*(1-smoother(st/.12))*(st>-.4 and 1 or 0)+n2(t,3)*1*go)*(1-out))))
		-- them: hung by the neck from the end of his arm, on their own weight
		local rel=root.CFrame:PointToObjectSpace(neck)
		local leg=hum and hum.RigType==Enum.HumanoidRigType.R15 and hum.HipHeight+root.Size.Y/2 or 3
		local y=math.clamp(rel.Y+leg+FEET_UP,4.7,7)
		local N=feet*V(NECK[1],y,-NECK[2]+.18*k)
		local Sp=rig.bones.RightUpperArm.TransformedWorldCFrame.Position
		local arm=(rig.bones.RightLowerArm.TransformedWorldCFrame.Position-Sp).Magnitude+(rig.bones.RightHand.TransformedWorldCFrame.Position-rig.bones.RightLowerArm.TransformedWorldCFrame.Position).Magnitude
		local far=arm*.985+GRIP;if (N-Sp).Magnitude>far then N=Sp+(N-Sp).Unit*far end
		local sway=CFrame.Angles(d(3*math.sin(t*3.1)*math.exp(-t*.45)-7*go),0,d(2.5*math.sin(t*2.3+1)*math.exp(-t*.35)+n2(t,9)*2*go))
		local rot=root.CFrame.Rotation*sway
		local want=N-rot*rel
		local pw=smooth(t/.3)*(1-out*out)
		root.CFrame=CFrame.new(root.Position:Lerp(want,pw))*root.CFrame.Rotation:Lerp(rot,pw)
		local at=root.CFrame*rel
		-- his hand, at their collar; his face, on theirs
		reach(rig,at+(Sp-at).Unit*GRIP-V(0,.06,0),w)
		local hb=rig.bones.Head;local W=hb.TransformedWorldCFrame;local fwd=W:VectorToWorldSpace(-rig.axes.Head.Z)
		local hd=char:FindFirstChild('Head');local to=((hd and hd.Position or at)-(W.Position+W.Rotation*V(0,.3,0))).Unit
		local q=swing(fwd,to);local ax,ang=q:ToAxisAngle();turnBone(hb,CFrame.fromAxisAngle(ax,math.min(ang,1)*w))
		local crack=smoother((t-tc)/.13)
		hb.Transform=hb.Transform*Rig.Rot(rig,'Head','Z',d(var.side*(8*smooth((t-.35)/math.max(.3,tc-.35))+26*crack)*(1-go)*w+n2(t,15)*3*go))*Rig.Rot(rig,'Head','X',d(12*go))
		if rig.fp then local g=.6*smooth((t-.35)/.6)*(1-go)*(1-out);Rig.FaceMix(rig,{grin=g,roar=go}) end
		return N
	end
	Catch._donor=donor
	if HOLD then
		RunService:BindToRenderStep('BlackwaterHoldOthers',Enum.RenderPriority.Camera.Value+10,function() -- (after the glide above)
			local m=workspace:FindFirstChild('MartyF4Local');local who,at=nil,nil
			if m then
				pcall(donor) -- (built while he is about, so the catch itself never waits for it)
				for _,p in Players:GetPlayers() do local v=p:GetAttribute('EHMartyHeldAt');if type(v)=='number' and p.Character and watched(p) then who,at=p,v end end
			end
			if not who or not don then H=nil;return end
			if not H or H.at~=at or H.model~=m then
				H={at=at,model=m,bones={},from={},roared=false}
				for _,b in m:GetDescendants() do if b:IsA('Bone') then H.bones[b.Name]=b end end
				for _,n in Order do if not H.bones[n] then H.bad=true;break end;H.from[n]=H.bones[n].Transform end
				H.rig={model=m,bones=H.bones,tf=don.tf,axes=don.axes,fp=don.fp}
			end
			if H.bad then return end
			local t=workspace:GetServerTimeNow()-at
			local var=Catch.Vary(who.UserId,at)
			local held=RunService:IsStudio() and workspace:GetAttribute('BWDebugCutT');if type(held)=='number' then t=held end
			local ok,err=pcall(Catch.PoseHold,H.rig,m:GetPivot()*don.off:Inverse(),who.Character,math.clamp(t,0,LEN+DROP),var,H.from)
			if not ok then warn('[MartyCatch] hold: '..tostring(err));H.bad=true;return end
			if t>=var.roar-.05 and not H.roared then H.roared=true
				if t<var.roar+.6 then pcall(function() require(RS.Game.Shared.Utilities.MartyRoar).Sound(H.bones.Head.TransformedWorldCFrame.Position,1) end) end
			end
		end)
	end
	Players.PlayerRemoving:Connect(function(p) held[p]=nil;facing[p]=nil;turn[p]=nil end)
end

return Catch
