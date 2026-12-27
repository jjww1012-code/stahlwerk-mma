from foot import *
o=np.array([-397.15,-878.7]); d=np.array([.6446,-.7645])
for n,x,z in [("halle",-428,-845),("bahnhof",-400,-880),("b2",-380,-820),("b3",-360,-850),("b4",-430,-890),("b5",-395,-850)]:
    for q,b,p in at(x,z,3):
        y=np.concatenate([R[0][:,1] for R in b["w"]+b["r"]]); g=p if p.geom_type=="Polygon" else max(p.geoms,key=lambda a:a.area)
        c=np.array(g.simplify(.4).exterior.coords)-o
        print(n,b.get("name"),"y",y.min().round(1),y.max().round(1),"A",round(p.area),[(round(float(a*d[1]-b_*d[0]),1),round(float(a*d[0]+b_*d[1]),1)) for a,b_ in c])
