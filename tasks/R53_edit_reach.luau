--!strict
assert(game.PlaceId == 96605018559143 and not game:GetService('RunService'):IsRunning(), 'Expected Game Edit')
local level = assert(assert(workspace:FindFirstChild('BlackwaterAuthoring')):FindFirstChild('Level3'))
local rows = {}
for _, reach in ipairs(game:GetService('CollectionService'):GetTagged('BlackWaterReach')) do
	if
		reach:IsDescendantOf(level)
		and (reach.Name == 'Reach1' or reach:GetAttribute('ReachId') == 1 or reach:GetAttribute('Zone') == 'Dosing')
	then
		table.insert(rows, {
			path = reach:GetFullName(),
			id = reach:GetAttribute('ReachId'),
			zone = reach:GetAttribute('Zone'),
			points = reach:GetAttribute('Points'),
			rest = reach:GetAttribute('RestLength'),
			asleep = reach:GetAttribute('Asleep'),
		})
	end
end
return game:GetService('HttpService'):JSONEncode({
	place = tostring(game.PlaceId),
	version = game.PlaceVersion,
	utc = os.time(),
	count = #rows,
	reaches = rows,
})
