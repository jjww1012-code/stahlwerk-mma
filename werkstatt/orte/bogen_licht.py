import sys
from PIL import Image,ImageDraw,ImageOps
D='/PROJEKT/werkstatt/orte/foto_licht/'
out=sys.argv[1]; F=sys.argv[2:]; w,h=760,570; c=2; r=(len(F)+1)//2
I=Image.new('RGB',(w*c,h*r)); d=ImageDraw.Draw(I)
for k,f in enumerate(F):
    m=ImageOps.contain(Image.open(D+f).convert('RGB'),(w,h)); I.paste(m,(k%c*w,k//c*h)); d.text((k%c*w+4,k//c*h+4),f[-45:],fill=(255,0,0))
I.save(D+out,quality=88)
