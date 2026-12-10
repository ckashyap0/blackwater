--!nonstrict
-- MARTY'S WHISPER (Dec 5, Ryan: 'add normal whispering sounds that are creepy, from Marty, that play ONCE only when
-- you're doing tasks'). Client only, this screen only. MartyWhisper.Task(key) is called when a job starts (a job
-- window opening - ControlRoomController - or a hold/crank/lever/pump starting - InteractionController); each job key
-- whispers at most ONCE a run.
-- Research (Bobby's Daycare, Alien: Isolation, binaural horror): a whisper works because it is close, quiet and
-- off to one side - it says 'someone is right next to you' without a jump. So: one short take of the licensed PSE
-- 'Eerie Whispering' (Roblox's own library), a slice of 2-3 s from a random point, in ONE ear just behind your head,
-- quiet, with a small room around it; never during a chase, never two within 25 s, not every job (65%).
local RS=game:GetService('ReplicatedStorage')
local Players=game:GetService('Players')
local Fear=require(RS.Game.Shared.Utilities.MartyFear)
local M={}
local done={}
local last=-999
local function floorId()
	local rt=workspace:FindFirstChild('Runtime');local env=rt and rt:FindFirstChild('DescentEnvironment')
	if not env then return nil end
	for _,x in env:GetChildren() do local id=x:GetAttribute('EncounterId');if id then return id,x end end
end
function M.Task(key)
	local id,floor=floorId()
	if id~='Level4' and id~='Level5' then return end
	key=tostring(id)..':'..tostring(key)
	if done[key] then return end
	done[key]=true
	if os.clock()-last<25 or math.random()>.65 then return end
	local st=floor and floor:GetAttribute('MartyState')
	if st=='Chase' or st=='Kill' or st=='Bang' then return end
	local p=Players.LocalPlayer
	if p:GetAttribute('EHCinematic') then return end
	last=os.clock()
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
-- a new run: every job may whisper again
function M.Reset() table.clear(done);last=-999 end
return M
