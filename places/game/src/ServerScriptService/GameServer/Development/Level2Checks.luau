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
		for _, n in { "Intercom", "StairGate", "StairGateLeaf", "StairGateBlock", "DrainA", "DrainB", "Pillar1", "Pillar2", "Pillar3", "Pillar4", "Cylinder1", "Cylinder5", "ChlorLever", "Pump1", "Pump4", "InletMouth2", "PumpCard", "OutletA", "OutletB", "FloodWheel", "FloodDoor", "DrownCheckpoint", "GalleryCheckpoint", "InletMouth", "Clearwell", "ClearwellSurface", "ShowerSpot", "Shower", "Crack1", "Crack2", "Crack3", "Clamp1", "Clamp3", "Breaker1", "Breaker2", "Breaker3", "Sluice1", "Sluice3", "SluiceWheel1", "SluiceWheel3", "Sample1", "Sample2", "Sample3", "SampleBottles3", "Tester", "TesterVials", "WheelSpare", "WheelLoose", "WheelFitted", "Winch", "WinchCrank", "WinchRim", "Clog", "BreakerSpark", "Flywheel1", "Flywheel4", "ClampTake1", "ClampTake3", "ClampSpare2", "BottleTake", "BottleSet" } do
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
			assert(Refs.Find(f.Model, "StairGateBlock").CanCollide == true and not go("BW2Pillar1"), "the gate is yours to open")
			assert(on.BW2Gate and go("BW2Gate") and not go("BW2Gate"), "open it once")
			assert(Refs.Find(f.Model, "StairGateBlock").CanCollide == false)
			for i = 1, 4 do for _ = 1, Config.SwitchSteps do assert(go("BW2Pillar" .. i)) end assert(not go("BW2Pillar" .. i), "one pillar counts once") end
			for i = 3, 1, -1 do
				assert(not go("BW2Crack" .. i), "no clamp in hand")
				assert(go("BW2Clamp" .. i) and not go("BW2Clamp" .. (i % 3 + 1)), "one clamp for each pair of hands")
				for _ = 1, Config.ClampTurns do assert(f._stage == "Cracks" and go("BW2Crack" .. i)) end
				assert(not go("BW2Crack" .. i), "one clamp each")
			end
			assert(f._stage == "Chlorine" and not go("BW2ChlorLever"), "leak first")
			assert(go("BW2Cylinder" .. f._leak) and go("BW2ChlorLever"))
			assert(f._stage == "Breakers" and not go("BW2Breaker2"), "it has no wheel")
			assert(go("BW2Wheel") and not go("BW2Wheel"))
			for _, i in { 2, 1 } do for _ = 1, Config.GateSteps do assert(go("BW2Breaker" .. i)) end assert(not go("BW2Breaker" .. i), "down once") end
			for _ = 1, 3 do assert(go("BW2Breaker3")) end
			assert(f._stage == "Breakers" and f._steps.BW2Breaker3.step == 1 and not go("BW2Breaker3"), "it is thrown up again once")
			f._tripUntil = 0
			for _ = 1, 3 do assert(go("BW2Breaker3")) end
			assert(f._stage == "Intake")
			for _ = 1, 12 do
				if f._stage == "Intake" then
					f._tugUntil = nil
					assert(go("BW2Winch"))
				end
			end
			assert(f._stage == "Samples" and not go("BW2Tester"), "three samples first")
			assert(not go("BW2Sample1") and go("BW2Bottles"), "bottles first")
			for i = 1, 3 do assert(go("BW2Sample" .. i) and go("BW2Sample" .. i) and f._stage == "Samples") end
			for _ = 1, Config.TestSteps do assert(go("BW2Tester")) end
			assert( f._stage == "Pumps")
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
	test("Level 2 water: the flood is over your head only after the time it should take, and never by the lift", function()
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
		assert(W.At(floor, tank, Vector3.new(0, 23, -40), 130) > 22 and W.At(floor, tank, Vector3.new(0, 23, -10), 130) < 21.6)
		for _, z in { -28, -22, -16 } do local y = W.At(floor, tank, Vector3.new(0, 23, z), 130) assert(y > 22.2 and y < 23.8, "the hall fills, and stays under your chin") end
		floor:Destroy() tank:Destroy()
	end)
	test("Level 2 flood: it takes you from the wheel to the lift, and nowhere else", function()
		local G = require(game.ReplicatedStorage.Game.Shared.Utilities.FloodSurge)
		local p, t = Vector3.new(10.9, 21, -56), 0
		while p.Z < -11 and t < 12 do
			p += G.Pull(p, t) * 0.02
			t += 0.02
			assert(p.Z < -50 or math.abs(p.X) < 7, "it carries you into the wall")
		end
		assert(t > 2 and t < 7, "from the wheel to the lift in " .. t)
		assert(G.Pull(Vector3.new(100, 21, -57), 3).Magnitude == 0 and G.Pull(Vector3.new(0, 21, -5), 3).Magnitude == 0, "not in the lift, not at the far end")
	end)
	test("Level 2 Marty: comes closer pool by pool, catches a walker, loses a runner, leaves", function()
		fixture(function(f)
			local m = f._marty
			local at, v = Vector3.new(0, 5, -220), 0
			local root = { Position = at, CFrame = CFrame.new(at), AssemblyLinearVelocity = Vector3.zero }
			local who = { p = { GetAttribute = function() return nil end }, root = root, pos = at }
			m._Prey = function() who.pos = Vector3.new(root.Position.X, 2.3, root.Position.Z) return { who } end
			local caught = false
			m.Kill = function() caught = true m:_End() end
			m.Pin = m.Kill -- (R107: he takes you by landing on you)
			local function run(speed)
				root.Position = at
				caught = false
				m.allowed = true
				m:StartHunt()
				local last, x = math.huge, 0
				for _ = 1, 1100 do
					m:Step(0.02)
					if m.mode == "Mole" and m.popAt then
						local d = (m.popAt - Vector3.new(root.Position.X, 2.3, root.Position.Z)).Magnitude
						assert(d > 23, "never under you")
						last = d
					elseif m.mode == "Hunt" then
						x += 0.02
						local s = type(speed) == "function" and speed(x) or speed
						local away = root.Position - m.pos
						away = Vector3.new(away.X, 0, away.Z).Unit
						local q = root.Position + away * s * 0.02
						root.Position = Vector3.new(math.clamp(q.X, -30, 30), 5, q.Z) -- (one lane; its ends are far enough for this)
						assert(math.abs(m.pos.X) <= 150 and m.pos.Y >= 2.2, "left the tank")
					elseif m.mode == "Away" then
						break
					end
				end
				assert(last < 45, "the last pool is close")
				return caught
			end
			assert(run(0), "standing still gets you caught")
			assert(run(9), "strolling gets you caught")
			assert(not run(function(x) return x < 5 and 18 or 12 end), "running gets you away")
			assert(m.mode == "Away", "he leaves")
			m.scareUntil, m.quietUntil = 0, 0
			assert(m:Scare("Glass", Vector3.zero, 3) and not m:Scare("Rain", Vector3.zero, 3), "one at a time")
		end)
	end)
	test("Level 2 paths: every run stays in its room, does not jump, and ends", function()
		local S = require(game.ReplicatedStorage.Game.Shared.Utilities.F2Scares)
		local me = { Shower = Vector3.new(170, 5, -160), Above = Vector3.new(-19, 5, -310), Shot = Vector3.new(84, 5, -222) }
		local n = 0
		for id in S.List do
			local P = S.Build(id, Vector3.new(84, 0, -196), 2, me[id], "")
			if id == "Shot" and not P then
				for x = 60, 132, 24 do for z = -148, -244, -24 do P = P or S.Build(id, Vector3.new(x, 0, z), 2, me[id], "") end end
			end
			assert(P and P.len > 1.2 and P.len < 7.5, id .. " " .. tostring(P and P.len))
			n += 1
			local last = nil
			for t = 0, P.len, 0.02 do
				local p, out, look = S.At(P, t)
				assert(p.X < 175 and p.X > -152 and p.Z < -51 and p.Z > -316 and p.Y < 38.5 and p.Y > -9, id .. " " .. tostring(p))
				assert(math.abs(out.Magnitude - 1) < 0.01 and look == look, id)
				assert(not last or (p - last).Magnitude < 2.2, id .. " jumps")
				last = p
			end
		end
		assert(n == 3, "three")
	end)
	test("Level 2 ducts: both ends, a floor from mouth to mouth, and nothing in the way", function()
		local n = 0
		for _, r in template.Ventilation:GetChildren() do
			n += 1
			local id = r:GetAttribute("VentId")
			assert(Refs.Find(r, "VentVolume" .. id) and r:GetAttribute("Corner"), "volume")
			for _, E in { "A", "B" } do
				assert(Refs.Find(r, "VentCover" .. id .. E) and Refs.Find(r, "VentMouth" .. id .. E) and r:GetAttribute("EntryFrame" .. E), "end " .. E)
				local at = r:GetAttribute("EntryFrame" .. E).Position
				local held = false
				for _, q in r:GetChildren() do
					if q.Name == "VentVolume" or q.Name == "VentSegment" then
						local p = q.CFrame:PointToObjectSpace(at + (template:GetAttribute("AuthoringOffset") or Vector3.zero) * (q.Position.Y < -200 and 1 or 0))
						held = held or math.abs(p.X) < q.Size.X / 2 and math.abs(p.Y) < q.Size.Y / 2 and math.abs(p.Z) < q.Size.Z / 2
					end
				end
				assert(held, "you climb into it at " .. E)
			end
		end
		assert(n == 2, "two ducts")
	end)
	test("Level 2 timeline: fixed, one of each, and every scene exists", function()
		local Q = require(root.Floors.F2Cues)
		local U = game.ReplicatedStorage.Game.Shared.Utilities
		local drawn = {}
		for id in require(U.F2Scares).List do drawn[id] = true end
		for id in require(U.F2Beats).List do assert(not drawn[id], id .. " twice") drawn[id] = true end
		for id in require(U.F2Strange).List do assert(not drawn[id], id .. " twice") drawn[id] = true end
		drawn.Rails = true -- (F2Dread)
		local seen, last = {}, 0
		for _, id in Q.Order do
			assert(Q.Cues[id] and drawn[id] and not seen[id], id)
			seen[id] = true
			local first = 99
			for st in Q.Cues[id].stages do first = math.min(first, table.find(Config.Stages, st) or error(st)) end
			assert(first >= last, id .. " is out of order")
			last = first
		end
		for id in Q.Cues do assert(seen[id], id .. " is never asked for") end
		assert(Config.Hunt.Max == 2, "two hunts")
	end)
	test("Level 2 hunt 1: up, along the roof and down; stand still and he has you, walk and he misses", function()
		fixture(function(f)
			local m = f._marty
			local function run(speed)
				local at = Vector3.new(84, 5, -200)
				local r = { Position = at, CFrame = CFrame.new(at), AssemblyLinearVelocity = Vector3.zero }
				local who = { p = { GetAttribute = function() return nil end }, root = r, pos = at }
				m._Prey = function() who.pos = Vector3.new(r.Position.X, 2.3, r.Position.Z) return { who } end
				local caught, steps, drops = nil, {}, 0
				m.Pin = function() caught = m.high == nil and "down" or "?" m:_End() end
				m.allowed = true
				m:StartHunt("Roof")
				local x = 0
				for _ = 1, 3000 do
					m:Step(0.02)
					x += 0.02
					if m.high then
						steps[m.high.name] = true
						-- keep out of his reach until he is up there; then do what the test says
						local v = (m.high.name == "Coil" or m.high.name == "Drop") and speed or 0
						r.Position += Vector3.new(0, 0, v * 0.02)
						assert(m.pos.Y > 2.2 and m.pos.Y < 38 and math.abs(m.pos.X) < 150, tostring(m.pos))
					elseif m.mode == "Hunt" and m.t > Config.Hunt.Leap then
						m.highNext = 0
						m.jump = nil
						m.pounceNext = math.huge
						local d = r.Position - m.pos
						if Vector3.new(d.X, 0, d.Z).Magnitude < 12 then
							r.Position = Vector3.new(math.clamp(m.pos.X + 14, 50, 140), 5, m.pos.Z > -200 and m.pos.Z - 8 or m.pos.Z + 8)
						end
					end
					drops = math.max(drops, m.drops or 0)
					if m.mode == "Away" then break end
				end
				return caught, steps, drops
			end
			local caught, steps = run(0)
			assert(steps.On and steps.Up and steps.Flare and steps.Roof and steps.Coil and steps.Drop, "every step of the climb")
			assert(caught == "down", "standing still under him: " .. tostring(caught))
			local free, _, drops = run(12)
			assert(free ~= "down" and drops >= 1, "walking gets you out from under him: " .. tostring(free) .. " " .. drops)
		end)
	end)
	test("Level 2 hunt 2: the water comes up, he bursts beside you, and it goes down again", function()
		fixture(function(f)
			local m = f._marty
			local at = Vector3.new(0, 5, -200)
			local r = { Position = at, CFrame = CFrame.new(at), AssemblyLinearVelocity = Vector3.zero }
			local who = { p = { GetAttribute = function() return nil end }, root = r, pos = at }
			m._Prey = function() who.pos = Vector3.new(r.Position.X, 2.3, r.Position.Z) return { who } end
			local killed = false
			m.Kill = function() killed = true m:_End() end
			local function run(v)
				killed = false
				r.Position = at
				m.allowed = true
				m:StartHunt("Flood")
				assert(m.mode == "Under" and f._flood.Folder:GetAttribute("ToRise") == Config.Hunt.Flood, "it rises")
				for _ = 1, 3000 do
					r.AssemblyLinearVelocity = Vector3.new(0, 0, v)
					r.Position += r.AssemblyLinearVelocity * 0.02
					-- (straight on: turning back into where he boils is how you get caught)
					m:Step(0.02)
					if m.mode == "Away" then break end
				end
				assert(m.mode == "Away" and f._flood.Folder:GetAttribute("ToRise") == 0, "it goes down again")
				return killed
			end
			assert(run(0), "standing still")
			assert(not run(8.4), "keep walking and he comes up behind you")
		end)
	end)
	test("Level 2 Marty: the last walk", function()
		fixture(function(f)
			local m = f._marty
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
