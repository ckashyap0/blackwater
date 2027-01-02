--!nonstrict
-- (Nov 16) Marty's one rig, shared by every Marty effect (MartyPeek at the Level 5 gate, MartyFlash in the lift).
-- The model is ReplicatedStorage.MartyStages.PeekRig (skinned M4 rig, normal colours, glowing-eye overlay EyeGlow).
-- Poses come from Blender in armature space (Config.MartyPeekPoses format: 9 rotation numbers + 3 for the move, or
-- the compact form {qx,qy,qz,qw, x,y,z}); Build turns every pose into bone Transforms once, so playing them back is
-- a Lerp per bone. Only ever ONE copy of him is built at a time by each effect (never a second Marty).
local RS = game:GetService('ReplicatedStorage')
local Poses = require(RS.Game.Shared.Config.MartyPeekPoses)

local M = {}
-- (Dec 11, R48) REALISM: a living body on top of the baked poses (springy chest/head follow in Settle, an uneven
-- breath with lagging shoulders, sub-degree noise, a slow hip weight shift and a steadied head in Idle, crossfades and
-- a faint breath on poses held with M.Set every frame). false = every function runs its old code unchanged.
local REALISM = true

-- Blender armature space -> the feet frame (Roblox: X = his right, Y = up, -Z = the way he faces)
local BLEND = CFrame.fromMatrix(Vector3.zero, Vector3.new(-1, 0, 0), Vector3.new(0, 0, 1), Vector3.new(0, 1, 0))
local function bvec(t) return BLEND:VectorToWorldSpace(Vector3.new(t[1], t[2], t[3])) end
M.BLEND, M.bvec = BLEND, bvec

-- {qx,qy,qz,qw,x,y,z} -> the 12-number form
local function expand(d)
	if #d == 12 then return d end
	local _, _, _, r00, r01, r02, r10, r11, r12, r20, r21, r22 = CFrame.new(0, 0, 0, d[1], d[2], d[3], d[4]):GetComponents()
	return {r00, r01, r02, r10, r11, r12, r20, r21, r22, d[5], d[6], d[7]}
end
M.Expand = expand

-- the Blender glitch (Config.MartyGlitch) as pose sets G1..Gn, plus its frame order
function M.GlitchSets()
	local G = require(RS.Game.Shared.Config.MartyGlitch)
	local sets = {}
	for i, p in G.Poses do
		local s = {}
		for _, n in Poses.Order do s[n] = expand(p[n] or {0, 0, 0, 1, 0, 0, 0}) end
		sets['G' .. i] = s
	end
	return sets, G.Order, G.Fps
end

-- (Nov 25) THE BODY UNDER THE NEW FACE. PeekRig's Skin is the M4 skin (arms, hands, neck) WITH its old head; the
-- Blender face rig (Face + Teeth + Throat, 23 face bones) sits on top. Studio can't save an edited mesh yet, so the
-- old head is cut off here, once per client, with an EditableMesh: every face whose vertices are all above the
-- model's HeadCutMeshY (Skin mesh space) goes. The result is cached and applied to every built copy. If the cut can't
-- be made, the old head stays and the new face is hidden (his old face, no scream mouth) - never both at once.
local AssetService = game:GetService('AssetService')
local body = nil -- nil = not tried, false = failed, table = ready
local function cutBody(tpl)
	if body ~= nil then return body end
	local skin = tpl:FindFirstChild('Skin'); local cut = tpl:GetAttribute('HeadCutMeshY')
	if not (skin and cut and tpl:FindFirstChild('Face')) then body = false; return body end
	body = false
	local ok, res = pcall(function()
		local em = AssetService:CreateEditableMeshAsync(Content.fromUri(skin.MeshId), {FixedSize = false})
		local kill = {}
		for _, f in em:GetFaces() do
			local all = true
			for _, v in em:GetFaceVertices(f) do if em:GetPosition(v).Y < cut then all = false; break end end
			if all then table.insert(kill, f) end
		end
		for _, f in kill do em:RemoveFace(f) end
		em:RemoveUnused()
		local mn, mx = Vector3.one * math.huge, -Vector3.one * math.huge
		for _, v in em:GetVertices() do local p = em:GetPosition(v); mn = mn:Min(p); mx = mx:Max(p) end
		local mp = AssetService:CreateMeshPartAsync(Content.fromObject(em))
		return {mp = mp, c = (mn + mx) / 2, size = mx - mn}
	end)
	if ok and res then body = res else warn('[Marty] body cut failed: ' .. tostring(res)) end
	-- (Nov 25 b, Ryan: 'the eyebrows are off') his lash/liner cards (FaceCards) were pinned to his Head, so when his
	-- lids and brows moved they floated like a second pair of brows. Re-skinned here onto his eyelid bones: the upper
	-- lash rides LidUpper, the lower one LidLower (mixed with the head).
	if type(body) == 'table' then
		local okC, cards = pcall(function()
			local fc = tpl:FindFirstChild('FaceCards'); if not fc then return nil end
			local em = AssetService:CreateEditableMeshAsync(Content.fromUri(fc.MeshId), {FixedSize = false})
			local k = fc.Size.Y / fc.MeshSize.Y
			local headId = em:GetBoneByName('Head')
			local function cfIn(b) local c = fc.CFrame:ToObjectSpace(b.WorldCFrame); return CFrame.new(c.Position / k) * c.Rotation end
			local ids = {}
			for _, n in {'LidUpperL', 'LidUpperR', 'LidLowerL', 'LidLowerR'} do
				local b = tpl:FindFirstChild(n, true); if not b then return nil end
				ids[n] = em:AddBone({Name = n, ParentId = headId, CFrame = cfIn(b), Virtual = false})
			end
			local eyeY = cfIn(tpl:FindFirstChild('EyeL', true)).Position.Y
			-- (his left is -X in this mesh)
			for _, v in em:GetVertices() do
				local p = em:GetPosition(v)
				local s = p.X < 0 and 'L' or 'R'
				local up = math.clamp((p.Y - eyeY + .35) / .7, 0, 1)
				local bs, ws = {}, {}
				if up > 0 then table.insert(bs, ids['LidUpper' .. s]); table.insert(ws, up) end
				if up < 1 then table.insert(bs, ids['LidLower' .. s]); table.insert(ws, (1 - up) * .6); table.insert(bs, headId); table.insert(ws, (1 - up) * .4) end
				em:SetVertexBones(v, bs); em:SetVertexBoneWeights(v, ws)
			end
			return AssetService:CreateMeshPartAsync(Content.fromObject(em))
		end)
		if okC and cards then body.cards = cards else body.hideCards = true; warn('[Marty] lash cards: ' .. tostring(cards)) end
	end
	return body
end
-- (made ahead of time on the client, so the first catch never waits for it)
function M.Prewarm()
	local stages = RS:FindFirstChild('MartyStages')
	local tpl = stages and stages:FindFirstChild('PeekRig')
	if tpl and not tpl:GetAttribute('SkinHeadless') and game:GetService('RunService'):IsClient() then task.spawn(cutBody, tpl) end
