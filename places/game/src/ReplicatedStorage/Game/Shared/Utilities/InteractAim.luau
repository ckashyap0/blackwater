--!nonstrict
-- (Dec 24 f, Ryan: 'make the interact system much more smooth, and the areas for the prompts making sense')
-- One rule for what you are looking at, used by the client (which prompt shows) and by the server (may you use it),
-- so a prompt you can see is one the server accepts. Pure geometry: no state, nothing is changed here.
-- Attributes on a target part (all optional, set them in Studio):
--   EHPromptAt   Vector3, in the part's own space: the handle / button / reader you would really touch (default: its middle)
--   EHPromptFace Vector3, in the part's own space: the side it is used from (default: any side)
--   EHAimAssist  studs of aim help round its box
--   EHReach      studs from your body to its box (default 6.5, 6.8 for big things)
local M={}
local SMALL_REACH,BIG_REACH=6.5,6.8
local SMALL_SLACK,BIG_SLACK=.35,.15
local MOP_REACH=.9
local STAY=.3 -- studs further off before the prompt you already have goes away (no flicker on the edge)
local OWN_MODEL_MAX=16 -- a target's own model never blocks it, unless that model is a whole room
local SOFT_SIZE=2.5    -- visible things you can walk through block the view only when bigger than this

function M.Anchor(t)
	local at=t:GetAttribute('EHPromptAt')
	if typeof(at)=='Vector3' then return t.CFrame*at end
	return t.Position
end
function M.Closest(t,p)
	local l,h=t.CFrame:PointToObjectSpace(p),t.Size/2
	return t.CFrame*Vector3.new(math.clamp(l.X,-h.X,h.X),math.clamp(l.Y,-h.Y,h.Y),math.clamp(l.Z,-h.Z,h.Z))
end
function M.Surface(t,p) return (M.Closest(t,p)-p).Magnitude end
function M.Facing(t,eye)
	local n=t:GetAttribute('EHPromptFace')
	if typeof(n)~='Vector3' or n.Magnitude<.01 then return true end
	return (eye-M.Anchor(t)):Dot(t.CFrame:VectorToWorldSpace(n.Unit))>-.1
end
function M.InReach(t,root,extra,at)
	extra=extra or 0
	local max=t:GetAttribute('EHMaximumDistance') or 8
	-- the yard's own targets (their remotes check their own distance) keep their own range
	if t:GetAttribute('EHWholeModel') then return ((at or M.Closest(t,root))-root).Magnitude<=max+extra end
	if max>8 or t:GetAttribute('EHLocalHold') then return (t.Position-root).Magnitude<=max+extra end
	local reach=t:GetAttribute('EHReach') or (t.Size.Magnitude<2.4 and SMALL_REACH or BIG_REACH)
	return M.Surface(t,root)<=math.min(reach,max)+extra
end
-- distance from the aim line to the box (0 = straight at it), and how far along the line
function M.Gap(t,o,d)
	local p=o+d*math.max(0,(t.Position-o):Dot(d))
	local q,s=nil,0
	for _=1,8 do
		q=M.Closest(t,p);s=math.max(0,(q-o):Dot(d));p=o+d*s
	end
	return (p-q).Magnitude,s,q
end
-- the spot on the box the aim line enters at (nil when it misses)
local function entry(t,o,d)
	local l,v,h=t.CFrame:PointToObjectSpace(o),t.CFrame:VectorToObjectSpace(d),t.Size/2
	local a,b=0,math.huge
	for _,k in {'X','Y','Z'} do
		if math.abs(v[k])<1e-6 then if math.abs(l[k])>h[k] then return nil end
		else
			local p,q=(-h[k]-l[k])/v[k],(h[k]-l[k])/v[k]
			a,b=math.max(a,math.min(p,q)),math.min(b,math.max(p,q))
		end
	end
	return a<=b and o+d*a or nil
end
-- mops lean and hang close together: measured to the shaft, not to the upright box
local function shaftGap(t,o,d)
	local h=t.Parent and (t.Parent:FindFirstChild('Handle') or t.Parent:FindFirstChild('MopWood'))
	if not (h and h:IsA('BasePart')) then return nil end
	local ax,half=h.CFrame.RightVector,h.Size.X/2
	local p0,p1=h.Position-ax*(half+.5),h.Position+ax*half
	local u,w=p1-p0,o-p0
	local B,C,D,E=d:Dot(u),u:Dot(u),d:Dot(w),u:Dot(w)
	local den=C-B*B
	local s,g=0,math.clamp(E/C,0,1)
	if den>1e-6 then
		g=math.clamp((E-B*D)/den,0,1);s=math.clamp(B*g-D,0,12);g=math.clamp((s*B+E)/C,0,1)
	end
	return ((o+d*s)-(p0+u*g)).Magnitude,s
end

local own=setmetatable({},{__mode='k'})
function M.OwnModel(t)
	local m=t.Parent
	if not (m and m:IsA('Model')) or m==workspace then return nil end
	local c=own[t]
	if not c or c.m~=m then c={m=m,ok=m:GetExtentsSize().Magnitude<=OWN_MODEL_MAX};own[t]=c end
	return c.ok and m or nil
