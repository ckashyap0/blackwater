import sys
from PIL import Image, ImageDraw, ImageFont
S,R,T=sys.argv[1:4]; F=ImageFont.truetype('arial.ttf',20)
def sheet(out,items,w,cols):
    ims=[]
    for lab,f in items:
        im=Image.open(f).convert('RGB'); im=im.resize((w,int(im.height*w/im.width)),Image.LANCZOS); d=ImageDraw.Draw(im); d.rectangle((0,0,14+F.getlength(lab),30),fill=(0,0,0)); d.text((7,4),lab,font=F,fill=(240,240,240)); ims.append(im)
    h=max(i.height for i in ims); W=Image.new('RGB',(cols*(w+6)-6,-(-len(ims)//cols)*(h+6)-6),(60,60,60))
    for i,im in enumerate(ims): W.paste(im,((i%cols)*(w+6),(i//cols)*(h+6)))
    W.save(T+'/'+out,quality=90); print(out,W.size)
c=R+'/r2c/'; p=c+'parked_'
sheet('car2_drive.jpg',[('Round 1, gate drive',S+'/old_10.jpg'),('Round 2, gate drive',S+'/g_10.2.jpg'),('Round 1, under the street lamp',S+'/old_11.jpg'),('Round 2, under the street lamp',S+'/g_11.jpg')],900,2)
sheet('car2_barrier.jpg',[('Round 1, barrier',S+'/old_bar.jpg'),('Round 2, barrier',S+'/new_bar.jpg'),('Round 2, from in front',c+'stop_nose_far.jpg'),('Round 2, rear',c+'stop_rear34.jpg')],900,2)
sheet('car2_eight_sides.jpg',[(n,p+f+'.jpg') for n,f in (('Front','t1_front'),('Front right','t2_front_right'),('Right','t3_right'),('Rear right','t4_rear_right'),('Rear','t5_rear'),('Rear left','t6_rear_left'),('Left','t7_left'),('Front left','t8_front_left'),('Front, low','t9_front_low'),('Rear, low','t10_rear_low'),('Headlamp, no torch','l1_head_close'),('Glass, real torch, 3 studs','g2_screen3'))],640,3)
d=R+'/r2d/stop_'
sheet('car2_parked_cars.jpg',[('Parked cars, black glass',d+'p1.jpg'),('',d+'p3.jpg'),('',d+'p7.jpg'),('',d+'q2.jpg')],760,2)
