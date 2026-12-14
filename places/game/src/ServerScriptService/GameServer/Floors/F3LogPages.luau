--!nonstrict
-- (Dec 13, package D) FLOOR 3 LOG PAGES + COIN PILES (vault "Dec13 - Horror Research and Floor 3 Beat Map", L1).
--   Place(model, context, coins, floorNumber) - called by ElevatorService right after Level3's Prepare.
-- * Each run 3 of the 8 pages in Config.Level3.LogPages lie on 3 of the LogAnchors in model['17_Anomalies'].D
--   (the first always on a Set=Dosing anchor). Pages nobody in the crew has found yet are picked first, so
--   returning players work toward 8/8 instead of rereading the same ones.
-- * READ PAPER opens the existing paper reader (LoreController / StarterGui.PocketRecords) for that player only;
--   the page stays for the rest of the crew. Never read over the radio.
-- * Every page a player reads is saved in its own DataStore (Utilities.DataStores 'BW_F3LogPages', key U_<userId>
--   -> {v=1,pages={["1"]=true,...}}), merged with UpdateAsync so a page is never lost. Player attributes:
--   BW3LogPages = "1,4,7", BW3LogPageCount = 3, BW3LogPageAt = server time of the last read (F3Beats.LogPages
--   counts it as a hook). The 8/8 lobby gallery frame can read the same store (not built: needs the owner's OK).
-- * 2 coin piles (CoinStashes.PlaceAt) on 2 random CoinSpots in the same folder, next to the anomaly beats.
local Players=game:GetService('Players')
local Shared=game:GetService('ReplicatedStorage').Game.Shared
local Config=require(Shared.Config.Level3)
local M={}
M.STORE='BW_F3LogPages'
M.PER_RUN=3
M.COIN_PILES=2
local store,storeTried=nil,false
local found={}   -- [player]={[n]=true}
local loading={}
local function getStore()
 if not storeTried then storeTried=true
  local ok,s=pcall(function()return require(Shared.Utilities.DataStores).Get(M.STORE)end)
  if ok then store=s else warn('[ElevatorHorror] F3 log pages: no DataStore ('..tostring(s)..'); pages are kept for this server only') end
 end
 return store
end
local function clean(raw)
 local d={v=1,pages={}}
 if type(raw)=='table' and type(raw.pages)=='table' then for k,v in raw.pages do local n=tonumber(k);if n and n>=1 and n<=8 and v==true then d.pages[tostring(n)]=true end end end
 return d
end
local function publish(p)
 if p.Parent~=Players then return end
 local list={};for n in found[p] or {} do table.insert(list,n) end;table.sort(list)
 local s={};for _,n in list do table.insert(s,tostring(n)) end
 p:SetAttribute('BW3LogPages',table.concat(s,','));p:SetAttribute('BW3LogPageCount',#list)
end
function M.Load(p)
 if found[p] or loading[p] then return end
 loading[p]=true
 local raw,ok=nil,false
 local s=getStore()
 if s then
  local fresh=Instance.new('DataStoreGetOptions');fresh.UseCache=false
  for attempt=1,3 do ok,raw=pcall(function()return s:GetAsync('U_'..p.UserId,fresh)end);if ok then break end;task.wait(attempt) end
 end
 loading[p]=nil
 if p.Parent~=Players then return end
 local mine=found[p] or {}
 for k in clean(ok and raw or nil).pages do mine[tonumber(k)]=true end
 found[p]=mine;publish(p)
end
local function save(p,n)
 local s=getStore();if not s then return end
 local userId=p.UserId
 task.spawn(function()
  for attempt=1,3 do
   local ok,err=pcall(function()
    s:UpdateAsync('U_'..userId,function(old)local d=clean(old);if d.pages[tostring(n)] then return nil end;d.pages[tostring(n)]=true;return d end)
   end)
   if ok then return end
   warn('[ElevatorHorror] F3 log page save failed: '..tostring(err));task.wait(attempt*2)
  end
 end)
end
Players.PlayerRemoving:Connect(function(p)found[p]=nil;loading[p]=nil end)
local function shuffle(t,rng)for i=#t,2,-1 do local j=rng:NextInteger(1,i);t[i],t[j]=t[j],t[i] end;return t end
-- the 3 pages for this run: pages nobody here has found first, the rest at random
local function pickPages(players,rng)
 local all={};for n=1,#Config.LogPages.Pages do table.insert(all,n) end
 shuffle(all,rng)
 local fresh,old={},{}
 for _,n in all do
  local seenByAll=#players>0
  for _,p in players do if not (found[p] and found[p][n]) then seenByAll=false end end
  table.insert(seenByAll and old or fresh,n)
 end
 local out={};for _,n in fresh do table.insert(out,n) end;for _,n in old do table.insert(out,n) end
 return {table.unpack(out,1,math.min(M.PER_RUN,#out))}
end
local function pickAnchors(folder,count,rng)
 local dosing,rest={},{}
 for _,a in folder:GetChildren() do if a:IsA('BasePart') then table.insert(a:GetAttribute('Set')=='Dosing' and dosing or rest,a) end end
 shuffle(dosing,rng);shuffle(rest,rng)
 local out={}
 if dosing[1] then table.insert(out,table.remove(dosing,1)) end
 for _,a in dosing do table.insert(rest,a) end;shuffle(rest,rng)
 for _,a in rest do if #out>=count then break end;table.insert(out,a) end
 return out
end
local function read(p,n)
 local L=Config.LogPages;local page=L.Pages[n];if not page then return end
 local mine=found[p] or {};found[p]=mine
 local new=not mine[n];mine[n]=true
 if new then save(p,n) end
 publish(p)
 local count=p:GetAttribute('BW3LogPageCount') or 0
 p:SetAttribute('EHLoreLevel',3);p:SetAttribute('EHLoreKind','Paper')
 p:SetAttribute('EHLoreTitle',L.Title..'  ('..n..'/8)')
 p:SetAttribute('EHLoreAuthor',L.Author or '')
 p:SetAttribute('EHLoreExcerpt',page.text)
 p:SetAttribute('EHLoreBody',page.at..'\n\n'..page.text..'\n\n\n'..(new and 'New page. ' or '')..'Pages found: '..count..' of 8')
 p:SetAttribute('EHLoreSerial',(p:GetAttribute('EHLoreSerial') or 0)+1)
 p:SetAttribute('BW3LogPageAt',workspace:GetServerTimeNow())
end
M._Read=read -- (Studio checks)
function M.Place(model,context,coins,floorNumber)
 local D=model:FindFirstChild('17_Anomalies');D=D and D:FindFirstChild('D')
 if not D then return 0 end
 local rng=Random.new()
 -- coin piles next to 2 of the beats (existing CoinStashes: same pile, same PICK UP, same pay)
 local spots=D:FindFirstChild('CoinSpots')
 if spots and coins then
  local list={};for _,s in spots:GetChildren() do if s:IsA('BasePart') then table.insert(list,s) end end
  local okC,CoinStashes=pcall(require,script.Parent.CoinStashes)
  if okC and CoinStashes.PlaceAt then
   local okP,errP=pcall(CoinStashes.PlaceAt,model,context,coins,floorNumber,list,M.COIN_PILES,'F3CoinStashes')
   if not okP then warn('[ElevatorHorror] F3 coin piles: '..tostring(errP)) end
  end
 end
 local anchors=D:FindFirstChild('LogAnchors');local template=game.ServerStorage.GameAssets:FindFirstChild('F3LogPage')
 if not anchors or not template or not Config.LogPages then return 0 end
 local folder=Instance.new('Folder');folder.Name='F3LogPages';folder.Parent=model
 task.spawn(function()
  -- give the crew's saved pages a moment to load, so the run prefers pages they have not found
  local players=context.GetPlayers and context.GetPlayers() or Players:GetPlayers()
  local real={};for _,p in players do if typeof(p)=='Instance' and p:IsA('Player') then table.insert(real,p);task.spawn(M.Load,p) end end
  local t0=os.clock();while os.clock()-t0<4 do local all=true;for _,p in real do if not found[p] then all=false end end;if all then break end;task.wait(.25) end
  if not folder.Parent then return end
  local pages=pickPages(real,rng);local at=pickAnchors(anchors,#pages,rng)
  for i,n in pages do
   local a=at[i];if not a then break end
   local part=template:Clone();part.Name='F3LogPage'..n
   -- flat on the anchor's surface, a little turned so no two lie the same way
   part.CFrame=a.CFrame*CFrame.new(0,-a.Size.Y/2+part.Size.Y/2+.004,0)*CFrame.Angles(0,rng:NextNumber(-.5,.5),0)
   part:SetAttribute('LogPage',n);part.Parent=folder
   local id='BW3LogPage'..n
   context.RegisterInteraction({interactionId=id,target=part,interactionType='Paper',label='READ PAPER',holdDuration=.3,allowedRunPhases={FloorActive=true},
    canUse=function()if not part.Parent or (context.IsSuspended and context.IsSuspended()) then return false,'Unavailable' end;return true end,
    complete=function(player)
     if not part.Parent or (context.IsSuspended and context.IsSuspended()) then return false,'Unavailable' end
     read(player,n);return true,'Read'
    end})
  end
 end)
 return 1
end
return table.freeze(M)
