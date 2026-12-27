# Originalfoto mit eingezeichnetem Hausumriss, 8 Haeuser je Blatt.  schau.py <praefix> x0,x1,z0,z1 rmin rmax
import gerade as G,json,math,sys,os
import numpy as np
from PIL import Image,ImageDraw
Q=G.Q; Z=G.Z; M=G.M; H={h["id"]:h for h in json.load(open(G.SP+"orte/haeuser_weit.json"))}
def proj(i,k,X,Y,w,h):
    m=M[i]; sc,pid,cx,cz,az,fov,di=Z[i][k][:7]; da,dn,pi=G.KAL.get(f"{i}_{k}",[0,0,0,0])[:3]; az+=da; cx+=m["nn"][0]*dn; cz+=m["nn"][2]*dn; s0=0
    for n,g in enumerate(m["seg"]):
        L=math.hypot(g[2]-g[0],g[3]-g[1])
        if X<s0+L or n==len(m["seg"])-1: break
        s0+=L
    ex=g[0]+(g[2]-g[0])/L*(X-s0); ez=g[1]+(g[3]-g[1])/L*(X-s0); vx,vz=ex-cx,ez-cz; hd=math.hypot(vx,vz); yaw=(math.degrees(math.atan2(vx,-vz))-az+180)%360-180; vy=Y-G.KH
    if fov>300: return (yaw/fov+.5)*w,(.5-math.degrees(math.atan2(vy,hd))/180)*h,yaw
    f=(w if w>=h else h)/2/math.tan(math.radians(fov/2)); r=math.radians(max(-80,min(80,yaw))); c=max(.05,math.cos(r)); t=math.tan(math.radians(pi)); a=vy/hd; return w/2+f*math.tan(r),h/2-f*(a-c*t)/(c+a*t),yaw
def feld(i):
    best=None
    for k in range(len(Z[i])):
        f=f"{Q}sd/{Z[i][k][1]}.jpg"
        if not os.path.exists(f): continue
        im=Image.open(f).convert("RGB"); w,h=im.size; LF,HH=M[i]["LF"],M[i]["H"]; P=[proj(i,k,LF*t,y,w,h) for t,y in [(0,0),(.25,0),(.5,0),(.75,0),(1,0),(1,HH),(.75,HH),(.5,HH),(.25,HH),(0,HH)]]
        s=sum(0<p[0]<w and 0<p[1]<h for p in P)/10; b=max(p[0] for p in P)-min(p[0] for p in P); s=s*min(1,b/(w*.12)) if Z[i][k][5]<300 else s
        if best is None or s>best[0]+.1: best=(s,im,P)
    if not best or best[0]<.25: return None
    s,im,P=best; w,h=im.size; xs=[min(w,max(0,p[0])) for p in P]; ys=[min(h,max(0,p[1])) for p in P]; bw=max(xs)-min(xs); bh=max(ys)-min(ys); r=max(bw*1.0,bh*1.35,w*.12); cx,cy=(max(xs)+min(xs))/2,(max(ys)+min(ys))/2-bh*.12; B=[cx-r*.8,cy-r*.6,cx+r*.8,cy+r*.6]; B=[max(0,B[0]),max(0,B[1]),min(w,B[2]),min(h,B[3])]
    c=im.crop([int(v) for v in B]); z=min(470/c.size[0],420/c.size[1]); c=c.resize((int(c.size[0]*z),int(c.size[1]*z)),Image.LANCZOS); D=ImageDraw.Draw(c); L=[((p[0]-B[0])*z,(p[1]-B[1])*z) for p in P]; D.line(L+L[:1],fill=(255,0,220),width=2); return c
if __name__=="__main__":
    pr=sys.argv[1]; x0,x1,z0,z1=[float(v) for v in sys.argv[2].split(",")]; r0,r1=float(sys.argv[3]),float(sys.argv[4]); di=lambda i:math.hypot(H[i]["c"][0]-131,H[i]["c"][1]+122)
    ids=[i for i in Z if i in M and i in H and x0<=H[i]["c"][0]<x1 and z0<=H[i]["c"][1]<z1 and r0<=di(i)<r1 and M[i]["LF"]<90 and H[i]["ar"]>35]; ids.sort(key=lambda i:((H[i]["a"] or "~").rsplit(" ",1)[0],di(i))); B=[]; o=None; n=0; os.makedirs(Q+"schau",exist_ok=True)
    F=[]
    for i in ids:
        try: c=feld(i)
        except Exception as e: print(i,repr(e)[:80]); continue
        if c is not None: F.append((i,c))
    for k in range(0,len(F),8):
        o=Image.new("RGB",(1900,940),(20,20,20)); D=ImageDraw.Draw(o)
        for j,(i,c) in enumerate(F[k:k+8]):
            X,Y=(j%4)*475,(j//4)*470; o.paste(c,(X,Y+44)); D.text((X+4,Y+2),f"{i} {H[i]['a'] or 'ohne Adresse'}"[:44],fill=(255,220,90),font=G.F2); D.text((X+4,Y+25),f"Front {M[i]['LF']} m, Traufe {M[i]['H']} m, {H[i]['ar']} qm {H[i]['n'] or ''}"[:62],fill=(220,220,220),font=G.F)
        o.save(f"{Q}schau/{pr}_{k//8:03d}.jpg",quality=86)
    print(pr,len(ids),"->",len(F),"Haeuser",(len(F)+7)//8,"Blaetter")
