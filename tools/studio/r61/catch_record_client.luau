local RS=game:GetService("RunService") local P=game.Players.LocalPlayer local pg=P.PlayerGui
local out=Instance.new("StringValue") out.Name="R62Rec" out.Parent=game.ReplicatedStorage
local L={} local last=nil local t0=workspace:GetServerTimeNow()
local function add(s) table.insert(L,string.format("%.2f %s",workspace:GetServerTimeNow()-t0,s)) out.Value=table.concat(L,"\n"):sub(-15000) end
workspace.DescendantAdded:Connect(function(d) if d:IsA("Sound") and d.Parent and d.Parent.Name=="Feet" then task.defer(function() add(string.format("step vol %.2f spd %.2f",d.Volume,d.PlaybackSpeed)) end) end end)
local minBank,maxBank,lastYaw,tb=0,0,nil,0
RS:BindToRenderStep("R62Rec",3000,function(dt)
 local on={} for _,g in pg:GetChildren() do if g:IsA("ScreenGui") and g.Enabled and (g.Name:find("Life") or g.Name:find("Revive") or g.Name:find("Death") or g.Name:find("Catch") or g.Name:find("Marty")) then
   local b=g:FindFirstChild("Black") on[#on+1]=g.Name..(b and b:IsA("GuiObject") and b.Visible and ("("..(b.BackgroundTransparency<.05 and "black" or b.BackgroundTransparency>.95 and "clear" or "fade")..")") or "") end end
 table.sort(on)
 local s=tostring(P:GetAttribute("EHLifeState")).." hold="..tostring(P:GetAttribute("EHReviveHold")).." cine="..tostring(P:GetAttribute("EHCinematic")).." cam="..workspace.CurrentCamera.CameraType.Name.." | "..table.concat(on,",")
 if s~=last then last=s add(s) end
 local m=workspace:FindFirstChild("MartyF4Local") local r=m and m.PrimaryPart
 if r then local x,y,z=r.CFrame:ToOrientation()
  if lastYaw then local yr=math.atan2(math.sin(y-lastYaw),math.cos(y-lastYaw))/dt
   if math.abs(yr)>.6 and os.clock()-tb>.15 then tb=os.clock() add(string.format("turn %.2f rad/s roll %.1f deg at %.0f,%.0f",yr,math.deg(z),r.Position.X,r.Position.Z)) end end
  lastYaw=y else lastYaw=nil end
end)
return "ok"
