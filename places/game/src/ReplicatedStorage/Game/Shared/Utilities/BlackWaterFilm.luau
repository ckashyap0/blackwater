--!strict
-- (R60 D4) THE LOOK OF THE BLACK WATER ON FLOOR 3. Client only, presentation only: the server owns Head
-- (Floors.BlackWaterReach) and nothing here changes the rule, the reach or its timing.
-- The authored Seg boxes stay (invisible): they give the path. Over them this draws, from ReplicatedStorage.Game.Assets.BlackWaterFilm:
--   FilmA/B/C  one body piece per Seg, shown once the head has gone over it, scaled in from the middle
--   FilmHead   the front: one broad mass, a rivulet, loose drops and a tail that sinks into the body. It slides along the path and never fades in
--   FilmPool   the wet patch over the drain, while the reach is out at all
--   StainLook  a SurfaceAppearance: the dull look a piece takes while it dries (gone in STAIN seconds)
-- Every piece stays parented to the reach and hides with Transparency, because F3Beats.TimeSlip hides the film by
-- walking the folder once.
-- Kit meshes: Y up, flat side at the bottom, front -Z. BlackWaterController calls new / Step.
local Film = {}
Film.__index = Film

local BODY = { 'FilmA', 'FilmB', 'FilmC' }
local OVERLAP = 0.9 -- a Seg is this much longer than its stretch of path
local PIECE_OVERLAP = 0.6 -- a body piece is this much longer than its stretch. FilmA, B, C are cut from one running line with exactly this overlap
local TIP = 0.5 -- the fingers reach this far past Head
local COVER = 6.4 -- a body piece ends in a straight cut. It shows once the head is this far past it, so the cut lies under the wide part of the head, behind its bare spot
local AIM = 7.75 -- the straight head points at the path this far back. 7 to 8.5 covers every bend there is; 5.3 and 10 leave a bare strip
local FOLLOW = 6 -- how fast the drawn head follows the server's number (as before)
local GROW, SHRINK, STAIN = 0.6, 0.9, 20
local STAIN_ALPHA = 0.4 -- transparency of a fresh stain
local NARROW = 0.3
local SWELL, SWELL_SECONDS, REST_SECONDS = 0.15, 0.4, 0.5
local MOVING = 0.3 -- further than this from the server's number = the head is on the move
local SHOWN = 0.2 -- below this the reach is back in its drain

type Piece = {
	part: BasePart,
	size: Vector3,
	at: CFrame,
	look: SurfaceAppearance?,
	stain: SurfaceAppearance?,
	wet: boolean,
	dull: boolean,
	grow: number,
	alpha: number, -- transparency
	dry: number,
}
type Fields = {
	Head: number, -- where the head is drawn, studs from the drain
	Moving: boolean,
	_segs: { BasePart },
	_cum: { number },
	_pieces: { Piece },
	_head: BasePart,
	_headSize: Vector3,
	_pool: BasePart,
	_poolAlpha: number,
	_still: number,
	_swell: number,
}
export type View = typeof(setmetatable({} :: Fields, Film))

local function smooth(u: number): number
	local v = math.clamp(u, 0, 1)
	return v * v * (3 - 2 * v)
end

local function take(kit: Instance, name: string, parent: Instance): BasePart
	local part = (kit:FindFirstChild(name) :: BasePart):Clone()
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Transparency = 1
	part.Parent = parent
	return part
end

-- the art kit, or nil while it is not in the place (the controller then keeps the old drawing)
function Film.Kit(): Instance?
	local game_ = game:GetService('ReplicatedStorage'):FindFirstChild('Game')
	local assets = game_ and game_:FindFirstChild('Assets')
	local kit = assets and assets:FindFirstChild('BlackWaterFilm')
	if not kit then
		return nil
	end
	for _, name in { 'FilmA', 'FilmB', 'FilmC', 'FilmHead', 'FilmPool' } do
		local mesh = kit:FindFirstChild(name)
		if not mesh or not mesh:IsA('BasePart') then
			return nil
		end
	end
	return kit
end

-- the path point `s` studs from the drain, on the floor, looking along the path
function Film._At(self: View, s: number): CFrame
	local segs, cum = self._segs, self._cum
	local i = 1
	while i < #segs and s > cum[i] do
		i += 1
	end
	local seg = segs[i]
	local from = cum[i - 1] or 0
	local gap = seg.Size.Z - OVERLAP
	return seg.CFrame * CFrame.new(0, -seg.Size.Y / 2, gap / 2 - math.clamp(s - from, 0, gap))
end

