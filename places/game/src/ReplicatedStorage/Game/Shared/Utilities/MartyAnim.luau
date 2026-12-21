--!nonstrict
-- MARTY ANIM - ONE module for Marty's keyframed acting (Dec 4 c, Ryan: 'make a Blender animation where he bangs on
-- the elevator door'; 'for his mouth opening scene make it better - research how to make a proper animation - with ONE
-- module'). Built on the vault note 'Animation Research (Dec 3).md' (re-read first):
--   * key poses + a smooth spline through them (Catmull-Rom/Hermite: position AND speed continuous - no step anywhere)
--   * anticipation before every big move, sized to the payoff (a breath before the scream, a wind-up before a hit)
--   * overlapping action: the torso leads, head ~0.035 s behind, forearms ~0.05, hands ~0.08 - nothing stops on the
--     same frame; fast in / slow out for weight; a small overshoot then settle; moving holds (never frozen)
--   * irregular rhythm for horror (uneven gaps), each segment itself smooth
-- Clips (all on top of his Stand pose / whatever body pose the caller set, bone-local, same signs as Utilities.MartyRoar:
-- UpperTorso/LowerTorso +X leans back; Head +X chin up; UpperArm +X forward, Left -Y / Right +Y out; LowerArm +X bends
-- the elbow; Hand +X curls):
--   Anim.Bang.Step(rig, e)      the LIFT DOOR: he pounds on the closed lift doors with both fists, an irregular
--                               rhythm (two quick blows, a pause, one heavy one), loops. Anim.Bang.Hits(e0,e1) -> the
--                               blows that landed between two times (for the sounds / the shake inside the lift).
--   Anim.Scream(rig, st, opts)  the death scene's MOUTH: st = seconds from the scream (negative = before it). A real
--                               scream in phases: the held breath (lips press, nostrils flare, brows crush down, head
--                               tucks), then the JAW leads the drop, the lips stretch a beat after, the brows and lids
--                               after that; an overshoot that settles; a held scream that pulses with his breath (two
--                               pushes, in time with the two yells) and trembles - never a frozen face.
-- (Dec 11, R48) REALISM: clips get sub-degree drift on hips/chest/head, and the door Bang gets a recoil through the body on
-- every blow (from the same HITS table, so the sounds stay in step) plus a per-cycle size and head-side change (no time
-- warp: the blows land at the same times). false = the old apply, unchanged. Scream is untouched.
local REALISM=true
local RS=game:GetService('ReplicatedStorage')
local Rig=require(RS.Game.Shared.Utilities.MartyRig)
local Order=require(RS.Game.Shared.Config.MartyPeekPoses).Order
local Anim={}
-- (Dec 12, agent scream) CURVES: the scream's timing is authored in Blender as F-curves and baked to
-- Config.MartyScreamCurves (Assets/Blender/Scream_Dec12): an inhale that lifts the chest and shoulders and parts the
-- lips, the head gathering (chin up, then a tuck), then the jaw LEADS the tear-open with a soft start (max ~0.14 of the
-- pose per 60 fps frame; was ~0.5 on the first frame), lips/cheeks/lids a beat behind, the head thrown forward and up
-- after the jaw, two breath pushes, a strain tremor. false = the Dec 4 c timing below, unchanged.
local CURVES=true
local okSC,SC=pcall(require,RS.Game.Shared.Config.MartyScreamCurves)
if not okSC then CURVES=false end
Anim.CURVES=CURVES
local d=math.rad
local R=CFrame.Angles
local Z={0,0,0}
local function smooth(u) u=math.clamp(u,0,1);return u*u*(3-2*u) end
local function smoother(u) u=math.clamp(u,0,1);return u*u*u*(u*(u*6-15)+10) end
Anim.smooth,Anim.smoother=smooth,smoother

