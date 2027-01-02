--!nonstrict
-- MARTY'S WHISPER (Dec 5, Ryan: 'add normal whispering sounds that are creepy, from Marty, that play ONCE only when
-- you're doing tasks'). Client only, this screen only. MartyWhisper.Task(key) is called when a job starts (a job
-- window opening - ControlRoomController - or a hold/crank/lever/pump starting - InteractionController); each job key
-- whispers at most ONCE a run.
-- Research (Bobby's Daycare, Alien: Isolation, binaural horror): a whisper works because it is close, quiet and
-- off to one side - it says 'someone is right next to you' without a jump. So: one short take of the licensed PSE
-- 'Eerie Whispering' (Roblox's own library), a slice of 2-3 s from a random point, in ONE ear just behind your head,
-- quiet, with a small room around it; never during a chase, never two within 25 s, not every job (65%).
-- (Dec 11, R48) REALISM: a person leaning in, not a file pinned to your head. Set false for the old fixed whisper.
--   * the plant hushes a moment first (the quiet before it), and about one time in three he breathes in your ear
--   * the voice starts behind you, a little off to one side, and comes forward to beside your ear (Quart ease)
--   * dry and close: less low cut, less room (a mouth an inch away has no reverb and a little warmth)
local REALISM=true
local RunService=game:GetService('RunService')
local RS=game:GetService('ReplicatedStorage')
local Players=game:GetService('Players')
local Fear=require(RS.Game.Shared.Utilities.MartyFear)
-- (Dec 14, voice agent; Ryan: 'custom voice lines of him... laughing scarily and quietly and whispering while you do
-- tasks') his OWN voice now: Utilities.MartyVoice takes (words, almost-words, a hush, a breath; licensed stand-ins until
-- the originals in vault Assets/Audio/Marty are uploaded). Floors 4 AND 3 (on 3 you see him on the landing and in
-- the booth, never on the roof, so in between his voice is most of his presence); Floor 5 stays silent (Config.Level5.TaskScares). Rarer and untimed: a random
-- 40-90 s gap, about half of the jobs, never right on another hook (ScareLedger), never in a chase or near a job's end.
local okV,Voice=pcall(require,RS.Game.Shared.Utilities.MartyVoice)
local okL,Ledger=pcall(require,RS.Game.Shared.Utilities.ScareLedger)
if okV then pcall(Voice.StartAmbience) end -- (Floor 4's rare quiet laugh)
local gap=40
local F4_MAX=2 -- (Dec 22) at most two whispers a run on Floor 4: rare, or nothing
local f4Count,f4Floor=0,nil
local M={}
local done={}
local last=-999
local lean -- (REALISM, below)
local function floorId()
	local rt=workspace:FindFirstChild('Runtime');local env=rt and rt:FindFirstChild('DescentEnvironment')
	if not env then return nil end
	local first
 for _,x in env:GetChildren() do
  local id=x:GetAttribute('EncounterId')
  if id and x:GetAttribute("TaskActive") then return id,x end
  if id and not first then first=x end
 end
 if first then return first:GetAttribute("EncounterId"),first end
end
-- The first sustained task at each landing gets a close shush. Existing chatter keeps its cooldown.
local hushed=setmetatable({},{__mode="k"})
local pending=setmetatable({},{__mode="k"})
local function shush(floor,key,window)
 if not okV or hushed[floor] then return false end
 -- A panel can open while its short activation hold is still pending.
 if pending[floor] and not window then return true end
 local p=Players.LocalPlayer
 local function working()
  if not floor.Parent or not floor:GetAttribute("TaskActive") then return false end
  if window then return window() end
  return p:GetAttribute("EHInteractionState")=="Holding" and p:GetAttribute("EHActiveInteraction")==key
 end
 if not floor:GetAttribute("TaskActive") then return false end
 if not window and (tostring(key):find("Marty") or tostring(key):find("Vent")) then return false end
 local token={}
 pending[floor]=token
 task.delay(window and 2.1 or 1.15,function()
  if pending[floor]~=token then return end
  pending[floor]=nil
  if not working() or not Voice.Calm(floor,5) or os.clock()-last<22 then return end
  local take=RS.Game.Shared.Utilities.MartyVoice.Takes:FindFirstChild("whisper_shh")
  if not take then return end
  -- The existing licensed take stays active until the approved BW_Marty_Shush.wav ID is available.
  local override=script:GetAttribute("ApprovedShushId")
  local source=take
  if type(override)=="number" and override>0 then
   source=take:Clone()
   source.SoundId="rbxassetid://"..override
   source.PlaybackSpeed=1;source:SetAttribute("Life",1.36)
   source:SetAttribute("PendingOriginal",nil)
  end
  local sound=Voice.Play(source,{vol=1.1,move=1.25})
  if source~=take then source:Destroy() end
  if sound then
   hushed[floor]=true;last=os.clock();done[tostring(floor:GetAttribute("EncounterId"))..":"..tostring(key)]=true
   Fear.Duck(1.2,.63)
   if okL then pcall(Ledger.Hook,"voice:whisper") end
  end
 end)
 return true
end
function M.Task(key,window)
	local id,floor=floorId()
	if id~='Level4' and id~='Level5' and id~='Level3' then return end -- (Dec 14 voice: + Floor 3)
	if (id=="Level4" or id=="Level5") and shush(floor,key,window) then return end
 -- Keep the old Floor 5 setting for all other task scares.
	if id=='Level5' and not require(RS.Game.Shared.Config.Level5).TaskScares then return end
	key=tostring(id)..':'..tostring(key)
	if done[key] then return end
	done[key]=true
	if os.clock()-last<(okV and gap or 25) or math.random()>(okV and (id=='Level3' and .5 or .45) or .65) then return end
	local st=floor and floor:GetAttribute('MartyState')
	if st=='Chase' or st=='Kill' or st=='Bang' then return end
	if okV and not Voice.Calm(floor,8) then return end -- (Dec 14 voice: F3 hunt states, intense, critical, right on a hook)
	gap=40+math.random()*50
	local p=Players.LocalPlayer
	if p:GetAttribute('EHCinematic') then return end
	if id=='Level4' then if f4Floor~=floor then f4Floor=floor;f4Count=0 end;if f4Count>=F4_MAX then return end;f4Count+=1 end
	last=os.clock()
	if REALISM then task.delay(.7+math.random()*1.6,function() pcall(lean) end);return end
	-- a beat after you start (you are already concentrating), in one ear, from just behind
	task.delay(1.2+math.random()*1.6,function()
		local side=math.random()<.5 and -1 or 1
		local s=Fear.Ear('whisper',side,{vol=.55,speed=.9+math.random()*.08,startAt=math.random()*3.5,life=3.2,fadeAfter=2.2,fadeTime=.9})
		if s then
			local rv=Instance.new('ReverbSoundEffect');rv.DecayTime=1.1;rv.Density=.8;rv.Diffusion=.9;rv.WetLevel=-14;rv.DryLevel=-1;rv.Parent=s
			local eq=Instance.new('EqualizerSoundEffect');eq.LowGain=-6;eq.MidGain=0;eq.HighGain=2;eq.Parent=s
		end
	end)
end
-- (REALISM) the lean-in. Timeline from t=0: maybe a breath (t=0), the hush (t=.1), the words (t=.5); the voice moves
-- from behind to beside your ear over the first 3 s, riding on the camera so it stays put whichever way you turn
local function quart(u) u=math.clamp(u,0,1);return u<.5 and 8*u^4 or 1-(-2*u+2)^4/2 end
lean=function()
	local cam=workspace.CurrentCamera;if not cam then return end
	local side=math.random()<.5 and -1 or 1
	local from=Vector3.new(side*.45,-.05,.85) -- behind, slightly off your shoulder
	local to=Vector3.new(side*.8,-.05,.15)    -- beside the ear
	local MOVE=3
	local LIFE=4.2 -- (Dec 14 voice: was 3.2; the longest take is 3.9 s)
	local holder=Instance.new('Attachment');holder.Name='MartyWhisperMouth';holder.WorldPosition=cam.CFrame*from;holder.Parent=workspace.Terrain
	local t=0
	local s=nil
	local started=false
	local conn
	conn=RunService.RenderStepped:Connect(function(dt)
		if not holder.Parent or (started and (not s or not s.Parent)) then
			conn:Disconnect();if holder.Parent then holder:Destroy() end;return
		end
		t+=math.min(dt,1/30)
		local c=workspace.CurrentCamera
		if c then holder.WorldPosition=c.CFrame*from:Lerp(to,quart(t/MOVE)) end
	end)
	task.delay(.5+LIFE+.6,function() if conn.Connected then conn:Disconnect() end;if holder.Parent then holder:Destroy() end end) -- (safety)
	if math.random()<.35 then
		if okV and Voice.Pick('breath') then pcall(Voice.Play,'breath',{at=holder,vol=.8}) else pcall(Fear.Cue,'exhale',
		{at=holder,vol=.3,near=1.2,far=14,muffle=false,life=1.6,fadeAfter=.9,fadeTime=.5}) end
	end
	task.wait(.1)
	pcall(Fear.Duck,2.4,.55)
	task.wait(.4)
	if not holder.Parent then return end
	-- (Dec 14 voice) his own takes first; the old PSE slice only if they are missing
	if okV then s=Voice.Play('whisper',{at=holder,vol=.95+math.random()*.15});if s then started=true;if okL then pcall(Ledger.Hook,'voice:whisper') end;return end end
	s=Fear.Cue('whisper',{at=holder,near=1.2,far=14,muffle=false,vol=.48+math.random()*.12,speed=.9+math.random()*.08,
		startAt=math.random()*3.5,life=LIFE,fadeAfter=2.2,fadeTime=.9})
	started=true
	if s then
		local rv=Instance.new('ReverbSoundEffect');rv.DecayTime=1.1;rv.Density=.8;rv.Diffusion=.9;rv.WetLevel=-19;rv.DryLevel=0;rv.Parent=s
		local eq=Instance.new('EqualizerSoundEffect');eq.LowGain=-2;eq.MidGain=1;eq.HighGain=2;eq.Parent=s
	end
end
-- a new run: every job may whisper again
function M.Reset() table.clear(done);table.clear(hushed);last=-999 end
return M
