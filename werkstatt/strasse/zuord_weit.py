# ordnet jedem Haus die besten Strassenfotos zu -> zuord.json
import json,math,collections
from pyproj import Transformer
from shapely.geometry import Polygon,LineString,Point
from shapely.strtree import STRtree
SP="/PROJEKT/werkstatt/"
T=Transformer.from_crs(4326,25832,always_xy=True); B=json.load(open("weit.json")); H=json.load(open(SP+"orte/haeuser_weit.json"))
P=[Polygon(h["p"]).buffer(0) for h in H]; tree=STRtree(P); cams=[]
for i,b in B.items():
    if b["az"] is None or b["fov"] is None: continue
    e,n=T.transform(*b["c"]); x,z=e-444000,-(n-5401000); cams.append((i,x,z,float(b["az"]),float(b["fov"]),b["t"]))
ct=STRtree([Point(c[1],c[2]) for c in cams]); out={}
for k,h in enumerate(H):
    pts=h["p"]; ring=Polygon(pts); s=1 if ring.exterior.is_ccw else -1; best=[]
    if h["ar"]<35: continue
    for a,b in zip(pts,pts[1:]):
        dx,dz=b[0]-a[0],b[1]-a[1]; L=math.hypot(dx,dz)
        if L<4: continue
        nx,nz=dz/L*s,-dx/L*s; mx,mz=(a[0]+b[0])/2,(a[1]+b[1])/2
        for j in ct.query(Point(mx,mz).buffer(45)):
            i,x,z,az,fov,t=cams[j]; vx,vz=x-mx,z-mz; d=math.hypot(vx,vz)
            if d<5 or d>45: continue
            fr=(vx*nx+vz*nz)/d
            if fr<.35: continue
            br=math.degrees(math.atan2(mx-x,-(mz-z))); rel=(br-az+180)%360-180
            if fov<300 and abs(rel)>fov/2-6: continue
            l=LineString([(x,z),(mx+nx*.6,mz+nz*.6)])
            if any(P[q].intersects(l) for q in tree.query(l) if q!=k): continue
            if P[k].buffer(-.3).intersects(l): continue
            best.append((round(fr*min(1,L/9)*(1-abs(d-15)/60)*(1.0 if t>="2020" else .6),3),i,round(x,1),round(z,1),az,fov,round(d,1),[a,b]))
    best.sort(key=lambda q:-q[0]); u=[]; se=set()
    for q in best:
        if q[1] in se: continue
        se.add(q[1]); u.append(q)
        if len(u)==2: break
    if u: out[h["id"]]=u
json.dump(out,open("zuord_weit.json","w"))
L0=(131,-122); big=[h for h in H if h["ar"]>=35]
for r0,r1 in [(0,150),(150,300),(300,500),(500,750),(750,1000)]:
    g=[h for h in big if r0<=math.hypot(h["c"][0]-L0[0],h["c"][1]-L0[1])<r1]; print(r0,r1,"Haeuser",len(g),"mit Foto",sum(h["id"] in out for h in g))
print("Haeuser mit Foto",len(out),"noetige Fotos",len({q[1] for u in out.values() for q in u}))
print(collections.Counter((h["a"] or "?").rsplit(" ",1)[0] for h in big if h["id"] in out).most_common(30))
