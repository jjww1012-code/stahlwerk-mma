import sys,json,math; sys.path.insert(0,'/PROJEKT/werkstatt/tools')
from common import *
from shapely.geometry import Polygon,Point
from shapely.strtree import STRtree
W=[];seen=set()
for k in range(4):
    for e in load(f"bld{k}"):
        b=e.get("bounds")
        if not b or e["id"] in seen: continue
        c=ll([ (b["minlon"]+b["maxlon"])/2 ],[(b["minlat"]+b["maxlat"])/2])[0]
        if math.hypot(c[0]-60,c[1])>1100: continue
        for r in rings(e)[:1]:
            p=Polygon(r)
            if p.area<25: continue
            seen.add(e["id"]); t=e.get("tags",{}); W.append(dict(id=e["id"],a=(t.get("addr:street","")+" "+t.get("addr:housenumber","")).strip(),n=t.get("name",""),b=t.get("building",""),lv=t.get("building:levels",""),c=[round(float(p.centroid.x),1),round(float(p.centroid.y),1)],ar=round(p.area),p=[[round(float(x),2),round(float(z),2)] for x,z in r]))
P=[Polygon(w["p"]) for w in W]; T_=STRtree(P)
poi=load("poi"); 
for e in poi:
    t=e.get("tags",{}); n=t.get("name")
    if not n or not(t.get("shop") or t.get("amenity") or t.get("tourism")): continue
    if "lat" in e: q=ll([e["lon"]],[e["lat"]])[0]
    else: continue
    if math.hypot(q[0]-60,q[1])>1100: continue
    i=int(T_.nearest(Point(*q)))
    if P[i].distance(Point(*q))<4: W[i].setdefault("s",[]).append(n)
json.dump(W,open(SP+"/orte/haeuser.json","w"),ensure_ascii=False)
print(len(W),sum(1 for w in W if w["a"]))
for w in sorted(W,key=lambda w:w["a"]):
    if w["a"].startswith(("Merkurstraße 6","Augustaplatz","Leopoldsplatz")): print(w["id"],w["a"],w["n"],w["c"],w["ar"],w.get("s",""))
