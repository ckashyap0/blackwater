--!nonstrict
-- HOW HE GOES, ON EVERY FLOOR (R109, Ryan: 'remember on Floor 5 how we built the glitch out, going down to Floor 4? Use that for him disappearing, whenever he
-- disappears; it must be smooth, an effect has to happen'). Client only. The effect is Utilities.MartyGlitchFx, the same one as at the lift doors:
--   0.00  the picture of him tears: he is held for a frame or two, jumps sideways, a black after-image where he was a moment ago. He keeps his way
--   0.20  he is black, his eyes stay; hands and feet whip into the one point
--   0.44  gone. The smoke comes apart where he was; one lamp near him sags and comes back
-- He is handed over, not copied: the figure on your screen is the one that breaks up, so there is no frame without him.
--   Exit.Go(fig, o)    fig = an F3Figure that is shown; it belongs to this from now on. o = {vel, quiet, light, lampPart, tear}
--   Exit.Take()        a figure that is ready (or a new one)
local U = script.Parent
local GFX = require(U.MartyGlitchFx)
local Figure = require(U.F3Figure)
local RunService = game:GetService("RunService")
local M = { Count = 0 }
local spare = nil
function M.Take()
	local f = spare
	spare = nil
	if f and f.model then
		return f
	end
	return Figure.New("S1")
end
local function ready()
	task.delay(0.4, function()
		if not spare then
			spare = Figure.New("S1")
		end
	end)
end
function M.Go(fig, o)
	o = o or {}
	M.Count += 1
	M.LastAt = os.clock()
	local model, light, lampPart = fig.model, o.light, o.lampPart
	local function finish()
		if lampPart then
			lampPart:Destroy()
		end
		fig:Destroy()
		ready()
	end
	local cam = workspace.CurrentCamera
	local p0 = model:GetPivot()
	local far = (cam.CFrame.Position - p0.Position).Magnitude
	if far > 170 then
		finish()
		return
	end
	local quiet = o.quiet or far > 90
	local skin = {}
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") or d:IsA("Decal") then
			table.insert(skin, d)
		end
	end
	local function setAlpha(k)
		for _, d in skin do
			d.LocalTransparencyModifier = 1 - k
		end
	end
	local rig = { model = model, bones = fig.bones, a = fig.a, cf = cam.CFrame.Rotation + p0.Position }
	local kept = fig:Keep()
	local bright = light and light.Brightness or 0
	local tear = o.tear or 0.2
	local v = o.vel or Vector3.zero
	v = v.Magnitude > 26 and v.Unit * 26 or v
	task.spawn(function()
		local ok, err = pcall(function()
			setAlpha(1)
			local g = GFX.Glitch(rig, { light = not quiet })
			local t, pivot = 0, p0
			while t < tear and model.Parent do
				local dt = math.min(RunService.RenderStepped:Wait(), 1 / 30)
				t += dt
				v *= math.exp(-dt * 5)
				pivot += v * dt
				for n, x in kept do
					local b = fig.bones[n]
					if b then
						b.Transform = x
					end
				end
				model:PivotTo(pivot)
				g:Step(dt, pivot)
				if light then
					light.Brightness = bright * (math.random() < 0.35 and 0.25 or 1)
				end
			end
			g:Finish()
			for n, x in kept do
				local b = fig.bones[n]
				if b then
					b.Transform = x
				end
			end
			model:PivotTo(pivot)
			RunService.RenderStepped:Wait() -- (the bones are where the picture has them)
			local e = GFX.Vanish(rig, { len = 0.24, quiet = quiet, setAlpha = setAlpha })
			local x = 0
			while not e:Step(math.min(RunService.RenderStepped:Wait(), 1 / 30)) do
				x += 1 / 60
				if light then
					light.Brightness = bright * math.max(0, 1 - x / 0.16)
				end
				if x > 1 then
					e:Finish()
					break
				end
			end
		end)
		if not ok then
			warn("[ElevatorHorror] exit: " .. tostring(err))
		end
		finish()
	end)
end
return M
