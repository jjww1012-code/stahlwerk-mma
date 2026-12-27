# umfeld.py x0 x1 z0 z1 : Grundrisse + lokale Kameras als Kartenbild
import sys,math,os
a=[float(v) for v in sys.argv[1:5]]; sys.argv=["x"]; sys.path.insert(0,"/PROJEKT/werkstatt/orte/d_arbeit")
import ueber as u
from PIL import Image,ImageDraw
s=1400/(a[1]-a[0]); im=Image.new("RGB",(1400,int((a[3]-a[2])*s)),"white"); g=ImageDraw.Draw(im); f=lambda x,z:((x-a[0])*s,(z-a[2])*s)
for h in u.H:
    p=[f(*q) for q in h["p"]]
    if all(x<0 or x>1400 or y<0 or y>im.height for x,y in p): continue
    g.polygon(p,outline="black",fill=(230,200,160) if h["id"] in u.ids else (225,225,225)); c=f(*h["c"]); g.text((c[0]-30,c[1]),f'{h["id"]}\n{h["a"]}',fill="blue")
n=0
for fn in os.listdir("/PROJEKT/werkstatt/strasse/sd"):
    try: c=u.cam(fn[:12])
    except Exception: continue
    if not c or not(a[0]<c[1]<a[1] and a[2]<c[2]<a[3]): continue
    x,y=f(c[1],c[2]); r=math.radians(c[3]); g.ellipse([x-4,y-4,x+4,y+4],fill="red"); g.line([x,y,x+30*math.sin(r),y-30*math.cos(r)],fill="red",width=2); g.text((x+5,y+5),fn[:8],fill="red"); n+=1
im.save("/PROJEKT/werkstatt/orte/d_arbeit/um.png"); print(n,im.size)
