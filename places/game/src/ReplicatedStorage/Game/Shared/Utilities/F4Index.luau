--!strict
-- F4Index (R64): what this screen needs to find on Floor 4, looked up once. The floor has about 15,000 pieces, so nothing
-- may search it over and over: one pass when the floor appears, and after that only what streams in or goes away.
-- Client only, one floor at a time.
--   local index = F4Index.Of(floor)   index:Find('DialKnob1')   index.Lights[light]   index.Screens[part]
local M = {}

local Index = {}
Index.__index = Index
local current: any = nil

function Index:_Add(d: Instance)
	local ref = d:GetAttribute('Ref')
	if type(ref) == 'string' then
		local known = self._refs[ref]
		if not known or not known.Parent then
			self._refs[ref] = d
		end
	end
	if d:IsA('Light') then
		self.Lights[d] = true
	elseif d:IsA('BasePart') then
		if d:GetAttribute('L4Screen') ~= nil then
			self.Screens[d] = true
		end
	elseif d:IsA('SurfaceGui') and d.Name == 'Gauge' then
		local part = d.Parent
		if part and part:IsA('BasePart') then
			self.Screens[part] = true
		end
	end
end
function Index:_Remove(d: Instance)
	self.Lights[d] = nil
	self.Screens[d] = nil
	local ref = d:GetAttribute('Ref')
	if type(ref) == 'string' and self._refs[ref] == d then
		self._refs[ref] = nil
	end
end
function Index:Find(name: string): any
	return self._refs[name]
end

function M.Drop()
	local index = current
	current = nil
	if index then
		for _, connection in index._connections do
			connection:Disconnect()
		end
	end
end
function M.Of(floor: Instance): any
	if current and current._floor == floor then
		return current
	end
	M.Drop()
	local index = setmetatable({
		_floor = floor,
		_refs = {} :: { [string]: Instance },
		_connections = {} :: { RBXScriptConnection },
		Lights = {} :: { [Light]: boolean },
		Screens = {} :: { [BasePart]: boolean },
	}, Index) :: any
	index._connections = {
		floor.DescendantAdded:Connect(function(d)
			index:_Add(d)
		end),
		floor.DescendantRemoving:Connect(function(d)
			index:_Remove(d)
		end),
	}
	for _, d in floor:GetDescendants() do
		index:_Add(d)
	end
	current = index
	return index
end

return M