function Film.new(folder: Instance, segs: { BasePart }, cum: { number }, kit: Instance, head: number): View
	local pieces: { Piece } = {}
	local stainLook = kit:FindFirstChild('StainLook')
	for i, seg in ipairs(segs) do
		for _, d in seg:GetChildren() do
			if d:IsA('Texture') then
				d.Transparency = 1 -- a Texture still draws on an invisible part
			end
		end
		local part = take(kit, BODY[(i - 1) % #BODY + 1], folder)
		part.Name = 'Film' .. i
		local length = seg.Size.Z - OVERLAP + PIECE_OVERLAP
		local size = Vector3.new(part.Size.X, part.Size.Y, length)
		-- every second piece lies .01 higher, so two pieces never fight for the same spot
		local lift = -seg.Size.Y / 2 + size.Y / 2 + (if i % 2 == 0 then 0.01 else 0)
		table.insert(pieces, {
			part = part,
			size = size,
			at = seg.CFrame * CFrame.new(0, lift, 0),
			look = part:FindFirstChildOfClass('SurfaceAppearance'),
			stain = if stainLook and stainLook:IsA('SurfaceAppearance') then stainLook:Clone() else nil,
			wet = false,
			dull = false,
			grow = 0,
			alpha = 1,
			dry = 0,
		})
	end
	local headPart, pool = take(kit, 'FilmHead', folder), take(kit, 'FilmPool', folder)
	headPart.Name, pool.Name = 'FilmHead', 'FilmPool'
	local self: View = setmetatable({
		Head = head,
		Moving = false,
		_segs = segs,
		_cum = cum,
		_pieces = pieces,
		_head = headPart,
		_headSize = headPart.Size,
		_pool = pool,
		_poolAlpha = 1,
		_still = REST_SECONDS,
		_swell = 0,
	}, Film)
	pool.CFrame = self:_At(0) * CFrame.new(0, pool.Size.Y / 2 + 0.005, 0)
	-- what is already wet when the player arrives is simply there
	for i, p in pieces do
		p.part.Size, p.part.CFrame = p.size, p.at
		if head >= cum[i] + COVER then
			p.wet, p.grow, p.alpha = true, 1, 0
			p.part.Transparency = 0
		end
	end
	return self
end

local function setDull(p: Piece, dull: boolean)
	if p.dull == dull then
		return
	end
	p.dull = dull
	if p.look and p.stain then
		p.look.Parent = if dull then nil else p.part
		p.stain.Parent = if dull then p.part else nil
	end
end

local function stepPiece(p: Piece, wet: boolean, dt: number, calm: boolean)
	if wet and not p.wet then
		p.wet, p.dry = true, 0
		setDull(p, false)
		-- under the head already, so it starts narrow and solid; without motion it fades instead
		p.grow = if calm then 1 else 0
		p.alpha = if calm then 1 else 0
	elseif not wet and p.wet then
		p.wet, p.dry, p.grow = false, 0, 1
		setDull(p, true) -- the head still lies on it, so nobody sees the shine go
	end
	if p.wet then
		p.grow = math.min(1, p.grow + dt / GROW)
		p.alpha = math.max(0, p.alpha - dt / GROW)
	elseif p.alpha < 1 then
		p.dry += dt
		if p.dry < SHRINK then
			p.alpha = math.max(p.alpha, STAIN_ALPHA * smooth(p.dry / SHRINK))
		else
			p.alpha = math.min(1, STAIN_ALPHA + (1 - STAIN_ALPHA) * (p.dry - SHRINK) / (STAIN - SHRINK))
		end
	end
	local width = p.size.X * (NARROW + (1 - NARROW) * smooth(p.grow))
	if math.abs(p.part.Size.X - width) > 1e-3 then
		p.part.Size = Vector3.new(width, p.size.Y, p.size.Z)
	end
	if p.part.Transparency ~= p.alpha then
		p.part.Transparency = p.alpha
	end
end

-- one frame. target = the server's Head; calm = Reduce Motion
function Film.Step(self: View, dt: number, target: number, calm: boolean)
	-- it gathers itself before it goes: one slow swell, then the head slides off
	local moving = math.abs(target - self.Head) > MOVING
	if moving and self._still >= REST_SECONDS and not calm and self.Head > SHOWN then
		self._swell = SWELL_SECONDS
	end
	self._still = if moving then 0 else self._still + dt
	self.Moving = moving
	local swell = 1
	if self._swell > 0 and not calm then
		self._swell = math.max(0, self._swell - dt)
		swell = 1 + SWELL * math.sin(math.pi * (1 - self._swell / SWELL_SECONDS))
	else
		self._swell = 0
		self.Head += (target - self.Head) * (1 - math.exp(-dt * FOLLOW))
	end

	local head = self.Head
	-- the head is long enough to cover the floor back to the last piece shown. The pieces nearest the end of a full reach
	-- never show at all: the head lies there
	for i, p in self._pieces do
		stepPiece(p, head >= self._cum[i] + COVER - (if p.wet then 0.1 else 0), dt, calm)
	end

	local out = head > SHOWN
	local part = self._head
	if out then
		-- near the drain the head is short: its back end never lies behind the drain by more than the pool covers
		local length = math.clamp(head + TIP + 2, 2.4, self._headSize.Z)
		part.Size = Vector3.new(self._headSize.X * swell, self._headSize.Y, length)
		local tip, back = self:_At(head), self:_At(head - AIM)
		local along = tip.Position - back.Position
		local face = if along.Magnitude > 0.5 then CFrame.lookAlong(tip.Position, along.Unit, tip.UpVector) else tip
		part.CFrame = face * CFrame.new(0, self._headSize.Y / 2 + 0.02, length / 2 - TIP)
	end
	local headAlpha = if out then 0 else 1
	if part.Transparency ~= headAlpha then
		part.Transparency = headAlpha
	end

	local poolAlpha = math.clamp(self._poolAlpha + (if out then -dt else dt) / GROW, 0, 1)
	if poolAlpha ~= self._poolAlpha then
		self._poolAlpha = poolAlpha
		self._pool.Transparency = 1 - smooth(1 - poolAlpha)
	end
end

-- how many meshes this reach may draw at once
function Film.Count(self: View): number
	return #self._pieces + 2
end

return table.freeze(Film)
