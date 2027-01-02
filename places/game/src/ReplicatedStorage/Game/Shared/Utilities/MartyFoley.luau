-- BW_Marty_<name>.wav. Zero or unavailable ID leaves the installed cue in control.
local clips={}
local active
local rng=Random.new()
local service=game:GetService("SoundService")
local debris=game:GetService("Debris")
local last=-math.huge
local Foley={}
function Foley.Active()
 local r=workspace:FindFirstChild("Runtime")
 local e=r and r:FindFirstChild("DescentEnvironment")
 if e then for _,floor in e:GetChildren() do
  local id=floor:GetAttribute("EncounterId")
  if (id=="Level4" or id=="Level5") and floor:GetAttribute("TaskActive") then return true end
 end end
 return false
end
function Foley.Play(name,at,gain)
 local base=clips[name]
 if not base or not base.IsLoaded then return false end
 if active and active.Parent then active:Destroy() end
 local s=base:Clone()
 s.Volume=math.clamp(gain,0,.95)
 s.PlaybackSpeed=rng:NextNumber(.97,1.025)
 s:SetAttribute("Fear",true)
 local holder
 if typeof(at)=="Vector3" then
  holder=Instance.new("Attachment");holder.Parent=workspace.Terrain;holder.WorldPosition=at
  s.RollOffMinDistance=12;s.RollOffMaxDistance=70
 end
 s.Parent=holder or service
 active=holder or s
 debris:AddItem(active,4)
 s:Play()
 return true
end
function Foley.Hit()
 if os.clock()-last<.38 then return false end
 last=os.clock()
 return true
end
if game:GetService("RunService"):IsClient() then
 local preload={}
 for _,name in {"Startle","Whisper","Scratch"} do
  local id=script:GetAttribute(name)
  if type(id)=="number" and id>0 then
   local s=Instance.new("Sound");s.SoundId="rbxassetid://"..id;s.Name="Marty_"..name;s.Parent=service
   clips[name]=s;table.insert(preload,s)
  end
 end
 if #preload>0 then task.spawn(function()pcall(function() game:GetService("ContentProvider"):PreloadAsync(preload) end) end) end
end
return Foley
