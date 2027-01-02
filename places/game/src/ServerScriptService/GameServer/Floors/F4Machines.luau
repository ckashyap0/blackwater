--!strict
-- F4Machines (R64, items C1 to C3 of tasks/R56_floor4_action_plan.md): the pump dials, the radio and the wire box worked
-- with the hands on the machine instead of in a window. Every step is one short hold (Floors.StepHold on a plain
-- InteractionService hold), so E, a pad button and a held thumb all work with no new input code.
-- Off by default: Config.Level4.Machines. A machine only runs when every part it needs is on the floor; otherwise the
-- old window stays. All rules live here, on the server. Clients draw from attributes:
--   floor:  MachineDials/MachineRadio/MachineWires = true   DialNow = "10,42,26"   RadioStop = 1..6
--           WiresJoined = "lead:post,lead:post"
--   player: EHL4Wire = the lead (1 to 4) this player holds
local RunService = game:GetService('RunService')
local Config = require(game.ReplicatedStorage.Game.Shared.Config.Level4) :: any
local Refs = require(game.ReplicatedStorage.Game.Shared.Utilities.FloorRefs) :: any
local StepHold = require(script.Parent.StepHold) :: any
local Crew = require(script.Parent.F4Crew)

local M = {}
M.Switches = Config.Machines :: { [string]: boolean } -- (the development checks swap in their own)
M.HOLD = 0.3
M.SET_HOLD = 1
M.LEVER_BACK = 0.5 -- s a refused SET lever stays down before it springs back
M.WIRE_DROP = 8 -- studs from the box before a held wire is dropped
M.RADIO_TURNS = 3
M.NEEDS = {
	Dials = { 'DialDesk', 'DialKnob1', 'DialKnob2', 'DialKnob3', 'DialSet' },
	Radio = { 'RadioSet', 'RadioKnob', 'RadioDial' },
	Wires = {
		'WirePanel',
		'WireLead1',
		'WireLead2',
		'WireLead3',
		'WireLead4',
		'WirePost1',
		'WirePost2',
		'WirePost3',
		'WirePost4',
	},
} :: { [string]: { string } }

