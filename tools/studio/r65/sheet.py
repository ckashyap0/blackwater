"""python tools/studio/r65/sheet.py <out.jpg> <columns> <cell width> label=path ...   labelled picture sheet"""
import sys
from PIL import Image, ImageDraw, ImageFont
out, cols, w = sys.argv[1], int(sys.argv[2]), int(sys.argv[3])
items = [a.split("=", 1) for a in sys.argv[4:]]
ims = [Image.open(p).convert("RGB") for _, p in items]
h = int(w * ims[0].height / ims[0].width)
rows = -(-len(ims) // cols)
S = Image.new("RGB", (w * cols, (h + 22) * rows), (24, 24, 24))
d = ImageDraw.Draw(S)
f = ImageFont.truetype("arial.ttf", 15)
for i, ((t, _), im) in enumerate(zip(items, ims)):
    x, y = i % cols * w, i // cols * (h + 22)
    im.thumbnail((w - 4, h)); S.paste(im, (x + (w - im.width) // 2, y + 22))
    d.text((x + 5, y + 3), t, font=f, fill=(235, 235, 235))
S.save(out, quality=86)
