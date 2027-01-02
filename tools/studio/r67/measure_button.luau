--!strict
-- R67 part C, red button scare: how loud are the short clips and where does the strike begin?
-- First run 2 January 2027 (version of df3bf95, every .05 s): good for cloth, breath and hum, too coarse for clicks and thuds.
-- Second run the same day (this version, every .002 s): a clear strike for all five. Results: tasks/R67_sound.md, A. Another run
-- needs the Studio turn and the lead's yes again. Run with execute_luau in the Game, in Edit.
-- Roblox only measures an AudioPlayer that is inside the place, so this puts ONE folder (R67Measure, not archivable, so it is never
-- saved) into SoundService and removes it at the end. Nothing plays, nothing else changes. Check afterwards that it is gone.
-- Volume = wanted level / peak (tasks/R67_sound.md, A).
local CLIPS: { { any } } = {
	-- name, id, from, to (seconds)
	{ 'press', 9116283749, 0, 1.2 },
	{ 'relay', 9120098454, 0, 1.5 },
	{ 'clunk top', 9116642648, 0, 2 },
	{ 'clunk top, other', 9116643292, 0, 2 },
	{ 'clunk low', 9113518281, 0, 1.5 },
}
local STEP = 0.002 -- seconds between two readings: a click is only a few thousandths long
local BIN = 10 -- readings per printed number (.02 s), the highest of them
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
			local peak, high, line = 0, 0, {}
			for _, v in wave do
				peak = math.max(peak, math.abs(v))
			end
			local strike = 0
			for i, v in wave do
				high = math.max(high, math.abs(v))
				if strike == 0 and math.abs(v) >= peak * 0.25 then
					strike = clip[3] + (i - 1) * STEP
				end
				if i % BIN == 0 then
					table.insert(line, tostring(math.floor(high * 100 + 0.5)))
					high = 0
				end
			end
			local head = string.format(
				'%s %d length %.2f readings %d peak %.3f strike at %.3f, each .02 s in hundredths:',
				clip[1],
				clip[2],
				p.TimeLength,
				#wave,
				peak,
				strike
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
