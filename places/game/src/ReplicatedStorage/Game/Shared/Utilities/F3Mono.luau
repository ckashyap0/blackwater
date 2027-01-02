--!strict
-- BLACK, WHITE AND GREY (Dec 27, Ryan: 'when he laughs the whole thing should be dark white gray black, that colour scheme would help').
-- The colour leaves the picture while he has you. One effect, one owner at a time; it always goes back by itself. Client only.
--   Mono.Set(k, dark)   k 0..1 how much of it, dark = how far the picture sinks. Call it every frame while it lasts
--   Mono.Off(seconds)   back to colour
--   Mono.Face(seconds)  something is right up against your eyes: whatever is in your hand and the whole HUD are gone at once, so
--                       nothing of yours pokes through it. They come back by themselves
-- (The saturation of every ColorCorrection in Lighting adds up, and below -1 the colours come back INVERTED: the blue face in the
-- first take. So the last thing each frame is to give this one exactly what is missing to -1.)
local Lighting = game:GetService('Lighting')
local RunService = game:GetService('RunService')
local M = {}
local cc: ColorCorrectionEffect? = nil
local token, setAt = 0, 0
local want = 0 -- how grey, 0..1
local faceUntil = 0
local held: { [Instance]: number } = {}
local player = game:GetService('Players').LocalPlayer
local function make(): ColorCorrectionEffect
	local c = cc
	if c and c.Parent then return c end
	local n = Instance.new('ColorCorrectionEffect')
	n.Name = 'F3Mono'
	n.Parent = Lighting
	cc = n
	return n
end
local function drop() want = 0 if cc then cc:Destroy() cc = nil end end
function M.Set(k: number, dark: number?)
	token += 1
	setAt = os.clock()
	if k <= .001 and (dark or 0) <= .001 then drop() return end
	local c = make()
	want = math.clamp(k, 0, 1)
	c.Contrast = .3 * k
	c.Brightness = -(dark or 0)
end
function M.Off(seconds: number?)
	local c = cc
	if not c then return end
	token += 1
	local mine = token
	local s, d, t0, len = want, c.Brightness, os.clock(), math.max(seconds or .5, .01)
	task.spawn(function()
		while token == mine and c.Parent do
			local u = math.clamp((os.clock() - t0) / len, 0, 1)
			u = 1 - u * u * (3 - 2 * u)
			want, c.Contrast, c.Brightness = s * u, s * .3 * u, d * u
			if u <= 0 then drop() return end
			RunService.RenderStepped:Wait()
		end
	end)
end
function M.Face(seconds: number)
	faceUntil = math.max(faceUntil, os.clock() + seconds)
	if player then player:SetAttribute('EHFaceClose', true) end
end
local function late()
	local c = cc
	if c then
		local others = 0
		for _, e in Lighting:GetChildren() do if e ~= c and e:IsA('ColorCorrectionEffect') and e.Enabled then others += e.Saturation end end
		c.Saturation = math.clamp((-1 - others) * want, -1, 1)
	end
	if faceUntil > 0 then
		local cam = workspace.CurrentCamera
		if os.clock() < faceUntil and cam then
			for _, d in cam:GetDescendants() do
				if d:IsA('BasePart') or d:IsA('Decal') then
					if held[d] == nil then held[d] = (d :: any).LocalTransparencyModifier end
					(d :: any).LocalTransparencyModifier = 1
				end
			end
		else
			faceUntil = 0
			for d, v in held do if d.Parent then (d :: any).LocalTransparencyModifier = v end end
			table.clear(held)
			if player then player:SetAttribute('EHFaceClose', nil) end
		end
	end
end
if RunService:IsClient() and player then RunService:BindToRenderStep('BlackwaterF3Mono', Enum.RenderPriority.Last.Value + 5, late) end
-- (whoever set it is gone without saying so: never leave a player in a grey world)
RunService.Heartbeat:Connect(function() if cc and os.clock() - setAt > 2.5 then setAt = os.clock() M.Off(.4) end end)
return M
