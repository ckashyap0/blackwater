local y=workspace.BlackwaterAuthoring.SurfaceYard local o={}
local function P(l) local p=l.Parent if p:IsA('Attachment') then return p.WorldPosition elseif p:IsA('BasePart') then return p.Position end return Vector3.zero end
local c={}
for _,d in y:GetDescendants()do
 if d:IsA('BasePart') and (d:GetAttribute('Flicker') or d:GetAttribute('EHFlicker')) then local q=d.Position table.insert(o,string.format('%s %s/%s at %.0f,%.0f,%.0f lights %d F=%s EH=%s',d:GetAttribute('Flicker') and 'FLICKER' or 'dip',d.Parent.Name,d.Name,q.X,q.Y,q.Z,#d:QueryDescendants('Light'),tostring(d:GetAttribute('Flicker')),tostring(d:GetAttribute('EHFlicker')))) end
 if d:IsA('Light') and d.Enabled then local k=(d.Parent.Parent.Name)..'/'..d.Parent.Name..' '..d.ClassName..' sh='..tostring(d.Shadows)..' r='..math.floor(d.Range)..' b='..string.format('%.1f',d.Brightness) c[k]=(c[k] or 0)+1 end
end
local g=y:FindFirstChild('MartyMarker_GatePlaza',true) local gp=g and (g:IsA('Model') and g:GetPivot().Position or g.Position)
table.insert(o,'gate marker '..tostring(gp))
local n={} for _,d in y:GetDescendants()do if d:IsA('Light') and d.Enabled then local q=P(d) if gp and math.abs(q.X-gp.X)<70 and math.abs(q.Z-gp.Z)<90 then table.insert(n,string.format('%s/%s %s at %.0f,%.0f,%.0f r%.0f b%.1f a%s sh=%s',d.Parent.Parent.Name,d.Parent.Name,d.ClassName,q.X,q.Y,q.Z,d.Range,d.Brightness,d:IsA('SpotLight') and d.Angle or '-',tostring(d.Shadows))) end end end
table.sort(n)
local cc={} for k,v in c do table.insert(cc,v..' x '..k) end table.sort(cc)
return table.concat(o,'\n')..'\n-- near gate\n'..table.concat(n,'\n')..'\n-- all\n'..table.concat(cc,'\n')
