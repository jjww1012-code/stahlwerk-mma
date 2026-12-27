import sys
from PIL import Image,ImageDraw
out=sys.argv[1];F=sys.argv[2:];W,H=640,500
im=Image.new('RGB',(W*3,H*((len(F)+2)//3)))
for i,f in enumerate(F):
    a=Image.open(f).convert('RGB');a.thumbnail((W,H));x,y=i%3*W,i//3*H;im.paste(a,(x,y));ImageDraw.Draw(im).text((x+4,y+4),f.split('/')[-1][:80],fill='red')
im.save(out,quality=88)
