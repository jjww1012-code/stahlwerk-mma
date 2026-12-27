# Hilfe: Blick aus einem Foto (Panorama oder flach) und Entzerrung beliebiger Wände
import json,math,os,sys,numpy as np
from PIL import Image,ImageDraw,ImageFont
from shapely.geometry import Polygon,LineString,Point
from shapely.strtree import STRtree
SP="/PROJEKT/werkstatt/"; Q=SP+"strasse/"
AUS="/PROJEKT/werkstatt/"
F=ImageFont.truetype("/System/Library/Fonts/Helvetica.ttc",15)
HL=[h for h in json.load(open(SP+"orte/haeuser_weit.json")) if abs(h["c"][0]-150)<450 and abs(h["c"][1]+200)<500]; H={h["id"]:h for h in HL}
P=[Polygon(h["p"]).buffer(0) for h in HL]; T=STRtree(P); IX={h["id"]:n for n,h in enumerate(HL)}
C={}
def cams():
    if C: return C
    from pyproj import Transformer
    tr=Transformer.from_crs(4326,25832,always_xy=True)
    for f in ("alle.json","weit.json","weit_neu.json"):
        if not os.path.exists(Q+f): continue
        d=json.load(open(Q+f))
        for i,b in (d.items() if isinstance(d,dict) else []):
            if not isinstance(b,dict) or b.get("az") is None or b.get("fov") is None or i in C or not os.path.exists(f"{Q}sd/{i}.jpg"): continue
            e,n=tr.transform(*b["c"]); C[i]=(e-444000,-(n-5401000),float(b["az"]),float(b["fov"]),b.get("t",""))
    if os.path.exists(SP+"neu/f_pose.json"):
        for i,v in json.load(open(SP+"neu/f_pose.json")).items():
            if i in C: x,z,a,f0,t=C[i]; C[i]=(x+v[0],z+v[1],a+v[2],f0,t)
    return C
def voll(p):
    r=[i for i in cams() if i.startswith(p)]; return r[0]
def blick(pid,ziel,fov=80,wpx=700,hpx=520,pitch=10):
    """Ansicht aus Foto pid Richtung Punkt ziel(x,z) oder Winkel"""
    pid=voll(pid); x,z,az,f0,_=C[pid]; im=np.asarray(Image.open(f"{Q}sd/{pid}.jpg").convert("RGB")); h,w=im.shape[:2]
    br=math.degrees(math.atan2(ziel[0]-x,-(ziel[1]-z))) if isinstance(ziel,(tuple,list)) else ziel
    f=wpx/2/math.tan(math.radians(fov/2)); X,Y=np.meshgrid(np.arange(wpx)-wpx/2,hpx/2-np.arange(hpx)); p=math.radians(pitch)
    fx=X; fy=Y*math.cos(p)+f*math.sin(p); fz=f*math.cos(p)-Y*math.sin(p)
    yaw=np.degrees(np.arctan2(fx,fz))+br-az; yaw=(yaw+180)%360-180; el=np.degrees(np.arctan2(fy,np.hypot(fx,fz)))
    return Image.fromarray(hole(im,yaw,el,f0))
def hole(im,yaw,el,f0):
    h,w=im.shape[:2]
    if f0>300: px=(yaw/f0+.5)*w; py=(.5-el/180)*h
    else:
        f=max(w,h)/2/math.tan(math.radians(f0/2)); r=np.radians(np.clip(yaw,-85,85)); px=w/2+f*np.tan(r); py=h/2-f*np.tan(np.radians(el))/np.cos(r); px=np.where(abs(yaw)>85,-1,px)
    if f0>300: px=px%w
    ok=(px>=0)&(px<w-1)&(py>=0)&(py<h-1); o=np.full(yaw.shape+(3,),25,np.uint8)
    a=np.clip(px,0,w-2); b=np.clip(py,0,h-2); i=a.astype(int); j=b.astype(int); u=(a-i)[...,None]; v=(b-j)[...,None]
    q=(im[j,i]*(1-u)+im[j,i+1]*u)*(1-v)+(im[j+1,i]*(1-u)+im[j+1,i+1]*u)*v; o[ok]=q[ok]; return o
def wand(pid,a,b,hmax=14,px=40,y0=-1,kh=2.1,rand=1.0,da=0):
    """entzerrt die Wand a->b (links->rechts von der Strasse); y=0 ist Gehweg am Fotostandort minus Kamerahöhe"""
    pid=voll(pid); x,z,az,f0,_=C[pid]; im=np.asarray(Image.open(f"{Q}sd/{pid}.jpg").convert("RGB")); L=math.hypot(b[0]-a[0],b[1]-a[1]); dx,dz=(b[0]-a[0])/L,(b[1]-a[1])/L
    X,Y=np.meshgrid(np.arange(-rand,L+rand,1/px),np.arange(hmax,y0,-1/px)); ex=a[0]+dx*X-x; ez=a[1]+dz*X-z
    yaw=(np.degrees(np.arctan2(ex,-ez))-az-da+180)%360-180; el=np.degrees(np.arctan2(Y-kh,np.hypot(ex,ez))); o=Image.fromarray(hole(im,yaw,el,f0)); D=ImageDraw.Draw(o,"RGBA"); W,HH=o.size
    for v in range(int(math.ceil(-rand)),int(L+rand)+1): q=(v+rand)*px; D.line([(q,0),(q,HH)],fill=(255,255,0,90 if v%5 else 200)); D.text((q+2,HH-17),str(v),fill=(255,255,0),font=F,stroke_width=2,stroke_fill=(0,0,0))
    for v in range(int(math.ceil(y0)),int(hmax)+1): q=(hmax-v)*px; D.line([(0,q),(W,q)],fill=(0,255,255,90 if v%5 else 200)); D.text((2,q-16),str(v),fill=(0,255,255),font=F,stroke_width=2,stroke_fill=(0,0,0))
    return o
