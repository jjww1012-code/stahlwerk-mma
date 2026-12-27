# i_schau.py name id[,n[,skip]] ...  oder  name foto:mitte:half:pit[:id..] : 360-Grad-Ausschnitte, Kippung aus senkrechten Kanten herausgerechnet
import json,os,sys,math; import numpy as np
from PIL import Image,ImageDraw,ImageFont
from shapely.geometry import Polygon,LineString,Point
S=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))+"/"; Q=S+"strasse/"; J=lambda f:json.load(open(f))
ZW=J(Q+"zuord_weit.json"); M=J(Q+"mass2.json"); HL=J(S+"orte/haeuser_weit.json"); H={h["id"]:h for h in HL}; da=set(os.listdir(Q+"sd"))
F={q[1]:(np.array(q[2:4]),q[4]) for v in ZW.values() for q in v if q[5]>300 and q[1]+".jpg" in da}
PF=S+"neu/k_pose.json"; POSE=J(PF) if os.path.exists(PF) else {}
POSE={**{a:b[:3] for a,b in J(Q+'yaw.json').items() if b[3]>.4},**POSE}
for _f,_v in POSE.items():
    if _f in F: F[_f]=(F[_f][0]+np.array(_v[:2]),F[_f][1]+_v[2])
FT=ImageFont.truetype("/System/Library/Fonts/Helvetica.ttc",16); KH=2.1
def poly(i): P=H[i]["p"]; P=P[0] if isinstance(P[0][0],list) else P; return Polygon(P).buffer(0)
KF=S+"neu/k_kipp.json"; KI=J(KF) if os.path.exists(KF) else {}
def kipp(fid):   # Hochachse im Kamerabild: moeglichst viele Kanten-Grosskreise gehen durch sie
    if fid in KI: return np.array(KI[fid])
    im=Image.open(Q+f"sd/{fid}.jpg").convert("L").resize((1440,720)); a=np.asarray(im,float); gy,gx=np.gradient(a); m=np.hypot(gx,gy); yy,xx=np.mgrid[0:720,0:1440]; ok=(yy>200)&(yy<430)&(m>18); y,x=yy[ok],xx[ok]; gx,gy,w=gx[ok],gy[ok],np.minimum(m[ok],60)
    lo=(x/1440-.5)*2*np.pi; la=(.5-y/720)*np.pi; c=np.cos(la); p=np.stack([c*np.sin(lo),np.sin(la),c*np.cos(lo)],1); eo=np.stack([np.cos(lo),0*lo,-np.sin(lo)],1); eu=np.stack([-np.sin(la)*np.sin(lo),c,-np.sin(la)*np.cos(lo)],1)
    n=eo*(gx/c)[:,None]-eu*gy[:,None]; n/=np.linalg.norm(n,axis=1)[:,None]   # Normale des Kanten-Grosskreises (= Gradient, senkrecht zu p)
    G=lambda u:(w*np.exp(-(n@u/.025)**2)).sum(); b=(0,0); bs=-1
    U=lambda r,t:np.array([math.sin(r),math.cos(r)*math.cos(t),math.cos(r)*math.sin(t)])
    for st,R in((2.5,10),(.6,5),(.2,4)):
        b0=b
        for i in range(-R,R+1):
            for j in range(-R,R+1):
                c_=(b0[0]+i*st,b0[1]+j*st); g=G(U(math.radians(c_[0]),math.radians(c_[1])))
                if g>bs: bs=g; b=c_
    KI[fid]=list(map(float,U(math.radians(b[0]),math.radians(b[1])))); json.dump(KI,open(KF,"w")); return np.array(KI[fid])
def blick(fid,mitte,half,pit,w=640,h=520):
    p,az=F[fid]; im=np.asarray(Image.open(Q+f"sd/{fid}.jpg").convert("RGB")); ih,iw=im.shape[:2]; up=kipp(fid); fw=np.array([0,0,1.]); fw=fw-up*(fw@up); fw/=np.linalg.norm(fw); ri=np.cross(up,fw)
    t=math.tan(math.radians(half)); r=math.radians(pit); u,v=np.meshgrid(np.linspace(-t,t,w),np.linspace(t*h/w,-t*h/w,h)); Y=v*math.cos(r)+math.sin(r); V=math.cos(r)-v*math.sin(r); g=math.radians(mitte-az); X=u*math.cos(g)+V*math.sin(g); Z=V*math.cos(g)-u*math.sin(g)
    D=X[...,None]*ri+Y[...,None]*up+Z[...,None]*fw; D/=np.linalg.norm(D,axis=-1)[...,None]; px=(np.arctan2(D[...,0],D[...,2])/2/np.pi+.5)*iw; py=(.5-np.arcsin(D[...,1])/np.pi)*ih
    im2=Image.fromarray(im[np.clip(py,0,ih-1).astype(int),px.astype(int)%iw])
    def pr(dx,dz,dy):
        a=math.atan2(dx,-dz)-math.radians(mitte); hd=math.hypot(dx,dz); x3=hd*math.sin(a); z3=hd*math.cos(a); yy=dy*math.cos(r)-z3*math.sin(r); zz=z3*math.cos(r)+dy*math.sin(r); return None if zz<.3 else (w/2+x3/zz/t*w/2,h/2-yy/zz/t*w/2)
    return im2,pr
