-- run a copy of F3HallLook by hand (Client, works with no picture): lamp values off, on, and put back
local U=game.ReplicatedStorage.Game.Shared.Utilities
local f=workspace.Runtime.DescentEnvironment.Level3 local P=game.Players.LocalPlayer
local was=workspace:GetAttribute("BWHallLook") workspace:SetAttribute("BWHallLook",true) P:SetAttribute("EHCinematic",nil)
local c=U.F3HallLook:Clone() c.Parent=U local M=require(c)
local function snap() local g={} for _,l in f:GetDescendants() do if l:IsA("SpotLight") and (l.Parent.Name=="HBLight" or l.Parent.Name=="LampLight") then g[l]=string.format("B%.2f R%.0f A%.0f %d,%d,%d",l.Brightness,l.Range,l.Angle,l.Color.R*255+.5,l.Color.G*255+.5,l.Color.B*255+.5) end end return g end
local a=snap() local off=f:FindFirstChild("ElevatorDock",true).Position-Vector3.new(0,-280,-8)
local st=M.new(f,off,{},{},{}) for _=1,200 do M.Step(st,P,Vector3.new(0,24,-200),.05,1,0,1,1) end
local b=snap() local n={} for l,v in b do if v~=a[l] then local k=a[l].."  ->  "..v n[k]=(n[k] or 0)+1 end end
local o={"lamps "..#st.lamps.." k "..st.k.." exp "..game.Lighting.ExposureCompensation} for k,v in n do o[#o+1]=v.." x "..k end
M.Restore(st) local z=snap() local bad=0 for l,v in z do if v~=a[l] then bad+=1 end end
o[#o+1]="not put back: "..bad.." exp "..game.Lighting.ExposureCompensation c:Destroy() workspace:SetAttribute("BWHallLook",was) return table.concat(o,"\n")
