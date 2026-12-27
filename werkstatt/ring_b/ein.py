# ein.py n0 n1 -> e<NN>.jpg: je Blatt 2 Haeuser (Reihenfolge von innen), je 3 Perspektiven mit Meterraster auf der kante-Front
import sys; sys.path.insert(0,"/PROJEKT/werkstatt/ring_b")
from ids import *
import numpy as np
from PIL import Image,ImageDraw,ImageFont
from wahl import CAM
KA=json.load(open(G.SP+"ring_b/kauto.json")); KM=json.load(open(G.SP+"ring_b/kmass.json"))
OF=[i for i in sorted(ids,key=di) if KM.get(str(i))]
F1=ImageFont.truetype("/System/Library/Fonts/Helvetica.ttc",13); F2=ImageFont.truetype("/System/Library/Fonts/Helvetica.ttc",15)
KHO=getattr(G,"KH",2.4)
def blick(i,pid,s0,s1,W,HH,raster=True,yt=None,fovmax=118,zoom=1):
    """Ansicht auf Frontabschnitt x=s0..s1 aus Foto pid; Raster 1 m"""
    pid=next(p for p in CAM if p.startswith(pid)); q=CAM[pid]; cx,cz,az,fv=q[2:6]; r=KM[str(i)]; segs=r["m"]["seg"]; pr=r["pr"]; ho=yt or max(p[3] for p in pr)
    def wp(x,y):
        for g,p in zip(segs,pr):
            if x<=p[1]+1e-6 or p is pr[-1]:
                L=p[1]-p[0]; t=(x-p[0])/L; return g[0]+(g[2]-g[0])*t,y,g[1]+(g[3]-g[1])*t
    gx=lambda x:next((p[6][0]+(p[6][2]-p[6][0])*(x-p[0])/(p[1]-p[0]) for p in pr if x<=p[1]+1e-6),pr[-1][6][2])
    def nahx():
        xs=np.linspace(s0,s1,40); return min(xs,key=lambda x:math.hypot(wp(x,0)[0]-cx,wp(x,0)[2]-cz))
    ch=gx(nahx())+KHO
    P=[]
    for x in (s0,(s0+s1)/2,s1):
        for y in (gx(x),ho+1.5):
            a,b,c=wp(x,y); d=math.hypot(a-cx,c-cz); P.append((math.degrees(math.atan2(a-cx,-(c-cz))),math.degrees(math.atan2(y-ch,d))))
    b0=P[0][0]; ys=[(p[0]-b0+180)%360-180 for p in P]; m=b0+(min(ys)+max(ys))/2; pit=max(-5,min(38,(max(-14,min(p[1] for p in P))+max(p[1] for p in P))/2)); fov=max(45,min(fovmax,max((max(ys)-min(ys))*1.12+8,(max(p[1] for p in P)-max(-14,min(p[1] for p in P)))*1.25)))/zoom
    im=np.asarray(Image.open(f"sd/{pid}.jpg").convert("RGB")); hh,w=im.shape[:2]; t=math.tan(math.radians(fov/2)); u,v=np.meshgrid(np.linspace(-t,t,W),np.linspace(t*HH/W,-t*HH/W,HH)); p=math.radians(pit)
    X,Y,Z_=u,v*math.cos(p)+math.sin(p),math.cos(p)-v*math.sin(p); yaw=np.degrees(np.arctan2(X,Z_))+m-az; yaw=(yaw+180)%360-180; hy=np.hypot(X,Z_)
    if fv>300: px=(yaw/fv+.5)*w; py=(.5-np.degrees(np.arctan2(Y,hy))/180)*hh; ok=np.ones(px.shape,bool)
    else: f=max(w,hh)/2/math.tan(math.radians(fv/2)); rr=np.radians(yaw); px=w/2+f*np.tan(np.clip(rr,-1.4,1.4)); py=hh/2-f*Y/hy/np.maximum(.05,np.cos(rr)); ok=abs(yaw)<80
    ok&=(px>=0)&(px<w)&(py>=0)&(py<hh); o=np.full((HH,W,3),25,np.uint8); o[ok]=im[py[ok].astype(int),px[ok].astype(int)]; o=Image.fromarray(o); D=ImageDraw.Draw(o,"RGBA")
    def pj(x,y):
        a,b,c=wp(x,y); dx,dz=a-cx,-(c-cz); mm=math.radians(m); lat=dx*math.cos(mm)-dz*math.sin(mm); fw=dx*math.sin(mm)+dz*math.cos(mm); yy=y-ch; zc=yy*math.sin(p)+fw*math.cos(p)
        if zc<.3: return None
        return (lat/zc/t+1)*W/2,(1-(yy*math.cos(p)-fw*math.sin(p))/zc/t*W/HH)*HH/2
    if raster:
        def li(a,b,c,wd=1):
            A,B=pj(*a),pj(*b)
            if A and B and max(map(abs,A+B))<9000: D.line([A,B],fill=c,width=wd)
        for sg in pr:
            for x in range(math.ceil(sg[0]),math.floor(sg[1])+1):
                g=gx(x); li((x,g),(x,sg[3]),(255,240,60,150 if x%5==0 else 60)); q_=pj(x,g)
                if q_ and (x%2==0): D.text((q_[0]-5,min(HH-16,q_[1]+1)),str(x),fill=(255,250,90,255),font=F1,stroke_width=1,stroke_fill=(0,0,0,255))
            for y in range(math.ceil(min(sg[6])),math.floor(sg[3])+1): li((sg[0],y),(sg[1],y),(80,235,255,170 if y%5==0 else 60))
            li((sg[0],sg[3]),(sg[1],sg[3]),(255,50,50,220),2); li((sg[0],min(sg[6])),(sg[0],sg[3]),(255,50,50,160),1); li((sg[1],min(sg[6])),(sg[1],sg[3]),(255,50,50,160),1)
        xs=[x for x in np.arange(s0+.3,s1,.5) if pj(x,3) and 10<pj(x,3)[0]<W-30]
        if xs:
            for xq in {xs[0],xs[-1]}:
                for y in range(0,int(ho)+1,2):
                    q_=pj(xq,y)
                    if q_ and 0<q_[1]<HH: D.text((q_[0],q_[1]-7),str(y),fill=(120,245,255,255),font=F1,stroke_width=1,stroke_fill=(0,0,0,255))
    D.text((3,2),f"{pid[:5]} x{s0:.0f}-{s1:.0f}",fill=(255,220,90,255),font=F2,stroke_width=2,stroke_fill=(0,0,0,255)); return o
