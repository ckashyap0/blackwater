--!strict
-- R67 part C, red button scare: how loud are the clips and where do they begin? NOT RUN YET (2 January 2027).
-- Run with execute_luau in Edit, with the Studio turn and the lead's yes: Roblox only measures an AudioPlayer that is inside the
-- place, so this puts ONE folder (R67Measure, not archivable, so it is never saved) into SoundService and removes it at the end, also
-- after an error. Nothing plays, nothing else changes. Takes under a minute. Then: Volume = wanted level / peak (tasks/R67_sound.md, A).
local CLIPS: { { any } } = {
	-- name, id, from, to (seconds)
	{ 'press', 9116283749, 0, 1.2 },
	{ 'relay', 9120098454, 0, 1.5 },
	{ 'clunk top', 9116642648, 0, 2 },
	{ 'clunk top, other', 9116643292, 0, 2 },
	{ 'clunk low', 9113518281, 0, 1.5 },
	{ 'core hum', 9125446564, 0, 6 },
	{ 'cloth 1 to 4', 130724517440996, 26.3, 29.95 },
	{ 'close breath 1 to 4', 101692877499814, 26.2, 35.15 },
}
local STEP = 0.05
local folder = Instance.new('Folder')
folder.Name = 'R67Measure'
folder.Archivable = false
folder.Parent = game:GetService('SoundService')
local out: { string } = {}
local done = 0
for _, clip in CLIPS do
	task.spawn(function()
		local ok, err = pcall(function()
			local p = Instance.new('AudioPlayer') :: any
			p.Asset = 'rbxassetid://' .. clip[2]
			p.Parent = folder
			local t0 = os.clock()
			while not p.IsReady and os.clock() - t0 < 20 do
				task.wait(0.1)
			end
			local to = if p.TimeLength > 0 then math.min(clip[4], p.TimeLength) else clip[4]
			local wave = p:GetWaveformAsync(NumberRange.new(clip[3], to), math.floor((to - clip[3]) / STEP + 0.5))
			local peak, line = 0, {}
			for _, v in wave do
				peak = math.max(peak, math.abs(v))
				table.insert(line, tostring(math.floor(math.abs(v) * 100 + 0.5)))
			end
			local head = string.format(
				'%s %d length %.2f peak %.3f, each .05 s in hundredths:',
				clip[1],
				clip[2],
				p.TimeLength,
				peak
			)
			table.insert(out, head .. ' ' .. table.concat(line, ' '))
		end)
		if not ok then
			table.insert(out, clip[1] .. ' FAILED ' .. tostring(err))
		end
		done += 1
	end)
end
local t0 = os.clock()
while done < #CLIPS and os.clock() - t0 < 45 do
	task.wait(0.2)
end
folder:Destroy()
return string.format('%d of %d\n', done, #CLIPS) .. table.concat(out, '\n')