------------------------------------------------------------------ the rules, free of the floor
-- three marks a knob can reach, never on the first notch (where the needles start) and never all the same
function M.DrawDials(rng: Random): { number }
	local notches = Config.DialNotches
	local out: { number } = {}
	repeat
		for k = 1, 3 do
			out[k] = notches[rng:NextInteger(2, #notches)]
		end
	until not (out[1] == out[2] and out[2] == out[3])
	return out
end
function M.NextNotch(value: number): number
	local notches = Config.DialNotches
	local at = table.find(notches, value) or 0
	return notches[at % #notches + 1]
end
function M.NextStop(stop: number, count: number): number
	return stop % count + 1
end
function M.FirstStop(target: number, count: number): number
	return (target - 1 - M.RADIO_TURNS) % count + 1
end

-- the parts a player works besides the machine itself: they share its white line, so the line stays lit up close while
-- you look at a knob (ObjectiveController, OUTLINE_AS)
function M.Controls(job: string): { string }
	local out = {}
	for n, name in M.NEEDS[job] or {} do
		if n > 1 and name ~= 'RadioDial' then
			table.insert(out, name)
		end
	end
	return out
end

------------------------------------------------------------------ which machines run
-- floor model -> { Dials = true, ... }: switched on and complete
function M.Active(model: Instance): { [string]: boolean }
	local all = RunService:IsStudio() and workspace:GetAttribute('BWMachines') == true
	local on: { [string]: boolean } = {}
	for id, needs in M.NEEDS do
		if all or M.Switches[id] == true then
			local missing = nil
			for _, name in needs do
				local part = Refs.Find(model, name)
				if not part or not part:IsA('BasePart') then
					missing = name
					break
				end
			end
			if missing then
				warn('[ElevatorHorror] Level 4 machine ' .. id .. ' keeps its window: no part ' .. missing)
			else
				on[id] = true
			end
		end
	end
	return on
end

local Machines = {}
Machines.__index = Machines

-- floor: the Level4Floor object (its rules decide what is live; this module only adds the machines)
function M.new(floor: any, on: { [string]: boolean }): any
	return setmetatable({
		_floor = floor,
		_on = on,
		_ids = {} :: { [string]: { string } }, -- job -> interaction ids
		_dials = {} :: { number },
		_knobs = {} :: { any },
		_stop = 1,
		_joined = {} :: { [number]: number }, -- lead -> post
		_held = {} :: { [Player]: number },
		_saidAt = setmetatable({}, { __mode = 'k' }) :: any,
	}, Machines)
end

function Machines:_Register(
	job: string,
	id: string,
	ref: string,
	name: string, -- the prompt's title
	label: string,
	hold: number,
	can: (any) -> (boolean, string?),
	land: (any) -> (boolean, string?)
)
	local floor = self._floor
	local target = Refs.Get(floor.Model, ref) :: BasePart
	if target:GetAttribute('EHAimAssist') == nil and math.max(target.Size.X, target.Size.Y, target.Size.Z) < 2.5 then
		target:SetAttribute('EHAimAssist', 0.8) -- (small targets get aim slack, as on Floor 3: thumbs)
	end
	if target:GetAttribute('EHObjectName') == nil then
		target:SetAttribute('EHObjectName', name)
	end
	local function live(): boolean
		return floor:_Live() and floor._stage == 'Jobs' and not floor._done[job]
	end
	local machine = target.Parent
	floor._context.RegisterInteraction({
		interactionId = id,
		target = target,
		lineOfSightModel = if machine and machine:IsA('Model') then machine else nil,
		interactionType = 'Panel',
		label = label,
		holdDuration = hold,
		allowedRunPhases = { FloorActive = true },
		-- InteractionService asks this ten times a second for the whole crew: it answers and does nothing else
		canUse = function(player: any)
			if not live() or (job == 'Dials' and floor:_BehindDesk(player)) then
				return false, 'Unavailable'
			end
			return can(player)
		end,
		complete = function(player: any)
			if not live() then
				return false, 'Unavailable'
			end
			local ok, why = can(player)
			if not ok then
				return false, why
			end
			ok, why = land(player)
			if ok and typeof(player) == 'Instance' and not floor._done[job] then -- (the last step ends the work instead)
				floor._crew:Landed(player, job, os.clock(), floor:_Now())
			end
			return ok, why
		end,
	})
	self._ids[job] = self._ids[job] or {}
	table.insert(self._ids[job], id)
end
-- a job of single steps that never runs out: every landed hold calls step(player). label() carries a count ("TURN (2/6)"):
-- InteractionController keeps the prompt of such a job between two steps, any other one goes away for .6 s
function Machines:_Steps(
	job: string,
	id: string,
	ref: string,
	name: string,
	label: () -> string,
	step: (any) -> ()
): any
	local floor = self._floor
	local hold = StepHold.new({
		id = id,
		target = Refs.Get(floor.Model, ref),
		now = function()
			return floor:_Now()
		end,
		label = label,
		step = function(_, player)
			step(player)
		end,
	})
	self:_Register(job, id, ref, name, label(), M.HOLD, function(player)
		return hold:Can(player)
	end, function(player)
		return hold:Land(player)
	end)
	return hold
end

function Machines:Prepare()
	local model = self._floor.Model
	for id in M.NEEDS do
		model:SetAttribute('Machine' .. id, self._on[id] or nil)
	end
	if self._on.Dials then
		self:_PrepareDials()
	end
	if self._on.Radio then
		self:_PrepareRadio()
	end
	if self._on.Wires then
		self:_PrepareWires()
	end
end
-- the prompts of a job go with the job (Level4Floor:_Publish calls this)
function Machines:Enable(enable: (string, boolean) -> any, live: boolean)
	for job, ids in self._ids do
		for _, id in ids do
			enable(id, live and not self._floor._done[job])
		end
	end
	if self._on.Wires and live and not self._floor._done.Wires then
		for lead, post in self._joined do
			enable('BW4WireLead' .. lead, false)
			enable('BW4WirePost' .. post, false)
		end
	end
end

------------------------------------------------------------------ C1: three knobs and a SET lever
function Machines:_PublishDials()
	self._floor.Model:SetAttribute('DialNow', table.concat(self._dials, ','))
	for _, knob in self._knobs do
		knob:Refresh()
	end
end
function Machines:_PrepareDials()
	local floor = self._floor
	local first = Config.DialNotches[1]
	self._dials = { first, first, first }
	self:_PublishDials()
	for k = 1, 3 do
		self._knobs[k] = self:_Steps('Dials', 'BW4DialKnob' .. k, 'DialKnob' .. k, 'PUMP ' .. k, function()
			local at = table.find(Config.DialNotches, self._dials[k]) or 1
			return string.format('TURN (%d/%d)', at, #Config.DialNotches)
		end, function()
			self._dials[k] = M.NextNotch(self._dials[k])
			self:_PublishDials()
		end)
	end
	local lever = Refs.Get(floor.Model, 'DialSet') :: BasePart
	local pulls = 0
	self:_Register('Dials', 'BW4DialSet', 'DialSet', 'SET LEVER', 'PULL', M.SET_HOLD, function()
		return true, nil
	end, function(player)
		pulls += 1
		local mine = pulls
		lever:SetAttribute('EHWorkProgress', 1) -- (SetPieceController swings the part its LeverRef names)
		for k = 1, 3 do
			if self._dials[k] ~= floor._dials[k] then
				for n = 1, 3 do
					self._dials[n] = first
				end
				self:_PublishDials()
				floor:_Slip(player, 'DialDesk')
				task.delay(M.LEVER_BACK, function()
					if pulls == mine and lever.Parent then
						lever:SetAttribute('EHWorkProgress', 0)
					end
				end)
				return true, 'Wrong'
			end
		end
		floor:_FinishJob('Dials', player)
		return true, 'Set'
	end)
	lever:SetAttribute('EHWork', 1) -- (after RegisterInteraction, which clears both on a plain hold)
	lever:SetAttribute('EHWorkProgress', 0)
end

------------------------------------------------------------------ C2: the radio finds Marty
function Machines:_PrepareRadio()
	local floor = self._floor
	local stops = Config.RadioFrequencies
	local target = table.find(stops, floor._freq) or 1
	self._stop = M.FirstStop(target, #stops)
	floor.Model:SetAttribute('RadioStop', self._stop)
	self:_Steps('Radio', 'BW4RadioKnob', 'RadioKnob', 'RADIO', function()
		return string.format('TUNE (%d/%d)', self._stop, #stops)
	end, function(player)
		self._stop = M.NextStop(self._stop, #stops)
		floor.Model:SetAttribute('RadioStop', self._stop)
		if self._stop == target then
			floor:_FinishJob('Radio', player)
		end
	end)
end

------------------------------------------------------------------ C3: four real wires
function Machines:_HolderOf(lead: number): Player?
	for player, held in self._held do
		if held == lead then
			return player
		end
	end
	return nil
end
function Machines:_Hold(player: any, lead: number?)
	self._held[player] = lead
	if typeof(player) == 'Instance' then
		player:SetAttribute('EHL4Wire', lead)
	end
	self:_DrawWires()
end
function Machines:_DrawWires()
	local floor = self._floor
	local joined = {}
	for lead, post in self._joined do
		table.insert(joined, lead .. ':' .. post)
	end
	table.sort(joined)
	floor.Model:SetAttribute('WiresJoined', table.concat(joined, ','))
	local held = {}
	for _, lead in self._held do
		held[lead] = true
	end
	local ok, err = pcall(function()
		local cables = require(game.ReplicatedStorage.Game.Shared.Utilities.WireCables) :: any
		cables.Draw(floor.Model, floor._wireOrder, self._joined, held)
	end)
	if not ok then
		warn('[ElevatorHorror] Level 4 wires: ' .. tostring(err))
	end
end
function Machines:_PrepareWires()
	local floor = self._floor
	for lead = 1, 4 do
		self:_Register(
			'Wires',
			'BW4WireLead' .. lead,
			'WireLead' .. lead,
			'WIRE ' .. string.sub('ABCD', lead, lead),
			'TAKE',
			M.HOLD,
			function(player)
				local holder = self:_HolderOf(lead)
				if self._joined[lead] or holder == player then
					return false, 'Unavailable'
				end
				return holder == nil, if holder then 'Busy' else nil
			end,
			function(player)
				self:_Hold(player, lead) -- (a wire already in the hand drops back)
				return true, 'Taken'
			end
		)
	end
	for post = 1, 4 do
		self:_Register('Wires', 'BW4WirePost' .. post, 'WirePost' .. post, 'SOCKET', 'CONNECT', M.HOLD, function()
			for _, at in self._joined do
				if at == post then
					return false, 'Unavailable'
				end
			end
			return true, nil
		end, function(player)
			local lead = self._held[player]
			if lead == nil then
				-- (empty hands may press: the answer is the hint. Said here and not in canUse, which nobody presses)
				if os.clock() - (self._saidAt[player] or -math.huge) > 2 then
					self._saidAt[player] = os.clock()
					floor:_Toast(player, Config.Text.WireFirst)
				end
				return false, 'NoWire'
			end
			if floor._wireOrder[post] ~= lead then
				self:_Hold(player, nil)
				floor:_Slip(player, 'WirePost' .. post)
				return true, 'Wrong'
			end
			self._joined[lead] = post
			self:_Hold(player, nil)
			for i = 1, 4 do
				if not self._joined[i] then
					floor:_Publish()
					return true, 'Connected'
				end
			end
			floor:_FinishJob('Wires', player)
			return true, 'Done'
		end)
	end
	self:_DrawWires()
end

------------------------------------------------------------------ every step of the floor (5 times a second)
function Machines:Step()
	if not self._on.Wires then
		return
	end
	local box = Refs.Find(self._floor.Model, 'WirePanel')
	local over = self._floor._done.Wires or self._floor._stage ~= 'Jobs'
	for player in table.clone(self._held) do
		local root = Crew.RootOf(player)
		if
			over
			or not player.Parent
			or not Crew.Standing(player)
			or not box
			or not root
			or (root.Position - box.Position).Magnitude > M.WIRE_DROP
		then
			self:_Hold(player, nil)
		end
	end
end
function Machines:Stop()
	for player in table.clone(self._held) do
		self._held[player] = nil
		if typeof(player) == 'Instance' then
			player:SetAttribute('EHL4Wire', nil)
		end
	end
end

return M
