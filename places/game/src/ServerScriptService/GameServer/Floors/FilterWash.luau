--!strict
-- FilterWash (R60 C3): the filter hall's job on Floor 3, without the floor around it, so it can be tested in memory.
--   wheel shut, AIR, WASH on, WASH off while the glass is clear, wheel open. Several players work at different filters.
--   The last filter to start its wash turns black: it is shut and stays shut, and the stage ends when all others are back.
-- Attributes on the floor model (the client draws lamps, glass and spray from them, so late joiners see the same):
--   Wash<n> = Due | Washing | Service | Black      WashStep<n> = 1 to 5      WashClearAt<n> = server time the glass clears
--   WashAirAt<n> = server time of the last blow    WashTurned<n> = server time the black came (only after it came)
local Wash = {}
Wash.__index = Wash

export type Tuning = {
	Count: { number }, -- filters by crew size
	Clear: { number }, -- seconds from brown to clear, drawn per wash
	Grace: number, -- a stop this much too early still counts
	Hold: { Wheel: number, Air: number, Wash: number }, -- the script's hold; the service adds HoldExtra
	HoldExtra: number,
}
export type Host = {
	now: () -> number,
	alive: () -> number,
	set: (name: string, value: any) -> (),
	changed: () -> (), -- publish the bar, prompts and outlines
	finish: () -> (),
	event: (name: string, filter: number, player: any) -> (), -- Shut, Air, Start, Early, Stop, Open, Black
}
type Filter = { step: number, at: number, clearAt: number, started: boolean, turned: boolean, done: boolean }
export type Kind = 'Wheel' | 'Air' | 'Wash'

local LEFT, RIGHT = { 1, 2, 3 }, { 5, 6 } -- 4 is never washed: it is the one that floods
local KIND: { Kind } = { 'Wheel', 'Air', 'Wash', 'Wash', 'Wheel' }
local LAG = 0.15 -- a hold may land this much short of its length (server frames)

function Wash.new(host: Host, tuning: Tuning, rng: Random)
	return setmetatable({
		_host = host,
		_t = tuning,
		_rng = rng,
		_set = {} :: { [number]: Filter },
		_black = nil :: number?,
		_running = false,
		_over = false,
	}, Wash)
end
export type Wash = typeof(Wash.new((nil :: any) :: Host, (nil :: any) :: Tuning, Random.new()))