yaw=lambda a,b:math.degrees(math.atan2(b[0]-a[0],-(b[1]-a[1])))
def beste(i,n,sk):
    po=poly(i); ec=list(po.exterior.coords); T=[poly(h["id"]) for h in HL if h["id"]!=i and math.dist(h["c"],H[i]["c"])<80]; L=[]
    for f,(p,az) in F.items():
        d=po.distance(Point(p))
        if d>45 or d<1.5: continue
        g=0
        for a,b in zip(ec,ec[1:]):
            if math.dist(a,b)<2: continue
            for s in(.1,.5,.9):
                q=(a[0]+(b[0]-a[0])*s,a[1]+(b[1]-a[1])*s); l=LineString([p,q])
                if po.buffer(-.05).intersects(l) or any(o.intersects(l) for o in T): continue
                v=np.subtract(p,q); D=np.linalg.norm(v); e=np.subtract(b,a); g+=math.dist(a,b)*abs(e[0]*v[1]-e[1]*v[0])/np.linalg.norm(e)/D/max(9,D)
        if g>.05: L.append((g,f,d))
    L.sort(reverse=True); O=[]
    for g in L:
        if all(np.hypot(*(F[g[1]][0]-F[o[1]][0]))>5 for o in O): O.append(g)
    return O[sk:sk+n],len(O)
def umriss(DD,pr,p,i,nr=True):
    ec=list(poly(i).exterior.coords); HH=M.get(str(i),{}).get("H",5); s=M.get(str(i),{}).get("seg",[])
    for n,(a,b) in enumerate(zip(ec,ec[1:])):
        A,B,C=[pr(q[0]-p[0],q[1]-p[1],y) for q,y in((a,-KH),(a,HH-KH),(b,HH-KH))]
        if A and B: DD.line([A,B],fill=(255,0,220))
        if B and C: DD.line([B,C],fill=(255,0,220))
    for g in s[:1]+s[-1:]:
        for q,t in((g[:2],"L"),(g[2:],"R")):
            u=pr(q[0]-p[0],q[1]-p[1],-KH)
            if u and ((t=="L" and g is s[0]) or (t=="R" and g is s[-1])): DD.text((u[0]-5,min(500,u[1])),t,fill=(0,255,0),font=FT,stroke_width=2,stroke_fill=(0,0,0))
if __name__=="__main__":
    B=[]
    for a in sys.argv[2:]:
        if ":" in a:
            q=a.split(":"); f=[i for i in F if i.startswith(q[0])][0]; im,pr=blick(f,*map(float,q[1:4]),900,730); DD=ImageDraw.Draw(im); [umriss(DD,pr,F[f][0],int(i)) for i in q[4:]]; DD.text((4,3),a,fill=(255,255,0),font=FT,stroke_width=2,stroke_fill=(0,0,0)); B.append(im); continue
        i,n,sk=([int(v) for v in a.split(",")]+[2,0][len(a.split(","))-1:])[:3]; O,N=beste(i,n,sk); HH=M[str(i)]["H"]
        for g,f,d in O:
            p=F[f][0]; ya=[yaw(p,c) for c in poly(i).exterior.coords]; m0=yaw(p,H[i]["c"]); re=[(y-m0+180)%360-180 for y in ya]; mi=m0+(max(re)+min(re))/2; top=math.degrees(math.atan2(HH+3-KH,d+1)); half=min(56,max(12,(max(re)-min(re))/2*1.15,top*.8)); pit=max(0,min(32,top/2-2))
            im,pr=blick(f,mi,half,pit); DD=ImageDraw.Draw(im); umriss(DD,pr,p,i); DD.text((4,3),f"{i} {H[i]['a']} {f[:5]}:{mi%360:.0f}:{half:.0f}:{pit:.0f} d{d:.0f} ({N})",fill=(255,255,0),font=FT,stroke_width=2,stroke_fill=(0,0,0)); B.append(im)
    c=2; w,h=max(b.size[0] for b in B),max(b.size[1] for b in B); o=Image.new("RGB",(c*w,((len(B)+c-1)//c)*h)); [o.paste(b,(k%c*w,k//c*h)) for k,b in enumerate(B)]; o.save(Q+f"pruef/g_schau/{sys.argv[1]}.jpg",quality=86)
