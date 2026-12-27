import sys,os
from PIL import Image,ImageDraw
D="/PROJEKT/werkstatt/orte/foto_kur/"; L=sys.argv[2:]; W,HH=640,480
im=Image.new("RGB",(3*W,((len(L)+2)//3)*HH)); d=ImageDraw.Draw(im)
F=sorted(os.listdir(D))
for i,t in enumerate(L):
    f=next(x for x in F if t in x); a=Image.open(D+f).convert("RGB"); a.thumbnail((W,HH)); im.paste(a,(i%3*W,i//3*HH)); d.text((i%3*W+4,i//3*HH+4),t,fill="red")
im.save(sys.argv[1],quality=85)
