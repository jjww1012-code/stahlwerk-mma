import json,sys
from PIL import Image,ImageDraw,ImageFont
H=json.load(open('/PROJEKT/werkstatt/orte/haeuser.json'))
x0,z0,x1,z1,s=map(float,sys.argv[1:6]); im=Image.new("RGB",(int((x1-x0)*s),int((z1-z0)*s)),"white"); d=ImageDraw.Draw(im)
f=ImageFont.load_default(size=11)
gx=10
import math
g=int(x0//gx*gx)
while g<x1: d.line([((g-x0)*s,0),((g-x0)*s,im.height)],fill="#ddd"); d.text(((g-x0)*s,0),str(g),fill="#999",font=f); g+=gx
g=int(z0//gx*gx)
while g<z1: d.line([(0,(g-z0)*s),(im.width,(g-z0)*s)],fill="#ddd"); d.text((0,(g-z0)*s),str(g),fill="#999",font=f); g+=gx
for h in H:
    p=[((a-x0)*s,(b-z0)*s) for a,b in h['p']]
    if max(q[0] for q in p)<0 or min(q[0] for q in p)>im.width or max(q[1] for q in p)<0 or min(q[1] for q in p)>im.height: continue
    d.polygon(p,outline="black",fill="#f3e8d0"); c=h['c']; d.text(((c[0]-x0)*s-25,(c[1]-z0)*s-6),(h['a'][-22:] or str(h['id'])),fill="blue",font=f)
im.save(sys.argv[6])
