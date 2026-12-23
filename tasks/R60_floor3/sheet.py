"""python sheet.py <outprefix> <cols> <cellw> <perSheet> <img...>: labelled contact sheets"""
import sys, os
from PIL import Image, ImageDraw, ImageFont
out,c,w,n=sys.argv[1],int(sys.argv[2]),int(sys.argv[3]),int(sys.argv[4]); F=sys.argv[5:]; font=ImageFont.truetype("arial.ttf",max(12,w//30))
for s in range(0,len(F),n):
    L=F[s:s+n]; im=[Image.open(f).convert("RGB") for f in L]; h=int(w*im[0].height/im[0].width); rows=-(-len(L)//c); S=Image.new("RGB",(c*w,rows*h))
    for i,(f,g) in enumerate(zip(L,im)):
        x,y=i%c*w,i//c*h; S.paste(g.resize((w,h)),(x,y)); d=ImageDraw.Draw(S); t=os.path.basename(f)[:-4]; d.rectangle((x,y,x+d.textlength(t,font)+8,y+w//24+4),fill=(0,0,0)); d.text((x+4,y+2),t,fill=(255,230,120),font=font)
    S.save(f"{out}_{s//n+1:02d}.jpg",quality=80); print(f"{out}_{s//n+1:02d}.jpg",len(L))
