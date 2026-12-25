--!nonstrict
-- F3Figure (Dec 25, Ryan: 'custom animations of Marty, abstract scares'). One small helper for the big Floor 3 beats:
-- a copy of Marty that a beat can pose, crawl on ANY surface (wall, roof, under water, open air) and turn joint by joint.
-- Built on MartyRig + Config.MartyF3Poses; the master rig is built once and kept out of the world. Client only.
--   local f = F3Figure.New('S1')        a copy in a baked pose, not shown yet (nil if his model is missing)
--   f:Pose(name) f:Mix(a, b, u) f:Cycle('C', phase)     whole body
--   f:Turn(bone, axis, degrees, keep)   a layered turn on top ('X' his right, 'Y' up, 'Z' back); keep = bones turned back
--   f:Place(cf)                         cf = the frame at his feet: UpVector = out of the surface, LookVector = his front
--   f:Show(on) f:Destroy()
--   F3Figure.Stride                     studs his body covers in one crawl cycle (so hands never slide)
local Shared = game.ReplicatedStorage.Game.Shared
local Rig = require(Shared.Utilities.MartyRig)
local Poses = require(Shared.Config.MartyF3Poses)
local M = { Shown = 0, Frames = Poses.Frames, ARMS = Rig.ARMS or { 'LeftUpperArm', 'RightUpperArm' } }
local A = nil
function M.Master()
	if A and A.model then return A end
	local sets = {}
	for k, v in Poses.Poses do sets[k] = v end
	A = Rig.Build(CFrame.new(0, -1000, 0), sets)
	if not A then return nil end
	A.model.Name = 'F3FigureMaster'
	A.model.Parent = nil
	M.Stride = Poses.Stride / (Poses.Duty or 1) * (A.scale or 3.57)
	return A
end
-- where this copy of the floor stands compared with its authored place (dock at 0,-280,-8)
function M.Offset(floor) local d = floor:FindFirstChild('ElevatorDock', true) return d and d.Position - Vector3.new(0, -280, -8) or Vector3.zero end
-- 0..1 with a soft start and end; a quick grab; a slow settle
function M.Smooth(u) u = math.clamp(u, 0, 1) return u * u * (3 - 2 * u) end
function M.Smoother(u) u = math.clamp(u, 0, 1) return u * u * u * (u * (u * 6 - 15) + 10) end
local C = {}
C.__index = C
function M.New(pose)
	local a = M.Master()
	if not a then return nil end
	local m = a.model:Clone()
	m.Name = 'MartyF3Figure'
	local bones = {}
	for _, d in m:GetDescendants() do
		if d:IsA('Bone') then bones[d.Name] = d
		elseif d:IsA('BasePart') then d.Anchored = true d.CanCollide = false d.CanQuery = false d.CanTouch = false end
	end
	local f = setmetatable({ model = m, bones = bones, a = a }, C)
	f:Pose(pose or 'S1')
	return f
end
function C:Pose(name)
	for n, t in self.a.tf[name] or {} do local b = self.bones[n] if b then b.Transform = t end end
	return self
end
function C:Mix(from, to, u)
	local P, Q = self.a.tf[from], self.a.tf[to]
	if not (P and Q) then return self end
	for n, t in P do local b = self.bones[n] if b and Q[n] then b.Transform = t:Lerp(Q[n], u) end end
	return self
end
-- the pose it has now, part of the way toward a baked one
function C:Blend(name, u)
	for n, t in self.a.tf[name] or {} do local b = self.bones[n] if b then b.Transform = b.Transform:Lerp(t, u) end end
	return self
end
-- turn it to cf's rotation and put his HEAD at a point
function C:PlaceHead(point, rot)
	self:Place(rot.Rotation + point)
	return self:Place(self.at + (point - self:Head().Position))
end
function C:Cycle(prefix, phase)
	local n = M.Frames
	local f = (phase % 1) * n
	local i = math.floor(f)
	return self:Mix(prefix .. (i % n + 1), prefix .. ((i + 1) % n + 1), f - i)
end
function C:Turn(bone, axis, deg, keep)
	local b = self.bones[bone]
	if not b or deg == 0 then return self end
	local d = Rig.Rot(self.a, bone, axis, math.rad(deg))
	b.Transform = b.Transform * d
	if keep then
		local inv = d:Inverse()
		for _, n in keep do local c = self.bones[n] if c then c.Transform = c.CFrame:Inverse() * inv * c.CFrame * c.Transform end end
	end
	return self
end
function C:Place(cf) self.at = cf self.model:PivotTo(cf * self.a.feet:Inverse() * self.a.base) return self end
function C:Show(on)
	local want = on ~= false
	if want ~= (self.shown == true) then self.shown = want M.Shown += want and 1 or -1 self.model.Parent = want and workspace or nil end
	return self
end
-- his face, part of the way (k 0..1) toward these weights of Config.MartyFacePoses: {roar=1,stare=.5}. Call it after Place
function C:Face(weights, k)
	if not self.a.fp then return self end
	local w = {}
	for n, v in weights do w[n] = v * (k or 1) end
	pcall(Rig.FaceMix, { fp = self.a.fp, bones = self.bones }, w)
	return self
end
-- where his head is right now (worked out along the bones: the engine's own answer is a frame late)
function C:Head()
	local b = self.bones.Head
	if not b then return self.model:GetPivot() end
	local cf = CFrame.identity
	while b and b:IsA('Bone') do cf = b.CFrame * b.Transform * cf b = b.Parent end
	return b.CFrame * cf
end
function C:Destroy() self:Show(false) self.model:Destroy() end
return M