end
-- the lift cabin round its button: the first model above it that is cabin sized
local cabins=setmetatable({},{__mode='k'})
local function cabinOf(t)
	local c=cabins[t]
	if c and t:IsDescendantOf(c) then return c end
	local a=t.Parent
	while a and a~=workspace do
		if a:IsA('Model') and a:GetExtentsSize().Magnitude>12 then cabins[t]=a;return a end
		a=a.Parent
	end
	return nil
end
-- opts: ignore (list), model (extra model that never blocks), through (true = people never block, for a hold under way)
function M.CanSee(t,eye,opts)
	opts=opts or {}
	if t:GetAttribute('EHWholeModel') and t.Parent then opts.model=opts.model or t.Parent end
	local mine=M.OwnModel(t)
	-- the lift button: only the cabin itself can be in the way, never a crowd in it
	local cabin=t:GetAttribute('EHInteractionType')=='Elevator' and cabinOf(t) or nil
	local ignore=opts.ignore and table.clone(opts.ignore) or {}
	local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Exclude;params.FilterDescendantsInstances=ignore
	local function clear(point,tol)
		local to=point-eye
		if to.Magnitude<.05 then return true end
		for _=1,10 do
			local hit=workspace:Raycast(eye,to,params)
			if not hit or hit.Distance>=to.Magnitude-tol then return true end
			local i=hit.Instance
			local blocks=true
			if i==t or i:IsDescendantOf(t) or (mine and i:IsDescendantOf(mine)) or (opts.model and i:IsDescendantOf(opts.model)) then blocks=false
			elseif cabin and not i:IsDescendantOf(cabin) then blocks=false
			elseif i:GetAttribute('R46Collider') then blocks=i.CanCollide -- (stands in for scenery that was baked into one mesh)
			elseif i.Transparency>=.95 then blocks=false
			elseif not i.CanCollide and i.Size.Magnitude<SOFT_SIZE then blocks=false end
			if blocks and opts.through then
				local a=i:FindFirstAncestorOfClass('Model')
				if a and a:FindFirstChildOfClass('Humanoid') then blocks=false end
			end
			if blocks then return false end
			table.insert(ignore,i);params.FilterDescendantsInstances=ignore
		end
		return false
	end
	if clear(M.Anchor(t),.6) then return true end
	if clear(M.Closest(t,eye),.35) then return true end
	return clear(t.Position,.6+math.min(t.Size.X,t.Size.Y,t.Size.Z)/2)
end
function M.Slack(t,help)
	local a=t:GetAttribute('EHAimAssist')
	return (type(a)=='number' and a or (t.Size.Magnitude<2.4 and SMALL_SLACK or BIG_SLACK))+(t:GetAttribute('EHWholeModel') and 0 or help or 0)
end
-- c: targets (set), eye, dir, root, ignore, help (extra aim studs), extra (extra reach), prev (what the prompt is on now), allow(t)
function M.Pick(c)
	local list={}
	for t in c.targets do
		if t.Parent and t:GetAttribute('EHInteractionEnabled')==true and t:GetAttribute('EHUsable')~=false
			and M.Surface(t,c.eye)<=13 and t:IsDescendantOf(workspace) then
			local score
			local stay=t==c.prev and STAY or 0
			local gap,along,at
			if t.Name=='MopHitbox' then
				gap,along=shaftGap(t,c.eye,c.dir)
				if gap and gap<=MOP_REACH+stay then score=gap*2+along*.06 end
			else
				gap,along,at=M.Gap(t,c.eye,c.dir)
				if t:GetAttribute('EHWholeModel') then at=entry(t,c.eye,c.dir) or at end
				if gap<=M.Slack(t,c.help)+stay and along>0 then
					local perp=(M.Anchor(t)-c.eye):Cross(c.dir).Magnitude
					score=gap*2+perp*.3+math.min(t.Size.Magnitude/2,4)*.2+along*.06
				end
			end
			if score then
				if t==c.prev then score-=.35 end -- (sticky: a neighbour has to be clearly better before the prompt moves)
				table.insert(list,{t=t,score=score,at=at})
			end
		end
	end
	table.sort(list,function(a,b)return a.score<b.score end)
	for i,e in list do
		if i>8 then break end
		if M.InReach(e.t,c.root,(c.extra or 0)+(e.t==c.prev and .25 or 0),e.at) and M.Facing(e.t,c.eye) and (not c.allow or c.allow(e.t))
			and M.CanSee(e.t,c.eye,{ignore=c.ignore}) then return e.t end
	end
	return nil
end
-- a hold under way forgives a small slip of the aim, a step, and somebody walking past
function M.Keep(c,t)
	if not t.Parent or not t:IsDescendantOf(workspace) then return false end
	local gap,along=M.Gap(t,c.eye,c.dir)
	if t.Name=='MopHitbox' then gap=math.max(0,(shaftGap(t,c.eye,c.dir) or gap)-.5) end
	if gap>math.max(M.Slack(t,c.help)+.9,along*.36) then return false end
	if not M.InReach(t,c.root,(c.extra or 0)+1,nil) then return false end
	return M.CanSee(t,c.eye,{ignore=c.ignore,through=true})
end
-- the server's word on range: the body is seen a moment late, so a little more than the client shows
function M.ServerReach(t,root,max)
	return (t.Position-root).Magnitude<=max+1.5 or M.Surface(t,root)<=max
end
return table.freeze(M)
