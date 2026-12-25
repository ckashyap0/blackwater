"""Joins the pictures of car_pictures.py: python tools/studio/r65/join_car_pictures.py PICTURES OUT.jpg [ZOOM.jpg x y size]   (ZOOM: a square of the headlamp picture, three times larger)"""
import sys
from PIL import Image, ImageDraw, ImageFont

D, out = sys.argv[1].rstrip('/') + '/', sys.argv[2]
W, H = 960, 720
font = ImageFont.truetype('arial.ttf', 26)
sheet = Image.new('RGB', (2 * W + 10, 2 * H + 90), (20, 20, 20))
draw = ImageDraw.Draw(sheet)
for r, (key, text) in enumerate((('bumper_corner', 'front bumper corner'), ('headlamp', 'headlamp opening'))):
    for c, (tag, note) in enumerate((('old', 'as in the game now'), ('new', 'new, not in the game'))):
        x, y = c * (W + 10), r * (H + 50)
        draw.text((x + 12, y + 6), f'{text}, {note} (Blender)', fill=(230, 230, 230), font=font)
        sheet.paste(Image.open(D + f'{tag}_{key}.png').convert('RGB'), (x, y + 40))
sheet.save(out, quality=90)
if len(sys.argv) > 3:
    x, y, s = map(int, sys.argv[4:7])
    z = Image.new('RGB', (6 * s + 10, 3 * s))
    for c, tag in enumerate(('old', 'new')):
        z.paste(Image.open(D + f'{tag}_headlamp.png').convert('RGB').crop((x, y, x + s, y + s)).resize((3 * s, 3 * s), 3), (c * (3 * s + 10), 0))
    z.save(sys.argv[3], quality=92)
