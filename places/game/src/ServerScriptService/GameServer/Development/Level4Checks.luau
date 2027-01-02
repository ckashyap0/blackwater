--!nonstrict
-- Development checks for Level 4, the control room (R64, item A11 of tasks/R56_floor4_action_plan.md). Studio only; run
-- with Workspace.RunDevChecks = true. A copy of the Level 4 template, a stand-in floor context and stand-in players:
-- never the live run, never a real player. Marty is a dummy here; his chase has its own test at real speed.
-- A test that fails with "no part ..." means the model work of that item is not in the place yet.
local Checks = {}
Checks.Home = workspace -- where the copy lives while a test runs
Checks.Template = nil -- (to try the checks themselves: another floor model than the parked template)
Checks.Only = nil -- (and a list of test numbers, to run them in parts)
local V = Vector3.new

function Checks.Run()
	local root = script.Parent.Parent
	local Shared = game.ReplicatedStorage.Game.Shared
	local Floor = require(root.Floors.Level4Floor)
	local Crew = require(root.Floors.F4Crew)
	local Machines = require(root.Floors.F4Machines)
	local Policy = require(root.Data.ElevatorPolicy)
	local Config = require(Shared.Config.Level4)
	local Refs = require(Shared.Utilities.FloorRefs)
	local Rooms = require(Shared.Utilities.F4Rooms)
	local results = {}
	local count = 0
	local function test(name, fn)
		count += 1
		if Checks.Only and not table.find(Checks.Only, count) then
			return
		end
		local ok, err = xpcall(fn, debug.traceback)
		table.insert(results, { name = 'Level 4: ' .. name, passed = ok, error = not ok and tostring(err) or nil })
	end
	local function template()
		return Checks.Template or game.ServerStorage.GameAssets.FloorTemplates.Level4
	end
	local function at(model, x, y, z) -- a place in the numbers of the plan
		local anchor = Refs.Get(model, 'RebootZone').Position
		return V(anchor.X + x - Config.RoomsAnchor[1], anchor.Y + y + 127, anchor.Z + z - Config.RoomsAnchor[2])
	end
	-- a stand-in player: attributes like the real thing, a real body
	local serial = 0
	local function person(model, position)
		serial += 1
		local body = Instance.new('Model')
		local part = Instance.new('Part')
		part.Name = 'HumanoidRootPart'
		part.Size = V(2, 2, 1)
		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.Position = position
		part.Parent = body
		body.PrimaryPart = part
		local humanoid = Instance.new('Humanoid')
		humanoid.Parent = body
		body.Parent = model
		local attributes = {}
		local p = {
			UserId = -serial,
			Name = 'StandIn' .. serial,
			DisplayName = 'StandIn' .. serial,
			Character = body,
			Parent = game:GetService('Players'),
			toasts = {},
		}
		function p:GetAttribute(name)
			return attributes[name]
		end
		function p:SetAttribute(name, value)
			attributes[name] = value
		end
		function p.Go(where)
			body:PivotTo(CFrame.new(where))
		end
		return p
	end
	local function fixture(fn, setup)
		local model = template():Clone()
		if setup then
			setup(model)
		end
		model.Parent = Checks.Home
		local floor = Floor.new(model, 4)
		local env = { defs = {}, enabled = {}, crew = {}, completed = 0, model = model }
		local context = {
			RunId = 'HorrorFixture',
			IsSuspended = function()
				return false
			end,
			RegisterInteraction = function(def)
				env.defs[def.interactionId] = def
			end,
			RegisterItem = function() end,
			RegisterSocket = function() end,
			SetInteractionEnabled = function(id, on)
				env.enabled[id] = on
			end,
			SetStatus = function() end,
			GetPlayers = function()
				return env.crew
			end,
			DrainStamina = function()
				return true
			end,
			SetSpeedModifier = function()
				return true
			end,
			Damage = function()
				return true
			end,
			CompleteObjective = function()
				env.completed += 1
				return true, 'Test'
			end,
		}
		local ok, err = xpcall(function()
			floor:Prepare(context)
			if floor._marty then
				pcall(floor._marty.Stop, floor._marty)
			end
			local calls = {}
			floor._marty = setmetatable({}, {
				__index = function(_, key)
					if key == 'pos' or key == 'state' then
						return nil
					end
					return function()
						calls[key] = (calls[key] or 0) + 1
					end
				end,
			})
			env.marty = calls
			floor._Toast = function(_, player, text)
				table.insert(player.toasts, text)
			end
			floor:Activate()
			-- the step is driven by hand: the fixture's own clock would mix with it
			fn(floor, env)
		end, debug.traceback)
		floor:Destroy()
		assert(ok, err)
	end
	local function use(env, id, player)
		local def = assert(env.defs[id], 'no interaction ' .. id)
		local ok, why = def.canUse(player)
		if not ok then
			return false, why
		end
		return def.complete(player)
	end
	local function near(env, player, ref, dz)
		player.Go(Refs.Get(env.model, ref).Position + V(0, 0, dz or 4))
	end
	-- finish a job by its short way, machines or windows
	local function finish(floor, id, player)
		floor:_FinishJob(id, player)
	end
	local function text(env)
		return env.model:GetAttribute('TaskText')
	end
	local function restore(fn) -- machines switched on for one test only
		local ok, err = xpcall(fn, debug.traceback)
		Machines.Switches = Config.Machines
		assert(ok, err)
	end

	test('every part the scripts need today is on the floor', function()
		local model, missing = template(), {}
		local names = {
			'Keycard',
			'CardReader',
			'ServerDoor',
			'UploadTerminal',
			'WirePanel',
			'DialDesk',
			'RadioSet',
			'RadioDial',
			'RebootButton',
			'RebootScreen',
			'RebootZone',
			'CoreCap',
		}
		for i = 1, 3 do
			table.insert(names, 'KeycardSpot' .. i)
			table.insert(names, 'DialNeedle' .. i)
		end
		for i = 1, 5 do
			table.insert(names, 'BreakerHit' .. i)
		end
		for _, name in names do
			if not Refs.Find(model, name) then
				table.insert(missing, name)
			end
		end
		assert(#missing == 0, 'no part ' .. table.concat(missing, ', '))
	end)
	test('the restart lamp and the five breaker plates are on the floor (A7, A8)', function()
		local model, missing = template(), {}
		local lamp = Refs.Find(model, 'RebootLampSource')
		if not (lamp and lamp:FindFirstChildWhichIsA('Light')) then
			table.insert(missing, 'RebootLampSource')
		end
		for i = 1, 5 do
			local plate = Refs.Find(model, 'BreakerPlate' .. i)
			if not (plate and plate:FindFirstChildWhichIsA('SurfaceGui')) then
				table.insert(missing, 'BreakerPlate' .. i)
			end
		end
		assert(#missing == 0, 'no part ' .. table.concat(missing, ', '))
	end)
	test('a machine that is switched on has all its parts', function()
		local model = template()
		for id, needs in Machines.NEEDS do
			if Config.Machines[id] then
				for _, name in needs do
					assert(Refs.Find(model, name), id .. ' has no part ' .. name)
				end
			end
		end
	end)
	test('the rooms are where the job list says', function()
		local model = template()
		for _, job in Config.Jobs do
			local part = Refs.Get(model, job.id == 'Breakers' and 'BreakerHit3' or job.target)
			local room = Rooms.RoomAt(model, part.Position)
			assert(room == job.room, job.id .. ' is in ' .. tostring(room) .. ', the list says ' .. job.room)
		end
		assert(Rooms.RoomAt(model, at(model, 0, -125, -168)) == 'Core Room')
		assert(Rooms.RoomAt(model, at(model, 0, -125, -128)) == 'Hall B')
		assert(Rooms.RoomAt(model, at(model, 300, -125, -128)) == nil, 'a room far outside the floor')
		for i = 1, 3 do
			local spot = Refs.Get(model, 'KeycardSpot' .. i)
			local room = Rooms.RoomAt(model, spot.Position)
			assert(
				spot:GetAttribute('Room') == room,
				'KeycardSpot' .. i .. ' says ' .. tostring(spot:GetAttribute('Room')) .. ', it is in ' .. tostring(room)
			)
		end
	end)
	test('objective text is short, in sentence case and without key names', function()
		for key, line in Config.Text do
			assert(not line:find('%u%u'), 'Text.' .. key .. ' has a word in capitals')
			assert(not line:lower():find('press e'), 'Text.' .. key .. ' names a key')
			assert(#line <= 90, 'Text.' .. key .. ' is long')
		end
		assert(Config.Text.Chase == '...', 'the chase line is not "..."')
	end)

	test('stages run in order and the floor completes once', function()
		fixture(function(floor, env)
			local a = person(env.model, at(env.model, 0, -125, -168))
			env.crew = { a }
			assert(floor._stage == 'Keycard' and text(env) == 'Talk to Marty', 'first line: ' .. tostring(text(env)))
			floor._metMarty = true
			floor:_Publish()
			assert(text(env):find('keycard'), 'second line: ' .. tostring(text(env)))
			assert(not use(env, 'BW4JobUpload', a), 'a job opened before the door did')
			floor:_OpenDoor()
			assert(floor._stage == 'Jobs' and text(env) == string.format(Config.Text.Jobs, 0, 5))
			assert(not use(env, 'BW4Reboot', a), 'the core restarted before the jobs were done')
			for n, job in Config.Jobs do
				finish(floor, job.id, a)
				if n < #Config.Jobs then
					assert(
						floor._stage == 'Jobs' and text(env) == string.format(Config.Text.Jobs, n, 5),
						'count after ' .. job.id
					)
				end
			end
			assert(floor._stage == 'Reboot' and env.marty.Blackout == 1, 'no blackout after the last job')
			assert(text(env) == Config.Text.Reboot and env.model:GetAttribute('TaskTargets') == 'RebootButton')
			assert(use(env, 'BW4Reboot', a))
			floor._reboot.progress = 99.99
			floor:_RebootStep(1)
			assert(floor._stage == 'Lift' and env.completed == 1, 'the floor did not complete once')
			assert(env.model:GetAttribute('TaskActive') == false, 'the lift line shows before the chase')
			floor:_RebootStep(1)
			assert(env.completed == 1, 'the floor completed twice')
		end)
	end)
	test('the breakers follow the order and a wrong one trips them all', function()
		fixture(function(floor, env)
			local a = person(env.model, Refs.Get(env.model, 'BreakerHit3').Position + V(0, 0, 4))
			env.crew = { a }
			floor:_OpenDoor()
			local order = floor._order
			assert(use(env, 'BW4Breaker' .. order[1], a) and use(env, 'BW4Breaker' .. order[2], a))
			assert(not use(env, 'BW4Breaker' .. order[1], a), 'a breaker was pulled twice')
			use(env, 'BW4Breaker' .. order[4], a)
			assert(floor._breakerProgress == 0 and next(floor._flipped) == nil, 'the bank did not trip')
			assert(env.model:GetAttribute('SlipRoom') == 'Control Room', 'no slip in the Control Room')
			assert(env.model:GetAttribute('HurryScareAt') == nil, 'the first slip already hurried him')
			use(env, 'BW4Breaker' .. order[3], a)
			assert(env.model:GetAttribute('HurryScareAt') ~= nil, 'the second slip did not')
			for i = 1, 5 do
				assert(use(env, 'BW4Breaker' .. order[i], a), 'breaker ' .. i .. ' of the order')
			end
			assert(floor._done.Breakers)
		end)
	end)
	test('each window job ends with the right answer only', function()
		fixture(function(floor, env)
			local a = person(env.model, V(0, 0, 0))
			env.crew = { a }
			floor:_OpenDoor()
			local function open(id, ref)
				near(env, a, ref)
				if id == 'Dials' then
					a.Go(Refs.Get(env.model, ref).CFrame:PointToWorldSpace(V(0, 0, 4)))
				end
				assert(use(env, 'BW4Job' .. id, a), id .. ' did not open')
				return floor._locks[id].serial
			end
			local back = {}
			for post, lead in floor._wireOrder do
				back[lead] = post
			end
			local wrong = table.clone(back)
			wrong[1], wrong[2] = wrong[2], wrong[1]
			local cases = {
				Wires = { 'WirePanel', wrong, back },
				Dials = {
					'DialDesk',
					{ floor._dials[1] + 30, floor._dials[2], floor._dials[3] },
					table.clone(floor._dials),
				},
				Radio = { 'RadioSet', floor._freq + 4, floor._freq },
			}
			for id, case in cases do
				local s = open(id, case[1])
				floor:_OnTask(a, 'Done', id, s + 1, case[3])
				assert(not floor._done[id], id .. ' took an old window')
				floor:_OnTask(a, 'Done', id, s, case[2])
				assert(not floor._done[id], id .. ' took a wrong answer')
				floor:_OnTask(a, 'Done', id, s, 0 / 0)
				assert(not floor._done[id], id .. ' took a broken answer')
				floor:_OnTask(a, 'Done', id, s, case[3])
				assert(floor._done[id], id .. ' refused the right answer')
			end
			local s = open('Upload', 'UploadTerminal')
			floor:_OnTask(a, 'Done', 'Upload', s)
			assert(not floor._done.Upload, 'the upload finished at once')
			floor._locks.Upload.at -= Config.UploadSeconds
			a:SetAttribute('EHLifeState', 'Downed')
			floor:_OnTask(a, 'Done', 'Upload', s)
			assert(not floor._done.Upload, 'a player who is down finished the job')
			a:SetAttribute('EHLifeState', nil)
			floor:_OnTask(a, 'Done', 'Upload', s)
			assert(floor._done.Upload)
		end)
	end)
	test('a job is free again when its player goes down, leaves or walks off (A3)', function()
		fixture(function(floor, env)
			local a, b = person(env.model, V(0, 0, 0)), person(env.model, V(0, 0, 0))
			env.crew = { a, b }
			floor:_OpenDoor()
			for _, how in { 'down', 'leave', 'walk' } do
				near(env, a, 'UploadTerminal')
				near(env, b, 'UploadTerminal')
				assert(use(env, 'BW4JobUpload', a), 'did not open for ' .. how)
				local ok, why = use(env, 'BW4JobUpload', b)
				assert(not ok and why == 'Busy', 'two players at one terminal')
				if how == 'down' then
					a:SetAttribute('EHLifeState', 'Downed')
				elseif how == 'leave' then
					a.Parent = nil
				else
					a.Go(Refs.Get(env.model, 'UploadTerminal').Position + V(0, 0, 21))
				end
				floor:_Step(0.2)
				assert(use(env, 'BW4JobUpload', b), 'still locked after ' .. how)
				floor:_OnTask(b, 'Cancel', 'Upload')
				a.Parent = b.Parent
				a:SetAttribute('EHLifeState', nil)
				a:SetAttribute('EHL4Task', nil)
			end
		end)
	end)
	test('the dials have no prompt from behind the desk (A9)', function()
		fixture(function(floor, env)
			local a = person(env.model, V(0, 0, 0))
			env.crew = { a }
			floor:_OpenDoor()
			for _, x in { -5, -2, 2, 5 } do
				a.Go(at(env.model, x, -126, -104.5)) -- between the desk and the console wall
				assert(not use(env, 'BW4JobDials', a), 'a prompt from behind at x ' .. x)
				a.Go(at(env.model, x, -126, -96.5))
				assert(env.defs.BW4JobDials.canUse(a), 'no prompt from the front at x ' .. x)
			end
			a.Character = nil
			assert(floor:_BehindDesk(a) == false, 'a player without a body')
		end)
	end)

	test('the restart needs everyone who is on their feet (A4)', function()
		fixture(function(floor, env)
			local a = person(env.model, at(env.model, 0, -125, -168))
			local b = person(env.model, at(env.model, 0, -125, -100))
			env.crew = { a, b }
			floor:_OpenDoor()
			for _, job in Config.Jobs do
				finish(floor, job.id, a)
			end
			local ok, why = use(env, 'BW4Reboot', a)
			assert(
				not ok and why == 'CrewMissing' and a.toasts[#a.toasts]:find('1/2'),
				'restarted without the second player'
			)
			b:SetAttribute('EHLifeState', 'Downed')
			assert(use(env, 'BW4Reboot', a), 'a downed player blocked the restart')
		end)
	end)
	test('one idle player is fetched, one who moves is not (A4)', function()
		fixture(function(floor, env)
			local m = env.model
			local a, b = person(m, at(m, 0, -125, -168)), person(m, at(m, 0, -125, -100))
			env.crew = { a, b }
			floor:_OpenDoor()
			for _, job in Config.Jobs do
				finish(floor, job.id, a)
			end
			floor:_IdleStep()
			local home = Crew.RootOf(b).Position
			local track = floor._crew._tracks[b]
			assert(track, 'nobody watches the second player')
			track.since -= Crew.IDLE_SECONDS
			assert(not use(env, 'BW4Reboot', a))
			assert(
				floor._move and b.toasts[#b.toasts] == string.format(Config.Text.IdleCore, Crew.MOVE_DELAY),
				'no warning'
			)
			-- he moves again in the five seconds: nothing happens to him
			b.Go(home + V(3, 0, 0))
			floor:_IdleStep()
			floor:_IdleStep()
			assert(
				(Crew.RootOf(b).Position - home - V(3, 0, 0)).Magnitude < 0.1 and floor._reboot == nil,
				'moved although awake'
			)
			-- he does not: fetched, and the first press counts
			floor._crew._tracks[b].since -= Crew.IDLE_SECONDS
			assert(not use(env, 'BW4Reboot', a) and floor._move)
			floor._move.at = 0
			floor:_IdleStep()
			assert(floor:_InCore(b), 'not brought into the core room')
			assert(floor._reboot, 'the press did not count')
			assert(not floor._crew:CanMove(b, os.clock()), 'could be moved twice in a minute')
		end)
	end)
	test('the lift waits at a place that counts as inside (A4)', function()
		for _, x in { -3, 3, -1, 1 } do
			assert(Policy.InCabin(V(x, 24, 2.5)), 'x ' .. x)
		end
		-- two crew mates can stand near all four points: the third still gets a place
		fixture(function(floor, env)
			local slots = floor:_CoreSpots()
			local a, b, c = person(env.model, slots[1]), person(env.model, slots[4]), person(env.model, V(0, 0, 0))
			local crowd = { slots[1], slots[4] }
			local spot = Crew.FreeSpot(crowd, env.model, V(0, 0, -1), c, { a, b, c })
			assert(spot, 'no place left for the third')
			local free = Crew.FreeSpot(slots, env.model, V(0, 0, -1), c, { a, b, c })
			assert(free and math.abs(free.Position.X - slots[2].X) < 0.1, 'did not take the free place')
		end)
	end)
	test('the work mark follows the hands and goes with them (A13)', function()
		fixture(function(floor, env)
			local a = person(env.model, Refs.Get(env.model, 'BreakerHit3').Position + V(0, 0, 4))
			env.crew = { a }
			floor:_OpenDoor()
			a:SetAttribute('EHActiveInteraction', 'BW4Breaker2')
			a:SetAttribute('EHInteractionState', 'Holding')
			floor:_WorkStep()
			assert(a:GetAttribute('EHL4Working') == 'Breakers')
			a:SetAttribute('EHInteractionState', nil)
			floor:_WorkStep()
			assert(a:GetAttribute('EHL4Working') == 'Breakers', 'gone at once')
			floor._crew._work[a].at -= Crew.WORK_LINGER
			floor:_WorkStep()
			assert(a:GetAttribute('EHL4Working') == nil, 'never goes')
			assert(
				Crew.JobOf('BW4DialKnob2') == 'Dials'
					and Crew.JobOf('BW4JobUpload') == 'Upload'
					and Crew.JobOf('BW4Reboot') == nil
					and Crew.JobOf('BW4Fan1') == nil
			)
		end)
	end)

	test('dial marks sit on notches, never at the start, never all the same (C1)', function()
		local rng = Random.new(64)
		for _ = 1, 500 do
			local d = Machines.DrawDials(rng)
			assert(#d == 3 and not (d[1] == d[2] and d[2] == d[3]))
			for _, v in d do
				assert((table.find(Config.DialNotches, v) or 1) >= 2, 'mark ' .. v)
			end
		end
		local v = Config.DialNotches[1]
		for _ = 1, #Config.DialNotches do
			v = Machines.NextNotch(v)
		end
		assert(v == Config.DialNotches[1], 'the knob does not come round')
		for target = 1, #Config.RadioFrequencies do
			local stop = Machines.FirstStop(target, #Config.RadioFrequencies)
			for _ = 1, Machines.RADIO_TURNS do
				assert(stop ~= target, 'the radio starts on him')
				stop = Machines.NextStop(stop, #Config.RadioFrequencies)
			end
			assert(stop == target, 'three turns do not reach him')
		end
	end)
	-- the machines on stand-in parts, so the rules can be tried before the models exist
	local function machineParts(model)
		local function part(name, position)
			if Refs.Find(model, name) then
				return
			end
			local p = Instance.new('Part')
			p.Name = name
			p.Size = V(0.4, 0.4, 0.4)
			p.Anchored = true
			p.CanCollide = false
			p.Position = position
			p:SetAttribute('Ref', name)
			p.Parent = model
			Refs.Clear(model)
		end
		local desk, radio, box =
			Refs.Get(model, 'DialDesk').Position, Refs.Get(model, 'RadioSet').Position, Refs.Get(model, 'WirePanel')
		for k = 1, 3 do
			part('DialKnob' .. k, desk + V(3 * k - 6, 1, 2))
		end
		part('DialSet', desk + V(5, 1, 2))
		part('RadioKnob', radio + V(0.5, 0, 0.5))
		for i = 1, 4 do
			local y = 2 - 0.8 * i
			part('WireLead' .. i, box.CFrame:PointToWorldSpace(V(-1.5, y, 0.4)))
			part('WirePost' .. i, box.CFrame:PointToWorldSpace(V(1.5, y, 0.4)))
		end
	end
	local function machine(id, fn)
		restore(function()
			Machines.Switches = { [id] = true }
			fixture(function(floor, env)
				local a, b = person(env.model, V(0, 0, 0)), person(env.model, V(0, 0, 0))
				env.crew = { a, b }
				floor:_OpenDoor()
				assert(floor._machineOn[id], id .. ' did not switch on')
				assert(env.defs['BW4Job' .. id] == nil, id .. ' still has its window')
				-- InteractionService asks every canUse ten times a second: it may answer, never talk
				local outlined = ',' .. tostring(env.model:GetAttribute('TaskTargets')) .. ','
				for name, def in env.defs do
					if Crew.JobOf(name) == id then
						def.canUse(a)
						def.canUse(b)
						assert(#a.toasts == 0 and #b.toasts == 0, name .. ' says something although nobody pressed')
						assert(def.target:GetAttribute('EHObjectName'), name .. ' has no title')
						assert(outlined:find(',' .. def.target.Name .. ',', 1, true), name .. ' is not in the outline')
					end
				end
				fn(floor, env, a, b)
				assert(floor._done[id], id .. ' did not finish')
				for name, on in env.enabled do
					assert(not (on and Crew.JobOf(name) == id), name .. ' still has a prompt')
				end
			end, machineParts)
		end)
	end
	test('dials: knobs step, a wrong SET springs back, the right one finishes (C1)', function()
		machine('Dials', function(floor, env, a)
			local m = env.model
			assert(m:GetAttribute('DialNow') == '10,10,10')
			-- (a count in the label: without it the prompt goes away for .6 s after every notch)
			local function label(k)
				return Refs.Get(m, 'DialKnob' .. k):GetAttribute('EHInteractionLabel')
			end
			assert(use(env, 'BW4DialKnob2', a) and m:GetAttribute('DialNow') == '10,26,10')
			assert(label(2) == 'TURN (2/6)' and label(1) == 'TURN (1/6)', 'labels ' .. tostring(label(2)))
			use(env, 'BW4DialSet', a)
			assert(not floor._done.Dials and m:GetAttribute('DialNow') == '10,10,10', 'a wrong SET was accepted')
			assert(label(2) == 'TURN (1/6)', 'the label stayed on the old notch')
			assert(m:GetAttribute('SlipRef') == 'DialDesk')
			for k = 1, 3 do
				for _ = 2, table.find(Config.DialNotches, floor._dials[k]) do
					assert(use(env, 'BW4DialKnob' .. k, a))
				end
			end
			assert(m:GetAttribute('DialNow') == m:GetAttribute('DialTargets'), 'the needles are not on the marks')
			use(env, 'BW4DialSet', a)
		end)
	end)
	test('radio: three turns find him (C2)', function()
		machine('Radio', function(floor, env, a)
			for n = 1, Machines.RADIO_TURNS do
				assert(not floor._done.Radio, 'found after ' .. (n - 1))
				assert(use(env, 'BW4RadioKnob', a))
				local words = Refs.Get(env.model, 'RadioKnob'):GetAttribute('EHInteractionLabel')
				assert(words:find('%d+/%d+'), 'no count in ' .. tostring(words))
			end
			assert(Config.RadioFrequencies[env.model:GetAttribute('RadioStop')] == floor._freq)
		end)
	end)
	test('wires: right pairs only, two players at once, dropped when you leave (C3)', function()
		machine('Wires', function(floor, env, a, b)
			local m, order = env.model, floor._wireOrder
			local post = {}
			for p, lead in order do
				post[lead] = p
			end
			near(env, a, 'WirePanel', 2)
			near(env, b, 'WirePanel', 2)
			assert(
				not use(env, 'BW4WirePost1', a) and a.toasts[#a.toasts] == Config.Text.WireFirst,
				'no word about taking a wire first'
			)
			assert(m:GetAttribute('WiresJoined') == '', 'an empty hand joined a wire')
			assert(use(env, 'BW4WireLead1', a) and a:GetAttribute('EHL4Wire') == nil or floor._machines._held[a] == 1)
			local ok, why = use(env, 'BW4WireLead1', b)
			assert(not ok and why == 'Busy', 'two players took one wire')
			assert(use(env, 'BW4WireLead2', b))
			use(env, 'BW4WirePost' .. post[2], a)
			assert(m:GetAttribute('WiresJoined') == '' and floor._machines._held[a] == nil, 'a wrong pair was accepted')
			assert(use(env, 'BW4WirePost' .. post[2], b) and m:GetAttribute('WiresJoined') == '2:' .. post[2])
			assert(not use(env, 'BW4WireLead2', a), 'a joined wire came loose')
			assert(use(env, 'BW4WireLead1', a))
			a.Go(Refs.Get(m, 'WirePanel').Position + V(0, 0, 30))
			floor._machines:Step()
			assert(floor._machines._held[a] == nil, 'he walked off with the wire')
			near(env, a, 'WirePanel', 2)
			for _, lead in { 1, 3, 4 } do
				assert(use(env, 'BW4WireLead' .. lead, a) and use(env, 'BW4WirePost' .. post[lead], a))
			end
		end)
	end)

	test('both long halls are wide enough to run through (A10)', function()
		local model, narrow = template(), {}
		if not model:IsDescendantOf(workspace) then
			model = model:Clone()
			model.Parent = workspace
			task.wait()
		end
		for _, hall in { { 'Hall A', -64, 8 }, { 'Hall B', -128, 9 } } do
			for x = -86, 86, 4 do
				local free = Checks.FreeWidth(model, at(model, x, -126.5, hall[2]))
				if free < hall[3] then
					table.insert(narrow, string.format('%s x %d: %.1f', hall[1], x, free))
				end
			end
		end
		if model ~= template() then
			model:Destroy()
		end
		assert(#narrow == 0, 'narrow at ' .. table.concat(narrow, '; '))
	end)
	return { results = results }
end

-- the widest clear gap across a hall (along Z, 16 studs) at body height: half-stud slices that nothing solid touches
function Checks.FreeWidth(model, middle)
	local params = OverlapParams.new()
	params.RespectCanCollide = true
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { model }
	local best, run = 0, 0
	for i = 0, 31 do
		local slice = CFrame.new(middle + Vector3.new(0, 0, -7.75 + i * 0.5))
		local hit = workspace:GetPartBoundsInBox(slice, Vector3.new(1, 3.5, 0.4), params)
		if #hit == 0 then
			run += 0.5
			best = math.max(best, run)
		else
			run = 0
		end
	end
	return best
end

return Checks
