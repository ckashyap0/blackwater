"""One sheet from a kit's gate 2 pictures: python art/hq/looks/rough_sheet.py <delivery folder> <out.jpg>"""
import glob, os, sys
from PIL import Image
names = sorted({os.path.basename(f)[:-6] for f in glob.glob(sys.argv[1] + '/previews/*_[012].png')}); s = 400
W = Image.new('RGB', (len(names) * s, 3 * s))
for i, n in enumerate(names):
    for k in range(3): W.paste(Image.open('%s/previews/%s_%d.png' % (sys.argv[1], n, k)).convert('RGB').resize((s, s)), (i * s, k * s))
W.save(sys.argv[2], quality=88)
