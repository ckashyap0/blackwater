--!nonstrict
-- Loading screen for the Game place, in the lobby's style. The screen itself is the ScreenGui
-- "BlackwaterLoading" inside this script (edit it there; to see it while editing, drag a copy into
-- StarterGui and delete the copy afterwards). It has to live here in ReplicatedFirst because it is the
-- very first thing drawn - before the map or the game scripts arrive - and replaces Roblox's default
-- screen. The dots run Loading. -> Loading.. -> Loading... on a steady beat. When your character is
-- standing on the surface and the wake-up is about to begin, the AtmosphereController sets
-- EHArrivalReady and this screen fades its words out over solid black.
-- Going back: the same card is handed to TeleportService, and when the server says you are returning
-- to the lobby (EHPartyMessage) the screen fades to it - so the trip back is the same card both ways,
-- and the lobby's own loading screen (Lobby ReplicatedFirst) picks it up and fades it away.
local Players=game:GetService('Players')
local TeleportService=game:GetService('TeleportService')
local RunService=game:GetService('RunService')
local ReplicatedFirst=game:GetService('ReplicatedFirst')
local player=Players.LocalPlayer
local template=script:WaitForChild('BlackwaterLoading')
local gui=template:Clone()
-- any trip out of here (back to the lobby, or being sent back because this isn't your descent)
-- shows this card instead of Roblox's default teleport screen
-- (Dec 27, Ryan: 'make it identical on both') ONE size rule, the same lines in the Lobby and the Game: a share of the real screen.
-- For the first moments a screen can report a size of nothing: until the real size is known the card keeps the size of the one
-- that came along with you (startScale). The words are always shown.
local lastSize
local function screenSize()
 local cam=workspace.CurrentCamera;local v=cam and cam.ViewportSize
 if v and v.X>=200 and v.Y>=120 then lastSize=v end
 return lastSize
end
local function cardScale(v)return math.min(1.5*math.max(math.min(v.X/1280,v.Y/720),.75),v.X*.92/340) end -- (Dec 27, Ryan: 20% bigger; never wider than the screen)
local function card()
 local c=template:Clone();c.Panel.Status.Text='Loading...'
 local v=screenSize() or Vector2.new(1280,720)
 local s=c.Panel:FindFirstChildOfClass('UIScale');if s then s.Scale=cardScale(v) end
 return c
end
-- the card for the next trip always fits the screen as it is now
task.spawn(function()
 while not screenSize() do task.wait() end
 while true do
  local v=screenSize();pcall(function()TeleportService:SetTeleportGui(card())end)
  while screenSize()==v do task.wait(1) end
 end
end)
local back=gui:WaitForChild('Black')
local panel=gui:WaitForChild('Panel')
local scale=panel:FindFirstChildOfClass('UIScale') or Instance.new('UIScale',panel)
local status=panel:WaitForChild('Status')
local words={}
for _,o in panel:GetChildren() do if o:IsA('TextLabel') then words[o]=o.TextTransparency end end
local lines={}
for _,o in panel:GetChildren() do if o:IsA('Frame') then lines[o]=o.BackgroundTransparency end end
local backBase=back.BackgroundTransparency
-- the dots grow without the word sliding sideways: pad with spaces to a fixed width
local FRAMES={'Loading.  ','Loading.. ','Loading...'}
-- same size as the card that came along, from the very first frame
local arriving;pcall(function()arriving=TeleportService:GetArrivingTeleportGui()end)
do
 local v=screenSize();local p=arriving and arriving:FindFirstChild('Panel');local s=p and p:FindFirstChildOfClass('UIScale')
 scale.Scale=v and cardScale(v) or s and s.Scale or 1.5
end
gui.Parent=player:WaitForChild('PlayerGui')
pcall(function()ReplicatedFirst:RemoveDefaultLoadingScreen()end)
-- the card the teleport carried over is identical; ours is now on top, so it can go
task.delay(.1,function() if arriving then arriving:Destroy() end end)
local t0=os.clock();local fadeAt
local STEP=.45 -- seconds per frame of the dots
-- Log only slow joins. Never record crew names, ticket data or user IDs.
local nextSample=6
local function stage()
 local scripts=player:FindFirstChild("PlayerScripts")
 local client=scripts and scripts:FindFirstChild("GameClient")
 if not client then return "replication" end
 local state=client:GetAttribute("BootstrapState")
 if state~="Running" then return "client-"..tostring(state) end
 if player:GetAttribute("EHSpawnError") then return "spawn-error" end
 if player:GetAttribute("ProfileStatus")=="Loading" then return "profile" end
 if player:GetAttribute("EHSessionAdmitted")==false then return "admission" end
 local ch=player.Character
 if not ch or not ch:FindFirstChild("HumanoidRootPart") then return "crew-or-character" end
 local rt=workspace:FindFirstChild("Runtime")
 local env=rt and rt:FindFirstChild("DescentEnvironment")
 local lift=env and env:FindFirstChild("Elevator")
 if not lift then return "environment" end
 if lift:GetAttribute("Boarding") then
  local yard=env:FindFirstChild("SurfaceYard")
  if not yard then return "yard-replication" end
  if not yard:GetAttribute("ArrivalCarAt") then return "crew-placement" end
 end
 return player:GetAttribute("EHWarmReady") and "reveal" or "assets"
end
local conn
conn=RunService.RenderStepped:Connect(function()
 if not fadeAt and os.clock()-t0>=nextSample then
  warn(("[BWJoin] v%d %.1fs %s"):format(game.PlaceVersion,os.clock()-t0,stage()))
  nextSample+=12
 end
 local now=os.clock()
 local size=screenSize();if size then scale.Scale=cardScale(size) end
 -- starts on 'Loading...', the same text the lobby's teleport card was showing
 status.Text=FRAMES[((math.floor((now-t0)/STEP)+2)%#FRAMES)+1]
 if not fadeAt and player:GetAttribute('EHArrivalReady')==true then
  fadeAt=now
  if nextSample>6 then print(("[BWJoin] v%d ready %.1fs"):format(game.PlaceVersion,now-t0)) end
 end
 -- safety: never block the screen for ever if the arrival signal is lost
 -- (180 s, was 90: as long as the server lets you load, SessionService LOAD_GRACE)
 if not fadeAt and now-t0>180 then fadeAt=now end
 if fadeAt then
  local u=math.clamp((now-fadeAt)/.45,0,1);u=u*u*(3-2*u)
  for o,base in words do o.TextTransparency=base+(1-base)*u end
  for o,base in lines do o.BackgroundTransparency=base+(1-base)*u end
  -- the black stays a moment longer so the eyes open out of the same black
  back.BackgroundTransparency=backBase+(1-backBase)*math.clamp((now-fadeAt-.45)/.2,0,1)
  if now-fadeAt>.7 then conn:Disconnect();gui:Destroy() end
 end
end)
-- (Dec 22) STILL LOADING after the opening lines (ArrivalDrive sets EHWarmHold while it waits in the black for the yard):
-- the same words fade in over that black after a second, and out again as soon as it is ready
player:GetAttributeChangedSignal('EHWarmHold'):Connect(function()
 if player:GetAttribute('EHWarmHold')~=true then return end
 task.wait(1);if player:GetAttribute('EHWarmHold')~=true then return end
 local c=card();c.Name='WarmHoldCard';c.Black.BackgroundTransparency=1
 local base={};for _,o in c.Panel:GetChildren() do if o:IsA('TextLabel') then base[o]=o.TextTransparency;o.TextTransparency=1 elseif o:IsA('Frame') then base[o]=o.BackgroundTransparency;o.BackgroundTransparency=1 end end
 c.Parent=player:WaitForChild('PlayerGui')
 local k=0;local h
 h=RunService.RenderStepped:Connect(function(dt)
  local on=player:GetAttribute('EHWarmHold')==true
  k=math.clamp(k+(on and dt or -dt)/.35,0,1)
  for o,b in base do if o:IsA('TextLabel') then o.TextTransparency=1-(1-b)*k else o.BackgroundTransparency=1-(1-b)*k end end
  c.Panel.Status.Text=FRAMES[(math.floor(os.clock()/STEP)%#FRAMES)+1]
  if not on and k<=0 then h:Disconnect();c:Destroy() end
 end)
end)
-- LEAVING (Dec 2, Ryan: 'when you go back go a black screen then does the BlackWater . . . loading screen and does NOT
-- show you in the elevator at all'). The moment you choose to leave - LOBBY / PLAY AGAIN on the death screen, Return to
-- lobby on the results screen (they set EHLeavingLocal on your own player), or the server saying you are going back -
-- the screen goes BLACK first, and only then the BlackWater card fades in on it, held through the teleport. Nothing of
-- the world (or the lift the run puts everyone back into when it ends) is ever shown again.
-- If the trip can't happen (Studio, or it failed and won't be retried) the card fades away again and gives the screen
-- back (EHLeavingLocal is cleared so the death screen comes back with its buttons).
local leaving=false;local out;local outConn
local function giveBack()
 if not leaving then return end
 leaving=false
 if outConn then outConn:Disconnect();outConn=nil end
 local o=out;out=nil
 if o then
  local s0=os.clock();local c
  c=RunService.RenderStepped:Connect(function()
   local u=math.clamp((os.clock()-s0)/.4,0,1)
   for _,x in o.Panel:GetChildren() do if x:IsA('TextLabel') then x.TextTransparency=math.max(x.TextTransparency,u) end end
   o.Black.BackgroundTransparency=u
   if u>=1 then c:Disconnect();o:Destroy() end
  end)
 end
 player:SetAttribute('EHLeavingLocal',nil)
end
local function leave(instant)
 if leaving then return end
 leaving=true
 pcall(function()TeleportService:SetTeleportGui(card())end)
 out=card();out.Name='LeavingCard';out.DisplayOrder=240
 local fwords={};for _,o in out.Panel:GetChildren() do if o:IsA('TextLabel') then fwords[o]=o.TextTransparency;o.TextTransparency=1 end end
 local flines={};for _,o in out.Panel:GetChildren() do if o:IsA('Frame') then flines[o]=o.BackgroundTransparency;o.BackgroundTransparency=1 end end
 -- from a black screen (the death screen) the black is there at once - no flash of the world in between
 out.Black.BackgroundTransparency=instant and 0 or 1
 out.Parent=player:WaitForChild('PlayerGui')
 -- Studio can't travel between places: show the whole hand-over, then give the screen back
 if RunService:IsStudio() then local me=out;task.delay(4,function() if out==me then giveBack() end end) end
 local s0=os.clock()
 outConn=RunService.RenderStepped:Connect(function()
  local t=os.clock()-s0
  if not instant then local b=math.clamp(t/.4,0,1);b=b*b*(3-2*b);out.Black.BackgroundTransparency=1-b end
  -- black first, then the card
  local w=math.clamp((t-.55)/.45,0,1);w=w*w*(3-2*w)
  for o,base in fwords do o.TextTransparency=1-(1-base)*w end
  for o,base in flines do o.BackgroundTransparency=1-(1-base)*w end
  out.Panel.Status.Text=FRAMES[(math.floor(os.clock()/STEP)%#FRAMES)+1]
  -- the teleport never came (it failed for good): give the screen back
  if t>30 then giveBack() end
 end)
end
local function onMessage()
 local m=player:GetAttribute('EHPartyMessage')
 if type(m)~='string' then return end
 -- (Studio can't travel between places: give the screen back. A failed attempt in the live game is retried by the
 -- server, so the card stays up for that; it only gives up after 30 s.)
 if m:find('published game') then return -- (Studio: the card gives itself back after showing the hand-over)
 elseif m:find('Returning to lobby') or m:find('Returning you to the lobby') or m:find('Starting a new run') then leave(false) end
end
player:GetAttributeChangedSignal('EHPartyMessage'):Connect(onMessage)
player:GetAttributeChangedSignal('EHLeavingLocal'):Connect(function()
 if player:GetAttribute('EHLeavingLocal')~=nil then leave(player:GetAttribute('EHLeavingLocal')=='black') end
end)
