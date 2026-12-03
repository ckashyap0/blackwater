--!nonstrict
-- (Nov 16) Marty's one rig, shared by every Marty effect (MartyPeek at the Level 5 gate, MartyFlash in the lift).
-- The model is ReplicatedStorage.MartyStages.PeekRig (skinned M4 rig, normal colours, glowing-eye overlay EyeGlow).
-- Poses come from Blender in armature space (Config.MartyPeekPoses format: 9 rotation numbers + 3 for the move, or
-- the compact form {qx,qy,qz,qw, x,y,z}); Build turns every pose into bone Transforms once, so playing them back is
-- a Lerp per bone. Only ever ONE copy of him is built at a time by each effect (never a second Marty).
local RS = game:GetService('ReplicatedStorage')
local Poses = require(RS.Game.Shared.Config.MartyPeekPoses)

local M = {}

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
function M.Build(feet, sets)
	local stages = RS:FindFirstChild('MartyStages')
	local tpl = stages and stages:FindFirstChild('PeekRig')
	if not tpl or not tpl.PrimaryPart then return nil end
	if body == nil and tpl:FindFirstChild('Face') and not tpl:GetAttribute('SkinHeadless') then cutBody(tpl) end -- (normally already made by Prewarm)
	local m = tpl:Clone()
	local faceOn = fitBody(m)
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
	return {model = m, bones = bones, tf = tf, base = m:GetPivot(), feet = feet, scale = s, eyes = eyes, face = face, fc = fc, fp = fp}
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

function M.Pose(a, from, to, u)
	local A, B = a.tf[from], a.tf[to]
	for _, n in Poses.Order do a.bones[n].Transform = A[n]:Lerp(B[n], u) end
end

function M.Set(a, name)
	local A = a.tf[name]
	for _, n in Poses.Order do a.bones[n].Transform = A[n] end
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

return M
