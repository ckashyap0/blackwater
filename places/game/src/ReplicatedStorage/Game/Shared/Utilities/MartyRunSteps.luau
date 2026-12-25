--!nonstrict
-- Two run contacts per animation cycle. Leave a footfall where it landed so a
-- fast turn cannot pan its tail through the listener or carry it down the hall.
local Steps = {}
local Debris = game:GetService('Debris')
local random = Random.new()
local sole = require(game.ReplicatedStorage.Game.Shared.Config.ImmersionConfig).ConcreteSound
local weight = 'rbxassetid://9113523963' -- F4TaskDread's overhead body hit
local function template(id, name, near, far)
 local sound=Instance.new('Sound')
 sound.Name=name
 sound.SoundId=id
 sound:SetAttribute('Fear',true)
 sound.RollOffMode=Enum.RollOffMode.InverseTapered
 sound.RollOffMinDistance=near
 sound.RollOffMaxDistance=far
 return sound
end
local heel=template(sole,'MartyHeel',25,120)
local body=template(weight,'MartyWeight',42,230)
if game:GetService('RunService'):IsClient() then
 task.defer(function()
  pcall(function() game:GetService('ContentProvider'):PreloadAsync({heel,body}) end)
 end)
end
local function play(source,holder,volume,rate,start,tail)
 local s=source:Clone()
 s.Volume=volume
 s.PlaybackSpeed=rate
 s.Parent=holder
 s.TimePosition=start
 s:Play()
 task.delay(tail,function()
  if s.Parent then game:GetService('TweenService'):Create(s,TweenInfo.new(.09),{Volume=0}):Play() end
 end)
end
function Steps.Contact(before,after)
 return math.floor(before*2)~=math.floor(after*2)
end
function Steps.Strike(position,right,phase,distance)
 if distance>=200 then return end
 local side=math.floor(phase*2)%2==0 and -1 or 1
 local foot=Instance.new('Attachment')
 foot.Name='MartyRunContact'
 foot.Parent=workspace.Terrain
 foot.WorldPosition=position+right*(.4*side)+Vector3.new(0,.12,0)
 Debris:AddItem(foot,.65)
 local close=math.clamp(1-distance/90,0,1)
 local accent=random:NextNumber(.95,1.03)
 local pitch=random:NextNumber(.96,1.04)
 -- (Dec 25, Ryan: 'just loud thumps that synchronise with his steps') one heavy thump a step; the sole is only its edge
 play(body,foot,(1.9+2.3*close)*accent,(.66+.02*side)*pitch,.05,.32)
 play(heel,foot,(.5+.45*close)*accent,(.8+.026*side)*pitch,0,.15)
 return foot
end
return table.freeze(Steps)
