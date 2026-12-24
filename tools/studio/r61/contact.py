# contact.py out.jpg cols w a.jpg b.jpg ... : contact sheet from tasks/r61_pictures
import sys;from PIL import Image,ImageDraw
o,c,w=sys.argv[1],int(sys.argv[2]),int(sys.argv[3]);n=sys.argv[4:];P='tasks/r61_pictures/'
I=[Image.open(P+x).convert('RGB') for x in n];h=round(w*I[0].height/I[0].width);S=Image.new('RGB',(w*c,h*((len(n)+c-1)//c)))
for i,x in enumerate(I):S.paste(x.resize((w,h)),(i%c*w,i//c*h));ImageDraw.Draw(S).text((i%c*w+6,i//c*h+4),n[i],fill='yellow')
S.save(o,quality=85)
