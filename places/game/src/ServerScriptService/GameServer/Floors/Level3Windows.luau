--!nonstrict
-- (Dec 14 f3windows) FLOOR 3 WINDOW JOBS. Two Floor 3 jobs open the shared pop-up job window (client: F3WindowController
-- + Utilities.JobWindow, gui StarterGui.F3Tasks), the same way Floor 4's jobs do (Level4Floor):
--   Dose   DOSING stage, before the valve: set the dosing pump from the faded 1974 shift log (target: Ref DosePump)
--   Jar1-3 SAMPLES stage, at the taps (R69): the bottle is held to the light and turned until the specks in it line up
--   Scope  SAMPLES stage, at the analyser: match your sample's trace to the 1974 reference; the analyser then runs as before
-- The server opens a window by setting EHL3TaskSerial + EHL3Task on the player, and checks every 'Done' on the Level3Task
-- remote: right job and stage, same player and serial, still close by, not instant, right answer.
-- Level3Floor (Jay's) only calls this module through small hooks marked "(Dec 14 f3windows)".
local Refs=require(game.ReplicatedStorage.Game.Shared.Utilities.FloorRefs)
local Players=game:GetService('Players')
local W={};W.__index=W
W.Text={Dose='Set the dose on the dosing pump from the shift log',Wrong="That's not right. Check it again."}
W.Range=18 -- studs from the job's part (Floor 4 uses 18 too)
W.JarClose=9 -- degrees either side of the answer that count (the shape reads the same from behind, so half a turn away counts too)
W.MinOpen=.6 -- seconds a window must be open before a Done counts
local JOBS={
 Dose={stage='Dosing',target='DosePump'},
 Scope={stage='Samples',target='Analyser'},
 Jar1={stage='Samples',target='SampleTap1'},Jar2={stage='Samples',target='SampleTap2'},Jar3={stage='Samples',target='SampleTap3'},
}
W.Jobs=JOBS
function W.new(floor)return setmetatable({floor=floor,_passed={},_locks={},_serial=0},W) end
-- a job with no prop in this template counts as done, so an older template still plays
function W:Passed(id)
 if id=='Dose' and not self._hasDose then return true end
 return self._passed[id]==true
end
function W:Check(id,answer)
 if id=='Dose' then return type(answer)=='number' and answer==self._dose end
 if id=='Scope' then return type(answer)=='table' and answer[1]==self._scope[1] and answer[2]==self._scope[2] end
 local jar=self:_Jar(id)
 if jar then
  if type(answer)~='number' or answer~=answer or math.abs(answer)>1e6 then return false end
  local d=(answer-self._jars[jar])%180;return math.min(d,180-d)<=W.JarClose
 end
 return false
end
function W:_Jar(id)return tonumber(string.match(id,'^Jar(%d)$')) end
function W:_Release(id)
 local l=self._locks[id];if not l then return end
 self._locks[id]=nil
 if l.life then l.life:Disconnect() end
 if typeof(l.player)=='Instance' and l.player.Parent and l.player:GetAttribute('EHL3Task')==id then l.player:SetAttribute('EHL3Task',nil) end
end
local function near(player,part,range)
 local root=player.Character and player.Character:FindFirstChild('HumanoidRootPart')
 return root~=nil and part~=nil and (root.Position-part.Position).Magnitude<=range
end
function W:_CanOpen(player,id)
 local f=self.floor;local j=JOBS[id]
 if not j or f._state~='Active' or f._context.IsSuspended() or f:InCut() then return false,'Unavailable' end
 if f._stage~=j.stage or self:Passed(id) then return false,'Unavailable' end
 if typeof(player)=='Instance' and player:GetAttribute('EHLifeState')~='Alive' then return false,'Unavailable' end
 local l=self._locks[id]
 if l and typeof(l.player)=='Instance' and (not l.player.Parent or l.player:GetAttribute('EHLifeState')~='Alive') then
  self:_Release(id);l=nil
 end
 if l and l.player~=player then
  -- Claim abandoned jobs on demand. Keep the extra two studs of movement tolerance.
  if os.clock()-l.at<120 and near(l.player,Refs.Find(f.Model,j.target),20) then return false,'Busy' end
  self:_Release(id)
 end
 if typeof(player)=='Instance' then local cur=player:GetAttribute('EHL3Task');if cur and cur~=id then return false,'Busy' end end
 return true
end
-- opens job id's window for player (called by the DosePump prompt and by the analyser's hook in Level3Floor)
function W:Open(player,id)
 local ok,why=self:_CanOpen(player,id);if not ok then return false,why end
 if typeof(player)~='Instance' or not player:IsA('Player') then return false,'NeedWindow' end
 if self._locks[id] then return true,'Opened' end
 self._serial=math.max(self._serial,player:GetAttribute('EHL3TaskSerial') or 0)+1
 local lock={player=player,serial=self._serial,at=os.clock()}
 self._locks[id]=lock
 lock.life=player:GetAttributeChangedSignal('EHLifeState'):Connect(function()
  if self._locks[id]==lock and player:GetAttribute('EHLifeState')~='Alive' then self:_Release(id) end
 end)
 player:SetAttribute('EHL3TaskSerial',self._serial);player:SetAttribute('EHL3Task',id)
 return true,'Opened'
