from common import *
from bake import rd
from shapely.geometry import Polygon,Point,LineString
from shapely.ops import unary_union
def fp(b):
    P=[]
    for R in b["r"]:
        try:
            p=Polygon(R[0][:,[0,2]]).buffer(0)
            if p.area>.5: P.append(p)
        except Exception: pass
    return unary_union(P).buffer(.05).buffer(-.05) if P else Polygon()
def at(x,z,r=0,cache={}):
    o=[]; k=(int(x//CS),int(z//CS))
    for i in(-1,0,1):
        for j in(-1,0,1):
            q=(k[0]+i,k[1]+j)
            if q not in cache: cache[q]=[(b,fp(b)) for b in rd(f"{SP}/raw/bc/{q[0]}_{q[1]}.pkl")]
            for b,p in cache[q]:
                if p.distance(Point(x,z))<=r: o.append((q,b,p))
    return o
if __name__=="__main__":
    for n,x,z,r in [("home",238,31,0),("gym",6.7,-347,0),("netto",260.8,144.8,3),("apt",114,-100,0),("villa",125,224,0),("rest",85,-70,0),("fsh",-428,-845,0),("bahnhof",-400,-880,0),("bahnhof2",-380,-820,0),("term",-11044,-2200,0),("kurhaus",-135,-94,0),("trink",-98,-255,0)]:
        for q,b,p in at(x,z,r):
            y=np.concatenate([R[0][:,1] for R in b["w"]+b["r"]]); g=p if p.geom_type=="Polygon" else max(p.geoms,key=lambda a:a.area)
            s=g.simplify(.35); c=np.array(s.exterior.coords)
            print(n,q,b.get("st"),b.get("nr"),b.get("name"),"y",y.min().round(1),y.max().round(1),"A",round(p.area),"w",len(b["w"]),"poly",[(float(a.round(1)),float(d.round(1))) for a,d in c][:40])
