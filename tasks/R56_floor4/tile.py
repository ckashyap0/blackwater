"""python tile.py dir outprefix cols rows w : contact sheets with file names"""
import glob, os, sys
from PIL import Image, ImageDraw
d, pre, C, R, W = sys.argv[1], sys.argv[2], *map(int, sys.argv[3:6])
fs = sorted(glob.glob(os.path.join(d, "*.jpg"))); H = W * 3 // 4
for i in range(0, len(fs), C * R):
    S = Image.new("RGB", (C * W, R * (H + 16)))
    dr = ImageDraw.Draw(S)
    for j, f in enumerate(fs[i:i + C * R]):
        g = Image.open(f); g.thumbnail((W, H)); x, y = j % C * W, j // C * (H + 16)
        S.paste(g, (x, y + 16)); dr.text((x + 3, y + 2), os.path.basename(f)[:-4], fill=(255, 255, 0))
    S.save(f"{pre}{i // (C * R) + 1:02d}.jpg", quality=80)
print(len(fs))
