--!nonstrict
-- THE DARK CLOSES IN (R112). Client only. The room round him goes, until he is the only thing left in the picture: what MartyCatch uses so that his hold runs on into
-- the scream without a cut. Made to end on a picture with nothing in it but him.
--   local e = DarkClose.New(out)      out = the way he faces (level)
--   e:Step(u, face, eye)              every frame; u 0..1 (1 = nothing is left), face = the middle of his face, eye = your eyes
--   e:Done()                          everything back at once (call it when the camera is somewhere else)
-- How: five black sheets make a tunnel from behind his head to behind you and come up out of nothing; whatever of the room stands inside that tunnel
-- thins out on this screen only; the lamps near it go down. No part of the room is moved or changed for anybody else.
local V = Vector3.new
local DarkClose = {}
DarkClose.__index = DarkClose
local BACK, HALF, TOP, LOW = 2.3, 4.2, 3.6, 5.2 -- studs from his face
local LAMPS = 34
local function sat(u) return math.clamp(u, 0, 1) end
local function smooth(u) u = sat(u) return u * u * (3 - 2 * u) end
function DarkClose.New(out)
	local self = setmetatable({ out = out, sheets = {}, parts = {}, seen = {}, guis = {}, lamps = nil }, DarkClose)
	local m = Instance.new('Model') m.Name = 'DarkClose'
	for i = 1, 5 do
		local p = Instance.new('Part')
		p.Anchored = true p.CanCollide = false p.CanQuery = false p.CanTouch = false p.CastShadow = false
		p.Material = Enum.Material.Neon p.Color = Color3.new(0, 0, 0) p.Transparency = 1 p.Parent = m
		self.sheets[i] = p
	end
	m.Parent = workspace
	self.model = m
	return self
end
local function ours(x)
	local top = x
	while top.Parent and top.Parent ~= workspace do top = top.Parent end
	return top == workspace.CurrentCamera or top.Name == 'DarkClose' or string.sub(top.Name, 1, 5) == 'Marty'
end
function DarkClose:_find(box, size)
	local op = OverlapParams.new()
	op.MaxParts = 400
	for _, p in workspace:GetPartBoundsInBox(box, size, op) do
		if not self.seen[p] then
			self.seen[p] = true
			if p:IsA('BasePart') and not ours(p) then
				if p.Transparency < 1 then table.insert(self.parts, { p = p, v = p.LocalTransparencyModifier }) end
				for _, x in p:GetChildren() do
					if x:IsA('Decal') then table.insert(self.parts, { p = x, v = x.LocalTransparencyModifier })
					elseif (x:IsA('SurfaceGui') or x:IsA('Beam') or x:IsA('ParticleEmitter')) and x.Enabled then table.insert(self.guis, x) end
				end
			end
		end
	end
end
function DarkClose:Step(u, face, eye)
	local out = self.out
	local right = out:Cross(Vector3.yAxis)
	local long = BACK + math.max((eye - face):Dot(out), 0) + 5
	local mid = face + out * (long / 2 - BACK)
	local rot = CFrame.fromMatrix(Vector3.zero, right, Vector3.yAxis, -out)
	local w, h, up = HALF * 2, TOP + LOW, (TOP - LOW) / 2
	local S = self.sheets
	S[1].Size = V(w, h, .1) S[1].CFrame = rot + (face - out * BACK + V(0, up, 0))
	for i, s in { -1, 1 } do S[1 + i].Size = V(.1, h, long) S[1 + i].CFrame = rot + (mid + right * (s * HALF) + V(0, up, 0)) end
	S[4].Size = V(w, .1, long) S[4].CFrame = rot + (mid + V(0, TOP, 0))
	S[5].Size = V(w, .1, long) S[5].CFrame = rot + (mid - V(0, LOW, 0))
	local k = smooth((u - .12) / .76)
	for _, p in S do p.Transparency = 1 - k end
	self.n = (self.n or 0) + 1
	if self.n % 4 == 1 then self:_find(rot + (mid + V(0, up, 0)), V(w, h, long)) end
	local gone = smooth((u - .3) / .62)
	for _, e in self.parts do if e.p.Parent then e.p.LocalTransparencyModifier = math.max(e.v, gone) end end
	if gone > .6 then for _, x in self.guis do x.Enabled = false end end
	if not self.lamps then
		self.lamps = {}
		for _, l in workspace:QueryDescendants('Light') do
			local p = l.Parent
			local at = p and (p:IsA('BasePart') and p.Position or p:IsA('Attachment') and p.WorldPosition)
			if l.Enabled and at and not ours(l) and (at - face).Magnitude < math.min(l.Range, 60) + 6 and #self.lamps < LAMPS then table.insert(self.lamps, { l = l, v = l.Brightness }) end
		end
	end
	local glow = 1 - smooth(u / .92)
	for _, e in self.lamps do
		if e.l.Parent then
			if e.now and e.l.Brightness ~= e.now then e.v = e.l.Brightness end -- (it flickers by itself: go down from where it is)
			e.l.Brightness = e.v * glow
			e.now = e.l.Brightness
		end
	end
end
function DarkClose:Done()
	for _, e in self.parts do if e.p.Parent then e.p.LocalTransparencyModifier = e.v end end
	for _, x in self.guis do if x.Parent then x.Enabled = true end end
	for _, e in self.lamps or {} do if e.l.Parent and e.l.Brightness == e.now then e.l.Brightness = e.v end end
	self.model:Destroy()
	table.clear(self.parts) table.clear(self.guis) self.lamps = {}
end
return DarkClose
