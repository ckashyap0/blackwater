--!strict
-- F4Rooms (R64, item A5): which room of Floor 4 a position is in. The boxes are Config.Level4.Rooms, in the numbers the
-- floor was authored in. The floor is moved but never turned at run time, so the RebootZone part gives the offset.
local Config = require(script.Parent.Parent.Config.Level4) :: any
local Refs = require(script.Parent.FloorRefs) :: any
local M = {}
M.MARGIN = 1 -- a player in a doorway or against a wall still counts as inside

local function outside(value: number, from: number, to: number): number
	return math.max(from - value, value - to, 0)
end
function M.RoomAt(floor: Instance, position: Vector3): string?
	local anchor = Refs.Find(floor, 'RebootZone')
	if not anchor or not anchor:IsA('BasePart') then
		return nil
	end
	local x = position.X - anchor.Position.X + Config.RoomsAnchor[1]
	local z = position.Z - anchor.Position.Z + Config.RoomsAnchor[2]
	-- the box it is really in wins; the margin only helps when there is none
	local best, bestGap = nil, M.MARGIN + 1e-3
	for _, room in Config.Rooms do
		local gap = math.max(outside(x, room[2], room[3]), outside(z, room[4], room[5]))
		if gap < bestGap then
			best, bestGap = room[1], gap
		end
	end
	return best
end

return M
