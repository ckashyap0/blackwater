"""Doubled texture sets: which id stays? Reads only (Studio in Edit). Writes tasks/R65_texture_doubles.md.
Same picture in all four maps (16 x 16 fingerprint, same size) = one group. The keeper must have a pack Roblox has built."""
import re,sys,threading,collections
sys.path.insert(0,'tools/studio');import studio_bridge as sb
src=open('tools/studio/r65/same_sets.luau',encoding='utf-8').read()
pb=open('tools/studio/r55/pack_built.py',encoding='utf-8').read()
WANT=re.search(r'^WANT = .*$',pb,re.M)[0];END=re.search(r'^END = .*$',pb,re.M)[0]
import base64,json;exec(WANT);exec(END)
cut=src.index("local o={'maps '")
head=src[:cut].replace("local sets={}","local SS=game:GetService('SerializationService') local function pack(d) local s=buffer.tostring(SS:SerializeInstancesAsync({d})) local p=s:find('TexturePackContent',1,true) local id=p and s:sub(p,p+140):match('rbxassetid://(%d+)') return id and #id>9 and id or '0' end\nlocal sets={}")
head=head.replace("local n=0 for _,d in workspace.Bl","local obj={} local n=0 for _,d in workspace.Bl",1)
tail=r'''
local use={} local mvs={} for _,d in game:GetService('MaterialService'):GetDescendants() do if d:IsA('MaterialVariant') then mvs[d.Name]=d.ColorMap..'|'..d.NormalMap..'|'..d.RoughnessMap..'|'..d.MetalnessMap obj[mvs[d.Name]]=obj[mvs[d.Name]] or d end end
for _,f in workspace.BlackwaterAuthoring:GetChildren() do for i,d in f:GetDescendants() do if i%4000==0 then task.wait() end local k if d:IsA('SurfaceAppearance') then k=d.ColorMap..'|'..d.NormalMap..'|'..d.RoughnessMap..'|'..d.MetalnessMap obj[k]=d elseif d:IsA('BasePart') and d.MaterialVariant~='' and not d:FindFirstChildOfClass('SurfaceAppearance') then k=mvs[d.MaterialVariant] end
 if k and sets[k] then use[k]=use[k] or {} use[k][f.Name]=(use[k][f.Name] or 0)+1 end end end
local o={} for gi in G do local kinds={} for k,s in sets do if s.g==gi then local hit for _,x in kinds do if same(s.m[1],x[1].m[1]) and same(s.m[2],x[1].m[2]) and same(s.m[3],x[1].m[3]) then hit=x break end end if hit then hit[#hit+1]=s else kinds[#kinds+1]={s} end s.k=k end end
 for ki,x in kinds do if #x>1 then for _,s in x do local u={} for f,c in use[s.k] or {} do u[#u+1]=f..':'..c end table.sort(u) o[#o+1]=table.concat({gi..'.'..ki,(s.who:gsub('%s','_')),s.c:match('%d+'),obj[s.k] and pack(obj[s.k]) or '0',obj[s.k] and obj[s.k].ClassName=='MaterialVariant' and 'material' or 'model',#u>0 and table.concat(u,',') or '-'},' ') end end end end
return 'REFUSED '..bad..'\n'..table.concat(o,'\n')'''
b=sb.Bridge(290);sid=b.studio_id('Game')
ok,t,*_=b.tool('execute_luau',{'code':head+tail,'datamodel_type':'Edit','studio_id':sid,'timeout':280});b.close()
if not ok: raise SystemExit(t)
rows=[x.split() for x in t.splitlines() if len(x.split())==6];print(t.splitlines()[0],len(rows))
st={}
def ask(L):
    c=sb.Bridge(40);s=c.studio_id('Game')
    for p in L:
        for _ in range(3):
            a=c.tool('open_cloud_invoke',{'studio_id':s,'method':'GET','endpoint':f'/asset-delivery-api/v1/assetId/{p}{END}'})[1]
            st[p]='built' if '"location"' in a else 'NOT built' if '"code":406' in a else 'no answer'
            if st[p]!='no answer': break
    c.close()
ids=sorted({r[3] for r in rows}-{'0'});T=[threading.Thread(target=ask,args=(ids[i::5],)) for i in range(5)];[x.start() for x in T];[x.join() for x in T]
st['0']='no pack';G=collections.OrderedDict()
for r in rows: G.setdefault(r[0],[]).append(r)
n=lambda r:0 if r[5]=='-' else sum(int(x.split(':')[1]) for x in r[5].split(','))
o=['# Doubled texture sets: which one stays (25 December, read only, nothing changed)','','Made by `tools/studio/r65/pick_sets.py`. One group = same picture in all four maps. KEEP = pack built by Roblox, then most users. Colour map ids.','','| Group | Set | Example | Colour map | Pack | Kind | Users |','|---|---|---|---|---|---|---|'];go=0;stuck=0
for g,L in G.items():
    L.sort(key=lambda r:(st[r[3]]!='built',-n(r)))
    k=st[L[0][3]]=='built';stuck+=not k
    for i,r in enumerate(L):
        go+=k and i>0
        o.append(f"| {g} | {'**KEEP**' if k and i==0 else 'goes' if k else 'none built: leave'} | {r[1]} | {r[2]} | {st[r[3]]} | {r[4]} | {r[5]} |")
o[2]+=f' {len(G)} groups, {go} sets can go, {stuck} groups without a built pack stay as they are.'
open('tasks/R65_texture_doubles.md','w',encoding='utf-8').write('\n'.join(o)+'\n');print(o[2]);print(collections.Counter(st[r[3]] for r in rows))
