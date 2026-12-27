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
local function cardScale(v)return 1.25*math.max(math.min(v.X/1280,v.Y/720),.75) end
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
 scale.Scale=v and cardScale(v) or s and s.Scale or 1.25
end
gui.Parent=player:WaitForChild('PlayerGui')
pcall(function()ReplicatedFirst:RemoveDefaultLoadingScreen()end)
-- the card the teleport carried over is identical; ours is now on top, so it can go
task.delay(.1,function() if arriving then arriving:Destroy() end end)
local t0=os.clock();local fadeAt
-- The spawn area can be playable before unrelated lobby content finishes replicating.
-- (Dec 27, Ryan: 'as short as possible') your avatar no longer holds the screen up: once the room is here it is shown from where
-- the camera will be, and the camera is handed over the moment your character stands there.
local view
local function frame(env)
 local cam,at=workspace.CurrentCamera,env.LobbySpawn.CFrame
 local eye=at.Position+Vector3.new(0,5,0)
 cam.CameraType=Enum.CameraType.Scriptable;cam.CFrame=CFrame.lookAt(eye-at.LookVector*12+Vector3.new(0,2.5,0),eye);view=cam
end
local function handOver()
 local cam=view;view=nil
 if cam and cam.CameraType==Enum.CameraType.Scriptable then cam.CameraType=Enum.CameraType.Custom end
end
local function ready(world,p,elapsed)
 local runtime=world:FindFirstChild("Runtime")
 local env=runtime and runtime:FindFirstChild("LobbyEnvironment")
 local character=p.Character
 local root=character and character:FindFirstChild("HumanoidRootPart")
 if not (env and world.CurrentCamera) then return false end
 local shell=env:FindFirstChild("Architecture")
 local spawnPoint=env:FindFirstChild("LobbySpawn")
 if not (spawnPoint and shell and shell:FindFirstChildWhichIsA("BasePart",true)) then return false end
 if not (root and character:IsDescendantOf(world)) then frame(env);return true end
 handOver()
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
-- shown before your character was there: the camera goes to it as soon as it is
task.spawn(function()
 while not fadeAt do task.wait() end
 while view do
  local c=player.Character;local h=c and c:FindFirstChildOfClass('Humanoid')
  if h and c:FindFirstChild('HumanoidRootPart') and c:IsDescendantOf(workspace) then view.CameraSubject=h;handOver() end
  RunService.RenderStepped:Wait()
 end
end)
