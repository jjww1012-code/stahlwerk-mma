import sys,os; exec(open("/PROJEKT/werkstatt/ring_c/waende.py").read().split("ids=json")[0])
from shapely.strtree import STRtree
S_={s["id"]:s for s in json.load(open(S+"orte/fass_st_c.json"))}
src=open(S+"haus.py").read(); src=src.replace("        o,nn,d,L,ev,ts,Q=w\n","        o,nn,d,L,ev,ts,Q=w\n        print('  WAND vorn' if id(w) in vorne else '  wand',round(x0,1),'L',round(L,1),'tr',round(ev+o[1]-Y0,1),'y %.1f..%.1f Flaeche %.0f%%'%(Q.bounds[1]+o[1]-Y0,Q.bounds[3]+o[1]-Y0,100*Q.area/max(.1,(Q.bounds[2]-Q.bounds[0])*(Q.bounds[3]-Q.bounds[1])))) if id(w) in vorne else None\n")
ns={"__name__":"x"}; exec(compile(src,"haus","exec"),ns)
for i in [int(x) for x in sys.argv[1].split(",")]:
    p=Polygon(H[i]["p"]).buffer(0); a,b,c,d=p.bounds; print(i,H[i]["a"])
    for kx in range(int(a//512),int(c//512)+1):
        for kz in range(int(b//512),int(d//512)+1):
            k=ns["kachel"](kx,kz)
            if not k or not k.ok: continue
            m=k.v[k.i].mean(1); N=k.n[k.i[:,0]]; q=m-N*np.array([.45,0,.45]); pj=p.buffer(.05); I=[t for t in np.where((q[:,0]>a)&(q[:,0]<c)&(q[:,2]>b)&(q[:,2]<d))[0] if pj.contains(Point(q[t,0],q[t,2]))]
            s=S_.get(i) or dict(id=i,a="",col="#ffffff",f={}); r=ns["haus"](s,p,lambda x,z:False,k,I); print("  Kachel",kx,kz,"Dreiecke",len(I),"Elemente",len(r[4]),"von",sum(e[-1]["n"] if isinstance(e[-1],dict) else 1 for e in s["f"].get("el",[])))
