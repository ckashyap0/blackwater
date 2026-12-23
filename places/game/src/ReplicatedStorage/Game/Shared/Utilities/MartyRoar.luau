--!nonstrict
-- MARTY ROARS. One keyframed animation on top of his Stand pose (Dec 2 b rebuild, Ryan: 'ROAR ANIMATION SHOULD BE CLEAN
-- VERY CLEAN ... NO OVERLAPPING WITHIN MARTY'). Built from how a person actually screams/roars + the animation principles:
--   * anticipation: he draws a breath first - chest lifts, head tips back, lips part (a muscle extends before it
--     contracts; the breath tells you something is coming)
--   * the roar: chest drives FORWARD (the trunk squeezes the air out), head thrust out and up so the throat opens, jaw
--     wide. Arms pulled back and AWAY from his body, elbows bent, hands clawed - tense, never touching his hips, belt,
--     chest or face (the Nov 30 pose flung them forward and his fingers ended up in his belt; the wide spread also
--     pinched his shoulders).
--   * a slight overshoot as he throws into it, a held trembling sustain, then he lets it go
--   * overlapping action: head, forearms and hands trail the torso by a few hundredths of a second, all land together
-- Every bone runs through the same key times on a smooth spline (no step anywhere; worst case ~4.8 deg per frame at
-- 60 fps, on the forearm at the throw). Face and eye light are continuous curves.
--   Roar.Step(rig, e)  pose him at e seconds into the roar (call every frame, after any body pose)
--   Roar.Sound(at)     the roar itself (call once, at Roar.HIT)
-- (Dec 11, R48) REALISM: the roar is placed in the space around you. Set false for the old one-chord roar.
--   * it arrives late by distance (sound is slow: ~0.8 ms a stud, at most .12 s), so a far roar lands a beat late
--   * through a wall it is dull and quieter (one ray from your camera to his mouth at the hit)
--   * chest, then voice, then throat: the three layers start a few hundredths apart
--   * far away the hall rings after it; close up it stays dry, and he breathes out as he lets it go
local REALISM=true
local RS=game:GetService('ReplicatedStorage')
local Rig=require(RS.Game.Shared.Utilities.MartyRig)
local Order=require(RS.Game.Shared.Config.MartyPeekPoses).Order
local Fear=require(RS.Game.Shared.Utilities.MartyFear)
local okA,Anim=pcall(require,RS.Game.Shared.Utilities.MartyAnim) -- (Dec 12) the Blender scream curves (MartyAnim.ScreamFace)
-- (Dec 22 m) Floor 4 loads this module at its start and the catch scene only at the catch: load that one now too, so its
-- sounds are ready the first time he gets you
if game:GetService('RunService'):IsClient() then task.spawn(pcall,require,RS.Game.Shared.Utilities:FindFirstChild('MartyCatch')) end
local Roar={}
Roar.HIT=.32  -- the moment he throws himself into it (sound starts here)
Roar.LEN=1.55 -- the whole thing
local d=math.rad
local R=CFrame.Angles
-- key times (s) and the pose at each key: degrees {x,y,z} per bone (missing bone = his Stand pose)
-- signs (checked on the rig): UpperTorso/LowerTorso +X leans back; Head +X chin up; UpperArm +X forward, Left -Y / Right +Y
-- out from the body; LowerArm +X bends the elbow; Hand +X curls
local T={0,.30,.42,.60,1.12,1.55}
local K={
	{}, -- rest
	{UpperTorso={9,0,0},Head={7,0,0},LeftUpperArm={-5,-3,0},RightUpperArm={-5,3,0},LeftLowerArm={4,0,0},RightLowerArm={4,0,0}}, -- breath in
	{LowerTorso={-4,0,0},UpperTorso={-14,0,0},Head={21,0,0},LeftUpperArm={-22,-23,0},RightUpperArm={-22,23,0},
		LeftLowerArm={30,0,0},RightLowerArm={30,0,0},LeftHand={16,0,0},RightHand={16,0,0}}, -- thrown into it (small overshoot)
	{LowerTorso={-4,0,0},UpperTorso={-11,0,0},Head={18,0,0},LeftUpperArm={-18,-21,0},RightUpperArm={-18,21,0},
		LeftLowerArm={26,0,0},RightLowerArm={26,0,0},LeftHand={14,0,0},RightHand={14,0,0}}, -- the held roar
	{LowerTorso={-4,0,0},UpperTorso={-12,0,0},Head={19,0,0},LeftUpperArm={-19,-22,0},RightUpperArm={-19,22,0},
		LeftLowerArm={28,0,0},RightLowerArm={28,0,0},LeftHand={15,0,0},RightHand={15,0,0}}, -- still holding, emptying his lungs
	{}, -- rest
}
-- overlapping action: how far (s) each part trails the body
local LAG={Head=.035,LeftUpperArm=.02,RightUpperArm=.02,LeftLowerArm=.05,RightLowerArm=.05,LeftHand=.08,RightHand=.08}
local Z={0,0,0}
local function key(i,n) return K[i][n] or Z end
-- non-uniform Catmull-Rom (zero speed at the first/last key): smooth position AND speed through every key
local function spline(n,t)
	if t<=T[1] or t>=T[#T] then return Z end
	local i=1;while T[i+1]<t do i+=1 end
	local t0,t1=T[i],T[i+1];local h=t1-t0;local u=(t-t0)/h
	local p0,p1=key(i,n),key(i+1,n)
	local out={0,0,0}
	for c=1,3 do
		local m0,m1=0,0
		if i>1 then m0=(key(i+1,n)[c]-key(i-1,n)[c])/(T[i+1]-T[i-1]) end
		if i+1<#T then m1=(key(i+2,n)[c]-key(i,n)[c])/(T[i+2]-T[i]) end
		local u2,u3=u*u,u*u*u
		out[c]=(2*u3-3*u2+1)*p0[c]+(u3-2*u2+u)*h*m0+(-2*u3+3*u2)*p1[c]+(u3-u2)*h*m1
	end
	return out
end
local function smooth(u) u=math.clamp(u,0,1);return u*u*(3-2*u) end
local function smoother(u) u=math.clamp(u,0,1);return u*u*u*(u*(u*6-15)+10) end
-- ki = breath, kp = how far into the roar (0..1), face = mouth (one curve: lips part on the breath, the jaw tears open
-- over ~0.22 s as he throws himself forward, holds, closes with the body), shake = the tremble while he holds it
function Roar.Weights(e)
	local ki=smooth(e/Roar.HIT)*(1-smooth((e-Roar.HIT)/.12))
	local kp=smoother((e-Roar.HIT)/.12)*(1-smoother((e-1.12)/(Roar.LEN-1.12)))
	local open=.22*smooth(e/Roar.HIT)+(1.08-.22)*smoother((e-(Roar.HIT-.04))/.22)
	local face=open*(1-smoother((e-1.12)/(Roar.LEN-1.12)))
	local shake=smooth((e-Roar.HIT-.05)/.15)*(1-smooth((e-1.0)/.18))
	return ki,kp,face,shake
end
-- the offset (on top of Stand) for bone n at e seconds
function Roar.Pose(n,e)
	local lag=(LAG[n] or 0)*(1-smooth((e-1.3)/.25)) -- trailing parts catch up by the end
	local a=spline(n,e-lag)
	return R(d(a[1]),d(a[2]),d(a[3]))
end
-- (Dec 12, agent scream) opts.from = a Rig.Snapshot of what he held when the roar began (mid-stride in the hunt): the
-- roar eases in from it over BLEND_IN s instead of popping to his Stand pose on the first frame
local BLEND_IN=.24
function Roar.Step(rig,e,opts)
	local st=rig.tf.Stand;if not st then return end
	local _,kp,face,shake=Roar.Weights(e)
	for _,n in Order do
		local b=rig.bones[n]
		if b and st[n] then
			local rot=Roar.Pose(n,e)
			if shake>0 and (n=='Head' or n=='UpperTorso') then -- a smooth tremble (noise over time), never a jump
				local a=(n=='Head' and 2.2 or .8)*shake
				rot=rot*R(d(math.noise(e*13,1)*a),d(math.noise(e*13,2)*a),d(math.noise(e*13,3)*a))
			end
			b.Transform=st[n]*rot
		end
	end
	if opts and opts.from and e<BLEND_IN then pcall(Rig.BlendFrom,rig,opts.from,e/BLEND_IN,{ease=Rig.Ease.smooth}) end
	if okA and Anim.CURVES and rig.fp then
		-- (Dec 12) the face from the Blender curves: lips part on the breath, the jaw leads the tear-open exactly as the
		-- sound lands (Roar.HIT = curve time 0), lips/cheeks/lids a beat behind; it lets go with his body from 1.12 s
		pcall(Anim.ScreamFace,rig,e-Roar.HIT,1-smoother((e-1.12)/(Roar.LEN-1.12)))
	else
	pcall(Rig.Face,rig,face+.035*shake*math.noise(e*11,4))
	end
	Rig.Eyes(rig,.5+.5*kp) -- the eye light swells with the roar instead of switching
end
-- (REALISM) where the roar comes from: a Vector3, an Attachment or a part; nil = no place (plays flat)
local function sourcePos(at)
	if typeof(at)=='Vector3' then return at end
	if typeof(at)=='Instance' and at.Parent then
		if at:IsA('Attachment') then return at.WorldPosition end
		if at:IsA('BasePart') then return at.Position end
	end
	return nil
end
-- (REALISM) is a wall between your camera and him? Only collidable parts count (the baked meshes have no collision,
-- their old parts stay as invisible colliders, so those are the real walls); characters never block
local function occluded(from,to,at)
	local skip={}
	for _,p in game:GetService('Players'):GetPlayers() do if p.Character then table.insert(skip,p.Character) end end
	if typeof(at)=='Instance' then local m=at:FindFirstAncestorOfClass('Model');if m then table.insert(skip,m) end end
	local rp=RaycastParams.new();rp.FilterType=Enum.RaycastFilterType.Exclude;rp.FilterDescendantsInstances=skip;rp.RespectCanCollide=true
	local dir=to-from;if dir.Magnitude<1 then return false end
	return workspace:Raycast(from,dir*(1-.6/dir.Magnitude),rp)~=nil -- (stop just short of his mouth)
end
local function addFx(s,class,props) if not s or not s.Parent then return end;local e=Instance.new(class);for k,v in props do e[k]=v end;e.Parent=s end
local function realSound(at,vol)
	local pos=sourcePos(at)
	local cam=workspace.CurrentCamera
	local dist,blocked=0,false
	if pos and cam then
		dist=(cam.CFrame.Position-pos).Magnitude
		blocked=occluded(cam.CFrame.Position,pos,at)
	end
	local lag=pos and math.min(dist*.0008,.12) or 0
	-- three layers: chest (the roar), the voice catching (scream), the throat rasping (screech); each lets go a little
	-- earlier the later it started, so all three still release together near the 1.12 s release key
	local function layer(pool,delay,v,speed,far,life,fadeAfter)
		task.delay(delay,function()
			if typeof(at)=='Instance' and not at.Parent then at=pos end -- (he was cleaned up: stay where he was)
			local fa=math.max(.5,fadeAfter-(delay-lag)+(math.random()*2-1)*.08)
			local s=Fear.Cue(pool,{at=at,vol=v,speed=speed,near=10,far=far,life=life,fadeAfter=fa,fadeTime=.3})
			if not s then return end
			if blocked then
				s.Volume*=.7
				addFx(s,'EqualizerSoundEffect',{LowGain=1,MidGain=-4,HighGain=-14})
			end
			if dist>40 then addFx(s,'ReverbSoundEffect',{DecayTime=1.6,Density=.85,Diffusion=.9,WetLevel=-10,DryLevel=0}) end
		end)
	end
	layer('roar',lag,1.6*vol,.62,200,3,1.1)
	layer('scream',lag+.03+math.random()*.03,1.1*vol,.72,200,3,1)
	layer('screech',lag+.08+math.random()*.03,.45*vol,.55,160,2.5,.9)
	-- close and in sight: he empties his lungs as he lets go (a person, after the monster noise)
	if pos and dist<14 and not blocked then
		task.delay(lag+1.15,function()
			local where=(typeof(at)=='Instance' and at.Parent) and at or pos
			Fear.Cue('exhale',{at=where,vol=.3*vol,near=4,far=30,muffle=false,life=3,fadeAfter=1.8,fadeTime=.9})
		end)
	end
end
function Roar.Sound(at,vol)
	vol=vol or 1
	if REALISM then
		local ok=pcall(realSound,at,vol)
		if ok then return end -- (anything odd falls through to the old roar, so a roar always plays)
	end
	Fear.Cue('roar',{at=at,vol=1.6*vol,speed=.62,near=10,far=200,life=3,fadeAfter=1.1,fadeTime=.3})
	Fear.Cue('scream',{at=at,vol=1.1*vol,speed=.72,near=10,far=200,life=3,fadeAfter=1,fadeTime=.3})
	Fear.Cue('screech',{at=at,vol=.5*vol,speed=.55,near=10,far=160,life=2.5,fadeAfter=.9,fadeTime=.3})
end
return Roar
