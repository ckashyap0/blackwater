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
	local hits=self.HITS~=nil and (self.loop or self.plan)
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
-- (Dec 23b) the same blows on a plan the server made: hits = {{t=seconds, w=weight 0-1.3, k='L' | 'R' | 'B' (both)}, ...}.
-- One fist strikes while the other stays on the door; his chest and hips go into every blow, further into the heavy ones.
local function strike(wind,k,w)
	local a=wind and (w>1 and BIG or WIND) or (w>1 and HEAVY or HIT);local o={}
	for _,s in {'Left','Right'} do
		local on=k=='B' or k==s:sub(1,1)
		for _,p in {'UpperArm','LowerArm','Hand'} do o[s..p]=(on and a or PRESS)[s..p] end
	end
	local turn=k=='L' and 1 or k=='R' and -1 or 0 -- (the striking shoulder goes back on the wind-up and through on the blow)
	if wind then o.LowerTorso={-3,4*turn,0};o.UpperTorso={-2,11*turn,0};o.Head={2,-9*turn,0}
	else o.LowerTorso={-6-3*w,-4*turn,0};o.UpperTorso={-12-9*w,-10*turn,0};o.Head={-9-3*w,8*turn,0} end
	return o
end
function Anim.BangPlan(hits)
	local T,K,H,V={-.6},{READY},{},{}
	local last=-.6
	local function key(t,k) t=math.max(t,last+.05);table.insert(T,t);table.insert(K,k);last=t end
	for i,h in hits do
		if h.t-last>.62 then if i>1 then key(last+.14,PRESS) end;key(h.t-.4,i>1 and PRESS or READY) end
		key(h.t-.2,strike(true,h.k,h.w));key(h.t-.04,strike(false,h.k,h.w))
		H[i]=h.t;V[i]=h.w>1
	end
	key(last+.3,PRESS);key(last+3,PRESS)
	return Anim.Clip({plan=true,T=T,K=K,LAG=Anim.Bang.LAG,HITS=H,HEAVY=V})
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

