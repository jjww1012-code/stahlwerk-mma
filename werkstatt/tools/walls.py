from foot import *
W=pickle.load(open(SP+"/raw/ways0.pkl","rb")); H=np.load(SP+"/raw/H4b.npy",mmap_mode="r"); from bake import samp
for n,x,z,r in [("home",238,31,0),("gym",6.7,-347,0),("netto",260.8,144.8,3),("apt",114,-100,0),("villa",125,224,0),("rest",85,-70,0),("term",-11044,-2200,0),("bahnhof",-400,-880,0)]:
    q,b,p=at(x,z,r)[0]; g=p if p.geom_type=="Polygon" else max(p.geoms,key=lambda a:a.area); c=np.array(g.simplify(.35).exterior.coords)
    from shapely.geometry.polygon import orient
    c=np.array(orient(g.simplify(.35),1).exterior.coords)
    print("==",n)
    nw=[w for w in W if np.hypot(w["g"][:,0]-x,w["g"][:,1]-z).min()<90 and w["lay"]==0]
    for a,d in zip(c,c[1:]):
        L_=np.hypot(*(d-a)); 
        if L_<4: continue
        m=(a+d)/2; t=(d-a)/L_; o=np.array([t[1],-t[0]])
        if g.contains(Point(*(m+o))): o=-o
        P=m+o*1.5; best=min((LineString(w["g"]).distance(Point(*P)),w["name"],w["h"]) for w in nw if len(w["g"])>1); near=len(at(P[0],P[1],0))
        print("  ",a.round(1),d.round(1),"L",L_.round(1),"out",o.round(2),"road",[best[0].__round__(1),best[1],best[2]],"y",[round(float(samp(H,a+(d-a)*f+o*1.5)),2) for f in(.1,.5,.9)],"blocked" if near else "")
