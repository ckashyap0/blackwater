import sys
sys.path.insert(0,"tools/studio")
from studio_bridge import Bridge
from PIL import Image, ImageDraw
out=sys.argv[1]; b=Bridge(60); sid=b.studio_id("Game")
def lua(c):
    r=b.tool("execute_luau",{"studio_id":sid,"datamodel_type":"Client","code":c}); return r[1] if isinstance(r,tuple) else r
Y='local y=workspace.Runtime:FindFirstChild("SurfaceYard",true) '
print(lua(Y+'for _,d in y:GetDescendants() do if d:IsA("BasePart") and d:GetAttribute("R65M") then d.Material=Enum.Material[d:GetAttribute("R65M")] d.Color=d:GetAttribute("R65C") d:SetAttribute("R65M",nil) end end task.wait(.2) return "colours back"'))
modes=[("as it is","return 1"),
("floor overlay off",Y+'for _,t in y:FindFirstChild("ShaftHallFloor",true):GetChildren() do if t:IsA("Texture") then t.LocalTransparencyModifier=1 end end return 1'),
("all hall overlays off",Y+'for _,g in {"15_ShaftHall","02_ShaftHeadHouse"} do for _,t in y[g]:GetDescendants() do if t:IsA("Texture") or t:IsA("Decal") then t.LocalTransparencyModifier=1 end end end return 1')]
views=[("far",(1.5,25,-74),(1.5,25.8,-10)),("near",(1.5,25,-46),(1.5,25.6,-10))]
rows=[]
for m,c in modes:
    lua(c); row=[]
    for v,p,a in views:
        lua(f'workspace:SetAttribute("R65Cam",CFrame.lookAt(Vector3.new{p},Vector3.new{a})) task.wait(.45) return 1')
        r=b.tool("screen_capture",{"studio_id":sid,"capture_id":"t","datamodel_type":"Client"},30)
        f=f"{out}/tex_{m.replace(' ','_')}_{v}.jpg"; open(f,"wb").write(r[2][0][1]); row.append((f"{m}, {v}",Image.open(f).convert("RGB")))
    rows.append(row)
lua(Y+'for _,t in y:GetDescendants() do if (t:IsA("Texture") or t:IsA("Decal")) and t.LocalTransparencyModifier==1 then t.LocalTransparencyModifier=0 end end return 1')
b.close()
w,h=720,523; S=Image.new("RGB",(w*3,h*2))
for i,row in enumerate(rows):
    for j,(n,im) in enumerate(row):
        t=im.resize((w,h)).point(lambda v:min(255,int(v*1.6))); ImageDraw.Draw(t).text((8,8),n,fill=(255,255,0)); S.paste(t,(i*w,j*h))
S.save(f"{out}/tex_sheet.jpg",quality=88)