end
-- (R79) the player's own machine says 'that was loud' (Utilities.F3Voice): a number, 1 or 2, nothing else. The worst a false one can do is bring
-- him to the one who sent it
function W:_Voice(player,level)
 local f=self.floor
 if level~=1 and level~=2 or f._state=='Stopped' or f._context.IsSuspended() or f:InCut() or not f._marty then return end
 local v=self._voiceAt or setmetatable({},{__mode='k'});self._voiceAt=v
 if os.clock()-(v[player] or 0)<1.2 then return end
 v[player]=os.clock()
 if f._marty:Voice(player,level) then f:_Toast(player,require(game.ReplicatedStorage.Game.Shared.Config.Level3).Text.HeardVoice) end
end
-- (R81, Ryan: 'make some scares turn real') a scare on somebody's own screen asks to be the real thing: Utilities.F3Scenes sends where he was
-- last seen there. MartyF3:Real decides (how often, when, whether the place will do); the worst a false one can do is bring him to the sender
function W:_Real(player,at)
 local f=self.floor
 if typeof(at)~='Vector3' or at~=at or at.Magnitude>1e5 then at=nil end
 if f._state~='Active' or f._context.IsSuspended() or f:InCut() or not f._marty then return end
 local v=self._realAt or setmetatable({},{__mode='k'});self._realAt=v
 if os.clock()-(v[player] or -9)<2 then return end
 v[player]=os.clock()
 f._marty:Real(player,at)
end
function W:_OnTask(player,action,id,serial,answer)
 if type(action)~='string' or type(id)~='string' or not JOBS[id] then return end
 local lock=self._locks[id]
 if not lock or lock.player~=player or lock.serial~=serial then return end
 if action=='Cancel' then self:_Release(id);return end
 if action~='Done' then return end
 -- The client closes on Done even if rejected. Clear the matching job before returning.
 self:_Release(id)
 local f=self.floor
 if f._state~='Active' or f._context.IsSuspended() or f._stage~=JOBS[id].stage or self._passed[id] then return end
 if player:GetAttribute('EHLifeState')~='Alive' or os.clock()-lock.at<W.MinOpen then return end
 if not near(player,Refs.Find(f.Model,JOBS[id].target),W.Range) then return end
 if self:Check(id,answer) then self:_Finish(id,player) else f:_Toast(player,W.Text.Wrong) end
