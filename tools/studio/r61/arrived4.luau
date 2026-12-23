local e for i=1,80 do e=nil for _,m in workspace.Runtime.DescentEnvironment:GetChildren() do if m:GetAttribute('EncounterId')=='Level4' then e=m end end if e and e:GetAttribute('TaskActive') then break end task.wait(3) end
if not e then return 'not there' end task.wait(6)
local P=RaycastParams.new() P.FilterType=Enum.RaycastFilterType.Include P.FilterDescendantsInstances={e}
local o={} for _,d in e:GetDescendants() do local r=d:GetAttribute('Ref') if r and d:IsA('BasePart') then local h=workspace:Raycast(d.Position+Vector3.new(0,1,0),Vector3.new(0,-14,0),P) o[#o+1]=string.format('%s %.0f,%.0f,%.0f',r,d.Position.X,d.Position.Y,d.Position.Z) end end table.sort(o)
return 'active '..tostring(e:GetAttribute('TaskActive'))..' stage '..tostring(e:GetAttribute('Stage'))..' '..table.concat(o,' | '):sub(1,5500)
