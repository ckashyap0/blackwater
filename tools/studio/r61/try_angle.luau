-- tuning only, lost when the playtest stops: wider cones on the hall lamps that cast no shadow (Client)
local n=0 for _,l in workspace.Runtime.DescentEnvironment.Level3:GetDescendants() do if l:IsA("SpotLight") and l.Parent.Name=="HBLight" and l.Angle>30 and not l.Shadows then l.Angle=100 n+=1 end end return n.." lamps wide"
