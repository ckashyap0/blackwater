"""Print length and djb2 hash of scripts at a git ref (or WORK), normalised like the Studio probe.
usage: python tasks/R53_hash.py REF [path...]"""
import subprocess, sys
ref = sys.argv[1]
paths = sys.argv[2:] or [p for p in subprocess.check_output(["git","diff","--name-only","f23c372","e7df1a8","--","places"],text=True).split()] + ["places/game/src/ReplicatedStorage/Game/Shared/Utilities/F3Beats/Hats.luau"]
for p in paths:
    b = open(p,"rb").read() if ref=="WORK" else subprocess.check_output(["git","show",ref+":"+p])
    b = b.replace(b"\r\n",b"\n").rstrip(b"\n"); h = 5381
    for c in b: h = (h*33+c) % 4294967296
    print(p.split("/")[-1].split(".")[0], len(b), "%08x"%h)
