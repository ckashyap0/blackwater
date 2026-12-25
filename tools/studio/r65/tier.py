import sys,time
sys.path.insert(0,"tools/studio")
from studio_bridge import Bridge
from PIL import Image, ImageDraw, ImageStat
out=sys.argv[1]; b=Bridge(60); sid=b.studio_id("Game")
def lua(c):
    r=b.tool("execute_luau",{"studio_id":sid,"datamodel_type":"Client","code":c}); return r[1] if isinstance(r,tuple) else r
lua('''local RS=game:GetService("RunService") pcall(function()RS:UnbindFromRenderStep("R65AB")end)
RS:BindToRenderStep("R65AB",Enum.RenderPriority.Last.Value+55,function() workspace.CurrentCamera.CFrame=workspace:GetAttribute("R65Cam") end) return 1''')
V={"near":((1.5,25,-46),(1.5,25.6,-10)),"far":((1.5,25,-74),(1.5,25.8,-10))}
seq=[("near",3),("near",1),("near",3),("far",3),("far",1),("near",1),("near",3),("far",1)]
W=[]
for v,t in seq:
    c,a=V[v]
    st=lua(f'''workspace:SetAttribute("R65Cam",CFrame.lookAt(Vector3.new{c},Vector3.new{a})) workspace:SetAttribute("BWForceTier",{t}) task.wait(2.6)
local y=workspace.Runtime:FindFirstChild("SurfaceYard",true) local s={{}} for _,d in y["15_ShaftHall"]:GetDescendants() do if d:IsA("Light") then s[#s+1]=d.Shadows and "S" or "-" end end
local n=0 for _,d in y:GetDescendants() do if d:IsA("Light") and d.Shadows then n+=1 end end return table.concat(s).." all "..n''')
    r=b.tool("screen_capture",{"studio_id":sid,"capture_id":"p","datamodel_type":"Client"},30)
    f=f"{out}/tier_{len(W)}.jpg"; open(f,"wb").write(r[2][0][1]); im=Image.open(f).convert("RGB"); w,hh=im.size
    wall=ImageStat.Stat(im.convert("L").crop((int(w*.2),int(hh*.3),int(w*.36),int(hh*.55)))).mean[0]
    n=f"{v} tier {t} {st}"; print(n,"wall %.1f"%wall); W.append((n,im))
lua('workspace:SetAttribute("BWForceTier",nil) return 1'); b.close()
w,h=540,393; S=Image.new("RGB",(w*4,h*2))
for i,(n,im) in enumerate(W):
    t=im.resize((w,h)).point(lambda v:min(255,int(v*1.6))); ImageDraw.Draw(t).text((8,8),n,fill=(255,255,0)); S.paste(t,((i%4)*w,(i//4)*h))
S.save(f"{out}/tier_sheet.jpg",quality=88)
