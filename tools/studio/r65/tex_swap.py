"""Doubled texture sets of one floor to one id each (tasks/R65_texture_doubles.md).  tex_swap.py list | swap | undo [Level5 | Level4 | Level3]
Without a floor: the yard. Retired old models (invisible, with the mark F5C_OldT, ShopAlpha or R46Collider) are left out.
list reads only and compares the pictures again at 64 x 64. swap needs the Studio turn: a copy of the keeper's own
SurfaceAppearance goes on (its built pack comes along), colour and the other settings stay the part's own. Old map ids:
attribute R65TexWas on the part. The old SurfaceAppearance itself: ServerStorage.BackupR65.<Yard or floor>TexDoubles, undo puts it back."""
import re,sys,collections
sys.path.insert(0,'tools/studio');import studio_bridge as sb
mode=sys.argv[1];floor=sys.argv[2] if len(sys.argv)>2 else 'SurfaceYard';folder=floor.replace('SurfaceYard','Yard')+'TexDoubles';G=collections.OrderedDict()
for l in open('tasks/R65_texture_doubles.md',encoding='utf-8'):
    c=[x.strip() for x in l.split('|')]
    if len(c)>8 and re.match(r'\d+\.\d+$',c[1]): G.setdefault(c[1],[]).append((c[2],c[4],c[5],c[6]))
rows=[]
for g,L in G.items():
    k=[x for x in L if 'KEEP' in x[0]]
    if k: rows+=['{"%s","%s","%s","%s"}'%(g,k[0][1],x[1],x[3]) for x in L if x[0]=='goes']
