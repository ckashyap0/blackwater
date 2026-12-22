--!nonstrict
-- MARTY'S VOICE (Dec 14, voice agent; Ryan: 'custom voice lines of him like laughing scarily and quietly and whispering
-- while you do tasks'). Client only, this screen only. The takes are REAL Sound instances under this module (Takes/),
-- editable by hand: each has Kind (whisper|laugh|hum|breath), Line, Life (s) and, while it is a licensed stand-in,
-- PendingOriginal = the original file waiting for upload (vault Assets/Audio/Marty, README there) plus SliceMax (random
-- start point in the long library take). Children named StandIn_* are the in-engine processing that makes the library
-- take sound like him. AFTER UPLOAD: paste the new id into SoundId and delete PendingOriginal - the StandIn_* effects
-- and the slicing then switch off by themselves (the original is already processed).
-- Research: a voice scares when it is CLOSE (dry, lip noise, behind and to one side), QUIET (under the room, never a
-- jump), RARE and UNTIMED (never on a rhythm, never every job), framed by SILENCE (the room hushes first, nothing
-- after), and almost-but-not-quite words.
--   Voice.Pick(kind)                 a take of that kind, never the one just used
--   Voice.Play(kind|take, opts)      plays it (opts.at = Attachment/Vector3 for a fixed spot, else the near-ear lean;
--                                    opts.vol scale, opts.side -1/1). Plays in SoundService.BW_Marty. Returns the Sound.
--   Voice.Calm(floor)                true when a quiet voice may play now (no chase/cut/down/critical job/peak)
--   Voice.StartAmbience()            Floor 4's rare quiet laugh (Floor 3's is the F3Beats 'MartyVoice' beat)
local RunService=game:GetService('RunService')
local SoundService=game:GetService('SoundService')
local Players=game:GetService('Players')
local Debris=game:GetService('Debris')
local RS=game:GetService('ReplicatedStorage')
local Fear=require(RS.Game.Shared.Utilities.MartyFear)
local okL,Ledger=pcall(require,RS.Game.Shared.Utilities.ScareLedger)
local player=Players.LocalPlayer
local Voice={}
Voice.Enabled=true
-- Floor 4 ambience: at most this many quiet laughs a visit, never closer than GapMin..GapMax s apart
Voice.F4={Max=2,FirstAfter=75,GapMin=110,GapMax=220,Chance=.5}

