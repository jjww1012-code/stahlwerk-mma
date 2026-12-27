# g_schau.py id [n] [skip] : beste Fotos (alle Richtungen) mit Hausumriss, perspektivisch entzerrt
import json,os,sys,math; import numpy as np
from PIL import Image,ImageDraw,ImageFont
from shapely.geometry import Polygon,LineString,Point
from shapely.strtree import STRtree
S=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))+"/"; Q=S+"strasse/"
Z=json.load(open(Q+"zuord.json")); W=json.load(open(Q+"weit.json")); W.update(json.load(open(Q+"alle.json"))); M=json.load(open(Q+"mass2.json")); HL=json.load(open(S+"orte/haeuser_weit.json")); H={h["id"]:h for h in HL}
# lon/lat -> x,z
A=[];B=[]
for v in Z.values():
    for q in v:
        if q[1] in W: A.append(W[q[1]]["c"]+[1]); B.append(q[2:4])
C=np.linalg.lstsq(np.array(A),np.array(B),rcond=None)[0]
da={i[:-4] for i in os.listdir(Q+"sd") if i.endswith(".jpg")}
F={i:(np.array(W[i]["c"]+[1])@C,W[i]["az"],W[i]["fov"],W[i]["t"]) for i in da if i in W}
# Fahrtrichtung statt falscher Kompasswerte bei den 70-Grad-Fotos (aus Fotokette und Bildinhalt)
AZ=dict(zip("190e 74dd 4243 8937 e598 e966 e43e 3e9d 4828 3b90 5c8a 1345 70c3 b5ab 0d8a 3f89 0a80 7175 8923 b5bd 0b9c 1a2c 5542 38ac 9a75 eb69 8902 ffb4 bb47 5af1 d43e d32b c6e3 a289 c86d f09a 19e6 a70d 693a 6e30 f5a9 1282 be89 3248 9119 12b0 1dfd 7146 85d0".split(),[255,257,258,258,245,245,250,40,52,53,61,61,50,50,54,46,47,40,20,332,336,345,345,306,306,305,320,318,322,347,347,356,0,8,14,16,10,10,12,11,13,11,5,348,348,344,269,269,269]))
F={i:(v[0],AZ.get(i[:4],v[1]) if v[2]<300 else v[1],v[2],v[3]) for i,v in F.items()}
FT=ImageFont.truetype("/System/Library/Fonts/Helvetica.ttc",18)
KH=2.3
def yaw_(a,b): return math.degrees(math.atan2(b[0]-a[0],-(b[1]-a[1])))
def blick(fid,mitte,half,pit,w=900,h=720):
    p,az,fov,_=F[fid]; im=np.asarray(Image.open(Q+f"sd/{fid}.jpg").convert("RGB")); ih,iw=im.shape[:2]; t=math.tan(math.radians(half)); u,v=np.meshgrid(np.linspace(-t,t,w),np.linspace(t*h/w,-t*h/w,h)); r=math.radians(pit)
    X,Y,V=u,v*math.cos(r)+math.sin(r),math.cos(r)-v*math.sin(r); ya=np.degrees(np.arctan2(X,V))+mitte-az; ya=(ya+180)%360-180; hy=np.hypot(X,V)
    if fov>300: px=(ya/fov+.5)*iw; py=(.5-np.degrees(np.arctan2(Y,hy))/180)*ih
    else: f=iw/2/math.tan(math.radians(fov/2)); a=np.radians(ya); px=np.where(np.abs(ya)<80,iw/2+f*np.tan(np.clip(a,-1.4,1.4)),-1); py=ih/2-f*Y/hy/np.maximum(.05,np.cos(a))
    ok=(px>=0)&(px<iw-1)&(py>=0)&(py<ih-1); o=np.zeros((h,w,3),np.uint8); o[ok]=im[py[ok].astype(int),px[ok].astype(int)]
    def pr(dx,dz,dy):
        a=math.radians(math.degrees(math.atan2(dx,-dz))-mitte); hd=math.hypot(dx,dz); x3=hd*math.sin(a); z3=hd*math.cos(a); y3=dy; yy=y3*math.cos(r)-z3*math.sin(r); zz=z3*math.cos(r)+y3*math.sin(r)
        return None if zz<.3 else (w/2+x3/zz/t*w/2,h/2-yy/zz/t*w/2)
    return Image.fromarray(o),pr
