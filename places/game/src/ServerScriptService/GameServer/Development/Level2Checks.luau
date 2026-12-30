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
		for _, n in { "Intercom", "DrainA", "DrainB", "Pillar1", "Pillar2", "Pillar3", "Pillar4", "Cylinder1", "Cylinder5", "ChlorLever", "Pump1", "Pump4", "InletMouth2", "PumpCard", "OutletA", "OutletB", "FloodWheel", "FloodDoor", "DrownCheckpoint", "GalleryCheckpoint", "InletMouth", "Clearwell", "ClearwellSurface", "ShowerSpot", "Shower" } do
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
			for i = 1, Config.Pumps do assert(go("BW2Pump" .. f._order[i])) assert(f._pumps == i) end
			assert(f._stage == "Climb")
			f._refillAt = 0
			f:_Step(0.02)
			assert(f._fastAt and f._flood.Folder:GetAttribute("ToRise") == Config.Water.Chest, "it fills")
			f:_SetStage("Outlet")
			assert(go("BW2OutletA") and f._stage == "Outlet" and go("BW2OutletB") and f._stage == "Door", "the flood door comes next")
			assert(not go("BW2FloodDoor"), "it has to be shut first")
			f._shut = true
			for i = 1, Config.DoorTurns do assert(go("BW2FloodDoor")) assert((f._stage == "Lift") == (i == Config.DoorTurns)) end
			f:_Step(0.02)
			assert(done() == 1 and f._state == "Completed", "the floor completes once")
		end)
	end)
	test("Level 2 water: the flood is over your head only after the time it should take, and thin by the lift", function()
		local W = require(game.ReplicatedStorage.Game.Shared.Utilities.ClearwellWater)
		local floor, tank = Instance.new("Model"), Instance.new("Folder")
		tank:SetAttribute("FromRise", 14) tank:SetAttribute("ToRise", 14)
		floor:SetAttribute("FloodAt", 100)
		assert(math.abs(W.Level(floor, tank, 99) - 16) < 0.01 and math.abs(W.Level(floor, tank, 105) - 20) < 0.05)
		local last = 0
		for t = 100, 140, 0.25 do local y = W.Level(floor, tank, t) assert(y >= last - 1e-6, "it never drops") last = y end
		assert(last <= 28.5 and W.Level(floor, tank, 114) < 24.6 and W.Level(floor, tank, 120) > 24.7)
		assert(W.At(floor, tank, Vector3.new(0, 23, -40), 130) < 0, "dry behind the shut door")
		floor:SetAttribute("DoorAt", 110)
		assert(W.At(floor, tank, Vector3.new(0, 23, -40), 130) > 22 and W.At(floor, tank, Vector3.new(0, 23, -10), 130) < 20.8)
		floor:Destroy() tank:Destroy()
	end)
	test("Level 2 Marty: walks the pans, stays away until allowed", function()
		fixture(function(f)
			local m = f._marty
			m:Step(1)
			assert(m.mode == "Away")
			m.allowed, m.walked = true, 100
			for _ = 1, 900 do
				m:Step(0.1)
				assert(math.abs(m.pos.X) <= 120.1 and m.pos.Z <= -87.9 and m.pos.Z >= -280.1, "left the tank")
				assert(math.abs((m.pos.X + 12) % 24 - 12) < 0.1 or math.abs((m.pos.Z + 100) % 24 - 12) < 0.1, "off the pans")
			end
			m:Rise()
			m:Step(0.05)
			assert(m.mode == "Rise", "he waits in the water")
			m:Come()
			for _ = 1, 400 do m:Step(0.05) end
			assert(math.abs(m.pos.Z + 12.5) < 0.6, "he ends at the lift's sill")
		end)
	end)
	return { results = results }
end
return Checks
