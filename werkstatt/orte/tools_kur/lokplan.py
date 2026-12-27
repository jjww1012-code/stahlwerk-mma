from lok import *
from PIL import Image,ImageDraw,ImageFont
import sys
def plan(ids,a,b,o,fn,s=6,m=6):
    X,Z=frame(a,b); f=ImageFont.load_default(size=11); P={i:[loc(p,o,X,Z) for p in Hs[i]['p']] for i in ids}; al=[p for v in P.values() for p in v]
    x0=min(p[0] for p in al)-m; x1=max(p[0] for p in al)+m; y0=min(p[1] for p in al)-m; y1=max(p[1] for p in al)+m
    im=Image.new("RGB",(int((x1-x0)*s),int((y1-y0)*s)),"white"); d=ImageDraw.Draw(im)
    for g in range(int(x0//10*10),int(x1)+1,10): d.line([((g-x0)*s,0),((g-x0)*s,im.height)],fill="#ddd"); d.text(((g-x0)*s,0),str(g),fill="#777",font=f)
    for g in range(int(y0//10*10),int(y1)+1,10): d.line([(0,(g-y0)*s),(im.width,(g-y0)*s)],fill="#ddd"); d.text((0,(g-y0)*s),str(g),fill="#777",font=f)
    for v in P.values(): d.polygon([((p[0]-x0)*s,(p[1]-y0)*s) for p in v],outline="black",fill="#f3e8d0")
    im.save(fn); return P,X,Z
if __name__=="__main__":
    a=(-95.19,-85.92); b=(-105.37,-115.95); o=((a[0]+b[0])/2,(a[1]+b[1])/2)
    P,X,Z=plan([7510277],a,b,o,"k.png"); print("KUR o",o,"X",X,"Z",Z); print(P[7510277])
    # Kolonnaden: Vorderseite zur Allee? zuerst 1a
    P,X,Z=plan([141973899,207216644,264217322,207216643] if 207216643 in Hs else [141973899,207216644,264217322],(-37.19,-44.17),(23.37,-67.15),(-37.19,-44.17),"kol.png",8); print("KOL",X,Z,P)
    P,X,Z=plan([1391891551,43326656],(-87.99,-254.96),(-94.8,-295.31),(-88.0,-255.0),"tr.png",8); print("TR",X,Z,P)
    P,X,Z=plan([114805398],(230.77,-357.3),(256.12,-374.73),(230.77,-357.3),"st.png",10); print("ST",X,Z,P)
