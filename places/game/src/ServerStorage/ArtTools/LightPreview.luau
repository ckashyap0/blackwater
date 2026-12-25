-- LightPreview (Dec 25): show the real in-game light in Edit for a picture, then put everything back. On(look) / Off()
local M={} local G=game:GetService('Lighting') local saved=nil
function M.On(look)
 if not saved then saved={} end
 local R=require(game.ReplicatedStorage.Game.Shared.Config.RuntimeLighting)
 local function set(i,k,v) saved[i]=saved[i] or {} if saved[i][k]==nil then saved[i][k]=i[k] end i[k]=v end
 for k,v in R.Lighting do set(G,k,v) end
 for n,ps in R.Effects do local e=G:FindFirstChild(n) if e then for k,v in ps do pcall(set,e,k,v) end end end
 if look then look(set) end
end
function M.Off() for i,ps in saved or {} do for k,v in ps do i[k]=v end end saved=nil end
return M
