-- R53: Marty back on the landing, the Dosing switch to the north wall, the note for Ryan. Edit mode, Studio turn held.
local L=workspace.BlackwaterAuthoring.Level3;local SS=game.ServerStorage;local o={}
local function p(...)local t={...};for i,v in t do t[i]=tostring(v) end;table.insert(o,table.concat(t,' | '))end
local B=SS:FindFirstChild('BackupR53b') or Instance.new('Folder');B.Name='BackupR53b';B.Parent=SS
-- Marty
local st=SS:FindFirstChild('BW_Stash_Dec13');local mm=st and st:FindFirstChild('martymech');local M=mm and mm:FindFirstChild('Marty')
if L.MartyMarkers:FindFirstChild('Marty') then p('Marty already there') elseif M then
 local c=M:Clone();c:SetAttribute('BackupOf',M:GetFullName());for _,t in game.CollectionService:GetTags(c) do game.CollectionService:RemoveTag(c,t) end;c.Name='Marty_stash';c.Parent=B
 M.Parent=L.MartyMarkers;p('Marty moved',M:GetFullName(),M:GetPivot().Position)
else p('NO MARTY') end
-- switch: x -87.2 instead of the spec's -88, so the 1.9-stud plate clears the junction box at -89.2
local s;for _,d in L['15_R45']:GetDescendants() do if d:GetAttribute('Ref')=='DosingLampSwitch' then s=d end end
if s:GetAttribute('R53From') then p('switch already moved') else
 local c=s:Clone();c:SetAttribute('BackupOf',s:GetFullName());c:SetAttribute('Ref',nil);c.Name='Replaced_DosingLampSwitch';c.Parent=B
 local from=s.CFrame;local to=CFrame.new(-87.2,-275.6,-30.75)
 for _,d in s:GetDescendants() do if d:IsA('BasePart') then d:SetAttribute('R53From',d.CFrame);d.CFrame=to*from:ToObjectSpace(d.CFrame) end end
 s:SetAttribute('R53From',from);s.CFrame=to
end
p('switch',s.CFrame,s:GetAttribute('Ref'));for _,d in s:GetDescendants() do if d:IsA('BasePart') then p('  ',d.Name,d.Position) end end
for _,d in {s,s.LabelPlate,s.Toggle} do local op=OverlapParams.new();op.FilterDescendantsInstances={s};for _,q in workspace:GetPartsInPart(d,op) do p('  overlap',d.Name,q:GetFullName()) end end
-- note
local N=SS:FindFirstChild('AgentNotes');local nm='2026-12-21_R53_MartyRule'
if not N:FindFirstChild(nm) then local v=Instance.new('StringValue');v.Name=nm
 v.Value=[[Chinmay changed the Floor 3 Marty rule on Dec 21. Outside a chase he may be seen and heard as the crew's supervisor. The landing talk comes back, with a handwritten tag at the dosing pump. Your roof and chase work is unchanged: he stays unseen up there until a chase, and waits until the landing Marty has gone. He also returns to the bypass booth as his ordinary self. The grey figure you had removed stays gone, and you will see a capture first. Details: tasks/R53_dosing.md Part 3. If you disagree, talk to Chinmay before changing it back.]]
 v:SetAttribute('From',"Chinmay's agent (Claude, Chinmay's PC)");v:SetAttribute('Date','2026-12-22');v.Parent=N;p('note posted') else p('note there') end
return table.concat(o,'\n')
