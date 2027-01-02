--!strict
-- R67 part C. READ ONLY: lists the placed sounds and SoundGroups, then measures clips. Run with execute_luau in Edit,
-- only while nobody plays (it loads up to 200 clips). It parents nothing and changes nothing.
-- 2 January 2027: TRIED, DOES NOT WORK AS IT IS. Roblox refuses GetWaveformAsync on an AudioPlayer that is not in a DataModel.
-- measure_button.luau shows the way (one temporary folder, removed at the end). It needs a Studio turn and the lead's yes.
local SoundService = game:GetService('SoundService')
local ContentProvider = game:GetService('ContentProvider')
local out: { string } = {}
local function add(...: string)
	table.insert(out, table.concat({ ... }, ' | '))
end
local ids: { [number]: boolean } = {}
local function idOf(text: string): number?
	return tonumber(string.match(text, '%d%d%d%d+'))
end

for _, g in SoundService:GetDescendants() do
	if g:IsA('SoundGroup') then
		local fx = {}
		for _, e in g:GetChildren() do
			if e:IsA('CompressorSoundEffect') then
				table.insert(
					fx,
					string.format('compressor side=%s thr=%.0f ratio=%.0f', tostring(e.SideChain), e.Threshold, e.Ratio)
				)
			elseif e:IsA('SoundEffect') then
				table.insert(fx, e.ClassName)
			end
		end
		add('GROUP', g:GetFullName(), string.format('vol=%.2f', g.Volume), table.concat(fx, '; '))
	end
end
local authoring = workspace:FindFirstChild('BlackwaterAuthoring')
local level3 = authoring and authoring:FindFirstChild('Level3')
for _, root in { SoundService, level3 } do
	for _, s in root:GetDescendants() do
		if s:IsA('Sound') then
			local id = idOf(s.SoundId)
			if id then
				ids[id] = true
			end
			add(
				'PLACED',
				(s.Parent and s.Parent.Name or '?') .. '.' .. s.Name,
				tostring(id),
				string.format(
					'vol=%.2f speed=%.2f range=%d-%d',
					s.Volume,
					s.PlaybackSpeed,
					s.RollOffMinDistance,
					s.RollOffMaxDistance
				),
				s.RollOffMode.Name,
				'loop=' .. tostring(s.Looped),
				'group=' .. (s.SoundGroup and s.SoundGroup.Name or '-')
			)
		end
	end
end

-- every clip id named in the scripts that sound on Floor 3
local shared = game:GetService('ReplicatedStorage').Game.Shared
local client = game:GetService('StarterPlayer').StarterPlayerScripts.GameClient.Controllers
local sources = {
	shared.Config.Level3,
	shared.Config.FX,
	shared.Config.ImmersionConfig,
	shared.Utilities.FearPulse,
	shared.Utilities.MartyFear,
	shared.Utilities.MartyNoise,
	client.AtmosphereController,
	client.ImmersionController,
}
for _, m in sources do
	for n in string.gmatch(m.Source, '%f[%d]9%d%d%d%d%d%d%d%d%d%f[%D]') do
		ids[tonumber(n) :: number] = true
	end
end

-- length, loudest point, and the first moment that reaches a tenth of it
local list = {}
for id in ids do
	table.insert(list, id)
end
table.sort(list)
local STEP = 0.05
local waiting = 0
local function measure(id: number)
	local p = Instance.new('AudioPlayer')
	local player = p :: any
	local okAsset = pcall(function()
		player.Asset = 'rbxassetid://' .. id
	end)
	if not okAsset then
		player.AssetId = 'rbxassetid://' .. id
	end
	pcall(function()
		ContentProvider:PreloadAsync({ p })
	end)
	local t0 = os.clock()
	while not p.IsReady and os.clock() - t0 < 8 do
		task.wait(0.1)
	end
	if not p.IsReady then
		add('CLIP', tostring(id), 'not ready')
		p:Destroy()
		return
	end
	local len = math.min(p.TimeLength, 12)
	local ok, wave = pcall(function()
		return p:GetWaveformAsync(NumberRange.new(0, len), math.max(1, math.floor(len / STEP)))
	end)
	if not ok then
		add('CLIP', tostring(id), string.format('len=%.2f', p.TimeLength), 'no waveform: ' .. tostring(wave))
	else
		local peak, sum, start = 0, 0, nil
		for _, v in wave do
			peak = math.max(peak, math.abs(v))
			sum += v * v
		end
		for i, v in wave do
			if math.abs(v) > peak * 0.1 then
				start = (i - 1) * STEP
				break
			end
		end
		add(
			'CLIP',
			tostring(id),
			string.format(
				'len=%.2f peak=%.3f mean=%.3f start=%.2f',
				p.TimeLength,
				peak,
				math.sqrt(sum / math.max(1, #wave)),
				start or 0
			)
		)
	end
	p:Destroy()
end
for _, id in list do
	while waiting >= 6 do
		task.wait()
	end
	waiting += 1
	task.spawn(function()
		pcall(measure, id)
		waiting -= 1
	end)
end
while waiting > 0 do
	task.wait(0.1)
end
return table.concat(out, '\n')