local function wanted(self: Wash): number
	return self._t.Count[math.clamp(self._host.alive(), 1, #self._t.Count)]
end

-- in filter order, so nothing depends on how a dictionary is walked
function Wash.List(self: Wash): { number }
	local out = {}
	for n = 1, 6 do
		if self._set[n] then
			table.insert(out, n)
		end
	end
	return out
end

function Wash._Put(self: Wash, n: number, step: number)
	local f = self._set[n]
	f.step, f.at = step, self._host.now()
	self._host.set('WashStep' .. n, step)
end

function Wash.Start(self: Wash)
	if self._running or self._over then
		return
	end
	self._running = true
	local a = LEFT[self._rng:NextInteger(1, #LEFT)]
	local b = RIGHT[self._rng:NextInteger(1, #RIGHT)]
	local picks, rest = { a, b }, {}
	for _, n in { 1, 2, 3, 5, 6 } do
		if n ~= a and n ~= b then
			table.insert(rest, n)
		end
	end
	for _ = 3, wanted(self) do
		table.insert(picks, (table.remove(rest, self._rng:NextInteger(1, #rest))))
	end
	for _, n in { 1, 2, 3, 5, 6 } do
		self._host.set('Wash' .. n, 'Service')
	end
	for _, n in picks do
		self._set[n] = { step = 1, at = 0, clearAt = 0, started = false, turned = false, done = false }
		self._host.set('Wash' .. n, 'Due')
		self:_Put(n, 1)
	end
	self._host.changed()
end

function Wash.Kind(self: Wash, n: number): Kind?
	local f = self._set[n]
	if not self._running or self._over or not f or f.done then
		return nil
	end
	return KIND[f.step]
end

function Wash.Can(self: Wash, kind: Kind, n: number): boolean
	return self:Kind(n) == kind
end

function Wash.Label(self: Wash, kind: Kind, n: number): string
	local f = self._set[n]
	if kind == 'Air' then
		return 'BLOW AIR'
	elseif kind == 'Wash' then
		if f and f.turned and f.step == 4 then
			return 'SHUT IT'
		end
		return if f and f.step == 4 then 'STOP WASH' else 'START WASH'
	end
	return (if f and f.step == 5 then 'OPEN FILTER ' else 'SHUT FILTER ') .. n
end

function Wash.Counts(self: Wash): (number, number)
	local done, all = 0, 0
	for _, f in self._set do
		all += 1
		if f.done then
			done += 1
		end
	end
	return done, all
end

function Wash._End(self: Wash, n: number)
	self._set[n].done = true
	local done, all = self:Counts()
	-- the black one is always among them: it is chosen before the last filter can come back (see Land and Step)
	if done == all and self._black then
		self._over = true
		self._host.changed()
		self._host.finish()
	else
		self._host.changed()
	end
end

-- a hold on this target has landed. False = refused, nothing changed
function Wash.Land(self: Wash, kind: Kind, n: number, player: any, force: boolean?): boolean
	if not self:Can(kind, n) then
		return false
	end
	local f, host, now = self._set[n], self._host, self._host.now()
	-- two players on one lever: a hold that began before this step existed belongs to the step before, and that one is done
	if not force and f.step > 1 and now - f.at < self._t.Hold[kind] + self._t.HoldExtra - LAG then
		return false
	end
	if f.step == 1 then
		host.set('Wash' .. n, 'Washing')
		host.set('Bed' .. n .. 'ShutAt', now)
		self:_Put(n, 2)
		host.event('Shut', n, player)
	elseif f.step == 2 then
		host.set('WashAirAt' .. n, now)
		self:_Put(n, 3)
		host.event('Air', n, player)
	elseif f.step == 3 then
		if not f.started then
			f.started = true
			if not self._black then
				local last = true
				for k, other in self._set do
					if k ~= n and not other.started then
						last = false
					end
				end
				if last then
					self._black = n
				end
			end
		end
		f.clearAt = now + self._rng:NextNumber(self._t.Clear[1], self._t.Clear[2])
		host.set('WashClearAt' .. n, f.clearAt)
		self:_Put(n, 4)
		host.event('Start', n, player)
	elseif f.step == 4 then
		if now + self._t.Grace < f.clearAt then
			host.set('WashClearAt' .. n, nil)
			self:_Put(n, 3)
			host.event('Early', n, player)
		elseif self._black == n then
			self:_Turn(n)
			host.set('Wash' .. n, 'Black')
			self:_Put(n, 5) -- the lever is up again. Nobody opens this one: _End marks it done
			host.event('Black', n, player)
			self:_End(n)
			return true
		else
			self:_Put(n, 5)
			host.event('Stop', n, player)
		end
	else
		host.set('Wash' .. n, 'Service')
		host.set('Bed' .. n .. 'ShutAt', nil)
		host.event('Open', n, player)
		self:_End(n)
		return true
	end
	host.changed()
	return true
end

function Wash._Turn(self: Wash, n: number)
	local f = self._set[n]
	if not f.turned then
		f.turned = true
		self._host.set('WashTurned' .. n, self._host.now())
	end
end

-- every server step: the black comes when the glass would have been clear, and a smaller crew gets fewer filters
function Wash.Step(self: Wash)
	if not self._running or self._over then
		return
	end
	local b = self._black
	if b then
		local f = self._set[b]
		if f.step == 4 and not f.turned and self._host.now() >= f.clearAt then
			self:_Turn(b)
			self._host.changed()
		end
	end
	if self._host.alive() < 1 then
		return
	end
	local want, dropped = wanted(self), false
	while true do
		local list, due = self:List(), {}
		for _, n in list do
			if self._set[n].step == 1 then
				table.insert(due, n)
			end
		end
		-- never the last one that is still due while none has turned black: it may have to be the black one
		if #list <= want or #due == 0 or (#due == 1 and not self._black) then
			break
		end
		local n = due[#due]
		self._set[n] = nil
		self._host.set('Wash' .. n, 'Service')
		self._host.set('WashStep' .. n, nil)
		dropped = true
	end
	if dropped then
		local done, all = self:Counts()
		if done == all and self._black then
			self._over = true
			self._host.changed()
			self._host.finish()
		else
			self._host.changed()
		end
	end
end

-- what the crew touches next: one Ref per filter. With nothing begun yet, the panel comes first
function Wash.Targets(self: Wash): { string }
	local out, begun = {}, false
	for _, n in self:List() do
		local kind = self:Kind(n)
		if self._set[n].step > 1 then
			begun = true
		end
		if kind then
			table.insert(
				out,
				(if kind == 'Wheel' then 'BedStand' elseif kind == 'Air' then 'WashAir' else 'WashLever') .. n
			)
		end
	end
	if not begun then
		table.insert(out, 1, 'BedBoard')
	end
	return out
end

export type Words = {
	Beds: string,
	BedsLeft: string,
	WashAir: string,
	WashStart: string,
	WashStop: string,
	WashOpen: string,
	WashBlack: string,
}
function Wash.Text(self: Wash, words: Words): string
	local done, all = self:Counts()
	local busy, one = 0, 0
	for _, n in self:List() do
		if self._set[n].step > 1 and not self._set[n].done then
			busy += 1
			one = n
		end
	end
	if busy == 1 then
		local f = self._set[one]
		if f.turned then
			return string.format(words.WashBlack, one)
		end
		local line = ({ '', words.WashAir, words.WashStart, words.WashStop, words.WashOpen })[f.step]
		return string.format(line, one)
	end
	local b = self._black
	if b and self._set[b].done then
		return words.BedsLeft
	end
	return string.format(words.Beds, done, all)
end

-- Studio only (Floor:Debug): the hall counts as washed
function Wash.Skip(self: Wash)
	self._over = true
	for n in self._set do
		self._host.set('Wash' .. n, 'Service')
		self._host.set('WashStep' .. n, nil)
	end
end

return Wash
