--!nonstrict
-- Development checks for Level 2 (the Clearwell, R101). Studio only; run with Workspace.RunDevChecks = true.
-- Plays a copy of the template through with a stand-in context, never the live run.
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
	local template = game.ServerStorage.GameAssets.FloorTemplates:FindFirstChild("Level2")
	local P = { UserId = 1 }
	local function fixture(fn)
		local m = template:Clone()
		m.Parent = workspace
		local f = Floor.new(m, 2)
		local defs, enabled, done = {}, {}, 0
		f:Prepare({
			RunId = "HorrorFixture",
			IsSuspended = function() return false end,
			GetPlayers = function() return {} end,
			RegisterInteraction = function(d) defs[d.interactionId] = d end,
			SetInteractionEnabled = function(id, on) enabled[id] = on end,
			CompleteObjective = function() done += 1 return true, "Ok" end,
			Damage = function() return true, "Dead" end,
		})
		f:Activate()
		local ok, err = xpcall(function() fn(f, defs, enabled, function() return done end) end, debug.traceback)
		f:Destroy()
		m:Destroy()
		assert(ok, err)
	end
	test("Level 2 template: anchors, refs and coin spots", function()
		Contract.ValidateTemplate(template)
		assert(require(root.Data.ElevatorPolicy).ValidateMap(template))
		for _, n in { "Intercom", "DrainA", "DrainB", "Pillar1", "Pillar2", "Pillar3", "Pillar4", "Cylinder1", "Cylinder2", "Cylinder3", "ChlorLever", "Pump1", "Pump2", "Pump3", "PumpCard", "OutletA", "OutletB", "GalleryCheckpoint", "InletMouth", "Clearwell", "ClearwellSurface", "ShowerSpot", "Shower" } do
			assert(Refs.Find(template, n), "missing " .. n)
		end
		assert(#template.CoinSpots:GetChildren() >= 20, "coin spots")
	end)
	test("Level 2 text: short, plain, no links", function()
		for _, group in { Config.Text, Config.Control } do
			for k, t in group do
				assert(#t <= 90 and not t:lower():find("http"), k)
			end
		end
	end)
	test("Level 2 plays from the intercom to the lift", function()
		fixture(function(f, d, on, done)
			local function go(id) return (d[id].complete(P)) end
			assert(on.BW2Intercom and not on.BW2DrainA and not go("BW2DrainA"), "drain is shut before the intercom")
			assert(go("BW2Intercom") and f._stage == "Drain")
			for _, k in { "A", "B" } do for _ = 1, Config.DrainTurns do assert(go("BW2Drain" .. k)) end end
			assert(f._stage == "Pillars" and not go("BW2Pillar1"), "stairs shut while it drains")
			f._gateAt = 0
			f:_Step(0.02)
			assert(Refs.Find(f.Model, "StairGateBlock").CanCollide == false)
			for i = 1, 4 do assert(go("BW2Pillar" .. i)) assert(not go("BW2Pillar" .. i), "one pillar counts once") end
			assert(f._stage == "Chlorine" and not go("BW2ChlorLever"), "leak first")
			assert(go("BW2Cylinder" .. f._leak) and go("BW2ChlorLever") and f._stage == "Pumps")
			assert(go("BW2Pump" .. f._order[2]) and f._pumps == 0, "a wrong pump starts nothing")
			for i = 1, 3 do assert(go("BW2Pump" .. f._order[i])) assert(f._pumps == i) end
			assert(f._stage == "Climb")
			f._refillAt = 0
			f:_Step(0.02)
			assert(f._flood:Stage() == 3, "it fills")
			f:_SetStage("Outlet")
			assert(go("BW2OutletA") and f._stage == "Outlet" and go("BW2OutletB") and f._stage == "Lift")
			f:_Step(0.02)
			assert(done() == 1 and f._state == "Completed", "the floor completes once")
		end)
	end)
	test("Level 2 Marty: walks the pans, stays away until allowed", function()
		fixture(function(f)
			local m = f._marty
			m:Step(1)
			assert(m.mode == "Away")
			m.allowed, m.walked = true, 100
			for _ = 1, 900 do
				m:Step(0.1)
				assert(math.abs(m.pos.X) <= 48.1 and m.pos.Z <= -81.9 and m.pos.Z >= -130.1, "left the tank")
				assert(math.abs(m.pos.X % 16) < 0.1 or math.abs(m.pos.X % 16 - 16) < 0.1 or math.abs((m.pos.Z + 82) % 16) < 0.1 or math.abs((m.pos.Z + 82) % 16 - 16) < 0.1, "off the pans")
			end
			m:Rise()
			for _ = 1, 400 do m:Step(0.05) end
			assert(math.abs(m.pos.Z + 12.5) < 0.6, "he ends at the lift's sill")
		end)
	end)
	return { results = results }
end
return Checks
