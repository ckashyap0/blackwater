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
gui.Parent=player:WaitForChild('PlayerGui')
pcall(function()ReplicatedFirst:RemoveDefaultLoadingScreen()end)
-- the card the teleport carried over is identical; ours is now on top, so it can go
task.defer(function()
 local arriving;pcall(function()arriving=TeleportService:GetArrivingTeleportGui()end)
 if arriving then arriving:Destroy() end
end)
local t0=os.clock();local fadeAt
-- The spawn area can be playable before unrelated lobby content finishes replicating.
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
 return (subject and subject:IsDescendantOf(character)) or elapsed>=3
end
local framesReady=0
local conn
conn=RunService.RenderStepped:Connect(function()
 local now=os.clock()
 scale.Scale=1.25*math.max(math.min(gui.AbsoluteSize.X/1280,gui.AbsoluteSize.Y/720),.75)
 status.Text=FRAMES[((math.floor((now-t0)/STEP)+2)%#FRAMES)+1]
 if not fadeAt then
  local elapsed=now-t0
  framesReady=ready(workspace,player,elapsed) and framesReady+1 or 0
  if framesReady>=2 or elapsed>=30 then fadeAt=now end
 end
 if fadeAt then
  local u=math.clamp((now-fadeAt)/.18,0,1);u=u*u*(3-2*u)
  for o,base in words do o.TextTransparency=base+(1-base)*u end
  local b=math.clamp((now-fadeAt-.06)/.26,0,1);b=b*b*(3-2*b)
  back.BackgroundTransparency=backBase+(1-backBase)*b
  if now-fadeAt>=.32 then conn:Disconnect();gui:Destroy() end
 end
end)
