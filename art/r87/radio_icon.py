# Our own drawing: the works' wall radio, for the dialogue box (no brand, no text).
from PIL import Image, ImageDraw, ImageFilter
import random
S=1024; im=Image.new('RGB',(S,S),(24,27,28)); d=ImageDraw.Draw(im)
for y in range(S):
    k=1-abs(y-430)/900; d.line([(0,y),(S,y)],fill=tuple(int(c*k) for c in (38,42,42)))
def rr(b,r,f,o=None,w=0): d.rounded_rectangle(b,r,fill=f,outline=o,width=w)
d.line([(730,330),(800,90)],fill=(120,124,120),width=16); d.ellipse([782,72,818,108],fill=(150,152,146))
rr([150,300,874,850],52,(18,20,20)); rr([160,300,864,836],48,(96,104,98)); rr([178,318,846,818],38,(74,82,77))
rr([214,362,560,774],24,(26,29,28))
for i in range(11):
    y=388+i*34; rr([240,y,534,y+14],7,(104,110,104))
rr([606,362,812,470],14,(20,20,18)); rr([616,372,802,460],10,(196,158,92))
for i in range(9): d.line([(634+i*19,430),(634+i*19,450 if i%2 else 412)],fill=(66,50,26),width=4)
d.line([(700,378),(700,456)],fill=(150,40,30),width=6)
for cx,cy,r in ((664,570,48),(764,570,36)):
    d.ellipse([cx-r-6,cy-r-2,cx+r+6,cy+r+10],fill=(28,31,30)); d.ellipse([cx-r,cy-r,cx+r,cy+r],fill=(126,130,122)); d.line([(cx,cy),(cx+int(r*.5),cy-int(r*.7))],fill=(30,32,30),width=9)
d.ellipse([684,680,734,730],fill=(60,20,16)); d.ellipse([692,688,726,722],fill=(206,66,46))
g=Image.new('RGB',(S,S)); ImageDraw.Draw(g).ellipse([660,656,758,754],fill=(90,24,16)); g=g.filter(ImageFilter.GaussianBlur(26))
from PIL import ImageChops
im=ImageChops.add(im,g); px=im.load(); random.seed(4)
for _ in range(90000):
    x,y=random.randrange(S),random.randrange(S); n=random.randint(-9,9); px[x,y]=tuple(max(0,min(255,c+n)) for c in px[x,y])
im.resize((512,512),Image.LANCZOS).save('/mnt/user-data/outputs/f3push/bw_radio_icon.png')
