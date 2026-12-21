--!nonstrict
-- The site keycard on the surface (Oct 25, rebuilt on the shared item system).
-- The card itself is an ordinary objective item (server InventoryService "SiteKeycard", kind Keycard): you are
-- handed it at the gatehouse, it sits in your LEFT hand (everyone sees it) and in your own view exactly like the
-- fuse, X drops it as a real tumbling object, anyone can take it back ("TAKE KEYCARD"), and holding E on the
-- card reader (its socket, "SiteKeycardReader") puts it in the slot and opens the works gate.
-- This module only does what is particular to the reader and the objective line:
--  * the reader's little screen: SWIPE CARD -> READING (+ a beep everyone near hears) while anyone holds E on
--    it -> ACCESS GRANTED once the gate opens (read from replicated attributes, so every player sees the same);
--  * the objective "Use your keycard on the gate reader" in the top task bar (ObjectiveSources): for whoever
--    carries the card, and for everyone while it lies on the ground (white outline on the card and the reader).
-- CardTemplate (child) is the card's look; the server clones it for the world item.
local Pitch=require(game:GetService('ReplicatedStorage').Game.Shared.Utilities.SoundPitch) -- (Nov 23) 0.92-1.08 on every hit/step/pickup
local RunService=game:GetService('RunService')
local Players=game:GetService('Players')
local M={}
local ITEM,SOCKET='SiteKeycard','SiteKeycardReader'
local toastGui
function M.Toast(text,secs)
 local pg=Players.LocalPlayer:FindFirstChild('PlayerGui');if not pg then return end
 if toastGui then toastGui:Destroy() end
 local g=Instance.new('ScreenGui');g.Name='KeycardNotice';g.ResetOnSpawn=false;g.DisplayOrder=40;g.IgnoreGuiInset=true
 local l=Instance.new('TextLabel');l.BackgroundTransparency=1;l.AnchorPoint=Vector2.new(.5,1);l.Position=UDim2.fromScale(.5,.86);l.Size=UDim2.fromScale(.5,.035)
 l.FontFace=Font.new('rbxasset://fonts/families/RobotoMono.json',Enum.FontWeight.Bold);l.TextScaled=true;l.TextColor3=Color3.fromRGB(232,226,206);l.TextTransparency=1;l.Text=text;l.Parent=g
 local c=Instance.new('UITextSizeConstraint');c.MaxTextSize=22;c.Parent=l
 g.Parent=pg;toastGui=g
 local t0=os.clock();local life=secs or 3.5
 local conn;conn=RunService.RenderStepped:Connect(function()
  local t=os.clock()-t0
  l.TextTransparency=t<.3 and 1-t/.3 or (t>life-.5 and math.clamp((t-(life-.5))/.5,0,1) or 0)
  if t>life or not g.Parent then conn:Disconnect();g:Destroy() end
 end)
end
local function yardNow()
 local runtime=workspace:FindFirstChild('Runtime');local env=runtime and runtime:FindFirstChild('DescentEnvironment')
 return env and env:FindFirstChild('SurfaceYard')
end
local function setScreen(reader,text,col,led)
 local scr=reader:FindFirstChild('Reader_Screen');local msg=scr and scr:FindFirstChild('Msg',true)
 if msg then msg.Text=text;msg.TextColor3=col end
 local l=reader:FindFirstChild('ReaderLED');if l then l.Color=led end
end
-- (kept for callers from before the rebuild: the reader is now an ordinary socket interaction)
function M.Allowed() return true end
function M.Begin() end
function M.Cancel() end
-- the reader screen, the same on every screen
local watchConn
function M.Hold()
 if watchConn then return end
 local state,greened=nil,false
 local rdYard,rdCache,rdNext=nil,nil,0
 watchConn=RunService.Heartbeat:Connect(function()
  local yard=yardNow();if not yard then state=nil;greened=false;return end
  -- (Dec20 perf) the reader is cached per yard (was a recursive FindFirstChild over the whole yard every frame)
  local rd=(rdYard==yard and rdCache and rdCache.Parent) and rdCache or nil
  if not rd then if rdYard==yard and os.clock()<rdNext then return end;rdYard=yard;rdNext=os.clock()+.5;rd=yard:FindFirstChild('KeycardReader',true);rdCache=rd;if not rd then return end end
  if yard:GetAttribute('GateOpenedAt') then
   if not greened then greened=true;state='open';setScreen(rd,'ACCESS\nGRANTED',Color3.fromRGB(110,235,120),Color3.fromRGB(60,255,90)) end
   return
  end
  local reading=false
  for _,p in Players:GetPlayers()do if p:GetAttribute('EHActiveInteraction')==SOCKET and p:GetAttribute('EHInteractionState')=='Holding' then reading=true;break end end
  local want=reading and 'reading' or 'idle'
  if want~=state then
   state=want
   if reading then
    setScreen(rd,'READING',Color3.fromRGB(255,200,90),Color3.fromRGB(255,170,40))
    local b=rd:FindFirstChild('Reader_Body',true)
    if b then local s=Instance.new('Sound');s.SoundId='rbxassetid://9113880475';s.Volume=.6;s.PlaybackSpeed=Pitch.Get(1.35);s.RollOffMinDistance=6;s.RollOffMaxDistance=60;s.Parent=b;s:Play();s.Ended:Once(function()s:Destroy()end) end
   else setScreen(rd,'SWIPE\nCARD',Color3.fromRGB(255,170,60),Color3.fromRGB(255,40,30)) end
  end
 end)
