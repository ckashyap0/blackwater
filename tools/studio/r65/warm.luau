local w=game.ServerStorage.ArtTools.WarmHolders
local c=w:Clone();c.Parent=w.Parent
local ok,r=pcall(function()return require(c).Build()end);c:Destroy()
return tostring(ok)..' '..tostring(r)..' | graphics '..tostring(settings().Rendering.QualityLevel)..' | PlayLock '..tostring(workspace:GetAttribute('BW_PlayLock'))