end
local function fitBody(m)
	-- (Nov 25 e) the shipped body is already headless and the lash cards already ride his lids (Blender,
	-- BW_Marty_BodyHeadless.fbx): nothing to cut at runtime - EditableMesh is blocked for players (the game's
	-- Security setting), which is why the scream face never showed in play
	if m:GetAttribute('SkinHeadless') then return true end
	local skin = m:FindFirstChild('Skin'); local face = m:FindFirstChild('Face')
	if not (skin and face) then return true end
	if type(body) == 'table' then
		local k = skin.Size.Y / skin.MeshSize.Y
		local rest = skin.CFrame
		skin:ApplyMesh(body.mp)
		skin.Size = body.size * k
		skin.CFrame = rest * CFrame.new(body.c * k)
		local fc = m:FindFirstChild('FaceCards')
		if fc then
			if body.cards then local r = fc.CFrame; fc:ApplyMesh(body.cards); fc.CFrame = r
			elseif body.hideCards then fc.Transparency = 1 end -- (never floating lashes)
		end
		return true
	end
	-- no cut body (yet): his old head, the new face hidden
	for _, n in {'Face', 'Teeth', 'Throat'} do local p = m:FindFirstChild(n); if p then p.Transparency = 1 end end
	return false
end

-- builds the rig standing on `feet` (a CFrame at his feet, LookVector = the way he faces), with the given pose sets
local HIDE_LASHES = true
-- (Dec 24, Ryan: 'fix his mouth, I can see what's below his teeth, it's like a white thing') wide open, you looked past the
-- bottom of the throat piece at the skin of his own neck, and at the bare plate his lower teeth stand on. Three soft dark
-- shapes close it: gums round the foot of the lower teeth, a floor behind them, and a bigger bag behind the throat. Measured
-- on his real meshes (five views, shut to full scream): nothing shows outside his face, the teeth stay in sight.
-- (R91) the first two are gone: his new mouth has real gums, a tongue and a floor of its own. Only the dark bag is left.
-- {rides: 'teeth' = lower teeth | 'half' = half way between head and jaw, y, z, w, h, d, tilt deg, colour}
local MOUTH = {
	{'half', -.166, .0035, .379, .423, .267, 13.6, Color3.fromRGB(9, 3, 3)},
}
-- the roar opened him a third wider than the scream, further than his chin covers: its jaw stops at the scream's
local ROAR_JAW = .55
local JAW_BONES = {'Jaw', 'LowerTeeth', 'LowerLipL', 'LowerLipR', 'LipCornerL', 'LipCornerR'}
local function buildMouth(m, bones, rest, feet)
	local jaw, low, head = bones.Jaw, bones.LowerTeeth, bones.Head
	if not (jaw and low and head) then return nil end
	local jr = jaw.WorldCFrame
	local b0 = feet.Rotation + jr.Position
	local mo = {parts = {}, jaw = jr:ToObjectSpace(b0), low = low.WorldCFrame:ToObjectSpace(b0), shut = (rest.Head or head.WorldCFrame):ToObjectSpace(b0), scale = m:GetScale()}
	for i, d in MOUTH do
		local p = Instance.new('Part')
		p.Name = 'MouthFill'; p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.CastShadow = false
		p.Material = Enum.Material.Fabric; p.Color = d[8]; p.Size = Vector3.new(d[4], d[5], d[6]); p.Transparency = 1; p.CFrame = b0
		local sm = Instance.new('SpecialMesh'); sm.MeshType = Enum.MeshType.Sphere; sm.Parent = p
		p.Parent = m; mo.parts[i] = p
	end
	return mo
end
local function scaled(c, k) return CFrame.new(c.Position * k) * c.Rotation end
-- put them where the mouth is now. Only drawn while a face is being mixed; hidden the moment he moves without one
local function placeMouth(a, open)
	local mo = a.mouth; if not mo then return end
	local k = a.model:GetScale() / mo.scale
	local jaw = a.bones.Jaw.TransformedWorldCFrame * scaled(mo.jaw, k)
	local low = a.bones.LowerTeeth.TransformedWorldCFrame * scaled(mo.low, k)
	local half = (a.bones.Head.TransformedWorldCFrame * scaled(mo.shut, k)):Lerp(jaw, .5)
	for i, d in MOUTH do
		local p = mo.parts[i]
		p.CFrame = (d[1] == 'teeth' and low or half) * CFrame.new(0, d[2] * k, d[3] * k) * CFrame.Angles(math.rad(d[7]), 0, 0)
		p.Transparency = open and 0 or 1
	end
	mo.at = a.bones.Head.TransformedWorldCFrame.Position
