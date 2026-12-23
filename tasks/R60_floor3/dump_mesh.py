"""R60, Edit, reads only: every distinct visible mesh of Floor 3 -> meshes/<id>.npz (pos, uv per corner, faces, source size) and maps -> maps/<id>.png (512 px).
python tasks/R60_floor3/dump_mesh.py <dir> mesh|maps"""
import base64, json, os, sys, time
import numpy as np
from PIL import Image
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "tools", "studio"))
from studio_bridge import Bridge
D = sys.argv[1]; b = Bridge(timeout=110); sid = b.studio_id("Game"); t0 = time.time()
R = [json.loads(l) for l in open(D + "/parts.jsonl", encoding="utf-8")]
def run(c):
    global b, sid
    for k in range(3):
        try:
            ok, t, _ = b.tool("execute_luau", {"code": c, "datamodel_type": "Edit", "studio_id": sid})
            return ok, t.strip().strip('"')
        except Exception as e:
            print("reconnect", repr(e)[:80], flush=True)
            try: b.close()
            except Exception: pass
            time.sleep(3); b = Bridge(timeout=60); sid = b.studio_id("Game")
    return False, "gave up"
MESH = r"""
local AS=game:GetService('AssetService') local E=game:GetService('EncodingService')
local em=AS:CreateEditableMeshAsync(Content.fromUri('rbxassetid://%s'),{FixedSize=true})
local vs,fs=em:GetVertices(),em:GetFaces() local idx={} for i,v in vs do idx[v]=i-1 end
local buf=buffer.create(#vs*12+#fs*36) local o=0
for _,v in vs do local p=em:GetPosition(v) buffer.writef32(buf,o,p.X) buffer.writef32(buf,o+4,p.Y) buffer.writef32(buf,o+8,p.Z) o+=12 end
for _,f in fs do local q=em:GetFaceVertices(f) for k=1,3 do buffer.writeu32(buf,o,idx[q[k]]) o+=4 end
 local u=em:GetFaceUVs(f) for k=1,3 do local w=u and u[k] and em:GetUV(u[k]) or Vector2.zero buffer.writef32(buf,o,w.X) buffer.writef32(buf,o+4,w.Y) o+=8 end end
em:Destroy() local z=E:CompressBuffer(buf,Enum.CompressionAlgorithm.Zstd,9) local s=buffer.tostring(E:Base64Encode(z))
local n=%d return #vs..'|'..#fs..'|'..#s..'|'..s:sub(n,n+94999)"""
IMG = r"""
local AS=game:GetService('AssetService') local E=game:GetService('EncodingService')
local im=AS:CreateEditableImageAsync(Content.fromUri('rbxassetid://%s')) local W,H=im.Size.X,im.Size.Y local N=math.min(512,W)
local px=im:ReadPixelsBuffer(Vector2.zero,im.Size) local out=buffer.create(N*N*4) local st=W/N
for y=0,N-1 do for x=0,N-1 do buffer.writeu32(out,(y*N+x)*4,buffer.readu32(px,(math.floor(y*H/N)*W+math.floor(x*st))*4)) end end im:Destroy()
local z=E:CompressBuffer(out,Enum.CompressionAlgorithm.Zstd,9) local s=buffer.tostring(E:Base64Encode(z)) local n=%d
return N..'|'..W..'|'..#s..'|'..s:sub(n,n+94999)"""
from compression import zstd
def pull(code, i):
    s = ""; head = None
    while True:
        ok, t = run(code % (i, len(s) + 1))
        if not ok: return None, t[:160]
        a, c, n, d = t.split("|", 3); head = (int(a), int(c)); s += d
        if len(s) >= int(n) or not d: return head, zstd.decompress(base64.b64decode(s))
if sys.argv[2] == "mesh":
    os.makedirs(D + "/meshes", exist_ok=True); ids = sorted({r["m"] for r in R if r["t"] == "P" and r.get("m")}); bad = []
    for k, i in enumerate(ids):
        p = D + "/meshes/%s.npz" % i
        if os.path.exists(p): continue
        try: h, d = pull(MESH, i)
        except Exception as e: h, d = None, repr(e)[:160]
        if not h: bad.append((i, d)); print("BAD", i, d, flush=True); continue
        nv, nf = h; pos = np.frombuffer(d, "<f4", nv * 3).reshape(-1, 3)
        rec = np.frombuffer(d, np.dtype([("f", "<u4", 3), ("uv", "<f4", 6)]), nf, nv * 12)
        np.savez_compressed(p, pos=pos, f=rec["f"], uv=rec["uv"].reshape(-1, 3, 2))
        if k % 60 == 0: print(k, len(ids), round(time.time() - t0), flush=True)
    print("done", len(ids), "bad", len(bad), round(time.time() - t0))
else:
    os.makedirs(D + "/maps", exist_ok=True); ids = {r[k] for r in R for k in ("sac", "san", "sar", "tx") if r["t"] in "PD" and r.get(k)}
    ok, t = run("local H=game:GetService('HttpService') local o={} local function id(s) return s and tostring(s):match('%d%d%d%d+') end for _,v in game:GetService('MaterialService'):GetDescendants() do if v:IsA('MaterialVariant') then table.insert(o,{n=v.Name,base=v.BaseMaterial.Name,s=v.StudsPerTile,c=id(v.ColorMap),nm=id(v.NormalMap),r=id(v.RoughnessMap),pat=v.MaterialPattern.Name}) end end return H:JSONEncode(o)")
    var = json.loads(t); json.dump(var, open(D + "/variants.json", "w")); use = {r.get("mv") for r in R}
    ids |= {v[k] for v in var if v["n"] in use for k in ("c", "nm", "r") if v.get(k)}; sizes = {}
    for k, i in enumerate(sorted(ids)):
        p = D + "/maps/%s.png" % i
        if os.path.exists(p): continue
        try: h, d = pull(IMG, i)
        except Exception as e: h, d = None, repr(e)[:160]
        if not h: print("BAD", i, d, flush=True); continue
        sizes[i] = h[1]; Image.frombytes("RGBA", (h[0], h[0]), d).save(p)
        if k % 15 == 0: print(k, len(ids), round(time.time() - t0), flush=True)
    json.dump(sizes, open(D + "/map_sizes.json", "w")); print("done maps", len(ids), round(time.time() - t0))
b.close()
