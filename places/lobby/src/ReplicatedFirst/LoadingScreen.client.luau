--!nonstrict
-- Loading screen for the Lobby. It is the same "BlackWater / Loading" card the Game place uses and the
-- one the teleport hands over, so coming back up from a descent (or joining) is one unbroken card:
-- black -> card -> the lobby fading in. The screen itself is the ScreenGui "BlackwaterLoading" inside
-- this script (edit it there - keep it in step with StarterGui.DepartureFade and the Game place's copy).
local Players=game:GetService('Players')
local RunService=game:GetService('RunService')
local ReplicatedFirst=game:GetService('ReplicatedFirst')
local TeleportService=game:GetService('TeleportService')
local player=Players.LocalPlayer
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
local gui=script:WaitForChild('BlackwaterLoading'):Clone()
local back=gui:WaitForChild('Black')
local panel=gui:WaitForChild('Panel')
local scale=panel:FindFirstChildOfClass('UIScale') or Instance.new('UIScale',panel)
local status=panel:WaitForChild('Status')
local words={}
for _,o in panel:GetChildren() do if o:IsA('TextLabel') then words[o]=o.TextTransparency end end
local backBase=back.BackgroundTransparency
local FRAMES={'Loading.  ','Loading.. ','Loading...'}
local STEP=.45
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
-- The spawn area can be playable before unrelated lobby content finishes replicating.
-- (Dec 27, Ryan: 'let it play out') the screen stays until the room is here AND your character stands in it
local function ready(world,p,elapsed)
 local runtime=world:FindFirstChild("Runtime")
 local env=runtime and runtime:FindFirstChild("LobbyEnvironment")
 local character=p.Character
 local root=character and character:FindFirstChild("HumanoidRootPart")
 if not (env and root and world.CurrentCamera and character:IsDescendantOf(world)) then return false end
 local shell=env:FindFirstChild("Architecture")
 local spawnPoint=env:FindFirstChild("LobbySpawn")
 if not (spawnPoint and shell and shell:FindFirstChildWhichIsA("BasePart",true)) then return false end
 local subject=world.CurrentCamera.CameraSubject
 return (subject and subject:IsDescendantOf(character)) or elapsed>=1
end
local framesReady=0
local conn
conn=RunService.RenderStepped:Connect(function()
 local now=os.clock()
 local size=screenSize();if size then scale.Scale=cardScale(size) end
 status.Text=FRAMES[((math.floor((now-t0)/STEP)+2)%#FRAMES)+1]
 if not fadeAt then
  local elapsed=now-t0
  framesReady=ready(workspace,player,elapsed) and framesReady+1 or 0
  -- (Dec 27) at least .8 s, so it is a loading screen and not a flicker
  if framesReady>=2 and elapsed>=.8 or elapsed>=30 then fadeAt=now end
 end
 if fadeAt then
  local u=math.clamp((now-fadeAt)/.18,0,1);u=u*u*(3-2*u)
  for o,base in words do o.TextTransparency=base+(1-base)*u end
  local b=math.clamp((now-fadeAt-.06)/.26,0,1);b=b*b*(3-2*b)
  back.BackgroundTransparency=backBase+(1-backBase)*b
  if now-fadeAt>=.32 then conn:Disconnect();gui:Destroy() end
 end
end)
