import json,math,random
from shapely.geometry import Polygon,Point,LineString
from shapely.strtree import STRtree
B="/PROJEKT/werkstatt/"
P=[Polygon(w["p"]).buffer(0) for w in json.load(open(B+"orte/haeuser.json"))]; T=STRtree(P); random.seed(4)
out=[]
while len(out)<6:
    x,z=random.uniform(-250,420),random.uniform(-330,330); c=Point(x,z)
    d=min(P[i].distance(c) for i in T.query(c.buffer(40)) ) if len(T.query(c.buffer(40))) else 99
    if not 4<d<9: continue
    best=(0,0)
    for a in range(0,360,15):
        r=math.radians(a); L=LineString([(x,z),(x-math.sin(r)*120,z-math.cos(r)*120)]); q=[P[i].distance(c) for i in T.query(L) if P[i].intersects(L)]; f=min(q+[120])
        if f>best[0]: best=(f,a)
    if best[0]>50: out.append(f"w:{x:.0f},1.7,{z:.0f},{best[1]},4")
print(" ".join(out))
