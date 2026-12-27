import sys,math,json,os
sys.argv=["x"]; sys.path.insert(0,"/PROJEKT/werkstatt/orte/d_arbeit")
import ueber as u
from shapely.geometry import Polygon,LineString
from shapely.strtree import STRtree
fertig={h["id"] for h in json.load(open(u.SP+"orte/fass_st_d.json"))}; P=[Polygon(h["p"]).buffer(0) for h in u.H]; T=STRtree(P); I=[h["id"] for h in u.H]
C=[]
for f in u.sd:
    try: C.append(u.cam(f[:14]))
    except Exception: pass
R={}
for k,h in enumerate(u.H):
    if h["id"] not in u.ids or h["id"] in fertig: continue
    L=[]
    for c in C:
        d0=math.hypot(h["c"][0]-c[1],h["c"][1]-c[2])
        if d0>75: continue
        sp=[]
        ring=P[k].exterior; n=int(ring.length)
        for j in range(n):
            q=ring.interpolate(j); d=math.hypot(q.x-c[1],q.y-c[2]); y=(math.degrees(math.atan2(q.x-c[1],-(q.y-c[2])))-c[3]+180)%360-180
            if abs(y)>min(c[4]/2,180)-1: continue
            l=LineString([(c[1],c[2]),(c[1]+(q.x-c[1])*(1-.15/d),c[2]+(q.y-c[2])*(1-.15/d))])
            if any(P[m].intersects(l) for m in T.query(l) if not P[m].contains(l.boundary.geoms[0])): continue
            sp.append((y,d))
        if len(sp)>3:
            w=max(a for a,_ in sp)-min(a for a,_ in sp); L.append((round(w,1),c[0][:8],round(min(d for _,d in sp)),round((min(a for a,_ in sp)+max(a for a,_ in sp))/2),round(c[4])))
    L.sort(reverse=True); R[h["id"]]=L[:8]; print(h["id"],h["a"],round(math.hypot(*h["c"])),"|"," ".join(f"{a[1]}:{a[0]}°/{a[2]}m/{a[3]}" for a in L[:6]))
json.dump(R,open(u.SP+"orte/d_arbeit/sicht.json","w"))
