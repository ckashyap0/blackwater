# sheet.py out.jpg tag spot,spot : before (left) and after (right)
import sys;from PIL import Image,ImageDraw,ImageFont
out,tag,sp=sys.argv[1:4];sp=sp.split(',');W,H=800,582
im=Image.new('RGB',(W*2,H*len(sp)));d=ImageDraw.Draw(im);f=ImageFont.truetype('arial.ttf',24)
for r,s in enumerate(sp):
    for c,k in enumerate(('before','after')):
        im.paste(Image.open('tasks/r61_pictures/%s_%s_%s.jpg'%(tag,s,k)).convert('RGB').resize((W,H)),(c*W,r*H));d.text((c*W+12,r*H+10),k.capitalize()+': '+s,fill=(255,255,255),font=f)
im.save(out,quality=88)
