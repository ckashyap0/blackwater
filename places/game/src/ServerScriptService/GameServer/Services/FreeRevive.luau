--!nonstrict
-- THE FREE REVIVE (R111, Ryan: 'give each new player a FREE REVIVE when they die ... after it is used once it goes back to tokens ... make sure it
-- saves so players don't get numerous free revives'). One per account, ever. Used by ReviveService only.
-- Its own DataStore (EHFreeReviveV1), key 'U_<userId>' -> { used = true, at = time, by = claim id }. The claim is one UpdateAsync made BEFORE anybody
-- stands up, so a rejoin, a second server or two quick clicks can never get it twice. A revive that then did not happen gives it back.
-- Player attribute EHFreeRevive = true only when the saved record has really been read and says it is still there (a failed read offers nothing).
--   Free.Load(p)   Free.Claim(p) -> true | false, 'FreeUsed' or 'TokensUnavailable'   Free.GiveBack(p)   Free.Forget(p)
local Players = game:GetService('Players')
local HttpService = game:GetService('HttpService')
local Stores = require(game.ReplicatedStorage.Game.Shared.Utilities.DataStores)
local STORE = 'EHFreeReviveV1'
local Free = {}
local okStore, store = pcall(function() return Stores.Get(STORE) end)
local claims = {} -- [userId] = the claim a revive is standing on
local function key(id) return 'U_' .. id end
local function show(p, on) if p.Parent == Players then p:SetAttribute('EHFreeRevive', on or nil) end end
function Free.Load(p)
	if not okStore then return end
	local fresh = Instance.new('DataStoreGetOptions')
	fresh.UseCache = false
	for try = 1, 3 do
		local ok, rec = pcall(function() return store:GetAsync(key(p.UserId), fresh) end)
		if ok then show(p, not (type(rec) == 'table' and rec.used == true)) return end
		task.wait(try * 2)
		if p.Parent ~= Players then return end
	end
	warn('[ElevatorHorror] Free revive record could not be read for ' .. p.UserId .. '; not offered this session')
end
function Free.Claim(p)
	if not okStore then return false, 'TokensUnavailable' end
	if p:GetAttribute('EHFreeRevive') ~= true then return false, 'FreeUsed' end
	local id, by = p.UserId, HttpService:GenerateGUID(false)
	for try = 1, 3 do
		local mine = false
		local ok, err = pcall(function()
			store:UpdateAsync(key(id), function(old)
				if type(old) == 'table' and old.used == true then
					mine = old.by == by -- (our own write that was reported as failed)
					return nil
				end
				mine = true
				return { used = true, at = os.time(), by = by }
			end)
		end)
		if ok then
			show(p, false)
			if mine then claims[id] = by return true end
			return false, 'FreeUsed'
		end
		warn('[ElevatorHorror] Free revive save failed: ' .. tostring(err))
		task.wait(try * .7)
	end
	-- it may or may not have been written: take our own claim off again, and nobody else's
	task.spawn(Free.GiveBack, p, by)
	return false, 'TokensUnavailable'
end
function Free.GiveBack(p, by)
	local id = p.UserId
	by = by or claims[id]
	if not by then return false end
	if claims[id] == by then claims[id] = nil end
	for try = 1, 4 do
		local back = false
		local ok = pcall(function()
			store:UpdateAsync(key(id), function(old)
				back = type(old) == 'table' and old.used == true and old.by == by
				if not back then return nil end
				return { used = false, at = os.time() }
			end)
		end)
		if ok then if back then show(p, true) end return back end
		task.wait(try * 2)
	end
	warn('[ElevatorHorror] Free revive could not be given back to ' .. id)
	return false
end
function Free.Forget(p) task.delay(30, function() if not Players:GetPlayerByUserId(p.UserId) then claims[p.UserId] = nil end end) end
return Free
