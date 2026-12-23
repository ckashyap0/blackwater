local GS=game.ServerScriptService.GameServer
local o={"boot "..tostring(GS:GetAttribute('BootstrapState')).." enabled "..tostring(GS.Bootstrap.Enabled)}
if not GS.Bootstrap.Enabled then
 local d=GS.Floors.MartyFloor4
 local ms,k=d.Source:gsub("(self%.root = root\n)","%1\tlocal h=Instance.new('BindableFunction') h.Name='R57H' h.Parent=game.ServerStorage h.OnInvoke=function(a) if a=='chase' then self.powerBack=true self:FinalChase() elseif a=='near' then local c=self:_Players()[1] local d=workspace:GetAttribute('R57Dir') self:_Publish(c.pos-Vector3.new(0,3,0)+d,0,0) self.chaseAt=os.clock()-10 end return self.state end\n",1)
 assert(k==1)
 local c=d:Clone() c.Source=ms local par=d.Parent d.Parent=nil c.Parent=par
 workspace:SetAttribute('BWDebugOwnLifePass',true)
 GS.Bootstrap.Enabled=true
 for i=1,120 do task.wait(.5) if GS:GetAttribute('BootstrapState')=='Running' or GS:GetAttribute('BootstrapState')=='Failed' then break end end
end
o[#o+1]=tostring(GS:GetAttribute('BootstrapState'))
task.wait(8)
return table.concat(o," > ").." debug "..tostring(GS:FindFirstChild('ElevatorDebug',true)~=nil)
