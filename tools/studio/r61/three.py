# three.py <tag> : old | first version | new, from hall_before_after.jpg and the new shots
import sys;from PIL import Image,ImageDraw,ImageFont,ImageStat
T=sys.argv[1];P='tasks/r61_pictures/';f=ImageFont.truetype('arial.ttf',26);W,H=900,655
o=Image.open(P+'hall_before_after.jpg');R=[(T+'_door','entrance (Marty placed for the picture)'),(T+'_south','south end'),(T+'_mezz','mezzanine'),(T+'w_filter','Filter 4 with black water'),(T+'b_filter','blackout')]
im=Image.new('RGB',(W*3,H*5));d=ImageDraw.Draw(im)
for r,(n,t) in enumerate(R):
    new=Image.open(P+n+'_after.jpg').convert('RGB').resize((W,H))
    a=[o.crop((c*W,r*H,(c+1)*W,(r+1)*H)) for c in (0,1)]+[new]
    print(t,[[round(v) for v in ImageStat.Stat(x.crop((0,60,W,H))).mean] for x in a])
    for c,x in enumerate(a):im.paste(x,(c*W,r*H))
    d.rectangle((2*W,r*H,2*W+640,r*H+50),fill=(0,0,0))
    d.text((2*W+14,r*H+12),'New version: '+t,fill='white',font=f)
    d.rectangle((W,r*H,W+760,r*H+50),fill=(0,0,0));d.text((W+14,r*H+12),'First version: '+t,fill='white',font=f)
im.save(P+'hall_three.jpg',quality=88)
