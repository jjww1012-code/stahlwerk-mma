import sys; sys.path[:0]=["/PROJEKT/werkstatt/orte","/PROJEKT/werkstatt/tools"]
from prof_bahn import *
import json
from common import load,geom,ll
H={h["id"]:h for h in json.load(open("/PROJEKT/werkstatt/orte/haeuser_weit.json")) if h["id"] in(601774243,263934923,138999095,799044065,1486899625)}
def loc(o,a,P): 
    a=np.array(a)/np.hypot(*a); s=np.array([-a[1],a[0]]); return [(round(float((np.array(p)-o)@a),2),round(float((np.array(p)-o)@s),2)) for p in P]
print("TAL lokal (Ursprung Gleis s=0, x bergauf, z sued)")
for i in(601774243,1486899625): print(i,loc(np.array([1962.5,-370.4]),(9.54,-3.94),H[i]["p"]))
print("BERG lokal (Ursprung s=1102.6)")
for i in(138999095,799044065): print(i,loc(np.array([3032.1,-595.5]),(.9976,-.0685),H[i]["p"]))
def grid(x0,x1,z0,z1,st=4):
    print("      "+" ".join(f"{x:6d}" for x in range(x0,x1+1,st)))
    for z in range(z0,z1+1,st): print(f"{z:6d}"," ".join(f"{h(x,z):6.1f}" for x in range(x0,x1+1,st)))
print("TAL"); grid(1928,1984,-388,-324)
print("BERG"); grid(3016,3096,-624,-548)
print("TUNNEL"); grid(2516,2584,-588,-540)
print("kreuzungen")
from shapely.geometry import LineString
tr=LineString([pt(s)[0] for s in np.arange(-20,1125,5)])
for e in load("roads"):
    g=geom(e)
    if g is None or len(g)<2: continue
    if abs(g[:,0].mean()-2500)>900 or abs(g[:,1].mean()+500)>700: continue
    l=LineString(g)
    if l.intersects(tr):
        q=l.intersection(tr); q=q if q.geom_type=="Point" else list(q.geoms)[0]
        print(round(tr.project(q)-20),(round(q.x),round(q.y)),e["id"],{k:v for k,v in e["tags"].items() if k in("highway","name","surface","width","bridge","tunnel","layer")})