end
function W:_Finish(id,player)
 if self._passed[id] then return end
 local f=self.floor;local m=f.Model
 self._passed[id]=true;self:_Release(id)
 m:SetAttribute('Win'..id..'At',f:_Now())
 if id=='Scope' then
  -- the analyser now runs exactly as before (stay close; Marty's window scare); its own job starts it
  local def=f._jobs and f._jobs.BW3Analyse
  if def then local ok,err=pcall(def.complete,player);if not ok then warn('[ElevatorHorror] Level 3 scope: '..tostring(err)) end end
  f:_Publish()
 elseif self:_Jar(id) then
  local def=f._jobs and f._jobs['BW3Tap'..self:_Jar(id)]
  if def then local ok,err=pcall(def.complete,player);if not ok then warn('[ElevatorHorror] Level 3 sample: '..tostring(err)) end end
 else
  local t=Refs.Find(m,JOBS[id].target);f:_Noise(t and t.Position,.25);f:_Publish()
 end
end
-- (from Level3Floor:_Publish) the objective while a window job is next
function W:Objective(st,text,targets)
 if st=='Dosing' and self._hasDose and not self._passed.Dose then return text,{'DosePump'} end -- (Dec 25) the part's own line stays
 return text,targets
end
-- (from Level3Floor:_Publish, after its own enables) the prompts; a stage change drops any window left open
function W:Enable(enable,live)
 local st=self.floor._stage
 for id in self._locks do if st~=JOBS[id].stage then self:_Release(id) end end
 if not self._hasDose then return end
 local open=st=='Dosing' and not self._passed.Dose
 enable('BW3Dose',live and open)
 if open then enable('BW3DosingValve',false) end -- the valve waits for the dose
end
function W:Prepare(context)
 local f=self.floor;local m=f.Model;local rng=f._rng
 -- this run's answers (the client draws them from these attributes, like Floor 4's WireOrder)
 self._scope={rng:NextInteger(2,8),rng:NextInteger(2,8)}
 m:SetAttribute('ScopeRef',self._scope[1]..','..self._scope[2])
 self._jars={};for i=1,3 do self._jars[i]=rng:NextInteger(0,359) end;m:SetAttribute('JarTurn',table.concat(self._jars,','))
 do -- (R81) what the specks make: three of the four, a different one at every tap
  local all={'Hand','Face','Eye','Man'};for i=#all,2,-1 do local j=rng:NextInteger(1,i);all[i],all[j]=all[j],all[i] end
  m:SetAttribute('JarShape',table.concat(all,',',1,3))
 end
 local log={};for i=1,4 do log[i]=rng:NextInteger(4,16)*5 end -- tenths: 2.0 .. 8.0 in halves
 while log[4]==log[3] do log[4]=rng:NextInteger(4,16)*5 end
 self._dose=log[4];m:SetAttribute('DoseLog',table.concat(log,','))
 local pump=Refs.Find(m,'DosePump')
 if pump then
  self._hasDose=true
  if pump:GetAttribute('EHAimAssist')==nil then pump:SetAttribute('EHAimAssist',.8) end
  context.RegisterInteraction({interactionId='BW3Dose',target=pump,lineOfSightModel=Refs.Find(m,'DosingSkid'),interactionType='Panel',label='SET DOSE',holdDuration=.35,allowedRunPhases={FloorActive=true},
   canUse=function(player)return self:_CanOpen(player,'Dose') end,
   complete=function(player)return self:Open(player,'Dose') end})
 end
 local network=game.ReplicatedStorage.Game:FindFirstChild('Network')
 if network then
  local remote=network:FindFirstChild('Level3Task')
  if not remote then remote=Instance.new('RemoteEvent');remote.Name='Level3Task';remote.Parent=network end
  local last=setmetatable({},{__mode='k'})
  f._scope:Add(remote.OnServerEvent:Connect(function(player,action,id,serial,answer)
   if action=='Voice' then local okV,errV=pcall(self._Voice,self,player,id);if not okV then warn('[ElevatorHorror] Level 3 voice: '..tostring(errV)) end;return end
   if action=='Real' then local okR,errR=pcall(self._Real,self,player,id);if not okR then warn('[ElevatorHorror] Level 3 real: '..tostring(errR)) end;return end
   if os.clock()-(last[player] or 0)<.15 then
    -- Never accept a throttled answer. Only free its own closed window.
    local lock=type(id)=='string' and self._locks[id]
    if (action=='Done' or action=='Cancel') and lock and lock.player==player and lock.serial==serial then self:_Release(id) end
    return
   end
   last[player]=os.clock()
   local ok,err=pcall(self._OnTask,self,player,action,id,serial,answer)
   if not ok then warn('[ElevatorHorror] Level 3 task: '..tostring(err)) end
  end))
 end
 f._scope:Add(Players.PlayerRemoving:Connect(function(p)for id,l in self._locks do if l.player==p then self:_Release(id) end end end))
 f._scope:Add(function()for id in self._locks do self:_Release(id) end end)
 f._scope:Add(function()for _,p in Players:GetPlayers()do if p:GetAttribute('EHL3Task') then p:SetAttribute('EHL3Task',nil) end end end)
end
return W
