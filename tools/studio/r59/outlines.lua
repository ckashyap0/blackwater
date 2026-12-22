-- R59: outline targets for Floor 3 (Edit mode, run once; running it again changes nothing)
local m=workspace.BlackwaterAuthoring.Level3
local ref={};for _,d in m:GetDescendants() do local r=d:GetAttribute('Ref');if r then ref[r]=d end end
local out={}
local function link(from,to)
	assert(from and to,'missing part');if from:FindFirstChild('OutlineTarget') then table.insert(out,from.Name..' had one');return end
	local v=Instance.new('ObjectValue');v.Name='OutlineTarget';v.Value=to;v:SetAttribute('R59',true);v.Parent=from
	table.insert(out,from.Name..' -> '..to.Name)
end
for i=1,6 do if i~=4 then link(ref['BedStand'..i],m['06_Props'].Hall['BedWheel'..i]) end end
-- the ladder: its rails and rungs become one model, so the line follows the ladder and nothing else
if not ref.HatchLadder then
	local ch=m['01_Shell'].Chamber;local lad=Instance.new('Model');lad.Name='HatchLadder';lad:SetAttribute('R59',true)
	local n=0
	for _,d in ch:GetChildren() do if d:IsA('BasePart') and (d.Name=='LadderRail' or d.Name=='Rung') and math.abs(d.Position.X)<2 and math.abs(d.Position.Z+126.46)<.3 then d.Parent=lad;n+=1 end end
	lad.Parent=ch
	local hit=Instance.new('Part');hit.Name='HatchLadderTarget';hit.Anchored=true;hit.CanCollide=false;hit.CanTouch=false;hit.CanQuery=false;hit.CastShadow=false
	hit.Transparency=1;hit.Size=Vector3.new(2,2,1);hit.Position=Vector3.new(0,-300,-126.5);hit:SetAttribute('Ref','HatchLadder');hit:SetAttribute('R59',true);hit.Parent=m['04_Interactables']
	link(hit,lad);table.insert(out,'ladder parts '..n)
end
return table.concat(out,'\n')
