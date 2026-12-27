from ids import *
from PIL import Image,ImageDraw,ImageFont
from shapely.geometry import Polygon,box
import sys
def karte(fn,x0,z0,w,h,px):
    im=Image.new("RGB",(int(w*px),int(h*px)),(235,235,230)); D=ImageDraw.Draw(im); f=ImageFont.truetype("/System/Library/Fonts/Helvetica.ttc",13); b=box(x0,z0,x0+w,z0+h); X=lambda p:((p[0]-x0)*px,(p[1]-z0)*px)
    for i,h_ in H.items():
        if len(h_["p"])<3 or not Polygon(h_["p"]).buffer(0).intersects(b): continue
        D.polygon([X(p) for p in h_["p"]],fill=(250,215,170) if i in ids else (205,205,205),outline=(80,80,80))
    for i in ids:
        for g in G.M[i]["seg"]: D.line([X(g[:2]),X(g[2:])],fill=(220,0,0),width=4)
        g=G.M[i]["seg"][0]; p=X(g[:2]); D.ellipse([p[0]-4,p[1]-4,p[0]+4,p[1]+4],fill=(0,130,0))
    for i,h_ in H.items():
        c=X(h_["c"]); 
        if 0<c[0]<w*px and 0<c[1]<h*px: D.text(c,f"{str(i)[-6:]}\n{(h_['a'] or '')[:18]}",fill=(0,0,120) if i in ids else (90,90,90),font=f,anchor="mm",align="center")
    seen=set()
    for qs in G.Z.values():
        for q in qs:
            if q[1] in seen or not os.path.exists(f"sd/{q[1]}.jpg"): continue
            seen.add(q[1]); c=X(q[2:4]); D.ellipse([c[0]-2,c[1]-2,c[0]+2,c[1]+2],fill=(0,120,220)); 
            if 0<c[0]<w*px and 0<c[1]<h*px: D.text((c[0]+3,c[1]-5),q[1][:4],fill=(0,120,220),font=f)
    im.save(G.SP+f"ring_b/{fn}.jpg",quality=85)
for n,(x,z) in enumerate([(H[265132441]["c"]),(H[264674726]["c"]),(H[264961855]["c"]),(H[264956747]["c"]),(H[263987928]["c"]),(H[264014970]["c"])]): print(n,x,z); karte(f"k{n}",x-80,z-55,160,110,11.5)
