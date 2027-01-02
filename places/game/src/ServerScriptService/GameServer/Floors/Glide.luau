--!nonstrict
-- GLIDE (Dec 25, Ryan: 'a clean animation to quickly enter or get out', 'fix the ladder physics'). Moves a player along a
-- short fixed path (into a closet, under a table, down a ladder). The server decides where they end up and holds the body
-- still; every client plays the same smooth path (Shared.Utilities.GlideMove). Without the client part they simply arrive.
--   Glide.Go(player, { kind = 'hide', seconds = .5, points = { CFrame, ... }, id = spotId, hold = true })
--   points: the path AFTER where they stand now; the last one is where they end. hold = stay anchored at the end.
--   Glide.Busy(player) -> still on the way
local HttpService = game:GetService('HttpService')
local M = {}
local serial = {}
setmetatable(serial, { __mode = 'k' })
local function pack(cf)
	local look = cf.LookVector
	return { math.round(cf.X * 100) / 100, math.round(cf.Y * 100) / 100, math.round(cf.Z * 100) / 100, math.round(math.atan2(-look.X, -look.Z) * 1000) / 1000 }
end
function M.Busy(player) return (player:GetAttribute('EHGlideUntil') or 0) > workspace:GetServerTimeNow() end
function M.Go(player, o)
	local char = player.Character
	local r = char and char:FindFirstChild('HumanoidRootPart')
	if not r or #o.points == 0 then return false end
	local n = (serial[player] or 0) + 1
	serial[player] = n
	local pts = { pack(r.CFrame) }
	for _, cf in o.points do table.insert(pts, pack(cf)) end
	local t = workspace:GetServerTimeNow()
	r.AssemblyLinearVelocity = Vector3.zero
	r.Anchored = true
	player:SetAttribute('EHGlide', HttpService:JSONEncode({ k = o.kind, t = t, d = o.seconds, p = pts, id = o.id }))
	player:SetAttribute('EHGlideUntil', t + o.seconds)
	r.CFrame = o.points[#o.points]
	if not o.hold then
		task.delay(o.seconds, function()
			if serial[player] == n and r.Parent and player.Character == char and not player:GetAttribute('EHHiding') then
				r.AssemblyLinearVelocity = Vector3.zero
				r.Anchored = false
			end
		end)
	end
	return true
end
-- cut short (hurt, down): free the body at once
function M.Stop(player) serial[player] = (serial[player] or 0) + 1 player:SetAttribute('EHGlideUntil', nil) end
return M