------------------------------------------------------------------ the engine
-- a clip: T = key times, K = poses (bone -> {x,y,z} degrees; missing = 0), LAG = overlap per bone, loop = wrap
local Clip={};Clip.__index=Clip
function Anim.Clip(def) return setmetatable(def,Clip) end
function Clip:key(i,n)
	local T=self.T
	if self.loop then i=((i-1)%(#T-1))+1 end
	return self.K[i][n] or Z
end
-- non-uniform Catmull-Rom through the keys (a looping clip wraps its neighbours, so the seam is smooth too)
function Clip:sample(n,t)
	local T=self.T;local N=#T
	if self.loop then t=t%T[N] else if t<=T[1] then return self:key(1,n) end;if t>=T[N] then return self:key(N,n) end end
	local i=1;while i<N-1 and T[i+1]<t do i+=1 end
	local t0,t1=T[i],T[i+1];local h=t1-t0;local u=(t-t0)/h
	local p0,p1=self:key(i,n),self:key(i+1,n)
	local function tm(j) -- time of key j, wrapped for loops
		if j<1 then return T[N+j-1]-T[N] elseif j>N then return T[N]+T[j-N+1] end;return T[j] end
	local out={0,0,0}
	for c=1,3 do
		local m0,m1=0,0
		if i>1 or self.loop then m0=(self:key(i+1,n)[c]-self:key(i-1<1 and N-1 or i-1,n)[c])/(t1-tm(i-1)) end
		if i+1<N or self.loop then m1=(self:key(i+2>N and 2 or i+2,n)[c]-p0[c])/(tm(i+2)-t0) end
		local u2,u3=u*u,u*u*u
		out[c]=(2*u3-3*u2+1)*p0[c]+(u3-2*u2+u)*h*m0+(-2*u3+3*u2)*p1[c]+(u3-u2)*h*m1
	end
	return out
end
function Clip:rot(n,t)
	local a=self:sample(n,t-(self.LAG and self.LAG[n] or 0))
	return R(d(a[1]),d(a[2]),d(a[3]))
end
-- pose the rig: base[n] * offset (base = the pose table to build on, default Stand)
function Clip:apply(rig,t,base,weight)
	base=base or rig.tf.Stand;if not base then return end
	weight=weight or 1
	if REALISM then return self:applyReal(rig,t,base,weight) end
	for _,n in Order do
		local b=rig.bones[n]
		if b and base[n] then
			local r=self:rot(n,t)
			if weight<1 then r=CFrame.identity:Lerp(r,weight) end
			b.Transform=base[n]*r
		end
	end
end

------------------------------------------------------------------ (R48) REALISM layer for clips
local ID=CFrame.new()
local function hash(c,k) local x=math.sin(c*12.9898+k*78.233)*43758.5453;return x-math.floor(x) end
-- a damped push: 0 at the blow, peaks after T, gone ~4T later (no step at the start)
local function kick(tau,T) if tau<=0 then return 0 end;local x=tau/T;return x*math.exp(1-x) end
-- recoil per bone on each blow: {delay s, degrees on X normal, degrees heavy}. The fists bounce off the door (wrists
-- flick back, elbows give), the chest is pushed back a little, the head whips a beat behind it.
local RECOIL={LowerTorso={0,.6,1.2},UpperTorso={0,1.8,3.2},Head={.03,-1.5,-2.6},
	LeftLowerArm={.04,3,5},RightLowerArm={.045,3,5},LeftHand={.05,-4,-6},RightHand={.06,-4,-6}}
-- drift per bone: {X degrees, Y degrees, seed} (two octaves, never a period you can read)
local DRIFT={LowerTorso={.12,.1,3.7},UpperTorso={.3,.22,1.1},Head={.35,.4,2.3}}
local function drift(t,seed) return math.noise(t*.3,seed,.5)*1.3+math.noise(t*1.1,seed,2.5)*.7 end
-- size and head side for the cycle at t, blended over the last 15 % of each cycle (the settle into READY, after the
-- last blow), so the seam never pops
function Clip:vary(t)
	local L=self.T[#self.T];local c=math.floor(t/L);local w=smooth((t/L-c-.85)/.15)
	local m0,m1=.92+.14*hash(c,1),.92+.14*hash(c+1,1)
	local s0,s1=hash(c,2)<.5 and -1 or 1,hash(c+1,2)<.5 and -1 or 1
	return m0+(m1-m0)*w,s0+(s1-s0)*w
end
function Clip:recoil(n,t)
	local R0=RECOIL[n];if not R0 or not self.HITS then return 0 end
	local L=self.T[#self.T];local out=0
	for i,h in self.HITS do
		local tau=(t-R0[1]-h)%L
		if tau<.6 then out+=kick(tau,.05)*((self.HEAVY and self.HEAVY[i]) and R0[3] or R0[2]) end
	end
	return out
end
function Clip:applyReal(rig,t,base,weight)
	local hits=self.HITS~=nil and self.loop
	for _,n in Order do
		local b=rig.bones[n]
		if b and base[n] then
			local tl=t-(self.LAG and self.LAG[n] or 0)
			local a=self:sample(n,tl)
			local x,y,z=a[1],a[2],a[3]
			if hits then
				local m,side=self:vary(tl)
				x*=m;y*=m;z*=m
				if n=='Head' then y*=side;z*=side end
				x+=self:recoil(n,t)
			end
			local q=DRIFT[n]
			if q then x+=q[1]*drift(t,q[3]);y+=q[2]*drift(t,q[3]+9.1) end
			local r=R(d(x),d(y),d(z))
			if weight<1 then r=ID:Lerp(r,weight) end
			b.Transform=base[n]*r
		end
	end
end

------------------------------------------------------------------ the lift door
-- one 2.6 s cycle: wind-up (arms rise, he leans back a little), BLOW (fists down on the door at head height, the
-- torso drives in, the head snaps forward a beat later), a quick second blow, a pause pressed against the door
-- (head turning, listening), the big wind-up, the heaviest blow, settle. Hits land at 0.56, 0.90, 2.02 s (the fists trail the key by the overlap).
local LEAN={LowerTorso={-5,0,0},UpperTorso={-12,0,0}}
local function pose(t) local o={};for k,v in LEAN do o[k]=v end;for k,v in t do o[k]=v end;return o end
local READY=pose{Head={-6,0,0},LeftUpperArm={78,-10,0},RightUpperArm={78,10,0},LeftLowerArm={55,0,0},RightLowerArm={55,0,0},LeftHand={30,0,0},RightHand={30,0,0}}
local WIND=pose{LowerTorso={-2,0,0},UpperTorso={2,0,0},Head={6,0,0},LeftUpperArm={128,-14,0},RightUpperArm={128,14,0},LeftLowerArm={46,0,0},RightLowerArm={46,0,0},LeftHand={40,0,0},RightHand={40,0,0}}
local HIT=pose{UpperTorso={-17,0,0},Head={-12,0,0},LeftUpperArm={88,-8,0},RightUpperArm={88,8,0},LeftLowerArm={8,0,0},RightLowerArm={8,0,0},LeftHand={44,0,0},RightHand={44,0,0}}
local SMALL=pose{UpperTorso={-6,0,0},Head={2,0,0},LeftUpperArm={108,-12,0},RightUpperArm={108,12,0},LeftLowerArm={64,0,0},RightLowerArm={64,0,0},LeftHand={38,0,0},RightHand={38,0,0}}
local PRESS=pose{UpperTorso={-15,0,0},Head={-14,-22,10},LeftUpperArm={88,-6,0},RightUpperArm={86,8,0},LeftLowerArm={30,0,0},RightLowerArm={34,0,0},LeftHand={20,0,0},RightHand={24,0,0}}
local BIG=pose{LowerTorso={2,0,0},UpperTorso={9,0,0},Head={10,4,0},LeftUpperArm={142,-16,0},RightUpperArm={142,16,0},LeftLowerArm={52,0,0},RightLowerArm={52,0,0},LeftHand={42,0,0},RightHand={42,0,0}}
local HEAVY=pose{LowerTorso={-8,0,0},UpperTorso={-22,0,0},Head={-15,0,0},LeftUpperArm={86,-6,0},RightUpperArm={86,6,0},LeftLowerArm={6,0,0},RightLowerArm={6,0,0},LeftHand={46,0,0},RightHand={46,0,0}}
Anim.Bang=Anim.Clip({
	loop=true,
	T={0,.36,.52,.68,.86,1.0,1.45,1.78,1.98,2.2,2.6},
	K={READY,WIND,HIT,SMALL,HIT,PRESS,PRESS,BIG,HEAVY,PRESS,READY},
	LAG={Head=.035,LeftUpperArm=.01,RightUpperArm=.02,LeftLowerArm=.03,RightLowerArm=.04,LeftHand=.05,RightHand=.06},
	HITS={.56,.9,2.02},HEAVY={[3]=true},
})
function Anim.Bang.Step(rig,e) Anim.Bang:apply(rig,e) end
function Anim.Bang.Hits(e0,e1)
	local out={};local L=Anim.Bang.T[#Anim.Bang.T]
	if e1<=e0 then return out end
	local c0=math.floor(e0/L)
	for c=c0,math.floor(e1/L) do
		for i,h in Anim.Bang.HITS do local at=c*L+h;if at>e0 and at<=e1 then table.insert(out,{at=at,heavy=Anim.Bang.HEAVY[i]==true}) end end
	end
	return out
end
-- in-between the rest (Stand) and the loop, for starting / stopping without a pop
function Anim.Bang.Blend(rig,e,k) Anim.Bang:apply(rig,e,nil,smooth(k)) end

------------------------------------------------------------------ the scream (face + head)
-- per-bone groups of his Blender face, each with its own timing (overlapping action)
local GROUP={
	Jaw='jaw',LowerTeeth='jaw',LowerLipL='lowlip',LowerLipR='lowlip',
	UpperLipL='lip',UpperLipR='lip',LipCornerL='lip',LipCornerR='lip',UpperTeeth='lip',
	CheekL='cheek',CheekR='cheek',NoseL='cheek',NoseR='cheek',
	BrowInnerL='brow',BrowInnerR='brow',BrowOuterL='brow',BrowOuterR='brow',
	LidUpperL='lid',LidUpperR='lid',LidLowerL='lid',LidLowerR='lid',
}
-- an overshooting settle: 0 -> ~1.07 -> 1 (critically fast, one bump, no wobble)
local function burst(u)
	if u<=0 then return 0 end;if u>=1 then return 1 end
	local c1,c3=1.7,2.7;return 1+c3*(u-1)^3+c1*(u-1)^2
end
-- how far each group is into the scream at st seconds (and the snarl that leads it in the held breath)
function Anim.ScreamWeights(st)
	if CURVES then
		local w={jaw=SC.At('jaw',st),lowlip=SC.At('lowlip',st),lip=SC.At('lip',st),cheek=SC.At('cheek',st),lid=SC.At('lid',st),brow=SC.At('brow',st)}
		local tr=SC.At('trem',st)
		if tr>0 then
			local trem=tr*(.03*math.noise(st*11,3.1)+.018*math.noise(st*23,7.7))
			w.jaw*=1+trem;w.lowlip*=1+trem;w.lip*=1+.6*trem
		end
		return w,SC.At('pre',st)
	end
	-- the held breath (st -0.25 .. 0): brows crush and the nose wrinkles FIRST (the snarl), lips press
	local pre=smooth((st+.25)/.22)
	-- the drop: jaw leads; lower lip with it; upper lip / corners .035 later; cheeks/nose .05; lids .06; brows
	-- already most of the way (they led)
	local function g(lag,len) return burst((st-lag)/len) end
	local w={jaw=g(0,.15),lowlip=g(.01,.16),lip=g(.035,.17),cheek=g(.05,.2),lid=g(.06,.18),brow=math.max(.55*pre,g(.02,.22))}
	-- the held scream: two pushes (his breath: at ~.55 and ~1.15 s, with the yells) - the jaw eases a little shut and
	-- tears wide again - and an irregular tremble on top (two noise rates, never a sine you can read)
	if st>.2 then
		local push=1-.14*smooth((st-.47)/.06)*(1-smooth((st-.55)/.1))-.12*smooth((st-1.07)/.06)*(1-smooth((st-1.15)/.1))
		local trem=.03*math.noise(st*11,3.1)+.018*math.noise(st*23,7.7)
		w.jaw*=push+trem;w.lowlip*=push+trem;w.lip*=1+.6*trem
	end
	return w,pre
end
-- face: uses the Blender poses (Config.MartyFacePoses via MartyRig): 'snarl' for the held breath, 'scream' for the
-- scream, per bone group with its own weight. Head/neck: a tuck on the breath, then thrust forward and up (throat
-- open) a beat after the jaw, a small overshoot, a living hold.
-- (Dec 12) the body of the scream from the Blender curves: the chest lifts on the inhale then drives forward and
-- pushes twice, the shoulders rise with the breath and stay tense, the head gathers then is thrown forward and up (a
-- small forward neck thrust), and a strain tremor made of smooth noise (never a per-frame jump). opts.keep = bones the
-- chest turns back (the death scene keeps his gripping arm still, so your view, held on his hand, never moves).
local SHRUG={LeftUpperArm={'LeftLowerArm'},RightUpperArm={'RightLowerArm'}}
local function screamBody(rig,st,opts)
	local b=rig.bones;local tr=SC.At('trem',st);local keep=opts and opts.keep
	local ut=b.UpperTorso
	if ut then Rig.Nudge(rig,'UpperTorso',R(d(SC.At('chest',st)+tr*.5*math.noise(st*7,8.3)),0,0),keep) end
	local sh=SC.At('shrug',st)
	if sh>0 and ut and rig.axes and rig.axes.UpperTorso then
		local up=ut.TransformedWorldCFrame:VectorToWorldSpace(rig.axes.UpperTorso.Y)
		local lift=(rig.scale or 3.5)*.022*sh
		for arm,ks in SHRUG do
			local ab=b[arm]
			if ab and not (keep and table.find(keep,arm)) then Rig.Nudge(rig,arm,CFrame.new(ab.TransformedWorldCFrame:VectorToObjectSpace(up)*lift),ks) end
		end
	end
	local hb=b.Head
	if hb then
		local hx=SC.At('head',st)+tr*(1.3*math.noise(st*6,1.3)+.5*math.noise(st*17,5.1))
		local hy=tr*(1.1*math.noise(st*5,2.2)+.35*math.noise(st*15,6.4))
		local hz=tr*.6*math.noise(st*4.3,9.9)
		local tw=hb.Transform*R(d(hx),d(hy),d(hz))
		local fwd=SC.At('neck',st)*.75
		if fwd~=0 and rig.axes and rig.axes.Head then tw=CFrame.new(-rig.axes.Head.Z*fwd)*tw end
		hb.Transform=tw
	end
end
function Anim.Scream(rig,st,opts)
	local fp=rig and rig.fp;if not fp then return false end
	opts=opts or {}
	local w,pre=Anim.ScreamWeights(st)
	local stare=opts.stare or 0
	-- the head first (FaceMix reads where the head is)
	local hb=rig.bones.Head
	if CURVES then screamBody(rig,st,opts);hb=nil end
	if hb then
		local tuck=pre*(1-smooth(st/.08))
		local thrust=burst((st-.035)/.2)
		local hold=st>.25 and (math.noise(st*6,1.3)*1.6) or 0
		hb.Transform=hb.Transform*R(d(-7*tuck+14*thrust+hold),d(math.noise(st*5,2.2)*1.2*thrust),d(3*tuck-2*thrust))
	end
	local ut=(not CURVES) and rig.bones.UpperTorso
	if ut then ut.Transform=ut.Transform*R(d(4*pre*(1-smooth(st/.1))-6*burst(st/.18)),0,0) end -- breath in (chest up), then drives forward
	local head=rig.bones.Head.TransformedWorldCFrame
	local world={}
	for _,n in fp.order do
		local c=fp.rest[n]
		local gname=GROUP[n]
		local sc=gname and math.clamp(w[gname] or 0,0,1.1)/1.08 or 0
		local sn=math.max(pre,opts.snarl or 0)*math.max(0,1-sc*1.5)
		local st0=fp.poses.stare and fp.poses.stare[n]
		if st0 and stare>0 then c=c*CFrame.identity:Lerp(st0,math.clamp(stare*(1-sc),0,1)) end
		local snp=fp.poses.snarl and fp.poses.snarl[n]
		if snp and sn>0 then c=c*CFrame.identity:Lerp(snp,math.clamp(sn,0,1)) end
		local scp=fp.poses.scream and fp.poses.scream[n]
		if scp and sc>0 then c=c*CFrame.identity:Lerp(scp,math.clamp(sc,0,1)) end
		local want=head*c
		local b=rig.bones[n]
		local par=b.Parent
		local pw=(par and par:IsA('Bone')) and (world[par.Name] or par.TransformedWorldCFrame) or b.Parent.CFrame
		b.Transform=(pw*b.CFrame):Inverse()*want
		world[n]=want
	end
	-- (Dec 5, Ryan: 'at the bottom of his mouth when he screams there is a gap between the bottom of his teeth and the
	-- mouth - fill it in') with the jaw dropped the lower lip rolls down past the lower teeth's gum line and a black
	-- strip showed between them: the lower teeth ride down onto the lip with the jaw (measured on the rig: ~0.04 studs)
	local lt=rig.bones.LowerTeeth
	if lt then
		local k=math.clamp(w.jaw or 0,0,1)
		if k>0 then
			local W=lt.TransformedWorldCFrame
			local delta=(-head.UpVector*.038+head.LookVector*.006)*k
			lt.Transform=lt.Transform*CFrame.new(W:VectorToObjectSpace(delta))
		end
	end
	return true
end

-- (Dec 12, agent scream) the scream FACE alone (MartyRoar uses it): the same groups and Blender curves as Anim.Scream,
-- every weight scaled by k (0..1: his release). Call after the body pose for the frame.
function Anim.ScreamFace(rig,st,k)
	local fp=rig and rig.fp;if not fp then return false end
	local w,pre=Anim.ScreamWeights(st)
	k=k or 1
	local head=rig.bones.Head.TransformedWorldCFrame
	local world={}
	for _,n in fp.order do
		local c=fp.rest[n]
		local g=GROUP[n]
		local sc=g and math.clamp((w[g] or 0)*k,0,1.1)/1.08 or 0
		local sn=pre*k*math.max(0,1-sc*1.5)
		local snp=fp.poses.snarl and fp.poses.snarl[n]
		if snp and sn>0 then c=c*CFrame.identity:Lerp(snp,math.clamp(sn,0,1)) end
		local scp=fp.poses.scream and fp.poses.scream[n]
		if scp and sc>0 then c=c*CFrame.identity:Lerp(scp,math.clamp(sc,0,1)) end
		local want=head*c
		local b=rig.bones[n]
		local par=b.Parent
		local pw=(par and par:IsA('Bone')) and (world[par.Name] or par.TransformedWorldCFrame) or b.Parent.CFrame
		b.Transform=(pw*b.CFrame):Inverse()*want
		world[n]=want
	end
	local lt=rig.bones.LowerTeeth
	if lt then
		local kk=math.clamp((w.jaw or 0)*k,0,1)
		if kk>0 then local W=lt.TransformedWorldCFrame;lt.Transform=lt.Transform*CFrame.new(W:VectorToObjectSpace((-head.UpVector*.038+head.LookVector*.006)*kk)) end
	end
	return true
end

return Anim
