--!nonstrict
-- Development checks for Level 2 (the Clearwell). Studio only; run with Workspace.RunDevChecks = true.
-- Uses a copy of the Level 2 template and a stand-in floor context, never the live run. Until the template is
-- built (attribute L2Built on FloorTemplates.Level2) only the config checks run; the rest report as skipped.
local Checks = {}
function Checks.Run()
	local root = script.Parent.Parent
	local Floor = require(root.Floors.Level2Floor)
	local Config = require(game.ReplicatedStorage.Game.Shared.Config.Level2)
	local Refs = require(game.ReplicatedStorage.Game.Shared.Utilities.FloorRefs)
	local Contract = require(game.ReplicatedStorage.Game.Shared.Contracts.FloorContract)
	local results = {}
	local function test(name, fn)
		local ok, err = xpcall(fn, debug.traceback)
		table.insert(results, { name = name, passed = ok, error = not ok and tostring(err) or nil })
	end
	local function template()
		local t = game.ServerStorage:FindFirstChild("GameAssets")
		t = t and t:FindFirstChild("FloorTemplates")
		return t and t:FindFirstChild("Level2")
	end
	local built = template() ~= nil and template():GetAttribute("L2Built") == true
	test("Level 2 config: stages, radio lines and papers are short and plain", function()
		assert(
			Config.Stages[1] == "Arrival" and Config.Stages[#Config.Stages] == "Lift",
			"stages must start at Arrival and end at Lift"
		)
		for _, group in { "Control", "Paper" } do
			for key, e in Config[group] do
				assert(type(e.text) == "string" and #e.text > 0 and #e.text <= 120, group .. "." .. key .. " length")
				assert(not e.text:lower():find("http") and not e.text:find("www"), group .. "." .. key .. " has a link")
				assert(not e.text:find(utf8.char(0x2014), 1, true), group .. "." .. key .. " has an em dash")
			end
		end
		local W = Config.Water
		local total = W.RefillDelay
		for _, s in W.Refill do
			total += s.seconds
		end
		assert(total <= 60, "the refill takes longer than a minute")
		assert(Config.Step.Pump.Window[1] < Config.Step.Pump.Window[2], "pump window inverted")
	end)
	if not built then
		table.insert(results, {
			name = "Level 2 template checks (skipped: FloorTemplates.Level2 has no L2Built attribute yet)",
			passed = true,
		})
		return { results = results }
	end
	local P = { UserId = 1 }
	local function fixture(fn)
		local m = template():Clone()
		m.Parent = workspace
		local f = Floor.new(m, 2)
		local defs = {}
		local count = 0
		local enabled = {}
		f:Prepare({
			RunId = "HorrorFixture",
			IsSuspended = function()
				return false
			end,
			RegisterInteraction = function(d)
				defs[d.interactionId] = d
			end,
			RegisterItem = function() end,
			RegisterSocket = function() end,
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
			CompleteObjective = function()
				count += 1
				return true, "Test"
			end,
		})
		f:Activate()
		local ok, err = xpcall(function()
			fn(f, defs, m, function()
				return count
			end, enabled)
		end, debug.traceback)
		f:Destroy()
		m:Destroy()
		assert(ok, err)
	end
	-- a press as InteractionService runs it: canUse when the hold starts (StepHold's 'begin' check), complete when
	-- it lands ('land' check). Player stand-ins are tables, so StepHold never sees them as already holding.
	local function use(defs, id, who)
		local d = assert(defs[id], "no interaction " .. id)
		local ok, why = d.canUse(who or P)
		if not ok then
			return false, why
		end
		return d.complete(who or P)
	end
	test("Level 2 template has its anchors, every job target, the clearwell and its camera markers", function()
		local m = template()
		Contract.ValidateTemplate(m)
		local names = {
			"DrainValveA",
			"DrainValveB",
			"GaugeDrainA",
			"GaugeDrainB",
			"CylinderValve1",
			"CylinderValve2",
			"ChlorLever",
			"HighLift1",
			"HighLift2",
			"HighLift3",
			"GaugePump1",
			"GaugePump2",
			"GaugePump3",
			"PumpCard",
			"OutletWheelA",
			"OutletWheelB",
			"GaugeOutletA",
			"GaugeOutletB",
			"OutletGauge",
			"PillarLamp1",
			"PillarLamp2",
			"PillarLure1",
			"PillarLure2",
			"GalleryZone",
			"GalleryCheckpoint",
			"GalleryLadder",
			"Clearwell",
			"ClearwellSurface",
			"InletMouth",
			"ChlorLamp1",
			"ChlorLamp2",
			-- (R49) no ControlBox here: GO DOWN is the lift's own box (Elevator.Controls), as on Level 3
			"HallBeacon1",
			"HallBeacon2",
			"HallBeacon3",
			"HallBeacon4",
			"HallLampsNorth",
			"HallLampsSouth",
			"ReflectMarty",
			"ReflectMartyClose",
			"MirrorZone",
			"DrainWheelPropA",
			"DrainWheelPropB",
			"OutletWheelPropA",
			"OutletWheelPropB",
			"ChlorLeverHandle",
			"ChlorCorner",
			"GalleryLampFar",
			"CamFloodA",
			"CamFloodB",
			"CamMainA",
			"CamMainB",
		}
		for _, n in names do
			assert(Refs.Find(m, n), "Missing Ref: " .. n)
		end
		local cw = Refs.Find(m, "Clearwell")
		assert(
			game:GetService("CollectionService"):HasTag(cw, "BWRisingWater"),
			"Clearwell folder not tagged BWRisingWater"
		)
		assert(cw:FindFirstChild("Volume"), "Clearwell has no Volume")
		assert(type(cw:GetAttribute("Stages")) == "string", "Clearwell has no Stages")
		local mk = m:FindFirstChild("MartyMarkers")
		assert(mk and mk:FindFirstChild("Marty"), "no pillar Marty")
		local n = 0
		for _, f in game:GetService("CollectionService"):GetTagged("BlackWaterReach") do
			if f:IsDescendantOf(m) and f:GetAttribute("Zone") == "Hall" then
				n += 1
			end
		end
		assert(n >= 1, "no Hall black water reach")
	end)
	test("Every job runs in order and the lift completes the floor exactly once", function()
		fixture(function(f, defs, m, count, enabled)
			assert(f._stage == "Arrival")
			f._activeAt -= 60
			f:_Step(0.1)
			assert(f._stage == "Drain", "arrival did not hand over")
			assert(enabled.BW2DrainA == true and enabled.BW2DrainB == true and not enabled.BW2ChlorLever)
			-- drain valves: a turn while the needle is up kicks back and costs one
			local dj = f._stepJobs.BW2DrainA
			assert(use(defs, "BW2DrainA") and dj.step == 1)
			local okK, whyK = use(defs, "BW2DrainA")
			assert(not okK and whyK == "TooSoon" and dj.step == 0, "a turn in the air lock was accepted")
			for _, k in { "A", "B" } do
				local j = f._stepJobs["BW2Drain" .. k]
				for _ = 1, Config.Step.Drain.Turns - j.step do
					j.pushAt = nil
					assert(use(defs, "BW2Drain" .. k))
				end
			end
			assert(type(m:GetAttribute("DrainStartAt")) == "number", "both valves open but no drain")
			f._drainAt -= Config.Water.DrainSeconds
			f:_Step(0.1)
			assert(f._stage == "Chlorine", "drained tank did not lead to the chlorine room")
			assert(not use(defs, "BW2ChlorLever"), "lever pulled before the cylinders")
			assert(use(defs, "BW2Cylinder1") and use(defs, "BW2Cylinder2"))
			assert(not use(defs, "BW2Cylinder1"), "a cylinder shut twice")
			assert(use(defs, "BW2ChlorLever"))
			assert(f._stage == "Pumps" and type(m:GetAttribute("Beat_ChlorineOff")) == "number")
			-- pumps: a pump out of order trips every pump
			local order = f._pumpOrder
			local PS = Config.Step.Pump
			local okT, whyT = use(defs, "BW2Pump" .. order[2])
			assert(not okT and whyT == "Trip" and f._pumpIdx == 1, "an out-of-order pump was accepted")
			local function start(i)
				local j = f._stepJobs["BW2Pump" .. i]
				for _ = 1, PS.Strokes do
					assert(use(defs, "BW2Pump" .. i))
				end
				j.primedAt = f:_Now() - 0.1 * PS.Sweep
				j._kickAt = {}
				local okM, whyM = use(defs, "BW2Pump" .. i)
				assert(not okM and whyM == "Misfire", "a START outside the green was accepted")
				assert(use(defs, "BW2Pump" .. i))
				j.primedAt = f:_Now() - (PS.Window[1] + PS.Window[2]) / 2 * PS.Sweep
				assert(use(defs, "BW2Pump" .. i) and j.finished, "pump did not start in the green")
			end
			start(order[1])
			f._stepJobs["BW2Pump" .. order[1]]._kickAt = {}
			local okT2, whyT2 = use(defs, "BW2Pump" .. order[3])
			assert(
				not okT2 and whyT2 == "Trip" and f._pumpIdx == 1 and not f._stepJobs["BW2Pump" .. order[1]].finished,
				"a wrong pump did not trip the running one"
			)
			for _, i in order do
				start(i)
			end
			assert(
				f._stage == "Flood" and type(m:GetAttribute("Beat_PumpsOn")) == "number",
				"pumps did not start the refill"
			)
			-- flood: a fail with nobody below goes straight to the Reckoning, which hands over after its hold
			f:_FloodFail()
			assert(
				type(m:GetAttribute("ReckoningAt")) == "number" and f._stage == "Flood",
				"no Reckoning after the flood"
			)
			f:_FloodFail()
			assert(type(m:GetAttribute("Beat_Reckoning")) == "number", "Reckoning beat not stamped")
			task.wait(Config.Reckoning.Hold + 0.3)
			assert(f._stage == "Outlet", "the Reckoning did not hand over")
			for _ = 1, 40 do
				if not f:InCut() then
					break
				end
				task.wait(0.25)
			end
			assert(not f:InCut(), "the flood cut never ended")
			-- outlet: solo (no crew) nothing slips; both wheels open it
			for _ = 1, Config.Step.Outlet.Turns do
				assert(use(defs, "BW2OutletA"))
			end
			assert(not f._outletOpen, "one wheel opened the outlet")
			for _ = 1, Config.Step.Outlet.Turns do
				assert(use(defs, "BW2OutletB"))
			end
			assert(f._outletOpen and type(m:GetAttribute("Beat_MainPrimed")) == "number", "outlet did not open")
			task.wait(Config.Payoff.LiftAfter + 0.5)
			assert(f._stage == "Lift" and count() == 1, "outlet did not hand over to the lift")
			f:_Step(0.1)
			assert(count() == 1, "objective completed twice")
		end)
	end)
	test("Two-man rule: with two on the gallery each turn needs the other wheel turned by someone else", function()
		fixture(function(f, defs)
			f:Debug("Stage=Outlet")
			assert(f._stage == "Outlet")
			local A, B = { UserId = 11 }, { UserId = 12 }
			local on = true
			f._TwoManActive = function()
				return on
			end
			-- the very first turn on the penstock starts it
			assert(
				use(defs, "BW2OutletA", A) and f._stepJobs.BW2OutletA.step == 1,
				"the first turn on untouched wheels slipped"
			)
			-- A again, with B never worked: slips
			f._stepJobs.BW2OutletA._kickAt = {}
			local ok, why = use(defs, "BW2OutletA", A)
			assert(
				not ok and why == "Slip" and f._stepJobs.BW2OutletA.step == 0,
				"a turn held with the other wheel never worked"
			)
			-- B turns wheel B; A's turn on A now holds
			f._stepJobs.BW2OutletB._kickAt = {}
			f._wheelAt.BW2OutletA = f:_Now()
			f._wheelBy.BW2OutletA = A
			assert(use(defs, "BW2OutletB", B), "B refused with A just worked")
			f._stepJobs.BW2OutletA._kickAt = {}
			assert(use(defs, "BW2OutletA", A) and f._stepJobs.BW2OutletA.step == 1, "A refused with B just worked")
			-- one player alternating both wheels: the other wheel was last turned by himself, so it slips
			f._stepJobs.BW2OutletB._kickAt = {}
			f._wheelBy.BW2OutletA = B
			local okS, whyS = use(defs, "BW2OutletB", B)
			assert(not okS and whyS == "Slip", "one operator worked both wheels")
			-- stale support slips
			f._wheelBy.BW2OutletA = A
			f._wheelAt.BW2OutletA = f:_Now() - Config.Step.Outlet.Together - 1
			f._stepJobs.BW2OutletB._kickAt = {}
			assert(not use(defs, "BW2OutletB", B), "stale support accepted")
			-- both wheels gone cold: a fresh first turn starts it again
			f._wheelAt.BW2OutletB = f:_Now() - Config.Step.Outlet.Together - 1
			f._stepJobs.BW2OutletB._kickAt = {}
			assert(use(defs, "BW2OutletB", B), "the rule could not restart after both wheels went cold")
			-- rule lifted (one crew up, or Fallback passed): nothing slips
			on = false
			f._stepJobs.BW2OutletB._kickAt = {}
			assert(use(defs, "BW2OutletB", B), "a turn slipped with the rule lifted")
			-- the real rule lifts after Fallback seconds
			f._TwoManActive = nil
			f._outletFrom = os.clock() - Config.Step.Outlet.Fallback - 1
			assert(not f:_TwoManActive(), "the rule did not lift after Fallback")
		end)
	end)
	test("Marty is parked until the tank is drained and the debug jumps work", function()
		fixture(function(f)
			if f._npc then
				assert(f._npc.Parent == nil, "Marty in the world before the sighting")
			end
			assert(f:Debug("Stage=Pumps") == "true" and f._stage == "Pumps" and f._cylCount == 2)
			assert(f:Debug("Stage=Lift") == "true")
		end)
	end)
	return { results = results }
end
return Checks
