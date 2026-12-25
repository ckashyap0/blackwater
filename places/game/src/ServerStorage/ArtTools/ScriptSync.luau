-- ScriptSync (Dec 25): put script text from an uploaded BWSync asset into the place. guards = {[path]='length:hash'} of the text it replaces.
local M={}
local function sum(s) local h=5381 for i=1,#s do h=(h*33+string.byte(s,i))%2147483647 if i%60000==0 then task.wait() end end return #s..':'..h end
M.Sum=sum
function M.Apply(assetId,round,guards,force)
 local box=game:GetService('InsertService'):LoadAsset(assetId) local out={}
 local B=game.ServerStorage:FindFirstChild('BW_ScriptBackups') or Instance.new('Folder',game.ServerStorage) B.Name='BW_ScriptBackups'
 local F=B:FindFirstChild(round) or Instance.new('Folder') F.Name=round F.Parent=B
 for _,v in box:GetDescendants() do if v:IsA('StringValue') then
  local parts=string.split(v.Name,'~') local cur=game:GetService(parts[1]) local ok=true
  for i=2,#parts-1 do cur=cur:FindFirstChild(parts[i]) if not cur then ok=false break end end
  if not ok then out[#out+1]='NO PARENT '..v.Name else
   local name=parts[#parts] local cls='ModuleScript'
   if name:match('%.client$') then cls='LocalScript' name=name:gsub('%.client$','') elseif name:match('%.server$') then cls='Script' name=name:gsub('%.server$','') end
   local s=cur:FindFirstChild(name)
   if s and s:IsA('LuaSourceContainer') then
    if s.Source==v.Value then out[#out+1]='same '..name
    elseif guards and guards[v.Name] and guards[v.Name]~=sum(s.Source) and not force then out[#out+1]='CHANGED BY SOMEONE '..v.Name..' '..sum(s.Source)
    else if not F:FindFirstChild(name) then local b=s:Clone() if b:IsA('BaseScript') then b.Enabled=false end b.Parent=F end s.Source=v.Value out[#out+1]='updated '..name end
   else local n=Instance.new(cls) n.Name=name n.Source=v.Value n.Parent=cur out[#out+1]='new '..name end
  end
 end end
 box:Destroy() return table.concat(out,'\n')
end
return M
