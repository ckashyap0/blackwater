--!strict
assert(game.PlaceId == 96605018559143 and not game:GetService('RunService'):IsRunning(), 'Expected Game Edit')
local level = assert(assert(workspace:FindFirstChild('BlackwaterAuthoring')):FindFirstChild('Level3'))
local rows = {}
for _, part in ipairs(level:GetDescendants()) do
	if
		part:GetAttribute('Ref') == 'ChamberMonitor'
		or (part.Name == 'ChamberMonitor' and part.Parent == level and part:GetAttribute('Ref') == nil)
	then
		local gui = part:FindFirstChildOfClass('SurfaceGui')
		local images: { [string]: string } = {}
		if gui then
			for _, key in ipairs({ 'Lit', 'Eyes', 'Empty' }) do
				local image = gui:FindFirstChild(key)
				if image and (image:IsA('ImageLabel') or image:IsA('ImageButton')) then
					images[key] = image.Image
				end
			end
		end
		table.insert(rows, { path = part:GetFullName(), images = images })
	end
end
return game:GetService('HttpService'):JSONEncode({
	place = tostring(game.PlaceId),
	version = game.PlaceVersion,
	utc = os.time(),
	count = #rows,
	monitors = rows,
})
