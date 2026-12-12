--!nonstrict
-- Development checks for Level 1 (the main valve) and the ending. Studio only; run with Workspace.RunDevChecks = true.
-- Most checks build a small stand-in floor in code (every Ref the floor needs, a Flood folder) with a fake crew and
-- context, so the stage machine and both endings are tested before the real Level1 is built. The template check
-- reads ServerStorage.GameAssets.FloorTemplates.Level1 (or the authoring copy) and fails until the build sheet
-- (tasks/Floor1_build_sheet.md) is done.
local Checks = {}
function Checks.Run()
	local server = script.Parent.Parent
	local Floor = require(server.Floors.Level1Floor)
	local Config = require(game.ReplicatedStorage.Game.Shared.Config.Level1)
	local Cinematics = require(game.ReplicatedStorage.Game.Shared.Config.Cinematics)
	local Refs = require(game.ReplicatedStorage.Game.Shared.Utilities.FloorRefs)
	local Contract = require(game.ReplicatedStorage.Game.Shared.Contracts.FloorContract)
	local CS = game:GetService('CollectionService')
	local results = {}
	local function test(name, fn)
		local ok, err = xpcall(fn, debug.traceback)
		table.insert(results, { name = name, passed = ok, error = not ok and tostring(err) or nil })
	end

	-- every Ref the floor script reads, and every camera marker its cuts use
	local JOB_REFS = { 'SumpPump1', 'SumpPump2', 'PodFeed1', 'PodFeed2', 'MainWheelA', 'MainWheelB', 'Isolator' }
	local ZONE_REFS = {
		'ValveHallZone',
		'PodZone',
		'ShaftExitZone',
		'ClimbCheckpoint',
		'ObjectivePanel',
		'MainValve',
		'PodDoor',
		'ShaftExit',
	}
	local function cutMarkers()
		local t = {}
		for _, cut in Cinematics.Level1 do
			for _, s in cut.shots do
				t[s.from] = true
				t[s.to] = true
			end
		end
		return t
	end

	-- a stand-in floor: one part per Ref, laid out on a line far from the map, plus a Flood folder
	local function standIn()
		local m = Instance.new('Model')
		m.Name = 'Level1Fixture'
		m:SetAttribute('EncounterId', 'Level1')
		local x = 0
		local function part(ref, size)
			local p = Instance.new('Part')
			p.Name = ref
			p.Anchored = true
			p.CanCollide = false
			p.Size = size or Vector3.new(2, 2, 2)
			p.Position = Vector3.new(5000 + x, 500, 5000)
			x += 30
			p:SetAttribute('Ref', ref)
			p.Parent = m
			return p
		end
		for _, r in JOB_REFS do
			part(r)
		end
		for _, r in ZONE_REFS do
			part(r, Vector3.new(10, 10, 10))
		end
		local flood = Instance.new('Folder')
		flood.Name = 'Flood'
		flood.Parent = m
		CS:AddTag(flood, 'BWRisingWater')
		local surf = Instance.new('Part')
		surf.Name = 'Surface'
		surf.Anchored = true
		surf.Size = Vector3.new(40, 0.2, 40)
		surf.Position = Vector3.new(5000, 490, 5100)
		surf.Parent = flood
		local vol = Instance.new('Part')
		vol.Name = 'Volume'
		vol.Anchored = true
		vol.CanCollide = false
		vol.Size = Vector3.new(40, 30, 40)
		vol.Position = Vector3.new(5000, 500, 5100)
		vol.Parent = flood
		m.Parent = workspace
		return m
	end
	-- a fake crew member standing at a part (or nowhere)
	local function member(id)
		local root = { Position = Vector3.new(0, -1000, 0), AssemblyLinearVelocity = Vector3.zero }
		local char = {
			SetAttribute = function() end,
			PivotTo = function(_, cf)
				root.Position = cf.Position
			end,
			FindFirstChild = function(_, n)
				return n == 'HumanoidRootPart' and root or nil
			end,
		}
		return {
			UserId = id,
			DisplayName = 'Crew' .. id,
			Character = char,
			_root = root,
			GetAttribute = function()
				return 'Alive'
			end,
			SetAttribute = function() end,
			at = function(_, part)
				root.Position = part.Position
			end,
		}
	end
	local function fixture(crewSize, fn)
		local m = standIn()
		local f = Floor.new(m, 1)
		local defs = {}
		local enabled = {}
		local escapes = {}
		local awards = {}
		local crew = {}
		for i = 1, crewSize do
			table.insert(crew, member(100 + i))
		end
		f:Prepare({
			RunId = 'HorrorFixture',
			IsSuspended = function()
				return false
			end,
			RegisterInteraction = function(d)
				defs[d.interactionId] = d
			end,
			SetInteractionEnabled = function(id, on)
				enabled[id] = on
			end,
			SetStatus = function() end,
			GetPlayers = function()
				return {}
			end,
			DrainStamina = function()
				return true
			end,
			SetSpeedModifier = function()
				return true
			end,
			-- (ElevatorService's Escape: pays the ending bonus to the accepted crew and returns their ids)
			Escape = function(p, bonus)
				table.insert(escapes, p)
				local ids = {}
				for _, c in crew do
					table.insert(ids, c.UserId)
				end
				if bonus then
					table.insert(awards, { name = bonus.name, amount = bonus.amount, ids = ids })
				end
				return true, 'Test', ids
			end,
		})
		f._Crew = function()
			return crew
		end -- (fake players: the floor never sees real Player objects here)
		-- (PushBack moves real characters a moment later: the stand-in only records who it was asked to move)
		f._pushBack = {
			Run = function(players)
				f._pushedCount = #players
			end,
		}
		f:Activate()
		local ok, err = xpcall(function()
			fn(f, defs, m, crew, enabled, escapes, awards)
		end, debug.traceback)
		f:Destroy()
		m:Destroy()
		assert(ok, err)
	end
	local function use(defs, id, player)
		local d = assert(defs[id], 'no interaction ' .. id)
		return d.complete(player or { UserId = 1 })
	end
	local function toChoice(f, m, crew)
		f._activeAt -= 60
		f:_Step(0.1)
		assert(f._stage == 'Drain', 'arrival did not lead to Drain')
		local defs = f._jobs
		assert(use(defs, 'L1SumpPump1'))
		assert(f._stage == 'Drain')
		assert(use(defs, 'L1SumpPump2'))
		assert(f._stage == 'Power', 'pumps did not lead to Power')
		assert(use(defs, 'L1PodFeed1'))
		assert(use(defs, 'L1PodFeed2'))
		assert(f._stage == 'Power' and m:GetAttribute('FeedsOnAt'), 'the feeds did not start the blackout')
		f:_SetStage('Valve') -- (the floor does this 3 s later)
		for _, p in crew do
			p:at(Refs.Get(m, 'ValveHallZone'))
		end
		f:_Step(0.1)
		assert(f._revealAt, 'the reveal did not start with the whole crew in the hall')
		f._cutUntil = 0
		f._choiceAt = os.clock() - 60
		f:_SetStage('Choice')
	end

	test('Every line is short, plain and has no dash or link', function()
		local function check(where, t)
			assert(type(t) == 'string', where .. ' not a string')
			assert(#t <= Config.MaxLine, where .. ' longer than ' .. Config.MaxLine)
			assert(not t:find('\226\128\148') and not t:find('\226\128\147'), where .. ' has a long dash')
			assert(not t:lower():find('http') and not t:find('www'), where .. ' has a link')
		end
		for k, t in Config.Text do
			check('Text.' .. k, t)
		end
		for k, e in Config.Radio do
			check('Radio.' .. k, e.text)
		end
		for i, t in Config.Reveal do
			check('Reveal.' .. i, t)
		end
		for id, cut in Cinematics.Level1 do
			for i, s in cut.shots do
				if s.caption then
					check('Cinematics.Level1.' .. id .. '.' .. i, s.caption)
				end
			end
		end
	end)

	test('Cut and flood config fit together', function()
		for _, id in { 'Reveal', 'ValveA', 'EndingA', 'EndingB' } do
			assert(Cinematics.Level1[id], 'missing cut ' .. id)
		end
		-- the reveal captions are the Config.Level1.Reveal lines, in order
		for i, t in Config.Reveal do
			assert(
				Cinematics.Level1.Reveal.shots[i].caption == t,
				'reveal caption ' .. i .. ' differs from Config.Level1.Reveal'
			)
		end
		-- the town is only ever shot in the two end cuts
		for id, cut in Cinematics.Level1 do
			if id ~= 'EndingA' and id ~= 'EndingB' then
				for _, s in cut.shots do
					for _, n in { s.from, s.to } do
						assert(
							not (n:find('Town') or n:find('Tap') or n:find('Dawn') or n:find('Gate')),
							id .. ' shows the town (' .. n .. ')'
						)
					end
				end
			end
		end
		local n = 0
		for _ in string.gmatch(Config.Flood.Stages, '[^;]+') do
			n += 1
		end
		for _, s in { Config.Flood.Start, Config.Flood.Drained, Config.Flood.Gone } do
			assert(s >= 1 and s <= n, 'flood stage out of range')
		end
		local heights = {}
		for v in string.gmatch(Config.Flood.Stages, '[^;]+') do
			table.insert(heights, tonumber(v))
		end
		assert(
			heights[Config.Flood.Climb[#Config.Flood.Climb][1]] >= Config.Flood.FailRise,
			'the climb never reaches the push-back line'
		)
		for _, c in Config.Flood.Climb do
			assert(c[1] <= n and heights[c[1]] ~= nil, 'climb stage out of range')
		end
		for _, b in
			{
				'PumpsOn',
				'PowerUp',
				'Cough',
				'Knocks',
				'ReflectGone',
				'MainSurge',
				'ValveOpen',
				'FloodStart',
				'TownHide',
				'TownA',
				'TownB',
			}
		do
			assert(Config.Beats[b], 'no beat ' .. b)
		end
	end)

	test('Level 1 template has its anchors, job targets, zones, flood and camera markers', function()
		local folder = game.ServerStorage:FindFirstChild('GameAssets')
			and game.ServerStorage.GameAssets:FindFirstChild('FloorTemplates')
		local m = (folder and folder:FindFirstChild('Level1'))
			or workspace:FindFirstChild('BlackwaterAuthoring')
				and workspace.BlackwaterAuthoring:FindFirstChild('Level1')
		assert(m, 'no Level1 template')
		Contract.ValidateTemplate(m)
		assert(
			m:GetAttribute('EncounterId') == 'Level1',
			'Level1 has no EncounterId=Level1 (still the placeholder: see tasks/Floor1_build_sheet.md)'
		)
		local missing = {}
		local names = {}
		for _, r in JOB_REFS do
			table.insert(names, r)
		end
		for _, r in ZONE_REFS do
			table.insert(names, r)
		end
		for r in cutMarkers() do
			table.insert(names, r)
		end
		for _, r in
			{
				'MartyStand',
				'MartyMouth',
				'MainSightGlass',
				'ValvePool',
				'PodGlow',
				'PodLamp',
				'VH1',
				'VH6',
				'Beacon1',
				'TownSet',
				'TapStream',
				'TapBasin',
				'NewCrewVan',
				'GateMarty',
				'MartyGrey',
				'PoolReflect',
				'CrewBoardToday',
				'DawnMark',
				'PipeKnock1',
				'PipeKnock2',
				'PipeKnock3',
				'MainKnock1',
				'MainKnock2',
				'MainKnock3',
				'VH2',
				'VH3',
				'VH4',
				'VH5',
				'Beacon2',
				'Beacon3',
				'Beacon4',
			}
		do
			table.insert(names, r)
		end
		for _, n in names do
			if not Refs.Find(m, n) then
				table.insert(missing, n)
			end
		end
		assert(#missing == 0, 'Missing Ref: ' .. table.concat(missing, ', '))
		local floods = 0
		for _, f in CS:GetTagged('BWRisingWater') do
			if f:IsDescendantOf(m) then
				floods += 1
			end
		end
		assert(floods == 1, 'expected 1 Flood folder tagged BWRisingWater, found ' .. floods)
		-- the end room mark sits inside FloorBounds (inventory and recovery live there)
		local b = Refs.Get(m, 'FloorBounds')
		local o = b.CFrame:PointToObjectSpace(Refs.Get(m, 'ObjectivePanel').Position)
		assert(
			math.abs(o.X) <= b.Size.X / 2 and math.abs(o.Y) <= b.Size.Y / 2 and math.abs(o.Z) <= b.Size.Z / 2,
			'ObjectivePanel is outside FloorBounds'
		)
	end)

	test('Jobs run in order and the reveal waits for the crew', function()
		fixture(2, function(f, defs, m, crew, enabled)
			assert(f._stage == 'Arrival')
			local ok = use(defs, 'L1SumpPump1')
			assert(not ok, 'a pump worked during the arrival')
			f._activeAt -= 60
			f:_Step(0.1)
			assert(f._stage == 'Drain' and enabled.L1SumpPump1 == true and not enabled.L1PodFeed1)
			assert(not use(defs, 'L1PodFeed1'), 'a feed worked before the pumps')
			assert(use(defs, 'L1SumpPump1'))
			assert(not use(defs, 'L1SumpPump1'), 'a pump started twice')
			assert(use(defs, 'L1SumpPump2'))
			assert(f._stage == 'Power')
			assert(f._water and f._water:Stage() == Config.Flood.Drained, 'the pumps did not take the flood down')
			assert(use(defs, 'L1PodFeed1'))
			assert(use(defs, 'L1PodFeed2'))
			assert(not use(defs, 'L1PodFeed1'), 'a feed worked again during the blackout')
			assert(f._stage == 'Power' and m:GetAttribute('FeedsOnAt'), 'no blackout after the feeds')
			task.wait(3.2)
			assert(f._stage == 'Valve', 'the blackout did not lead to Valve')
			assert(m:GetAttribute('Beat_PowerUp'), 'no PowerUp beat')
			-- one crew member in the hall: no reveal until the other comes or WaitForCrew passes
			crew[1]:at(Refs.Get(m, 'ValveHallZone'))
			f:_Step(0.1)
			assert(not f._revealAt, 'the reveal started with half the crew')
			f._valveFirst -= Config.Valve.WaitForCrew + 1
			f:_Step(0.1)
			assert(f._revealAt, 'the reveal did not start after WaitForCrew')
			assert(m:GetAttribute('CineId') == 'Reveal', 'the reveal cut was not played')
			assert(not use(defs, 'L1WheelA'), 'a wheel turned during the reveal')
		end)
	end)

	test('Ending A: two wheels inside the window open the valve, the pod ends the run once', function()
		fixture(2, function(f, defs, m, crew, enabled, escapes, awards)
			toChoice(f, m, crew)
			assert(enabled.L1WheelA and enabled.L1WheelB and enabled.L1Isolator)
			assert(use(defs, 'L1WheelA', crew[1]))
			assert(f._choice == nil, 'one wheel chose an ending')
			assert(m:GetAttribute('TaskText'):find('1/2'), 'no 1/2 on the task bar')
			-- one person cannot turn both wheels when the crew is 2+
			assert(use(defs, 'L1WheelB', crew[1]))
			assert(f._choice == nil and f._wheels.A == nil, 'one player turned both wheels')
			f._wheels = {}
			f._wheelBy = {}
			-- the lone wheel unwinds after the window
			f._wheels.A = os.clock() - Config.Choice.SyncWindow - 1
			f:_Step(0.1)
			assert(f._wheels.A == nil, 'a lone wheel did not unwind')
			assert(use(defs, 'L1WheelA', crew[1]))
			assert(use(defs, 'L1WheelB', crew[2]))
			assert(
				f._choice == 'A'
					and f._stage == 'Pod'
					and m:GetAttribute('Ending') == 'A'
					and m:GetAttribute('Beat_ValveOpen')
			)
			assert(not use(defs, 'L1Isolator'), 'the isolator still worked after the valve opened')
			f._cutUntil = 0
			for _, p in crew do
				p:at(Refs.Get(m, 'PodZone'))
			end
			f:_Step(0.1)
			assert(f._ending == 'A' and m:GetAttribute('CineId') == 'EndingA' and m:GetAttribute('Beat_TownA'))
			f:_Gather()
			local mark = Refs.Get(m, 'ObjectivePanel').Position
			for _, p in crew do
				assert((p._root.Position - mark).Magnitude <= 8, 'a crew member was not gathered at ObjectivePanel')
			end
			assert(f:_Escape() and #escapes == 1 and f._state == 'Completed')
			assert(not f:_Escape() and #escapes == 1, 'escaped twice')
			assert(#awards == (Config.EndingBonus.A > 0 and 1 or 0), 'ending A bonus paid wrongly')
		end)
	end)

	test(
		'Ending B: one player pulls the isolator, the flood climbs, the push-back drops it, the exit ends the run',
		function()
			fixture(3, function(f, defs, m, crew, _, escapes, awards)
				toChoice(f, m, crew)
				f._choiceAt = os.clock()
				assert(not use(defs, 'L1Isolator'), 'the isolator worked inside its lock')
				f._choiceAt = os.clock() - 60
				assert(use(defs, 'L1WheelA', crew[1]), 'wheel A')
				assert(use(defs, 'L1Isolator', crew[2]), 'the isolator could not overrule one turned wheel')
				assert(f._choice == 'B' and f._stage == 'Climb' and m:GetAttribute('Beat_FloodStart'))
				assert(not use(defs, 'L1WheelB', crew[3]), 'a wheel still turned after the isolator')
				assert(f._water:Stage() == Config.Flood.Climb[1][1], 'the climb did not start the flood')
				f._climb.at -= 999
				f:_Step(0.1)
				assert(f._climb.idx == 2, 'the flood did not climb on its timer')
				f:_ClimbFail()
				task.wait(0.6)
				assert(
					f._climb.idx == math.max(1, 2 - Config.Flood.PushBackDrop),
					'the push-back did not drop the water'
				)
				crew[1]:at(Refs.Get(m, 'ShaftExitZone'))
				f:_Step(0.1)
				assert(not f._ending, 'the end came with one of three out')
				f._exitFirst -= Config.Escape.WaitForCrew + 1
				f:_Step(0.1)
				assert(f._ending == 'B' and m:GetAttribute('CineId') == 'EndingB' and m:GetAttribute('Beat_TownB'))
				f:_Gather()
				assert(f:_Escape() and #escapes == 1)
				assert(
					#awards == (Config.EndingBonus.B > 0 and 1 or 0)
						and (#awards == 0 or (awards[1].name == 'EndingB' and #awards[1].ids == 3)),
					'ending B bonus'
				)
			end)
		end
	)

	test('A lone player opens the valve one wheel at a time', function()
		fixture(1, function(f, defs, m, crew)
			toChoice(f, m, crew)
			assert(use(defs, 'L1WheelA', crew[1]))
			f._wheels.A = os.clock() - Config.Choice.SyncWindow - 30
			f:_Step(0.1)
			assert(f._wheels.A, 'a solo wheel unwound')
			assert(use(defs, 'L1WheelB', crew[1]))
			assert(f._choice == 'A', 'solo valve did not open')
		end)
	end)

	test('Studio debug commands answer and stop at Choice', function()
		fixture(1, function(f)
			assert(f:Debug('Stage=Choice') == 'Stage Choice' and f._stage == 'Choice')
			assert(f:Debug('Stage=Pod') == 'Unknown', 'Debug jumped past the choice')
			assert(f:Debug('State'):find('stage=Choice'))
		end)
	end)

	return { results = results }
end
return Checks