local takes=script:WaitForChild('Takes',5)
local last={}
function Voice.Pick(kind)
	if not takes then return nil end
	local list={}
	for _,s in takes:GetChildren() do if s:IsA('Sound') and s:GetAttribute('Kind')==kind then table.insert(list,s) end end
	if #list==0 then return nil end
	local recent=last[kind] or {}
	local choices={}
	for _,s in list do if not table.find(recent,s.Name) then table.insert(choices,s) end end
	if #choices==0 then choices=list end
	local t=choices[math.random(1,#choices)]
	table.insert(recent,1,t.Name);while #recent>math.min(3,#list-1) do table.remove(recent) end;last[kind]=recent
	return t
end
local function quart(u) u=math.clamp(u,0,1);return u<.5 and 8*u^4 or 1-(-2*u+2)^4/2 end
-- the lean (same as MartyWhisper's R48 lean): starts behind you, a little off one shoulder, comes forward to beside
-- your ear over `move` s, riding on the camera so it stays put whichever way you turn
local function lean(side,move,life)
	local cam=workspace.CurrentCamera;if not cam then return nil end
	local from=Vector3.new(side*.45,-.05,.85);local to=Vector3.new(side*.8,-.05,.15)
	local holder=Instance.new('Attachment');holder.Name='MartyVoiceMouth';holder.WorldPosition=cam.CFrame*from;holder.Parent=workspace.Terrain
	local t=0
	local conn;conn=RunService.RenderStepped:Connect(function(dt)
		if not holder.Parent then conn:Disconnect();return end
		t+=math.min(dt,1/30)
		local c=workspace.CurrentCamera;if c then holder.WorldPosition=c.CFrame*from:Lerp(to,quart(t/move)) end
	end)
	task.delay(life+.5,function() if conn.Connected then conn:Disconnect() end;if holder.Parent then holder:Destroy() end end)
	return holder
end
function Voice.Play(what,opts)
	if not Voice.Enabled then return nil end
	opts=opts or {}
	local take=typeof(what)=='Instance' and what or Voice.Pick(what);if not take then return nil end
	local standIn=take:GetAttribute('PendingOriginal')~=nil
	local life=take:GetAttribute('Life') or 3
	local s=take:Clone()
	s:SetAttribute('Fear',true) -- (Fear.Duck leaves it alone)
	for _,c in s:GetChildren() do if not standIn and string.sub(c.Name,1,8)=='StandIn_' then c:Destroy() end end
	if standIn then
		local sm=take:GetAttribute('SliceMax') or 0
		-- (never past the end of the take: a slice that starts too late is silence)
		if sm>0 and take.IsLoaded and take.TimeLength>0 then sm=math.min(sm,math.max(0,take.TimeLength-life*take.PlaybackSpeed)) end
		if sm>0 then s.TimePosition=math.random()*sm end
	end
	s.Volume=take.Volume*(opts.vol or 1)
	s.PlaybackSpeed=take.PlaybackSpeed*(.97+math.random()*.06) -- (a breath of variation; he is the same man every time)
	local g=SoundService:FindFirstChild('BW_Marty');if g and g:IsA('SoundGroup') then s.SoundGroup=g end
	local at=opts.at;local holder
	if typeof(at)=='Vector3' then holder=Instance.new('Attachment');holder.WorldPosition=at;holder.Parent=workspace.Terrain;Debris:AddItem(holder,life+1);at=holder end
	if not at then at=lean(opts.side or (math.random()<.5 and -1 or 1),opts.move or 2.6,life) end
	if not at then return nil end
	s.RollOffMode=Enum.RollOffMode.InverseTapered;s.RollOffMinDistance=opts.near or 1.2;s.RollOffMaxDistance=opts.far or 16
	s.Parent=at;s:Play()
	-- faded, never cut (a stand-in slice ends mid-take)
	task.delay(math.max(.3,life-.6),function() if s.Parent then Fear.FadeOut(s,.6) end end)
	Debris:AddItem(s,life+.5)
	return s
end
-- may a QUIET voice play now? (never in a chase, a cut, a death, at a job's critical end, or right on another hook)
local BUSY={Chase=1,Kill=1,Bang=1,Hunt=1,Search=1,Drop=1,Telegraph=1}
function Voice.Calm(floor,minSinceHook)
	if player:GetAttribute('EHCinematic') then return false end
	if (player:GetAttribute('EHLifeState') or 'Alive')~='Alive' then return false end
	if Fear.Intense() then return false end
	if floor then
		-- (R53) never in two places: no stray laugh, hum or whisper while he still stands on Floor 3's landing
		local mk=floor:GetAttribute('EncounterId')=='Level3' and floor:FindFirstChild('MartyMarkers')
		if mk and mk:FindFirstChild('Marty') then return false end
		if BUSY[floor:GetAttribute('MartyState') or ''] or BUSY[floor:GetAttribute('MF3State') or ''] then return false end
	end
	if okL then
		if Ledger.Critical(player) then return false end
		if Ledger.Tension()>.7 then return false end
		local t=Ledger.LastHook();if t and os.clock()-t<(minSinceHook or 10) then return false end
	end
	return true
end
local function floorOf()
	local rt=workspace:FindFirstChild('Runtime');local env=rt and rt:FindFirstChild('DescentEnvironment')
	if not env then return nil end
	for _,x in env:GetChildren() do local id=x:GetAttribute('EncounterId');if id then return id,x end end
end
Voice.Floor=floorOf
-- FLOOR 4: one or two quiet laughs a visit, from just behind you (closer than the room, further than a whisper)
local started=false
function Voice.StartAmbience()
	if started or not RunService:IsRunning() then return end;started=true -- (never in Edit)
	task.spawn(function()
		local visit,count,nextAt=nil,0,0
		while true do
			task.wait(2+math.random()*2)
			local ok=pcall(function()
				local id,floor=floorOf()
				if id~='Level4' then visit=nil;return end
				if visit~=floor then visit=floor;count=0;nextAt=os.clock()+Voice.F4.FirstAfter+math.random()*40 end
				if count>=Voice.F4.Max or os.clock()<nextAt then return end
				if not Voice.Calm(floor,20) then return end
				nextAt=os.clock()+Voice.F4.GapMin+math.random()*(Voice.F4.GapMax-Voice.F4.GapMin)
				if math.random()>Voice.F4.Chance then return end -- (a skipped window: you can never time him)
				local cam=workspace.CurrentCamera;if not cam then return end
				local side=math.random()<.5 and -1 or 1
				local spot=cam.CFrame*Vector3.new(side*(2+math.random()*2),.3,3.5+math.random()*2.5)
				Fear.Duck(1.6,.5)
				task.wait(.35)
				local s=Voice.Play('laugh',{at=spot,near=3,far=28,vol=.9})
				if s then count+=1;if okL then pcall(Ledger.Hook,'voice:laugh') end end
			end)
			if not ok then task.wait(5) end
		end
	end)
end
return Voice