def kandidaten(id,maxd=60,minL=3):
    k=IX[id]; pts=H[id]["p"]; s=1 if Polygon(pts).exterior.is_ccw else -1; r=[]
    for a,b in zip(pts,pts[1:]+pts[:1]):
        dx,dz=b[0]-a[0],b[1]-a[1]; L=math.hypot(dx,dz)
        if L<minL: continue
        nx,nz=dz/L*s,-dx/L*s; mx,mz=(a[0]+b[0])/2,(a[1]+b[1])/2
        for i,(x,z,az,fov,t) in cams().items():
            vx,vz=x-mx,z-mz; d=math.hypot(vx,vz)
            if d<3 or d>maxd: continue
            fr=(vx*nx+vz*nz)/d
            if fr<.2: continue
            if fov<300 and abs((math.degrees(math.atan2(mx-x,-(mz-z)))-az+180)%360-180)>fov/2: continue
            l=LineString([(x,z),(mx+nx*.6,mz+nz*.6)])
            fr2=sum(1 for q in T.query(l) if q!=k and P[q].intersects(l))
            if fr2: continue
            r.append((fr*min(1,L/8)*(1-abs(d-14)/80),i,round(d,1),round(fr,2),round(L,1),(round(nx,2),round(nz,2)),a,b))
    r.sort(key=lambda q:-q[0]); return r
def blatt(id,n=6,fov=75):
    r=kandidaten(id); se=set(); u=[]
    for q in r:
        if (q[1],) in se: continue
        se.add((q[1],)); u.append(q)
        if len(u)>=n: break
    o=Image.new("RGB",(3*640,((len(u)+2)//3)*500)); D=ImageDraw.Draw(o)
    for j,q in enumerate(u):
        m=((q[6][0]+q[7][0])/2,(q[6][1]+q[7][1])/2); im=blick(q[1],m,fov,636,480,12); o.paste(im,((j%3)*640,(j//3)*500+18)); D.text(((j%3)*640+4,(j//3)*500),f"{q[1][:8]} d{q[2]} fr{q[3]} L{q[4]} n{q[5]} {C[q[1]][4][:10]}",fill=(255,255,0),font=F)
    fn=f"{AUS}b_{id}.jpg"; o.save(fn,quality=88); return fn,len(u)
def streif(pid,m,b=110,e0=-35,e1=55,z=14):
    """Ausschnitt mit Gradnetz: gelb = Bildwinkel (0 = Bildmitte), tuerkis = Hoehenwinkel"""
    pid=voll(pid); im=np.asarray(Image.open(f"{Q}sd/{pid}.jpg").convert("RGB")); X,Y=np.meshgrid(np.arange(m-b/2,m+b/2,1/z),np.arange(e1,e0,-1/z)); o=Image.fromarray(hole(im,(X+180)%360-180,Y,C[pid][3])); D=ImageDraw.Draw(o,"RGBA")
    for v in range(int(math.ceil((m-b/2)/5))*5,int(m+b/2)+1,5): q=(v-m+b/2)*z; D.line([(q,0),(q,o.size[1])],fill=(255,255,0,90)); D.text((q+2,o.size[1]-18),str(v),fill=(255,255,0),font=F,stroke_width=2,stroke_fill=(0,0,0))
    for v in range(int(math.ceil(e0/5))*5,e1+1,5): q=(e1-v)*z; D.line([(0,q),(o.size[0],q)],fill=(0,255,255,90)); D.text((2,q-16),str(v),fill=(0,255,255),font=F,stroke_width=2,stroke_fill=(0,0,0))
    return o
def pose(pid,pts,sp=3.0,sa=40):
    """pts=[(Bildwinkel,(x,z)),...] -> Standort und Blickrichtung richtigstellen (wird in f_pose.json gemerkt)"""
    from scipy.optimize import least_squares
    pid=voll(pid); x,z,az,f0,t=C[pid]; w=lambda a:(a+180)%360-180
    def R(v): return [w(math.degrees(math.atan2(p[0]-x-v[0],-(p[1]-z-v[1])))-az-v[2]-q)/.7 for q,p in pts]+[v[0]/sp,v[1]/sp,v[2]/sa]
    b=min((least_squares(R,[0,0,a]) for a in(-40,-20,0,20,40)),key=lambda r:r.cost); v=b.x; print(pid[:8],"dx %.1f dz %.1f daz %.1f"%tuple(v),"Rest",[round(r*.7,1) for r in R(v)[:len(pts)]])
    C[pid]=(x+v[0],z+v[1],az+v[2],f0,t); f=SP+"neu/f_pose.json"; d=json.load(open(f)) if os.path.exists(f) else {}; d[pid]=[float(q) for q in v]; json.dump(d,open(f,"w"))
if __name__=="__main__":
    for i in sys.argv[1:]: print(blatt(int(i)))
