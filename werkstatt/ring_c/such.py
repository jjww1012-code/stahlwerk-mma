# such.py ids -> je Haus die besten Fotos mit freier Sicht (Grundrisse als Sichthindernis), such.jpg
import sys
A=[int(v) for v in sys.argv[1].split(",")]; sys.argv=["x"]
from bl import *
import shapely.geometry
from shapely.geometry import Polygon,LineString
from shapely.strtree import STRtree
HH={h["id"]:h for h in json.load(open(S+"orte/haeuser_weit.json"))}
P=[Polygon(h["p"]).buffer(0) for h in HH.values() if len(h["p"])>3]; I_=[h["id"] for h in HH.values() if len(h["p"])>3]; T=STRtree(P); R=[]
for i in A:
    p=Polygon(HH[i]["p"]).buffer(0); p=shapely.geometry.polygon.orient(p,1) if False else p; c=list(p.exterior.coords); s_=1 if p.exterior.is_ccw else -1; r=[]
    for a,b in zip(c,c[1:]):
        if s_<0: a,b=b,a
        L=math.dist(a,b)
        if L<4: continue
        # Aussenseite
        nx,nz=(b[1]-a[1])/L,-(b[0]-a[0])/L; mx,mz=(a[0]+b[0])/2,(a[1]+b[1])/2
        if p.contains(shapely.geometry.Point(mx+nx*.3,mz+nz*.3)): nx,nz=-nx,-nz
        for pid,(cx,cz,az,fov) in B.items():
            d=math.hypot(mx-cx,mz-cz)
            if not 3<d<60 or not os.path.exists(f"sd/{pid}.jpg"): continue
            fr=((cx-mx)*nx+(cz-mz)*nz)/d
            if fr<.15: continue
            f=0
            for t in(.2,.5,.8):
                q=(a[0]+(b[0]-a[0])*t+nx*.3,a[1]+(b[1]-a[1])*t+nz*.3); l=LineString([(cx,cz),q]); f+=not any(P[k].intersection(l).length>.5 for k in T.query(l))
            if not f: continue
            xs=[(math.degrees(math.atan2(q[0]-cx,-(q[1]-cz)))-az+180)%360-180 for q in(a,(mx,mz),b)]; vis=sum(abs(x)<fov/2 for x in xs)
            if vis<2 or max(xs)-min(xs)>170: continue
            r.append((f*fr*L/max(d,7)*vis,pid,cx,cz,az,fov,xs,d,(nx,nz),L))
    r.sort(key=lambda q:-q[0]); o=[]
    for q in r:
        if all(math.hypot(q[2]-k[2],q[3]-k[3])>6 or q[8]!=k[8] for k in o): o.append(q)
        if len(o)==3: break
    print(i,HH[i]["a"],[(round(q[0],1),round(q[7]),round(q[9],1),tuple(round(v,2) for v in q[8])) for q in o])
    Z_=Image.new("RGB",(1230,350))
    for k,q in enumerate(o):
        v=ansicht(0,q[1],q[2],q[3],q[4],q[5],q[6],400,330); Z_.paste(v,(k*410,18))
    ImageDraw.Draw(Z_).text((2,0),f"{i} {HH[i]['a']} "+" | ".join(f"d{q[7]:.0f} n{q[8][0]:.2f},{q[8][1]:.2f} L{q[9]:.1f}" for q in o),fill=(255,110,110)); R.append(Z_)
o=Image.new("RGB",(1230,350*len(R))); [o.paste(v,(0,350*k)) for k,v in enumerate(R)]; o.save(S+"ring_c/such.jpg",quality=88)