def waehle(i,n=3):
    r=KM[str(i)]; ka=KA[str(i)]; A=[p for p in r["pr"] if p[1]-p[0]>3] or r["pr"]; out=[]; used=set()
    fl=[]
    for p in A:
        e=[e for e in ka["e"] if e[1][0]*p[2][0]+e[1][1]*p[2][1]>.93 and e[2]]; c={}
        for x in e:
            for s,pid in x[2]: c[pid]=max(c.get(pid,0),s)
        if c: fl.append((p,sorted(((s,pid) for pid,s in c.items()),reverse=True)))
    fl.sort(key=lambda v:-(v[0][1]-v[0][0])*v[1][0][0])
    for k in range(4):
        for p,c in fl:
            if len(out)>=n: break
            c=[x for x in c if x[1] not in used]
            if c: out.append((c[0][1],p[0],p[1])); used.add(c[0][1])
    return out
def blatt(n):
    o=Image.new("RGB",(1920,1270))
    for j,i in enumerate(OF[n*2:n*2+2]):
        r=KM[str(i)]; D=ImageDraw.Draw(o); y=j*635
        D.text((4,y+1),f"{i} {H[i]['a']} {','.join(H[i].get('s') or [])[:40]} LF{r['m']['LF']} H{r['m']['H']} | "+"  ".join(f"x{p[0]}-{p[1]} T{p[3]} o{p[4]} Boden{p[6][0]}..{p[6][2]}" for p in r["pr"]),fill=(255,220,90),font=F2)
        for c,(pid,a,b) in enumerate(waehle(i)):
            try: o.paste(blick(i,pid,a,b,636,612),(c*641,y+21))
            except Exception as e: print(i,pid,repr(e))
    o.save(f"{G.SP}ring_b/e{n:02d}.jpg",quality=88)
def vorschau(i,W=460,HH=460,n=0):
    v=waehle(i,n+1); pid,a,b=v[min(n,len(v)-1)]; return blick(i,pid,a,b,W,HH,False)
if __name__=="__main__":
    from multiprocessing import Pool
    a,b=int(sys.argv[1]),int(sys.argv[2])
    with Pool(5) as p: p.map(blatt,range(a,b))
    print([(n,OF[n*2:n*2+2]) for n in range(a,b)][:3])

