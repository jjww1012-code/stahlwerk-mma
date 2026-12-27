# persp.py name pid:ziel_id[:fov[:pitch[:daz]]] ...  normale Ansicht mit Hausnummern an den Peilungen
import sys; sys.path.insert(0,"/PROJEKT/werkstatt/ring_b")
from ids import *
import numpy as np, shapely
from PIL import Image,ImageDraw
from shapely.geometry import Polygon,LineString
from wahl import CAM,PO,HL,TR
def ans(pid,ziel,fov,pit,daz,W,HH):
    pid=next(p for p in CAM if p.startswith(pid)); q=CAM[pid]; cx,cz,az,fv=q[2:6]; h=H[ziel]; m=math.degrees(math.atan2(h["c"][0]-cx,-(h["c"][1]-cz)))+daz
    im=np.asarray(Image.open(f"sd/{pid}.jpg").convert("RGB")); hh,w=im.shape[:2]; t=math.tan(math.radians(fov/2)); u,v=np.meshgrid(np.linspace(-t,t,W),np.linspace(t*HH/W,-t*HH/W,HH)); p=math.radians(pit)
    X,Y,Z_=u,v*math.cos(p)+math.sin(p),math.cos(p)-v*math.sin(p); yaw=np.degrees(np.arctan2(X,Z_))+m-az; yaw=(yaw+180)%360-180; hy=np.hypot(X,Z_)
    if fv>300: px=(yaw/fv+.5)*w; py=(.5-np.degrees(np.arctan2(Y,hy))/180)*hh; ok=np.ones(px.shape,bool)
    else: f=max(w,hh)/2/math.tan(math.radians(fv/2)); r=np.radians(yaw); px=w/2+f*np.tan(np.clip(r,-1.4,1.4)); py=hh/2-f*Y/hy/np.maximum(.05,np.cos(r)); ok=abs(yaw)<80
    ok&=(px>=0)&(px<w)&(py>=0)&(py<hh); o=np.full((HH,W,3),25,np.uint8); o[ok]=im[py[ok].astype(int),px[ok].astype(int)]; o=Image.fromarray(o); D=ImageDraw.Draw(o)
    lab={}
    for a in np.arange(-fov/2+.5,fov/2,1):   # Strahlen: erstes Haus
        b=math.radians(m+a); l=LineString([(cx,cz),(cx+90*math.sin(b),cz-90*math.cos(b))]); best=None
        for j in TR.query(l):
            g=l.intersection(PO[j]); 
            if g.is_empty: continue
            d=g.distance(shapely.Point(cx,cz)); 
            if d>.01 and (best is None or d<best[0]): best=(d,j)
        if best: lab.setdefault(best[1],[]).append((a,best[0]))
    for j,L in lab.items():
        a0,a1=L[0][0]-.5,L[-1][0]+.5; x0,x1=[(math.tan(math.radians(max(-fov/2,min(fov/2,a))))/t+1)*W/2 for a in (a0,a1)]; c=(255,80,80) if j%2 else (90,220,255); D.rectangle([x0,HH-34,x1-2,HH-30],fill=c); s=f"{str(HL[j]['id'])[-6:]} {(HL[j]['a'] or '')[:14]} {min(d for _,d in L):.0f}m"
        D.text((x0+2,HH-30+(j%2)*14),s[:max(6,int((x1-x0)/6))],fill=c,font=G.F)
    D.text((3,2),f"{pid[:6]} -> {ziel} {h['a']}",fill=(255,220,90),font=G.F,stroke_width=2,stroke_fill=(0,0,0)); return o
if __name__=="__main__":
    a=sys.argv[2:]; n=len(a); C={1:1,2:2,3:3,4:2,5:3,6:3}.get(n,3); R=-(-n//C); W=1900//C; HH=min(900,1200//R); o=Image.new("RGB",(1900,R*HH))
    for j,s in enumerate(a):
        p=s.split(":"); o.paste(ans(p[0],int(p[1]),float(p[2]) if len(p)>2 else 90,float(p[3]) if len(p)>3 else 15,float(p[4]) if len(p)>4 else 0,W-4,HH-4),(j%C*W,j//C*HH))
    fn=f"{G.SP}ring_b/{sys.argv[1]}.jpg"; o.save(fn,quality=88); print(fn)