end
-- (Nov 8) the Floor 4 server-room reader works the same way as the gate reader: blue light while it waits,
-- READING + the same beep while someone holds E on it, then green ACCESS GRANTED once the card is in.
local BLUE,AMBER,GREEN=Color3.fromRGB(70,150,255),Color3.fromRGB(255,170,40),Color3.fromRGB(60,255,90)
local f4Conn
function M.HoldFloor4()
 if f4Conn then return end
 local vis,slot,state,nextFind=nil,nil,nil,0
 f4Conn=RunService.Heartbeat:Connect(function()
  if not (vis and vis.Parent and slot and slot.Parent) then
   vis,slot,state=nil,nil,nil
   if os.clock()<nextFind then return end
   nextFind=os.clock()+1
   local rt=workspace:FindFirstChild('Runtime');if not rt then return end
   -- (Dec20 perf) only Floor 4 has the CardReader: search it alone (was every descendant of Runtime, every second, on every floor)
   local env=rt:FindFirstChild('DescentEnvironment');local f4=env and env:FindFirstChild('Level4');if not f4 then return end
   for _,d in f4:GetDescendants()do if d.Name=='ReaderVisual' and d.Parent and d.Parent.Name=='CardReader' then vis=d;break end end
   if not vis then return end
   for _,d in vis.Parent:GetDescendants()do if d:IsA('BasePart') and d:GetAttribute('Ref')=='CardReader' then slot=d;break end end
   if not slot then slot=vis.Parent:FindFirstChild('CardSlot') end
   if not slot then vis=nil;return end
  end
  local want
  if slot:GetAttribute('EHInstalledItem') then want='open'
  else
   want='idle'
   for _,p in Players:GetPlayers()do if p:GetAttribute('EHActiveInteraction')=='BW4CardReader' and p:GetAttribute('EHInteractionState')=='Holding' then want='reading';break end end
  end
  if want==state then return end
  state=want
  local scr=vis:FindFirstChild('Reader_Screen');local msg=scr and scr:FindFirstChild('Msg',true)
  local lamp;for _,d in vis:GetDescendants()do if d:IsA('BasePart') and (d:GetAttribute('Ref')=='ReaderLamp' or d.Name=='ReaderLamp') then lamp=d;break end end
  local text,col,led=('SWIPE\nCARD'),Color3.fromRGB(150,200,255),BLUE
  if want=='reading' then text,col,led='READING',Color3.fromRGB(255,200,90),AMBER
   local b=vis:FindFirstChild('Reader_Body',true)
   if b then local snd=Instance.new('Sound');snd.SoundId='rbxassetid://9113880475';snd.Volume=.6;snd.PlaybackSpeed=Pitch.Get(1.35);snd.RollOffMinDistance=6;snd.RollOffMaxDistance=60;snd.Parent=b;snd:Play();snd.Ended:Once(function()snd:Destroy()end) end
  elseif want=='open' then text,col,led='ACCESS\nGRANTED',Color3.fromRGB(110,235,120),GREEN end
  if msg then msg.Text=text;msg.TextColor3=col end
  if lamp then lamp.Color=led;lamp.Material=Enum.Material.Neon end
 end)
end
function M.Watch()
 M.Hold();M.HoldFloor4()
 local me=Players.LocalPlayer
 local Sources=require(script.Parent:WaitForChild('ObjectiveSources'))
 local Lock=require(script.Parent:WaitForChild('ControlLock'))
 Sources.Register('Keycard',function(p)
  if p~=me or Lock.active or me:GetAttribute('EHCinematic') then return nil end
  local yard=yardNow();if not yard or yard:GetAttribute('GateOpenedAt') then return nil end
  if not yard:GetAttribute('GateDriveDone') then return nil end -- (Nov 3: the car comes first - the reader is past the barrier) -- (Nov 3: the car comes first - the reader is past the barrier)
  local rd=yard:FindFirstChild('KeycardReader',true)
  if me:GetAttribute('EHCarriedKind')=='Keycard' then return {key=yard,text='Use your keycard on the gate reader',targets={rd}} end
  -- lying on the ground: everyone is pointed at it (and the reader)
  local card=yard:FindFirstChild(ITEM)
  if card and card:GetAttribute('EHItemState')=='Dropped' then return {key=yard,text='Use your keycard on the gate reader',targets={card,rd}} end
  return nil
 end)
end
return M