------------------------------------------------------------------ THE RUN LAYER (Dec 22, Ryan: 'marty's run is kinda off')
-- What a baked cycle can't know, laid over the Floor 4 chase sprint (Config.MartyF4Poses R1..R24) after the floor script
-- has posed him for the frame. Utilities.MartyChaseFx drives it; it only ever touches the model it is given.
--   * HEAD: locked dead still on YOU (each player sees him staring at them) while the body works under it
--   * LEAN: into the run as he picks up speed, back as he brakes; INTO corners, by speed x turn rate
--   * FEET: two-bone legs put both feet back where the run had them, and a planted foot stays on its spot in the world
--   * HITCH: every few seconds chest and arms stick for a few hundredths and flow on; the legs never miss a step
-- Fades out by itself whenever he isn't covering ground (standing, the roar). false = the plain cycle.
local RUN_LAYER=true
local RUN={
	HEAD_YAW=d(65),HEAD_PITCH=d(28),HEAD_COCK=d(5),HEAD_HALF=.07, -- how far / how fast the head follows you
	LEAN=d(3),LEAN_ACC=d(7),LEAN_FULL=10, -- the cycle's own lean; the most added, at LEAN_FULL studs/s2
	BANK=.55,BANK_MAX=d(12),G=35, -- share of a true corner lean, its cap, gravity at his size
	PLANT=.45, -- a planted foot is held at most this far from where the cycle has it (studs)
	HITCH={1e9,1e9},HITCH_HOLD=.06,HITCH_OUT=.16, -- (Dec 23b, Ryan: 'fix his running') off (was {2.8,5.5}): it read as a stutter
}
Anim.RUN=RUN
local UPPER={'UpperTorso','LeftUpperArm','LeftLowerArm','LeftHand','RightUpperArm','RightLowerArm','RightHand'}
local function ease(half,dt) return 1-2^(-dt/half) end
local function wrap(a) return (a+math.pi)%(2*math.pi)-math.pi end
-- the smallest turn that takes direction a onto direction b
local function swing(a,b)
	local ax=a:Cross(b);local s=ax.Magnitude
	if s<1e-6 then return CFrame.identity end
	return CFrame.fromAxisAngle(ax/s,math.atan2(s,a:Dot(b)))
end
local Run={};Run.__index=Run
function Anim.NewRun(model)
	if not RUN_LAYER or not model or not model.PrimaryPart then return nil end
	local L=setmetatable({model=model,root=model.PrimaryPart,bones={},w=0,v=0,acc=0,yr=0,lean=RUN.LEAN,bank=0,feet={},hitchAt=os.clock()+RUN.HITCH[1]},Run)
	for _,b in model:GetDescendants() do if b:IsA('Bone') then L.bones[b.Name]=b end end
	for _,n in Order do if not L.bones[n] then return nil end end
	-- rest frames in the root's space, from the bones' own rest CFrames
	local rest={}
	local parents=require(RS.Game.Shared.Config.MartyPeekPoses).Parents
	for _,n in Order do local p=parents[n];rest[n]=(p and rest[p] or CFrame.identity)*L.bones[n].CFrame end
	L.headRest=rest.Head.Rotation
	for _,s in {'Left','Right'} do
		local f=rest[s..'Foot'];local p=f.Position
		L.feet[s]={off=Vector3.zero,toe=f:PointToObjectSpace(Vector3.new(p.X,0,p.Z-.8)),heel=f:PointToObjectSpace(Vector3.new(p.X,0,p.Z+.2)),
			a=(rest[s..'LowerLeg'].Position-rest[s..'UpperLeg'].Position).Magnitude,b=(p-rest[s..'LowerLeg'].Position).Magnitude}
	end
	return L
end
-- which foot is on the floor (or nearer to it), and where it is
function Run:Ground()
	local l,r=self.bones.LeftFoot.TransformedWorldCFrame,self.bones.RightFoot.TransformedWorldCFrame
	if l.Position.Y<=r.Position.Y then return 'Left',l*self.feet.Left.toe end
	return 'Right',r*self.feet.Right.toe
end
-- every frame, after he has been placed and posed. eye = what he stares at. false = the model is gone
function Run:Step(dt,eye)
	local root=self.root
	if not self.model.Parent or not root.Parent then return false end
	dt=math.clamp(dt,1/240,1/20)
	local cf=root.CFrame;local look=cf.LookVector
	local yaw=math.atan2(-look.X,-look.Z)
	local at=cf.Position
	-- how he is really moving
	local raw=self.at and Vector3.new(at.X-self.at.X,0,at.Z-self.at.Z).Magnitude/dt or 0
	if raw>60 then -- (moved, not run)
		raw=self.v
		for _,f in self.feet do f.lock=nil;f.off=Vector3.zero;f.last=nil end
	end
	local v0=self.v
	self.v+=(raw-self.v)*ease(.05,dt)
	self.acc+=((self.v-v0)/dt-self.acc)*ease(.14,dt)
	self.yr+=((self.yaw and wrap(yaw-self.yaw)/dt or 0)-self.yr)*ease(.08,dt)
	self.at,self.yaw=at,yaw
	local rate=self.model:GetAttribute('Rate') -- (Dec 24: in slow motion it is still the sprint, however little ground he covers)
	self.w+=((type(rate)=='number' and rate<.97 and 1 or smooth((self.v-2.5)/4)*(self.gate or 1))-self.w)*ease(.05,dt) -- (gate: Floor 3 fades it in with the run)
	local w=self.w
	if w<.004 then
		self.hitch=nil;self.hy=nil
		for _,f in self.feet do f.lock=nil;f.off=Vector3.zero;f.last=nil end
		return true
	end
	local B=self.bones
	-- where the cycle has the feet, under its own plain lean
	local base=CFrame.new(at)*CFrame.Angles(0,yaw,0)
	local plain=base*CFrame.Angles(-RUN.LEAN,0,0)
	local want={}
	for s in self.feet do
		local now=B[s..'Foot'].TransformedWorldCFrame
		want[s]=now:Lerp(plain*cf:ToObjectSpace(now),w)
	end
	-- the hitch: chest and arms stick, then flow on
	local t=os.clock()
	if not self.hitch and t>=self.hitchAt and w>.95 then
		self.hitch={t=0,snap={}}
		for _,n in UPPER do self.hitch.snap[n]=B[n].Transform end
		self.hitchAt=t+RUN.HITCH[1]+math.random()*(RUN.HITCH[2]-RUN.HITCH[1])
	end
	local h=self.hitch
	if h then
		h.t+=dt
		local k=h.t<RUN.HITCH_HOLD and 1 or 1-smoother((h.t-RUN.HITCH_HOLD)/RUN.HITCH_OUT)
		if k<=0 then self.hitch=nil else for n,snap in h.snap do B[n].Transform=B[n].Transform:Lerp(snap,k) end end
	end
	-- the body's lean: speed picking up, and into the corner
	local lean=RUN.LEAN+RUN.LEAN_ACC*math.clamp(self.acc/RUN.LEAN_FULL,-.6,1)
	local bank=math.clamp(math.atan(self.v*self.yr/RUN.G)*RUN.BANK,-RUN.BANK_MAX,RUN.BANK_MAX)
	self.lean+=(lean-self.lean)*ease(.09,dt);self.bank+=(bank-self.bank)*ease(.09,dt)
	local newRoot=cf:Lerp(base*CFrame.Angles(-self.lean,0,self.bank),w)
	self.model:PivotTo(newRoot*cf:ToObjectSpace(self.model:GetPivot()))
	-- the legs reach back to where the feet belong
	local hipW=B.LowerTorso.TransformedWorldCFrame
	for s,f in self.feet do
		local T=want[s]
		-- a sole point that has stopped moving over the ground is planted: hold it there
		local toe,heel=T*f.toe,T*f.heel
		local low=toe.Y<heel.Y and 'toe' or 'heel'
		local p=low=='toe' and toe or heel
		local flat=Vector3.new(p.X,0,p.Z)
		local planted=f.last and f.low==low and (flat-f.last).Magnitude/dt<.3*self.v and w>.8
		f.last=flat;f.low=low
		if planted then
			if not f.lock or f.lockOn~=low then f.lock=flat+f.off;f.lockOn=low end
			local off=f.lock-flat
			if off.Magnitude>RUN.PLANT then off=off.Unit*RUN.PLANT end
			f.off=off
		else f.lock=nil;f.off*=1-ease(.045,dt) end
		T=T+f.off*w
		local bu,bl,bf=B[s..'UpperLeg'],B[s..'LowerLeg'],B[s..'Foot']
		local U0=hipW*bu.CFrame*bu.Transform;local L0=U0*bl.CFrame*bl.Transform
		local H=U0.Position
		local to=T.Position-H;local dist=math.min(to.Magnitude,f.a+f.b-.004)
		local dir=to.Unit
		local pole=L0.Position-H;pole-=dir*pole:Dot(dir)
		if pole.Magnitude<.02 then pole=base.LookVector-dir*base.LookVector:Dot(dir) end
		pole=pole.Unit
		local ca=math.clamp((f.a*f.a+dist*dist-f.b*f.b)/(2*f.a*dist),-1,1)
		local K=H+dir*(f.a*ca)+pole*(f.a*math.sqrt(1-ca*ca))
		local U1=CFrame.new(H)*swing((L0.Position-H).Unit,(K-H).Unit)*U0.Rotation
		bu.Transform=(hipW*bu.CFrame):ToObjectSpace(U1)
		local L1=U1*bl.CFrame*bl.Transform
		local F1=(L1*bf.CFrame).Position
		local A=H+dir*dist
		local L2=CFrame.new(L1.Position)*swing((F1-L1.Position).Unit,(A-L1.Position).Unit)*L1.Rotation
		bl.Transform=(U1*bl.CFrame):ToObjectSpace(L2)
		bf.Transform=CFrame.new(bf.Transform.Position)*(L2*bf.CFrame).Rotation:ToObjectSpace(T.Rotation)
	end
	-- the head: a level stare that ignores everything the body does
	if eye then
		local hb=B.Head;local neck=B.UpperTorso.TransformedWorldCFrame*hb.CFrame
		local rel=base:VectorToObjectSpace(eye-(neck.Position+Vector3.new(0,.6,0)))
		local y=math.clamp(math.atan2(-rel.X,-rel.Z),-RUN.HEAD_YAW,RUN.HEAD_YAW)+yaw
		local p=math.clamp(math.atan2(rel.Y,math.sqrt(rel.X*rel.X+rel.Z*rel.Z)),-RUN.HEAD_PITCH,RUN.HEAD_PITCH)
		if not self.hy then self.hy,self.hp=yaw,0 end
		local e=ease(RUN.HEAD_HALF,dt)
		self.hy+=wrap(y-self.hy)*e;self.hp+=(p-self.hp)*e
		local stare=CFrame.Angles(0,self.hy,0)*CFrame.Angles(self.hp,0,0)*CFrame.Angles(0,0,-RUN.HEAD_COCK)*self.headRest
		hb.Transform=hb.Transform:Lerp(CFrame.new(hb.Transform.Position)*neck.Rotation:ToObjectSpace(stare),w)
	end
	return true
end

return Anim