if __name__=="__main__":
    i=int(sys.argv[1]); n=int(sys.argv[2]) if len(sys.argv)>2 else 4; sk=int(sys.argv[3]) if len(sys.argv)>3 else 0
    P=H[i]["p"]; P=P[0] if isinstance(P[0][0],list) else P; po=Polygon(P); m=M[str(i)]; HH=m["H"]
    T=[Polygon(h["p"][0] if isinstance(h["p"][0][0],list) else h["p"]).buffer(0) for h in HL if h["id"]!=i and math.dist(h["c"],H[i]["c"])<120]
    L=[]; ec=list(po.exterior.coords)
    ed=[(ec[k],ec[k+1]) for k in range(len(ec)-1) if math.dist(ec[k],ec[k+1])>2]
    for f,(p,az,fov,t) in F.items():
        d=po.distance(Point(p))
        if d>70 or d<2: continue
        g=0
        for a,b in ed:
            for s in(.15,.5,.85):
                q=(a[0]+(b[0]-a[0])*s,a[1]+(b[1]-a[1])*s); l=LineString([p,q]); v=np.subtract(p,q); D=np.linalg.norm(v); e=np.subtract(b,a); co=abs(e[0]*v[1]-e[1]*v[0])/np.linalg.norm(e)/D
                if fov<300 and abs((yaw_(p,q)-az+180)%360-180)>fov/2-2: continue
                if po.buffer(-.05).intersects(l) or any(o.intersects(l) for o in T): continue
                g+=math.dist(a,b)/3*co/max(9,D)
        if g>.02: L.append((g,f,d))
    L.sort(reverse=True); O=[]; 
    for g in L:   # nicht zweimal fast gleiche Stelle
        if all(np.hypot(*(F[g[1]][0]-F[o[1]][0]))>5 for o in O): O.append(g)
    O=O[sk:sk+n]; im=Image.new("RGB",(1800,(len(O)+1)//2*745),(0,0,0)); D=ImageDraw.Draw(im); print(i,H[i]["a"],"LF",m["LF"],"H",HH,"Y0",m["Y0"],len(L),"Fotos")
    for k,(g,f,d) in enumerate(O):
        p=F[f][0]; ya=[yaw_(p,c) for c in ec]; m0=yaw_(p,po.centroid.coords[0]); re=[(y-m0+180)%360-180 for y in ya]; mi=m0+(max(re)+min(re))/2; half=min(55,max(14,(max(re)-min(re))/2*1.15)); top=math.degrees(math.atan2(HH+2,d+2)); half=max(half,min(52,top*.75)); pit=max(0,min(35,top/2-3))
        a,pr=blick(f,mi,half,pit); DD=ImageDraw.Draw(a); 
        for x,z in ec:
            u,v=[pr(x-p[0],z-p[1],yy) for yy in(-KH,HH-KH)]
            if u and v: DD.line([u,v],fill=(255,0,220),width=1)
        for (a1,b1) in zip(ec,ec[1:]):
            u,v=[pr(q[0]-p[0],q[1]-p[1],HH-KH) for q in(a1,b1)]
            if u and v: DD.line([u,v],fill=(255,0,220),width=1)
        x=(k%2)*900; y=k//2*745; im.paste(a,(x,y+25)); D.text((x+4,y+3),f"{f[:13]} d={d:.0f} pos={p[0]:.0f},{p[1]:.0f} blick={mi%360:.0f} half={half:.0f} pit={pit:.0f} {F[f][3]}",fill=(255,220,90),font=FT)
    os.makedirs(Q+"pruef/g_schau",exist_ok=True); im.save(Q+f"pruef/g_schau/{i}_{sk}.jpg",quality=85)
