"""Picture of a mesh's front (seen from local -Z) with no Studio view: rays against an EditableMesh, colours from the local PNG.
python tools/studio/r59/mesh_view.py <out.png>"""
import os, sys, json
sys.path.insert(0, os.path.join(os.path.dirname(__file__), ".."))
from studio_bridge import Bridge
from PIL import Image
A = "C:/Users/chinm/Downloads/BlackWaterModels/BW3/r53_art/"
PARTS = [("F3PumpTag", A + "r53_tag_v3/F3PumpTag_Color.png"), ("F3LureSwitch", A + "r53_lure_v2/F3_Lure_Color.png"), ("F3LureSwitch_Lever", A + "r53_lure_v2/F3_Lure_Color.png")]
N = 120
LUA = """local AS=game:GetService('AssetService') local p=game.ServerStorage.R59_Kits['%s']
local em=AS:CreateEditableMeshAsync(p.MeshContent) local mn,mx=Vector3.one*1e9,-Vector3.one*1e9
for _,v in em:GetVertices() do local q=em:GetPosition(v) mn=mn:Min(q) mx=mx:Max(q) end
local o={} local N=%d for r=%d,%d do for c=0,N-1 do
local x=mx.X-(c+.5)/N*(mx.X-mn.X) local y=mx.Y-(r+.5)/N*(mx.Y-mn.Y) local L=mx.Z-mn.Z
local f,pt,b=em:RaycastLocal(Vector3.new(x,y,mn.Z-L),Vector3.new(0,0,3*L))
if f then local u=em:GetFaceUVs(f) local a,bb,cc=em:GetUV(u[1]),em:GetUV(u[2]),em:GetUV(u[3]) local w=a*b.X+bb*b.Y+cc*b.Z table.insert(o,string.format('%%d,%%d,%%d',w.X*4095,w.Y*4095,(pt.Z-mn.Z)/L*99)) else table.insert(o,'') end end if r%%10==0 then task.wait() end end return 'OK'..table.concat(o,';')"""
b = Bridge(); sid = b.studio_id("Game"); sheet = Image.new("RGB", (3 * 480, 480), (255, 0, 255))
for i, (n, png) in enumerate(PARTS):
    tex = Image.open(png).convert("RGB"); W, H = tex.size; im = Image.new("RGB", (N, N), (255, 0, 255))
    for r0 in range(0, N, 30):
        ok, t, _ = b.tool("execute_luau", {"studio_id": sid, "datamodel_type": "Edit", "code": LUA % (n, N, r0, r0 + 29)})
        t = t.strip()
        if not t.startswith("OK"): print(n, t[:400]); break
        for k, s in enumerate(t[2:].split(";")):
            if s:
                u, v, d = map(int, s.split(",")); c = tex.getpixel((min(W - 1, int(u / 4095 * W) % W), min(H - 1, int(v / 4095 * H) % H)))
                f = 1 - d / 99 * .5; im.putpixel((k % N, r0 + k // N), tuple(int(x * f) for x in c))
    sheet.paste(im.resize((480, 480), Image.NEAREST), (i * 480, 0))
sheet.save(sys.argv[1]); b.close(); print("saved")
