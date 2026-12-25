-- Playtest, Client: what is still on its way, second by second (start right after Play). Result: _G-free, kept in ReplicatedStorage.BWLoadLog (this screen only).
local RS=game:GetService('ReplicatedStorage') local CP=game:GetService('ContentProvider') local P=game:GetService('Players')
while not P.LocalPlayer do task.wait() end local pl=P.LocalPlayer
local out=RS:FindFirstChild('BWLoadLog') or Instance.new('StringValue') out.Name='BWLoadLog' out.Parent=RS out.Value=''
local M=require(RS:WaitForChild('Game'):WaitForChild('Shared'):WaitForChild('Config'):WaitForChild('FloorPackManifest'))
local t0=os.clock() local last='' local lines={}
local function st(id) local ok,s=pcall(function() return CP:GetAssetFetchStatus(id) end) return ok and s.Name or '?' end
task.spawn(function() while os.clock()-t0<900 and out.Parent do
 local rt=workspace:FindFirstChild('Runtime') local env=rt and rt:FindFirstChild('DescentEnvironment') local here={} if env then for _,c in env:GetChildren() do here[#here+1]=c.Name end table.sort(here) end
 local pg=pl:FindFirstChild('PlayerGui') local cov='' if pg then for _,n in {'BlackwaterLoading','ArrivalDrive','WarmHoldCard'} do local g=pg:FindFirstChild(n) local b=g and g:FindFirstChild('Black') if g then cov..=n..'='..(b and string.format('%.1f',b.BackgroundTransparency) or 'x')..' ' end end end
 local per={} for _,n in {'SurfaceYard','Elevator','Level5','Level4','Level3'} do local m=M[n] if m then local s,l,f=0,0,0 for _,id in m.packs do local x=st(id) if x=='Success' then s+=1 elseif x=='Loading' then l+=1 elseif x~='None' then f+=1 end end if s+l+f>0 then per[#per+1]=n..' '..s..'/'..#m.packs..(l>0 and ' loading '..l or '')..(f>0 and ' failed '..f or '') end end end
 local yard=env and env:FindFirstChild('SurfaceYard')
 local s=table.concat({table.concat(here,'+'),cov,'ready '..tostring(pl:GetAttribute('EHWarmReady'))..' hold '..tostring(pl:GetAttribute('EHWarmHold'))..' arr '..tostring(pl:GetAttribute('EHArrivalReady'))..' drive '..tostring(yard and yard:GetAttribute('ArrivalDriveAt')~=nil),table.concat(per,', '),'queue '..CP.RequestQueueSize},' | ')
 if s~=last then last=s lines[#lines+1]=string.format('%6.1f %d ',os.clock()-t0,os.time())..s out.Value=table.concat(lines,'\n'):sub(-190000) end
 task.wait(.5) end end)
return 'watching'