code=r'''
local MODE='@M' local R={@R}
local Y=workspace.BlackwaterAuthoring['@F']
local function gone(p) return p:IsA('BasePart') and p.Transparency>=1 and (p:GetAttribute('F5C_OldT')~=nil or p:GetAttribute('ShopAlpha')~=nil or p:GetAttribute('R46Collider')~=nil) end local SS=game:GetService('ServerStorage')
local B=SS:FindFirstChild('BackupR65') local F=B and B:FindFirstChild('@B')
local MAPS={'ColorMap','NormalMap','RoughnessMap','MetalnessMap'}
if MODE=='undo' then local n,bad=0,0 for _,v in F and F:GetChildren() or {} do local p=v.Value local old=v:FindFirstChildOfClass('SurfaceAppearance') if p and old then local now=p:FindFirstChildOfClass('SurfaceAppearance') if now then now:Destroy() end old:Clone().Parent=p p:SetAttribute('R65TexWas',nil) n+=1 v:Destroy() else bad+=1 end end return 'put back '..n..', failed '..bad end
local SA,yard,mvs={}, {}, {}
for i,d in workspace.BlackwaterAuthoring:GetDescendants() do if i%4000==0 then task.wait() end if d:IsA('SurfaceAppearance') then local id=d.ColorMap:match('%d+$') if id then SA[id]=SA[id] or d if d:IsDescendantOf(Y) and not gone(d.Parent) then yard[id]=yard[id] or {} table.insert(yard[id],d) end end end end
for _,d in game:GetService('MaterialService'):GetDescendants() do if d:IsA('MaterialVariant') then mvs[d.Name]=d.ColorMap:match('%d+$') end end
local byMat={} for _,d in Y:GetDescendants() do if d:IsA('BasePart') and not gone(d) and d.MaterialVariant~='' and not d:FindFirstChildOfClass('SurfaceAppearance') then local id=mvs[d.MaterialVariant] if id then byMat[id]=(byMat[id] or 0)+1 end end end
local AS=game:GetService('AssetService') local fp={}
local function px(id) if id=='' then return nil end if not fp[id] then local im=AS:CreateEditableImageAsync(Content.fromUri(id)) local s=AS:CreateEditableImage({Size=Vector2.new(64,64)}) s:DrawImageTransformed(Vector2.new(32,32),Vector2.new(64/im.Size.X,64/im.Size.Y),0,im) fp[id]={im.Size,s:ReadPixelsBuffer(Vector2.zero,s.Size)} im:Destroy() s:Destroy() end return fp[id] end
local function diff(a,b) if a==b then return 0 end local x,y=px(a),px(b) if not x or not y or x[1]~=y[1] then return 999 end local m=0 for i=0,64*64*4-1 do if i%4~=3 then m=math.max(m,math.abs(buffer.readu8(x[2],i)-buffer.readu8(y[2],i))) end end return m end
local o,groups={}, {} local total=0
-- how many copies of a group the yard itself holds: with one there is nothing to win
local own={} for _,r in R do local t=own[r[1]] or {} own[r[1]]=t for _,id in {r[2],r[3]} do if yard[id] or byMat[id] then t[id]=true end end end
local function copies(g) local n=0 for _ in own[g] do n+=1 end return n end
for _,r in R do local g,keep,old=r[1],r[2],r[3] local L=yard[old] local k=SA[keep]
 groups[g]=groups[g] or {} if yard[keep] or byMat[keep] then groups[g][keep]=true end
 if byMat[old] then groups[g][old]=true o[#o+1]=g..' '..old..' worn as a MATERIAL by '..byMat[old]..' parts: left' end
 if L then groups[g][old]=true
  if copies(g)<2 then o[#o+1]=g..' '..old..' only copy on this floor: left' elseif not k then o[#o+1]=g..' '..old..' keeper is only a material: left' else
   local w=0 for _,m in MAPS do w=math.max(w,diff(k[m],L[1][m])) end
   local alpha=0 for _,d in L do if d.AlphaMode~=k.AlphaMode then alpha+=1 end end
   local mixed=0 for _,d in L do for _,m in MAPS do if d[m]~=L[1][m] then mixed+=1 break end end end
   o[#o+1]=('%s %s -> %s: %d parts, e.g. %s, biggest pixel difference %d, other alpha mode %d, other maps %d%s'):format(g,old,keep,#L,L[1].Parent.Name,w,alpha,mixed,yard[keep] and '' or ', keeper not on this floor yet')
   if MODE=='swap' and w<=6 and alpha==0 and mixed==0 then
    if not B then B=Instance.new('Folder') B.Name='BackupR65' B.Parent=SS end if not F then F=Instance.new('Folder') F.Name='@B' F:SetAttribute('BackupOf',Y:GetFullName()) F.Parent=B end
    for _,d in L do local p=d.Parent local v=Instance.new('ObjectValue') v.Name=p.Name v.Value=p local n=k:Clone() n.Name=d.Name n.Color=d.Color
     pcall(function() n.EmissiveStrength=d.EmissiveStrength n.EmissiveTint=d.EmissiveTint n.EmissiveMaskContent=d.EmissiveMaskContent end)
     for a in n:GetAttributes() do n:SetAttribute(a,nil) end for a,x in d:GetAttributes() do n:SetAttribute(a,x) end
     for _,t in n:GetTags() do n:RemoveTag(t) end for _,t in d:GetTags() do n:AddTag(t) end
     p:SetAttribute('R65TexWas',table.concat({d.ColorMap,d.NormalMap,d.RoughnessMap,d.MetalnessMap},'|')) d.Parent=v v.Parent=F n.Parent=p total+=1 end end end end end
local before,after,mb=0,0,0 for g,t in groups do local n=0 for id in t do n+=1 end before+=n after+=math.min(n,1) if n>1 then o[#o+1]='floor holds '..n..' copies of group '..g end end
return table.concat(o,'\n')..('\ncopies %d, needed %d; changed %d parts'):format(before,after,total)'''.replace('@M',mode).replace('@F',floor).replace('@B',folder).replace('@R',','.join(rows))
b=sb.Bridge(290);r=b.tool('execute_luau',{'code':code,'datamodel_type':'Edit','studio_id':b.studio_id('Game'),'timeout':280});print(r[1]);b.close()
