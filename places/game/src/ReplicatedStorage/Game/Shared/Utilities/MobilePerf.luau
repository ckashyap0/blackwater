--!nonstrict
-- R37 (Nov 13) made Floors 5-3 lighter on phones. R51: the device lighting tiers (GameClient.Controllers.
-- LightingTiersController) own that now, and this module is the one place that scales particle rates on this screen:
--  * the tier controller sets the scale (1 on PC, .5 on phones, .25 on the low tier) and tracks every emitter in
--    Runtime.DescentEnvironment; scripts may track emitters they keep elsewhere (Rain, SetPieceFX)
--  * a script that animates a tracked emitter's rate calls SetRate with the unscaled value, so the two never fight
-- Light shadows belong to the tier controller. Nothing changes on the server.
local M = {}
local scale = 1
local rates = setmetatable({}, {__mode = 'k'}) -- emitter -> {authored=, current=} (unscaled rates)

function M.ParticleScale() return scale end

function M.SetParticleScale(value)
	if scale == value then return end
	scale = value
	for e, r in rates do e.Rate = r.current * scale end
end

-- start scaling an emitter; its rate right now counts as authored
function M.Track(e)
	if rates[e] then return end
	rates[e] = {authored = e.Rate, current = e.Rate}
	if scale ~= 1 then e.Rate = e.Rate * scale end
end

-- stop scaling; the emitter gets its latest unscaled rate back
function M.Untrack(e)
	local r = rates[e]
	if not r then return end
	rates[e] = nil
	e.Rate = r.current
end

-- the rate an emitter was authored with, before any scaling
function M.AuthoredRate(e)
	local r = rates[e]
	return r and r.authored or e.Rate
end

-- set an emitter's unscaled rate (scaled here if tracked); changes within `tolerance` are skipped. An emitter made this
-- frame may not be tracked yet (DescendantAdded is deferred): it gets the raw rate, and Track scales it a moment later
function M.SetRate(e, rate, tolerance)
	local r = rates[e]
	if r then r.current = rate;rate *= scale end
	if math.abs(e.Rate - rate) > (tolerance or 0) then e.Rate = rate end
end

return M
