local y=workspace.Runtime.DescentEnvironment:FindFirstChild('SurfaceYard') if not y then return 'no yard' end
local o={} for _,m in y:GetChildren() do if m:IsA('Model') or m:IsA('Folder') then local c,s if m:IsA('Model') then c,s=m:GetBoundingBox() end o[#o+1]=m.Name..(c and string.format(' %.0f,%.0f,%.0f',c.X,c.Y,c.Z) or '') end end
for _,n in {'MartyMarker_GatePlaza','MartyMarker_ShaftHall','MartyMarker_LiftLanding'} do local d=y:FindFirstChild(n,true) if d then o[#o+1]=n..' '..tostring(d:GetPivot().Position) end end
o[#o+1]='player '..tostring(game.Players:GetPlayers()[1].Character:GetPivot().Position)
return table.concat(o,' | ')