end
function M.Build(feet, sets)
	local stages = RS:FindFirstChild('MartyStages')
	local tpl = stages and stages:FindFirstChild('PeekRig')
	if not tpl or not tpl.PrimaryPart then return nil end
	if body == nil and tpl:FindFirstChild('Face') and not tpl:GetAttribute('SkinHeadless') then cutBody(tpl) end -- (normally already made by Prewarm)
	local m = tpl:Clone()
	local faceOn = fitBody(m)
	-- (Dec 24) his lash strip rides his lids: with the mouth wide open the lids pull it through the skin and it shows as
	-- jagged black bits round both eyes. Never drawn on an effect rig (his lids are painted on the face itself)
	if HIDE_LASHES then local fc = m:FindFirstChild('FaceCards'); if fc then fc.Transparency = 1 end end
	local bones = {}
	for _, d in m:GetDescendants() do
		if d:IsA('Bone') then bones[d.Name] = d
		elseif d:IsA('BasePart') then d.Anchored = true; d.CanCollide = false; d.CanQuery = false; d.CanTouch = false end
	end
	for _, n in Poses.Order do if not bones[n] then m:Destroy() return nil end end
	-- fit: a frame on hips/head/legs in both spaces gives the turn, the head-hips length gives the scale
	local function frame(lt, head, ll, rl)
		local up = (head - lt).Unit
		local r = rl - ll; r = (r - up * r:Dot(up)).Unit
		return CFrame.fromMatrix(lt, r, up)
	end
	local P = function(n) return bones[n].WorldPosition end
	local Q = function(n) return bvec(Poses.Rest[n]) end
	local s = (P('Head') - P('LowerTorso')).Magnitude / (Q('Head') - Q('LowerTorso')).Magnitude
	local Gp = frame(P('LowerTorso'), P('Head'), P('LeftUpperLeg'), P('RightUpperLeg'))
	local Gq = frame(Q('LowerTorso') * s, Q('Head') * s, Q('LeftUpperLeg') * s, Q('RightUpperLeg') * s)
	m:PivotTo(feet * Gq * Gp:Inverse() * m:GetPivot())
	local root = m.PrimaryPart
	local rest = {}
	for _, n in Poses.Order do rest[n] = bones[n].WorldCFrame end
	-- (Dec 11) each body bone's own axes for small layered turns (M.Rot): X = his right, Y = up, Z = back, in the
	-- bone's rest frame, so a head roll is always about his nose line whatever the pose
	local axes = {}
	for _, n in Poses.Order do
		local r = rest[n]
		axes[n] = {X = r:VectorToObjectSpace(feet.RightVector), Y = r:VectorToObjectSpace(feet.UpVector), Z = r:VectorToObjectSpace(-feet.LookVector)}
	end
	local inv = feet:Inverse()
	local tf = {}
	for name, pose in sets or {} do
		local want, t = {}, {}
		for _, n in Poses.Order do
			local d = expand(pose[n] or {0, 0, 0, 1, 0, 0, 0})
			local rot = BLEND * CFrame.new(0, 0, 0, d[1], d[2], d[3], d[4], d[5], d[6], d[7], d[8], d[9]) * BLEND:Inverse()
			local change = feet * (CFrame.new(bvec({d[10], d[11], d[12]}) * s) * rot) * inv
			want[n] = change * rest[n]
			local par = Poses.Parents[n]
			local pw = par and want[par] or root.CFrame
			t[n] = (pw * bones[n].CFrame):Inverse() * want[n]
		end
		tf[name] = t
	end
	-- (Nov 16) no grey looks any more: he always keeps his own colours
	local gl = m:FindFirstChild('GreyLooks'); if gl then gl:Destroy() end
	local clip = m:FindFirstChild('Clipboard'); if clip then clip:Destroy() end
	local eyes = m:FindFirstChild('EyeGlow')
	-- (Nov 24) his face rig, when the model has it (Jaw, UpperLip, LipCornerL/R, BrowL/R, UpperTeeth, LowerTeeth: the
	-- Blender scream, Config.MartyScreamPose): each face bone's scream frame RELATIVE TO HIS HEAD, so the face plays
	-- the same on top of any body pose
	local face = nil
	-- (Nov 24 c) the real face rig: BW_Marty_FACS.fbx imports with a FaceControls (Roblox FACS, 42 poses authored in
	-- Blender on a DynamicHead joint). When it is there it drives the whole face and the old bone scream stays off.
	local fc = m:FindFirstChildWhichIsA('FaceControls', true)
	local fp = nil
	local okP, FP = pcall(require, RS.Game.Shared.Config.MartyFacePoses)
	if faceOn and bones.DynamicHead and bones.Jaw and okP then
		-- (Nov 24 d, Ryan: 'use Blender to animate like earlier') the face is BONE-driven from the Blender poses
		-- (Config.MartyFacePoses): per pose, each face bone's change in its OWN space, blended in MartyRig.FaceMix.
		-- The FaceControls would fight that, so this copy drops them.
		if fc then fc:Destroy(); fc = nil end
		local headRest = rest.Head or bones.Head.WorldCFrame
		fp = {rest = {}, poses = {}, order = {}}
		local seen = {}
		local function addOrder(n) if bones[n] and not seen[n] then seen[n] = true; table.insert(fp.order, n) end end
		addOrder('Jaw') -- (parents first: the lower lip and fangs ride the jaw)
		for _, pose in FP do for n in pose do if n ~= 'Jaw' then addOrder(n) end end end
		for _, n in fp.order do fp.rest[n] = headRest:Inverse() * bones[n].WorldCFrame end
		for name, pose in FP do
			local t = {}
			for n, d in pose do
				local b = bones[n]
				if b then
					local e = expand(d)
					local rot = BLEND * CFrame.new(0, 0, 0, e[1], e[2], e[3], e[4], e[5], e[6], e[7], e[8], e[9]) * BLEND:Inverse()
					local change = feet * (CFrame.new(bvec({e[10], e[11], e[12]}) * s) * rot) * inv
					local r0 = b.WorldCFrame
					t[n] = r0:Inverse() * (change * r0) -- (in the bone's own space: small, lerps cleanly)
				end
			end
			fp.poses[name] = t
		end
		if fp.poses.roar then for _, n in JAW_BONES do local d = fp.poses.roar[n]; if d then fp.poses.roar[n] = CFrame.identity:Lerp(d, ROAR_JAW) end end end
	elseif fc then
		for _, n in M.FACS do pcall(function() fc[n] = 0 end) end
	elseif bones.Jaw and bones.Head then
		local okF, F = pcall(require, RS.Game.Shared.Config.MartyScreamPose)
		if okF then
			face = {}
			local headRest = rest.Head or bones.Head.WorldCFrame
			for n, d in F do
				local b = bones[n]
				if b then
					local e = expand(d)
					local rot = BLEND * CFrame.new(0, 0, 0, e[1], e[2], e[3], e[4], e[5], e[6], e[7], e[8], e[9]) * BLEND:Inverse()
					local change = feet * (CFrame.new(bvec({e[10], e[11], e[12]}) * s) * rot) * inv
					local r0 = b.WorldCFrame
					face[n] = {bone = b, from = headRest:Inverse() * r0, to = headRest:Inverse() * (change * r0)}
				end
			end
			-- (parents first: the lower fangs ride the jaw)
			face.order = {'Jaw', 'UpperLip', 'LipCornerL', 'LipCornerR', 'BrowL', 'BrowR', 'UpperTeeth', 'LowerTeeth'}
		end
	end
	local throat = m:FindFirstChild('Throat')
	if throat then throat.Material = Enum.Material.Fabric; throat.Color = Color3.fromRGB(9, 3, 3) end -- (smooth plastic shone grey in a light)
	local rig = {model = m, bones = bones, tf = tf, base = m:GetPivot(), feet = feet, scale = s, eyes = eyes, face = face, fc = fc, fp = fp, axes = axes}
	if fp then
		rig.mouth = buildMouth(m, bones, rest, feet)
		if rig.mouth then
			local conn
			conn = game:GetService('RunService').Heartbeat:Connect(function()
				if not m.Parent then return end
				local mo = rig.mouth
				if mo.at and mo.parts[1].Transparency == 0 and (bones.Head.TransformedWorldCFrame.Position - mo.at).Magnitude > .03 then for _, p in mo.parts do p.Transparency = 1 end end
			end)
			m.Destroying:Connect(function() conn:Disconnect() end)
		end
	end
	return rig
end

-- (Nov 24 d) his face from the Blender poses: weights = {pose = w, ...} (stare, smirk, snarl, scream, jaw, funnel;
-- 0..1). Call after the body pose for the frame.
function M.FaceMix(a, weights)
	local fp = a and a.fp; if not fp then return false end
	local head = a.bones.Head.TransformedWorldCFrame
	local world = {}
	for _, n in fp.order do
		local c = fp.rest[n]
		for name, w in weights do
			local d = fp.poses[name] and fp.poses[name][n]
			if d and w ~= 0 then c = c * CFrame.identity:Lerp(d, math.clamp(w, 0, 1)) end
		end
		local want = head * c
		local b = a.bones[n]
		local par = b.Parent
		local pw = (par and par:IsA('Bone')) and (world[par.Name] or par.TransformedWorldCFrame) or b.Parent.CFrame
		b.Transform = (pw * b.CFrame):Inverse() * want
		world[n] = want
	end
	placeMouth(a, next(weights) ~= nil)
	return true
end

-- (Nov 24) the scream face: k = 0 (his normal face) .. 1 (the full scream; a little over 1 overshoots). Call it after
-- the body pose for the frame (it reads where his head is now).
function M.Face(a, k)
	if a.fp then
		-- (the Blender scream is already at full stretch: an overshoot past 1 maps into it, so 1.08 = the peak)
		return M.FaceMix(a, {scream = k / 1.08})
	end
	if a.fc then
		-- past 1 (the overshoot) the jaw cannot open further, so it goes into the brows and the snarl instead
		local over = math.max(0, k - 1)
		local want = {}
		for n, v in M.Expressions.scream do want[n] = v * math.min(k, 1) end
		want.Corrugator = (want.Corrugator or 0) + over * 2
		want.LeftNoseWrinkler = (want.LeftNoseWrinkler or 0) + over * 2
		want.RightNoseWrinkler = (want.RightNoseWrinkler or 0) + over * 2
		M.Expr(a, want)
		return true
	end
	local f = a.face; if not f then return false end
	local head = a.bones.Head.TransformedWorldCFrame
	local world = {}
	for _, n in f.order do
		local e = f[n]
		if e then
			local want = head * e.from:Lerp(e.to, k)
			local b = e.bone
			local par = b.Parent
			local pw = (par and par:IsA('Bone')) and (world[par.Name] or par.TransformedWorldCFrame) or b.Parent.CFrame
			b.Transform = (pw * b.CFrame):Inverse() * want
			world[n] = want
		end
	end
	return true
end
function M.HasFace(a) return a and (a.face ~= nil or a.fc ~= nil or a.fp ~= nil) end

-- (Nov 24 c) the FACS controls he has (Blender frames 1..42, same order)
M.FACS = {'JawDrop', 'JawLeft', 'JawRight',
	'LeftUpperLipRaiser', 'RightUpperLipRaiser', 'LeftLipStretcher', 'RightLipStretcher', 'LeftLowerLipDepressor', 'RightLowerLipDepressor',
	'LeftLipCornerPuller', 'RightLipCornerPuller', 'LeftLipCornerDown', 'RightLipCornerDown', 'LeftDimpler', 'RightDimpler',
	'LeftBrowLowerer', 'RightBrowLowerer', 'LeftInnerBrowRaiser', 'RightInnerBrowRaiser', 'LeftOuterBrowRaiser', 'RightOuterBrowRaiser',
	'LeftNoseWrinkler', 'RightNoseWrinkler', 'LeftCheekRaiser', 'RightCheekRaiser', 'LeftCheekPuff', 'RightCheekPuff',
	'LeftEyeClosed', 'RightEyeClosed', 'LeftEyeUpperLidRaiser', 'RightEyeUpperLidRaiser', 'Corrugator',
	'EyesLookLeft', 'EyesLookRight', 'EyesLookUp', 'EyesLookDown', 'Funneler', 'Pucker', 'LipsTogether', 'ChinRaiser', 'MouthLeft', 'MouthRight'}
-- his faces (values 0..1 per control). scream = the reference: jaw wide, both fang rows bared, lips peeled back and
-- stretched, brows crushed down and in, nose wrinkled, eyes wide and glaring
M.Expressions = {
	neutral = {},
	scream = {JawDrop = 1, LeftUpperLipRaiser = 1, RightUpperLipRaiser = 1, LeftLipStretcher = .9, RightLipStretcher = .9,
		LeftLowerLipDepressor = 1, RightLowerLipDepressor = 1, LeftBrowLowerer = 1, RightBrowLowerer = 1, Corrugator = .9,
		LeftNoseWrinkler = 1, RightNoseWrinkler = 1, LeftCheekRaiser = .6, RightCheekRaiser = .6,
		LeftEyeUpperLidRaiser = .5, RightEyeUpperLidRaiser = .5},
	smirk = {RightLipCornerPuller = .7, RightCheekRaiser = .3, LeftLipCornerDown = .2, LeftBrowLowerer = .35, Corrugator = .2},
	snarl = {LeftUpperLipRaiser = .6, RightUpperLipRaiser = .45, LeftNoseWrinkler = .7, RightNoseWrinkler = .5, JawDrop = .12,
		LeftBrowLowerer = .8, RightBrowLowerer = .8, Corrugator = .6},
	stare = {LeftEyeUpperLidRaiser = .8, RightEyeUpperLidRaiser = .8, LeftBrowLowerer = .3, RightBrowLowerer = .3, LipsTogether = .5},
	mutter = {JawDrop = .1, Funneler = .25, LeftBrowLowerer = .4, RightBrowLowerer = .4, Corrugator = .3},
}
-- set his face: `want` = an expression name or a {Control = value} table; controls not named go to 0. k scales it.
function M.Expr(a, want, k)
	if a and a.fp then
		if type(want) == 'string' then return M.FaceMix(a, {[want] = k or 1}) end
		return false
	end
	local fc = a and a.fc; if not fc then return false end
	if type(want) == 'string' then want = M.Expressions[want] or {} end
	k = k or 1
	for _, n in M.FACS do
		local v = math.clamp((want[n] or 0) * k, 0, 1)
		if fc[n] ~= v then fc[n] = v end
	end
	return true
end

------------------------------------------------------------------ (Dec 11) EASING, PER-BONE DELAY, GAIT, LAYERS
-- Research "Dec11 - Rig and Animation" (the eight upgrades). All opt-in: M.Pose(a, from, to, u) with no 5th
-- argument is exactly the old straight Lerp, so Floor 4 (Set/Build/Face only) and every older caller are untouched.
local Order, Parents = Poses.Order, Poses.Parents
local function clamp01(x) return x < 0 and 0 or (x > 1 and 1 or x) end
local Ease = {}
Ease.linear = function(x) return x end
Ease.smooth = function(x) x = clamp01(x); return x * x * (3 - 2 * x) end
Ease.smoother = function(x) x = clamp01(x); return x * x * x * (x * (x * 6 - 15) + 10) end
Ease.inOut = function(x) x = clamp01(x); return .5 - .5 * math.cos(math.pi * x) end
Ease.out = function(x) x = clamp01(x); local y = 1 - x; return 1 - y * y * y end -- fast start, soft finish
Ease['in'] = function(x) x = clamp01(x); return x * x * x end -- soft start, fast finish
Ease.outQuad = function(x) x = clamp01(x); return 1 - (1 - x) * (1 - x) end
Ease.inQuad = function(x) x = clamp01(x); return x * x end
M.Ease = Ease
local function easeFn(e) if type(e) == 'function' then return e end; return e and Ease[e] or nil end
local ARMS = {'LeftUpperArm', 'RightUpperArm'}
M.ARMS = ARMS
-- stand-up / unfold (#7, 1.6 s): hips and legs lead, chest and arms 0.2 s behind, head 0.4 s behind. Use as the
-- `delay` of M.Pose / M.BlendFrom (fractions of the move, so it scales to any length).
M.STAND = {UpperTorso = .125, LeftUpperArm = .125, LeftLowerArm = .125, LeftHand = .125,
	RightUpperArm = .125, RightLowerArm = .125, RightHand = .125, Head = .25}

-- opts (all optional): ease = a name in M.Ease or a function (per bone, after its delay); delay = {Bone = 0..<1}
-- (that bone starts later and still lands at u = 1); only = {Bone = true} (pose just those bones)
function M.Pose(a, from, to, u, opts)
	local A, B = a.tf[from], a.tf[to]
	if not opts then
		for _, n in Order do a.bones[n].Transform = A[n]:Lerp(B[n], u) end
		return
	end
	local e, delay, only = easeFn(opts.ease), opts.delay, opts.only
	for _, n in Order do
		if not only or only[n] then
			local v = u
			local d = delay and delay[n]
			if d and d > 0 then v = clamp01((u - d) / (1 - d)) end
			if e then v = e(v) end
			a.bones[n].Transform = A[n]:Lerp(B[n], v)
		end
	end
end

-- what the body bones hold right now (for a crossfade with M.BlendFrom)
function M.Snapshot(a)
	local s = {}
	for _, n in Order do s[n] = a.bones[n].Transform end
	return s
end
-- crossfade FROM a pose name (or a Snapshot) INTO what the bones hold now: w = 0 (all `from`) .. 1 (all now).
-- opts as M.Pose (ease, delay: M.STAND makes the hips lead an unfold)
function M.BlendFrom(a, from, w, opts)
	local A = type(from) == 'string' and a.tf[from] or from
	if not A then return end
	local e = easeFn(opts and opts.ease)
	local delay = opts and opts.delay
	for _, n in Order do
		local v = clamp01(w)
		local d = delay and delay[n]
		if d and d > 0 then v = clamp01((w - d) / (1 - d)) end
		if e then v = e(v) end
		if v < 1 and A[n] then local b = a.bones[n]; b.Transform = A[n]:Lerp(b.Transform, v) end
	end
end

-- a small turn about one of the bone's own axes ('X' his right, 'Y' up, 'Z' back), as a CFrame for M.Nudge
function M.Rot(a, name, axis, angle)
	local ax = a.axes and a.axes[name] and a.axes[name][axis]
	if not ax or angle == 0 then return CFrame.identity end
	return CFrame.fromAxisAngle(ax, angle)
end
-- turn one bone by `delta` (in its own posed frame, about its joint). Each child named in `keep` is turned back, so
-- that child and everything below it (a planted hand) stays exactly where it was.
function M.Nudge(a, name, delta, keep)
	local b = a.bones[name]
	if not b or delta == CFrame.identity then return end
	b.Transform = b.Transform * delta
	if keep then
		local inv = delta:Inverse()
		for _, c in keep do
			local cb = a.bones[c]
			if cb then cb.Transform = cb.CFrame:Inverse() * inv * cb.CFrame * cb.Transform end
		end
	end
end

-- (#1) GAIT. For a baked cycle prefix..1..n this finds each limb's planted frames from the poses themselves (hand or
-- foot at its lowest), then per limb: while planted, the cycle is re-timed so the hand/foot travels at an even rate
-- (the body moves evenly, so it stays stuck to the floor: no slide); in the air the step is eased (peels off slowly,
-- quick through the air, settles onto the floor). Torso and head keep the plain phase. Cached per rig and cycle.
local ENDS = {LeftArm = 'LeftHand', RightArm = 'RightHand', LeftLeg = 'LeftFoot', RightLeg = 'RightFoot'}
local LIMB = {LeftUpperArm = 'LeftArm', LeftLowerArm = 'LeftArm', LeftHand = 'LeftArm',
	RightUpperArm = 'RightArm', RightLowerArm = 'RightArm', RightHand = 'RightArm',
	LeftUpperLeg = 'LeftLeg', LeftLowerLeg = 'LeftLeg', LeftFoot = 'LeftLeg',
	RightUpperLeg = 'RightLeg', RightLowerLeg = 'RightLeg', RightFoot = 'RightLeg'}
local function fk(a, T)
	local W = {}
	for _, n in Order do
		local par = Parents[n]
		W[n] = (par and W[par] or CFrame.identity) * a.bones[n].CFrame * T[n]
	end
	return W
end
M.FK = fk
local function gait(a, prefix, n)
	a._gait = a._gait or {}
	local key = prefix .. n
	if a._gait[key] ~= nil then return a._gait[key] end
	local g = {}
	local W = {}
	for k = 1, n do
		local T = a.tf[prefix .. k]
		if not T then a._gait[key] = false; return false end
		W[k] = fk(a, T)
	end
	for limb, e in ENDS do
		local ys, zs, lo = {}, {}, math.huge
		for k = 1, n do local p = W[k][e].Position; ys[k] = p.Y; zs[k] = p.Z; lo = math.min(lo, p.Y) end
		local st = {}
		for k = 1, n do st[k] = ys[k] <= lo + .02 end
		local s = nil
		for k = 1, n do if st[k] and not st[((k - 2) % n) + 1] then s = k break end end
		if s then
			local len = 0
			while len < n and st[((s - 1 + len) % n) + 1] do len += 1 end
			local z = {}
			for j = 0, len - 1 do z[j] = zs[((s - 1 + j) % n) + 1] end
			if len >= 2 and len < n then g[limb] = {f0 = s - 1, sl = len - 1, z = z, len = len} end
		end
	end
	a._gait[key] = g
	return g
end
M.Gait = gait
local function remap(L, f, n, k)
	local rel = (f - L.f0) % n
	if rel <= L.sl then
		-- planted: even travel
		local z, sl = L.z, L.sl
		local z0, z1 = z[0], z[sl]
		if math.abs(z1 - z0) < 1e-4 then return f end
		local want = z0 + (z1 - z0) * rel / sl
		for j = 0, sl - 1 do
			local za, zb = z[j], z[j + 1]
			if (want - za) * (want - zb) <= 0 and za ~= zb then
				return (L.f0 + j + (want - za) / (zb - za)) % n
			end
		end
		return f
	end
	-- in the air: eased
	local sw = n - L.sl
	local x = (rel - L.sl) / sw
	x = x + k * (Ease.smooth(x) - x)
	return (L.f0 + L.sl + x * sw) % n
end
-- one frame of a baked cycle at `phase` (0..1 loops). opts: gait = false (plain, like the old cycle), swing = 0..1
-- (how eased the step in the air is; default .7)
function M.Cycle(a, prefix, n, phase, opts)
	local f = (phase % 1) * n
	local g = not (opts and opts.gait == false) and gait(a, prefix, n) or nil
	local k = opts and opts.swing or .7
	local fl = {}
	if g then for limb, L in g do fl[limb] = remap(L, f, n, k) end end
	for _, b in Order do
		local fb = fl[LIMB[b] or ''] or f
		local i = math.floor(fb)
		local u = fb - i
		a.bones[b].Transform = a.tf[prefix .. (i % n + 1)][b]:Lerp(a.tf[prefix .. ((i + 1) % n + 1)][b], u)
	end
end

------------------------------------------------------------------ (Dec 11, R48) REALISM helpers
-- quart in/out (the house fade)
local function quart(x) x = clamp01(x); if x < .5 then return 8 * x * x * x * x end; local y = 2 - 2 * x; return 1 - y * y * y * y / 2 end
-- a rotation as an axis * angle vector (radians), and back
local function rotvec(c)
	local ax, ang = c:ToAxisAngle()
	if ang > math.pi then ang -= 2 * math.pi end
	if ang ~= ang or math.abs(ang) < 1e-7 or ax.X ~= ax.X then return Vector3.zero end
	return ax * ang
end
local function rotOf(v) local m = v.Magnitude; if m < 1e-9 or m ~= m then return CFrame.identity end; return CFrame.fromAxisAngle(v / m, m) end
-- second-order follow of a rotation (t3ssel8r's f / zeta / r, semi-implicit Euler, in the follower's own frame): it
-- trails the target like a mass on a spring, with one small overshoot at zeta .7-.8 instead of a dead lag. S keeps
-- y (where it is), w (spin), xp (last target). dt is capped at 1/30 and k2 kept inside the stable range.
local function spring(S, x, dt, f, z, r)
	if not S.y then S.y = x; S.w = Vector3.zero; S.xp = x; return x end
	dt = math.min(math.max(dt or 0, 0), 1 / 30)
	if dt <= 0 then return S.y end
	local e = rotvec(S.y:Inverse() * x)
	if e.Magnitude > 1 then S.y = x; S.w = Vector3.zero; S.xp = x; return x end -- (a cut or a jump: never swing across it)
	local w2 = 2 * math.pi * f
	local k1, k2, k3 = z / (math.pi * f), 1 / (w2 * w2), r * z / w2
	k2 = math.max(k2, dt * dt / 2 + dt * k1 / 2, dt * k1)
	local xd = rotvec(S.xp:Inverse() * x) / dt
	S.xp = x
	local w = S.w + dt * (e + k3 * xd - k1 * S.w) / k2
	if w.Magnitude > 40 then w = w.Unit * 40 end
	S.w = w
	S.y = S.y * rotOf(w * dt)
	return S.y
end
-- the breath: in over 40 % (eased), out quicker over 35 %, then a still 25 % before the next one. x 0..1 -> 0..1
local function breathCurve(x)
	if x < .4 then return Ease.smooth(x / .4) end
	if x < .75 then return 1 - Ease.smooth((x - .4) / .35) end
	return 0
end
-- slow drift with no period the eye can find: two octaves (about 0.3 and 1.1 Hz), roughly -0.7..0.7
local function drift(t, seed) return math.noise(t * .3, seed, .5) * 1.3 + math.noise(t * 1.1, seed, 2.5) * .7 end
local HIPKEEP = {'UpperTorso', 'LeftUpperLeg', 'RightUpperLeg'}
local SHOULDER = {LeftUpperArm = {'LeftLowerArm'}, RightUpperArm = {'RightLowerArm'}}
-- one frame of life on whatever pose the bones hold. L = state table, br = breath size in degrees (as M.Idle),
-- keep = bones the chest turns back (planted hands), k = overall amount, period = mean seconds per breath.
-- Layers: hips roll toward one leg every 7-11 s (legs and chest held exactly, the chest counters a little);
-- chest breath (uneven, period jittered +-12 % per breath) + drift; shoulders rise ~0.15 s behind the chest
-- (forearms held, so hands stay put); the head is held still through all of it and given back only 30 % (his
-- stare stays on you while his body breathes), plus its own drift. All sub-degree apart from the breath itself.
local function life(a, L, dt, br, keep, k, period)
	dt = math.min(math.max(dt or 0, 0), 1 / 30)
	local t = os.clock()
	local b = a.bones
	if not (b.LowerTorso and b.UpperTorso and b.Head) then return end
	if not L.seed then L.seed = math.random() * 50 + .37; L.bp = math.random(); L.per = period * (.88 + math.random() * .24) end
	L.bp += dt / L.per
	if L.bp >= 1 then L.bp -= 1; L.per = period * (.88 + math.random() * .24) end
	-- weight shift
	L.wsNext = L.wsNext or t + 2 + math.random() * 4
	if t >= L.wsNext then
		local to = L.wsTo or 0
		L.wsFrom = L.ws or 0
		L.wsTo = (to == 0) and (math.random() < .5 and -1 or 1) or (math.random() < .75 and -to or 0)
		L.wsAt = t; L.wsLen = 1.2 + math.random() * .6; L.wsNext = t + 7 + math.random() * 4
	end
	if L.wsAt then L.ws = L.wsFrom + (L.wsTo - L.wsFrom) * quart((t - L.wsAt) / L.wsLen) end
	local s = math.rad(br) * k
	local seed = L.seed
	local ws = math.rad(math.min(math.abs(br), 1.5) * 1.4) * k * (L.ws or 0)
	local hipRoll = ws + s * .2 * drift(t, seed + 1)
	local hipYaw = .35 * ws + s * .15 * drift(t, seed + 2)
	M.Nudge(a, 'LowerTorso', M.Rot(a, 'LowerTorso', 'Z', hipRoll) * M.Rot(a, 'LowerTorso', 'Y', hipYaw), HIPKEEP)
	local chestX = s * (breathCurve(L.bp) * 2 - 1) + s * .3 * drift(t, seed + 3)
	local chestZ = -.4 * ws + s * .25 * drift(t, seed + 4)
	if L.kSrc ~= keep then
		L.kSrc = keep; L.kH = {'Head'}
		for _, n in keep do if n ~= 'Head' then table.insert(L.kH, n) end end
	end
	M.Nudge(a, 'UpperTorso', M.Rot(a, 'UpperTorso', 'X', chestX) * M.Rot(a, 'UpperTorso', 'Z', chestZ), L.kH)
	-- shoulders: a lift along his chest's up, a beat behind the chest, a third of its size (about 0.8 cm at breath 1)
	local lift = (a.scale or 4) * .008 * math.min(math.abs(br), 1.5) * k * breathCurve((L.bp - .15 / L.per) % 1)
	if lift > 1e-4 and a.axes and a.axes.UpperTorso then
		local up = b.UpperTorso.TransformedWorldCFrame:VectorToWorldSpace(a.axes.UpperTorso.Y)
		for arm, ks in SHOULDER do
			local ab = b[arm]
			if ab then M.Nudge(a, arm, CFrame.new(ab.TransformedWorldCFrame:VectorToObjectSpace(up) * lift), ks) end
		end
	end
	local headX = .3 * chestX + s * .35 * drift(t, seed + 5)
	local headY = s * .4 * drift(t, seed + 6)
	M.Nudge(a, 'Head', M.Rot(a, 'Head', 'X', headX) * M.Rot(a, 'Head', 'Y', headY) * M.Rot(a, 'Head', 'Z', .3 * chestZ))
end

-- (#2) head and chest trail the limbs by about 2 frames (30 fps), and every 4-6 s his head freezes for 0.4 s, then
-- catches up softly (no snap). Call AFTER the frame's pose, with dt. The chest lag is rotation only, and the arms
-- are turned back so planted hands never move. opts: lag (s), freeze = false, freezeTime (s)
function M.Settle(a, dt, opts)
	opts = opts or {}
	local L = a._lag
	if not L then L = {}; a._lag = L end
	local t = os.clock()
	if L.at and t - L.at > .25 then L.ut = nil; L.hd = nil; L.freezeUntil = nil end -- not used for a while: start fresh
	L.at = t
	if opts.freeze ~= false then
		L.nextFreeze = L.nextFreeze or t + 4 + math.random() * 2
		if not L.freezeUntil and t >= L.nextFreeze then
			L.freezeUntil = t + (opts.freezeTime or .4); L.nextFreeze = L.freezeUntil + 4 + math.random() * 2
		end
		if L.freezeUntil and t >= L.freezeUntil then L.freezeUntil = nil; L.resumeAt = t end
	else
		L.freezeUntil = nil
	end
	local ut, hd = a.bones.UpperTorso, a.bones.Head
	if not (ut and hd) then return end
	if REALISM then
		-- (R48) the chest and head follow like real mass (second order: a short trail, one small overshoot, settle).
		-- opts.lag maps to the spring rate (f = 1 / (2 pi lag)); the head freeze and soft resume are kept.
		if L.su and L.sat and t - L.sat > .25 then L.su = nil; L.sh = nil end
		L.sat = t
		local base = opts.lag and opts.lag > 0 and 1 / (2 * math.pi * opts.lag) or nil
		local fu, fh = base and base * 1.34 or 3.2, base and base * 1.09 or 2.6
		L.su = L.su or {}; L.sh = L.sh or {}
		local cu = ut.Transform
		local yu = spring(L.su, cu.Rotation, dt, fu, .75, .5)
		M.Nudge(a, 'UpperTorso', cu:Inverse() * (CFrame.new(cu.Position) * yu), ARMS)
		local ch = hd.Transform
		local yh
		if L.freezeUntil and L.sh.y then L.sh.xp = ch.Rotation; L.sh.w = Vector3.zero; yh = L.sh.y
		else yh = spring(L.sh, ch.Rotation, dt, fh, .7, 0) end
		hd.Transform = CFrame.new(ch.Position) * yh
		return
	end
	local tau = opts.lag or (2 / 30)
	local k = 1 - math.exp(-math.max(dt, 0) / tau)
	local kh = k
	if L.freezeUntil then kh = 0
	elseif L.resumeAt and t - L.resumeAt < .35 then kh = 1 - math.exp(-math.max(dt, 0) / .12) end
	local cu = ut.Transform
	L.ut = L.ut and L.ut:Lerp(cu.Rotation, k) or cu.Rotation
	M.Nudge(a, 'UpperTorso', cu:Inverse() * (CFrame.new(cu.Position) * L.ut), ARMS)
	local ch = hd.Transform
	L.hd = L.hd and L.hd:Lerp(ch, kh) or ch
	hd.Transform = L.hd
end

-- (#6) head-tilt cadence: a quick tick to 60 % (0.12 s), a 0.3 s hold, then the rest over 0.8 s. t in s -> 0..1
function M.TiltK(t)
	if t <= 0 then return 0 end
	if t < .12 then return .6 * Ease.outQuad(t / .12) end
	if t < .42 then return .6 end
	return .6 + .4 * Ease.inOut((t - .42) / .8)
end
-- (#5) peek: lean in over 0.9 s (ease-out), hold `hold` s (1.2-2), snap back out in 0.25 s (ease-in).
-- t in s -> amount 0..1 and whether it is over
function M.PeekK(t, hold)
	hold = hold or 1.6
	if t < .9 then return Ease.outQuad(t / .9), false end
	if t < .9 + hold then return 1, false end
	local x = (t - .9 - hold) / .25
	return 1 - Ease.inQuad(x), x >= 1
end

-- (#3 #6 #8) a still, living hold. o: from, to, u (the base pose, as M.Pose); breath = degrees of chest rise on a
-- `period` s sine (2.4; arms turned back so hands stay put); roll = degrees (#3: hold 1.5-3 s, then a head roll
-- over 1.2 s, next time back to level); tilt = degrees (#6: the tilt cadence, 3-5 s still between); twitch = true
-- (#8: a 0.06 s head twitch, at most one per 8 s). Turning a feature off eases the head back level.
function M.Idle(a, dt, o)
	local t = os.clock()
	local I = a._idle
	if not I or t - I.at > .5 then I = {t0 = t, ang = 0}; a._idle = I end
	I.at = t
	if o.from then M.Pose(a, o.from, o.to or o.from, o.u or 0) end
	local br = o.breath or 0
	if br ~= 0 and REALISM then
		life(a, I, dt, br, o.keep or ARMS, 1, o.period or 2.8)
	elseif br ~= 0 then
		M.Nudge(a, 'UpperTorso', M.Rot(a, 'UpperTorso', 'X', math.rad(br) * math.sin((t - I.t0) * 2 * math.pi / (o.period or 2.4))), o.keep or ARMS)
	end
	-- one head event at a time: roll (slow, even) or tilt (the tick cadence); each goes out, holds, comes back
	local want = o.roll or o.tilt
	if not I.evNext then I.evNext = t + 1.5 + math.random() * 1.5 end
	if want and t >= I.evNext and not I.ev then
		local to = (math.abs(I.ang) < .5) and ((math.random() < .5 and -1 or 1) * want) or 0
		I.ev = {from = I.ang, to = to, at = t, tick = (o.roll == nil) and to ~= 0}
	end
	if not want and math.abs(I.ang) > .01 and not (I.ev and I.ev.to == 0) then
		I.ev = {from = I.ang, to = 0, at = t}
	end
	if I.ev then
		local e = I.ev
		local x = t - e.at
		local k, done
		if e.tick then k = M.TiltK(x); done = x >= 1.22
		else local len = o.roll and 1.2 or 1; k = Ease.inOut(x / len); done = x >= len end
		I.ang = e.from + (e.to - e.from) * k
		if done then I.ev = nil; I.ang = e.to; I.evNext = t + (o.roll and (1.5 + math.random() * 1.5) or (3 + math.random() * 2)) end
	end
	if math.abs(I.ang) > .01 then M.Nudge(a, 'Head', M.Rot(a, 'Head', 'Z', math.rad(I.ang))) end
	if o.twitch then
		I.twNext = I.twNext or t + 8 + math.random() * 6
		if t >= I.twNext then I.twAt = t; I.twAxis = math.random() < .5 and 'X' or 'Y'; I.twSign = math.random() < .5 and -1 or 1; I.twNext = t + 8 + math.random() * 6 end
		if I.twAt and t - I.twAt < .06 then
			M.Nudge(a, 'Head', M.Rot(a, 'Head', I.twAxis, I.twSign * math.rad(6) * math.sin(math.pi * (t - I.twAt) / .06)))
		end
	end
end

-- crawl or hold, crossfaded (no pop when he stops and starts). o: prefix, n, phase, moving, idle (M.Idle opts),
-- settle (M.Settle opts)
function M.Locomote(a, dt, o)
	local L = a._loco
	if not L or L.prefix ~= o.prefix or os.clock() - L.at > .5 then L = {w = o.moving and 1 or 0, prefix = o.prefix}; a._loco = L end
	L.at = os.clock()
	L.w += ((o.moving and 1 or 0) - L.w) * (1 - math.exp(-math.max(dt, 0) / .12))
	local w = Ease.smooth(L.w)
	if w < .999 then M.Idle(a, dt, o.idle or {}) end
	if w > .001 then
		local snap = w < .999 and M.Snapshot(a) or nil
		M.Cycle(a, o.prefix, o.n, o.phase, o.cycle)
		M.Settle(a, dt, o.settle)
		if snap then M.BlendFrom(a, snap, w) end
	end
end

-- (R48) M.Set called every frame on a held pose (Floor 4's CCTV figure: Stand behind your friend, Wall1/Wall2 on
-- the wall feed). One-shot Sets, the first frame of a hold, glitch frames (G1..Gn) and a rig that just jumped
-- (moved over 3 studs) stay the old instant write. While held: switching to another pose after 1 s on the old one
-- crossfades over .4 s (quart, hips first, head last) instead of popping, and after .5 s a faint life layer fades
-- in (half of M.Idle's at breath 1: breath, drift, weight shift, steady head; hands kept where the pose put them).
local SETFADE = {ease = quart, delay = M.STAND}
local function setReal(a, name)
	if type(name) ~= 'string' or not a.tf[name] or string.match(name, '^G%d+$') then a._set = nil; return false end
	local t = os.clock()
	local S = a._set
	local m = a.model
	local piv = m and m:GetPivot().Position or Vector3.zero
	if not S or t - S.last > .25 or (piv - S.piv).Magnitude > 3 then
		a._set = {name = name, at = t, last = t, held = t, piv = piv, life = {}}
		return false
	end
	local dt = t - S.last
	if dt < .004 then -- (called twice in one frame: plain write, no fade)
		if name ~= S.name then S.name = name; S.at = t; S.from = nil end
		S.piv = piv
		return false
	end
	S.last = t; S.piv = piv
	if name ~= S.name then
		if t - S.at > 1 then S.from = M.Snapshot(a); S.fadeAt = t else S.from = nil end
		S.name = name; S.at = t
	end
	local A = a.tf[name]
	for _, n in Order do a.bones[n].Transform = A[n] end
	if S.from then
		local w = (t - S.fadeAt) / .4
		if w >= 1 then S.from = nil else M.BlendFrom(a, S.from, w, SETFADE) end
	end
	local k = .5 * Ease.smooth((t - S.held - .5) / .6)
	if k > 0 then life(a, S.life, dt, 1, ARMS, k, 3.2) end
	return true
end

function M.Set(a, name)
	if REALISM and setReal(a, name) then return end
	local A = a.tf[name]
	for _, n in Poses.Order do a.bones[n].Transform = A[n] end
end

-- (Dec 22, Ryan: 'make sure his eyes glow') M.Halo(a, k): a small burning point in each eye with a soft halo round it, seen
-- from up close and from down a hall. Drawn from code only (neon + stacked soft discs), hidden by walls and by his own
-- head like anything real. Call it every frame after the pose; k = 0 hides it. Lives in his model, so it goes with him.
local HALO = Color3.fromRGB(255, 226, 178)
local RINGS = {{1, .93}, {.66, .86}, {.4, .72}, {.22, .35}}
function M.Halo(a, k)
	k = math.clamp(k or 0, 0, 1.5)
	local h = a.halo
	if not h then
		if k <= 0 then return end
		h = {}
		for _, side in {'EyeL', 'EyeR'} do
			local b = a.bones[side]
			if b then
				local p = Instance.new('Part')
				p.Name = 'EyeSpark'; p.Shape = Enum.PartType.Ball; p.Size = Vector3.one * .055; p.Material = Enum.Material.Neon; p.Color = HALO
				p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.CastShadow = false; p.Transparency = 1
				local g = Instance.new('BillboardGui')
				g.Name = 'Halo'; g.Size = UDim2.fromScale(.62, .62); g.LightInfluence = 0; g.Brightness = 2.2; g.StudsOffset = Vector3.new(0, 0, .16); g.MaxDistance = 140; g.Adornee = p
				local rings = {}
				for i, r in RINGS do
					local f = Instance.new('Frame')
					f.AnchorPoint = Vector2.new(.5, .5); f.Position = UDim2.fromScale(.5, .5); f.Size = UDim2.fromScale(r[1], r[1]); f.BackgroundColor3 = HALO; f.BorderSizePixel = 0; f.BackgroundTransparency = 1; f.ZIndex = i
					local c = Instance.new('UICorner'); c.CornerRadius = UDim.new(.5, 0); c.Parent = f
					f.Parent = g; rings[i] = f
				end
				g.Parent = p; p.Parent = a.model
				table.insert(h, {part = p, bone = b, gui = g, rings = rings})
			end
		end
		a.halo = h
	end
	local hb = a.bones.Head
	local back = a.axes and a.axes.Head and a.axes.Head.Z
	local fwd = back and hb.TransformedWorldCFrame:VectorToWorldSpace(-back) or hb.TransformedWorldCFrame.LookVector
	local cam = workspace.CurrentCamera
	for _, e in h do
		local at = e.bone.TransformedWorldCFrame.Position + fwd * .075
		e.part.CFrame = CFrame.new(at)
		local d = cam.CFrame.Position - at
		local facing = d.Magnitude > .01 and math.clamp((fwd:Dot(d.Unit) - .05) / .3, 0, 1) or 0
		local v = k * facing
		e.part.Transparency = 1 - math.min(1, v)
		e.gui.Enabled = v > .01
		-- far away the halo is a touch bigger, so two points still read down a long hall
		local s = .5 + math.clamp(d.Magnitude - 10, 0, 40) * .012
		e.gui.Size = UDim2.fromScale(s, s)
		for i, r in RINGS do e.rings[i].BackgroundTransparency = 1 - (1 - r[2]) * math.min(1, v) end
	end
end
-- glowing eyes: k = 0 (off) .. 1 (full)
function M.Eyes(a, k)
	local e = a.eyes; if not e then return end
	-- (Nov 23 b) the glow mesh is never drawn: shrunk inside the eyes its eyeball geometry poked out under the lids as two
	-- white crescents by his nose (and full size it covered his face). Only the eye light shines now.
	-- (Nov 24 c) k > 1 = BURNING, for when he stands far off in the red (MartyGlow): the eye mesh is lit neon - from that
	-- far away (50+ studs, in the dark) it reads as two glowing eyes, never as the crescents it showed up close
	local burn = k > 1
	local t = burn and .08 or 1
	if e.Transparency ~= t then e.Transparency = t end
	if burn and e.Material ~= Enum.Material.Neon then e.Material = Enum.Material.Neon; e.Color = Color3.fromRGB(255, 214, 170) end
	local light = e:FindFirstChild('Glow')
	if light then light.Enabled = k > .05; light.Brightness = burn and 3 or 1.4 * k; light.Range = burn and 9 or 3 end
end

------------------------------------------------------------------ (Dec 20, agent scream) THE HEAD LEADS
-- A predator's head moves first and in decisions: it picks a target, snaps most of the way there in ~0.1 s, holds
-- dead still, then picks again (no lazy tracking). The chest gives a quarter of the turn a beat later. Call AFTER the
-- frame's pose (Locomote / Idle / Set). o: at = a world point to watch (nil = look ahead), scan = true (searching: he
-- sweeps the dark in uneven looks, with a slow listening head-cock now and then), k = 0..1 amount, maxYaw / maxPitch
-- (degrees, default 65 / 30), keep = bones the chest turns back (default the arms, so planted hands stay planted).
-- All angles are springs on goals that change in steps, so the head never pops even when the goal does.
local function smoothTo(x, g, dt, hl) return g + (x - g) * 2 ^ (-dt / hl) end
function M.Look(a, dt, o)
	o = o or {}
	dt = math.min(math.max(dt or 0, 0), 1 / 30)
	local hb, ut = a.bones.Head, a.bones.UpperTorso
	if not (hb and ut and a.axes and a.axes.Head) then return end
	local L = a._look
	local t = os.clock()
	if not L or t - L.at > .5 then L = {yaw = 0, pitch = 0, roll = 0, gy = 0, gp = 0, gr = 0, next = 0, kw = 0}; a._look = L end
	L.at = t
	local my, mp = math.rad(o.maxYaw or 65), math.rad(o.maxPitch or 30)
	L.kw = smoothTo(L.kw, o.k or 1, dt, .25)
	if t >= L.next then
		if o.at then
			local hw = hb.TransformedWorldCFrame
			local v = hw:VectorToObjectSpace(o.at - hw.Position)
			local ax = a.axes.Head
			local x, y, z = v:Dot(ax.X), v:Dot(ax.Y), v:Dot(ax.Z)
			local gy = math.clamp(-math.atan2(x, -z), -my, my)
			local gp = math.clamp(math.atan2(y, math.sqrt(x * x + z * z)), -mp, mp)
			-- a new look only when the target has moved enough to matter (decisions, not tracking)
			if math.abs(gy - L.gy) > math.rad(5) or math.abs(gp - L.gp) > math.rad(4) then L.gy, L.gp = gy, gp end
			L.gr = 0
			L.next = t + .18 + math.random() * .3
		elseif o.scan then
			L.gy = math.rad((math.random() * 2 - 1) * 55)
			L.gp = math.rad(math.random() * 10 - 4)
			L.gr = (math.random() < .35) and math.rad((math.random() < .5 and -1 or 1) * (8 + math.random() * 6)) or 0
			L.next = t + .9 + math.random() * 1.1
		else
			L.gy, L.gp, L.gr = 0, 0, 0
			L.next = t + .3
		end
	end
	-- the tick: fast to the goal (halflife .045 s), the roll (listening) slower
	-- (two chained smoothers: it starts from rest, so even the quick tick has no first-frame jump)
	L.sy = smoothTo(L.sy or 0, L.gy, dt, .04); L.sp = smoothTo(L.sp or 0, L.gp, dt, .04)
	L.yaw = smoothTo(L.yaw, L.sy, dt, .045)
	L.pitch = smoothTo(L.pitch, L.sp, dt, .05)
	L.roll = smoothTo(L.roll, L.gr, dt, .18)
	-- the chest follows a beat later, a quarter of the turn
	L.cy = smoothTo(L.cy or 0, L.yaw * .25, dt, .16)
	local k = L.kw
	if k < .001 then return end
	M.Nudge(a, 'UpperTorso', M.Rot(a, 'UpperTorso', 'Y', L.cy * k), o.keep or ARMS)
	M.Nudge(a, 'Head', M.Rot(a, 'Head', 'Y', (L.yaw - L.cy) * k) * M.Rot(a, 'Head', 'X', L.pitch * k) * M.Rot(a, 'Head', 'Z', L.roll * k))
end

return M
