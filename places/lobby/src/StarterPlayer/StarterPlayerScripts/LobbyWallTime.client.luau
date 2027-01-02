-- Each player sees local wall time. Resolve again after streaming or a lobby rebuild.
local function draw(m,hour,minute,second)
 local face=m:FindFirstChild("Face")
 if not face then return end
 local function hand(name,turn,depth,reach)
  local p=m:FindFirstChild(name)
  if p then
   p.CFrame=CFrame.new(face.Position)*CFrame.Angles(0,0,turn*math.pi*2)*CFrame.new(0,reach,depth)
  end
 end
 hand("HourHand",((hour%12)+(minute+second/60)/60)/12,-.205,.515)
 hand("MinuteHand",(minute+second/60)/60,-.268,.765)
 hand("SecondHand",second/60,-.317,.615)
end
while true do
 local r=workspace:FindFirstChild("Runtime")
 local l=r and r:FindFirstChild("LobbyEnvironment")
 local fixtures=l and l:FindFirstChild("Fixtures")
 local clock=fixtures and fixtures:FindFirstChild("StoppedClock")
 local d=DateTime.now():ToLocalTime()
 if clock then draw(clock,d.Hour,d.Minute,d.Second) end
 task.wait(math.max(.05,1-d.Millisecond/1000))
end