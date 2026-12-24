"""python tools/studio/r60look/pair.py <out.jpg> <width> <name[:label]>... : two or more pictures of art/hq/out/r60look in columns of two"""
import pathlib, sys
from PIL import Image, ImageDraw, ImageFont
D = pathlib.Path(__file__).resolve().parents[3] / 'art/hq/out/r60look'
out, w, items = sys.argv[1], int(sys.argv[2]), sys.argv[3:]
f = ImageFont.truetype('arial.ttf', max(14, w // 34)); ims = []
for it in items:
    n, _, label = it.partition(':'); im = Image.open(D / (n + '.jpg')).convert('RGB'); im = im.resize((w, im.height * w // im.width)); d = ImageDraw.Draw(im); label = label or n
    b = d.textbbox((8, 6), label, font=f); d.rectangle((0, 0, b[2] + 8, b[3] + 6), fill=(12, 12, 12)); d.text((8, 6), label, font=f, fill=(240, 240, 235)); ims.append(im)
h = max(i.height for i in ims); S = Image.new('RGB', (2 * w + 6, ((len(ims) + 1) // 2) * (h + 6) - 6), (30, 30, 30))
for k, im in enumerate(ims): S.paste(im, (k % 2 * (w + 6), k // 2 * (h + 6)))
S.save(out, quality=88)
