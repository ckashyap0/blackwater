"""Writes gate_test.luau: the grey gate for one playtest. Runs on the SERVER of a running playtest and changes the runtime yard only,
so stopping Play takes everything out again. Nothing in the place is touched.
  python tools/studio/r65/gate_test.py <delivery folder> <model asset id> <out.luau>"""
import json, sys
D, ASSET, OUT = sys.argv[1:4]
man = json.load(open(D + "/manifest.json"))
rows = ",\n".join("\t{ '%s', '%s', Vector3.new(%s), Vector3.new(%s) }" % (m["prop"], m["name"], ", ".join("%.4f" % v for v in m["size_studs"]),
                  ", ".join("%.4f" % v for v in m["bbox_centre_from_origin_roblox_studs"])) for m in man["meshes"])
LUA = """local yard = workspace.Runtime.DescentEnvironment.SurfaceYard
local gate = yard["14_Enclosure"].Gate
assert(not gate:FindFirstChild("R65_Grey"), "already in")
local ROWS = {
@ROWS
}
local model = game:GetService("InsertService"):LoadAsset(@ASSET)
local src, out = {}, {}
for _, d in model:GetDescendants() do
	if d:IsA("MeshPart") then
		src[d.Name] = d
	end
end
local piers = {}
for _, d in gate:GetChildren() do
	if d.Name == "GatePier" then
		piers[#piers + 1] = d.Position
	end
end
assert(#piers == 2, "piers " .. #piers)
local mid = CFrame.new((piers[1] + piers[2]) / 2 - Vector3.new(0, 8.5, 0)) -- ground, middle of the gate
local HOLD = Instance.new("Folder")
HOLD.Name = "R65_Grey"
local dark = { GateReader = true }
local function put(prop, at)
	local n = 0
	for _, r in ROWS do
		if r[1] == prop then
			local m = assert(src[r[2]], "no mesh " .. r[2]):Clone()
			for _, c in m:GetChildren() do
				c:Destroy()
			end
			m.Size, m.CFrame, m.Anchored, m.CanCollide = r[3], mid * at * CFrame.new(r[4]), true, false
			m.CanQuery, m.CanTouch, m.Material = false, false, Enum.Material.SmoothPlastic
			m.Color = dark[prop] and Color3.fromRGB(48, 50, 50) or Color3.fromRGB(128, 127, 122)
			m.Parent = HOLD
			n += 1
		end
	end
	assert(n > 0, "no rows for " .. prop)
end
local turn = CFrame.Angles(0, math.pi, 0)
local heads = {}
for _, s in { -1, 1 } do
	put("GatePier", CFrame.new(9.4 * s, 0, 0))
	put("GatePierTop", CFrame.new(9.4 * s, 0, 0))
	for _, face in { CFrame.new(9.4 * s, 10.65, -1), CFrame.new(9.4 * s, 10.65, 1) * turn } do
		put((s < 0) == (face.Z < 0) and "GateSignalHead" or "GateSignalHeadB", face)
		heads[#heads + 1] = mid * face
	end
	for _, y in { 1.2, 6.9, 13.1 } do
		put(s > 0 and "GateHingeE" or "GateHingeW", CFrame.new(8.1 * s, y, 1.3))
	end
end
put("GateTrack", CFrame.new())
put("GateSignBoard", CFrame.new(-15.8, 10.5, -0.2))
local readerAt = CFrame.new(-9.5, 4.62, -1)
put("GateReader", readerAt)

-- old parts: hidden, not removed
local hid = 0
local function hide(p)
	if p:IsA("BasePart") and p.Transparency < 1 then
		p.Transparency = 1
		hid += 1
	end
	for _, g in p:GetChildren() do
		if g:IsA("SurfaceGui") then
			g.Enabled = false
		end
	end
end
local OLD = { GatePier = 1, PierCap = 1, HingeBracket = 1, HingePin = 1, GateTrack = 1 }
for _, d in gate:GetDescendants() do
	if OLD[d.Name] and d.Parent == gate then
		hide(d)
	elseif d.Name == "Render_Panel" and math.abs(math.abs((mid:Inverse() * d.CFrame).X) - 9.4) < 1.3 then
		hide(d)
	end
end
hide(gate.SafetyNotice.Board)
local kr = gate.KeycardReader
for _, n in { "Reader_Body", "Reader_Keypad", "ReaderSlot" } do
	hide(kr[n])
end
local rot = kr.Reader_Screen.CFrame.Rotation
kr.Reader_Screen.Size = Vector3.new(0.3, 0.2, kr.Reader_Screen.Size.Z)
kr.Reader_Screen.CFrame = CFrame.new((mid * readerAt * CFrame.new(-0.035, 0.27, -0.262)).Position) * rot
kr.ReaderLED.CFrame = CFrame.new((mid * readerAt * CFrame.new(-0.035, 0.112, -0.262)).Position) * rot
-- lamps: round, one in each lens, still switched by GateStatus
local ROW, lamps = { Red = 0.95, Amber = 0, Green = -0.95 }, 0
local status = assert(gate:FindFirstChild("GateStatus", true), "no GateStatus")
for _, d in status:GetDescendants() do
	if d:IsA("BasePart") then
		local kind = d:GetAttribute("GateStatus")
		if kind then
			local best, dist
			for _, h in heads do
				local q = (h.Position - d.Position).Magnitude
				if not dist or q < dist then
					best, dist = h, q
				end
			end
			if d:IsA("Part") then
				d.Shape = Enum.PartType.Cylinder
			end
			d.Size = Vector3.new(0.02, 0.64, 0.64)
			d.CFrame = best * CFrame.new(0, ROW[kind], -0.69) * CFrame.Angles(0, math.pi / 2, 0)
			lamps += 1
		else
			hide(d)
		end
	end
end
HOLD.Parent = gate
model:Destroy()
return ("in: %d meshes, hidden %d, lamps %d, ground %.2f"):format(#HOLD:GetChildren(), hid, lamps, mid.Y)
"""
open(OUT, "w", encoding="utf8").write(LUA.replace("@ROWS", rows).replace("@ASSET", ASSET))
print(len(man["meshes"]), "meshes ->", OUT)
