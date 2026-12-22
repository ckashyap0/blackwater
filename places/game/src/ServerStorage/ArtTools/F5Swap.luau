-- Floor 5 prop swap (Dec 21, claude56). Edit-mode tool only; nothing in the game requires it.
-- Swap(model, new, opts): puts a clone of `new` (a Model/MeshPart from the kit) in the old prop's pivot frame, then stashes
-- the old visuals. Colliders stay (hidden), and anything carrying a light, prompt, sound, tag or EH attribute is only hidden.
local CS=game:GetService('CollectionService')
local M={} local STASH='claude56'
function M.Stash() local r=game.ServerStorage.BW_Stash_Dec13 local s=r:FindFirstChild(STASH) if not s then s=Instance.new('Folder') s.Name=STASH s.Parent=r end return s end
local SPECIAL={Light=1,ProximityPrompt=1,Sound=1,ParticleEmitter=1,Beam=1,Trail=1,BillboardGui=1,ClickDetector=1,Constraint=1,BaseScript=1}
function M.Special(p)
	if #CS:GetTags(p)>0 then return true end
	for k in p:GetAttributes() do if k:sub(1,2)=='EH' then return true end end
	for _,d in p:GetDescendants() do for c in SPECIAL do if d:IsA(c) then return true end end if #CS:GetTags(d)>0 then return true end end
	return false
end
function M.HideOld(model,keep,folder)
	local n,h=0,0
	for _,d in model:GetDescendants() do if d:IsA('BasePart') and d.Parent and not d:GetAttribute('F5New') and not d:GetAttribute('f5dNew') then
		local k=false for _,w in keep or {} do if d.Name:find(w) then k=true break end end
		if M.Only then k=true for _,w in M.Only do if d.Name:find(w) then k=false break end end end
		if not k and d.Transparency<1 then
			if d.CanCollide or M.Special(d) or d:FindFirstChildWhichIsA('BasePart',true) then
				if d:GetAttribute('F5C_OldT')==nil then d:SetAttribute('F5C_OldT',d.Transparency) end d.Transparency=1 d.CastShadow=false
				for _,x in d:GetChildren() do if x:IsA('Decal') or x:IsA('Texture') then x:SetAttribute('F5C_OldT',x.Transparency) x.Transparency=1 elseif x:IsA('SurfaceGui') then x:SetAttribute('F5C_OldOn',x.Enabled) x.Enabled=false end end h+=1
			else d:SetAttribute('StashedFrom',d.Parent:GetFullName()) d.Parent=folder n+=1 end
		end end end
	return n,h
end
function M.Swap(model,new,o)
	o=o or {} local pv=model:GetPivot()
	local c=new:Clone() local parts={} if c:IsA('BasePart') then parts={c} else for _,d in c:GetDescendants() do if d:IsA('BasePart') then table.insert(parts,d) end end end
	local scale=o.scale or 1
	local place=pv*(o.offset or CFrame.new())
	for _,p in parts do
		local rel=o.origin and o.origin:ToObjectSpace(p.CFrame) or CFrame.new()
		if scale~=1 then p.Size*=scale rel=CFrame.new(rel.Position*scale)*rel.Rotation end
		p.CFrame=place*rel p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false p.CollisionFidelity=Enum.CollisionFidelity.Box p.RenderFidelity=Enum.RenderFidelity.Automatic
		p.CastShadow=o.shadow~=false p:SetAttribute('F5New',true) p:SetAttribute('PlacedBy','claude56') if o.name then p.Name=o.name end
		p.Parent=model
	end
	if c.Parent==nil and not c:IsA('BasePart') then c:Destroy() end
	local f=Instance.new('Folder') f.Name=model.Name f:SetAttribute('From',model:GetFullName()) f.Parent=M.Stash()
	local n,h=M.HideOld(model,o.keep,f) if n==0 then f:Destroy() end
	return parts,n,h
end
-- Put(model, kitPart, frame, keep, name): kit parts carry their place in the prop's pivot frame, so frame*part.CFrame is the spot
function M.Put(model,part,frame,keep,o)
	o=o or {} local p=part:Clone() p.CFrame=frame*part.CFrame p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false
	p.CollisionFidelity=Enum.CollisionFidelity.Box p.RenderFidelity=Enum.RenderFidelity.Automatic p.CastShadow=o.shadow~=false
	p.Name='BW5_'..part.Name p:SetAttribute('F5New',true) p:SetAttribute('PlacedBy','claude56')
	if o.tint then local s=p:FindFirstChildOfClass('SurfaceAppearance') if s then s.Color=o.tint end end
	p.Parent=model model:SetAttribute('F5C_Swapped',part.Name)
	local f=Instance.new('Folder') f.Name=model.Name f:SetAttribute('From',model:GetFullName()) f.Parent=M.Stash()
	local n,h=M.HideOld(model,keep,f) if n==0 then f:Destroy() end
	return p,n,h
end
return M
