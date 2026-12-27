# nimmt einzelne einfache Haeuser (Nummern) aus der fertigen Karte: haus_raus.py 89133278 ...
import sys,os,json,glob
import numpy as np
W=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,W); ids=[int(x) for x in sys.argv[1:]]; sys.argv=["x"]
src=open(W+"/bruecken_neu.py").read().replace("\nmain()\n","\n"); exec(compile(src,"bn","exec"))
import shapely
from shapely.geometry import Polygon
H={h["id"]:h for h in json.load(open(W+"/orte/haeuser.json"))}
fj=BB+"/fass.json"; F=json.load(open(fj))
for i in ids:
    P=Polygon(H[i]["p"]).buffer(.75) if i!=264013088 else Polygon(H[i]["p"]).buffer(.3).union(Polygon([(242,20.5),(246,20.5),(246,38.5),(241.5,38.5)])); x0,z0,x1,z1=P.bounds
    for cx in range(int(np.floor(x0/CS)),int(np.floor(x1/CS))+1):
        for cz in range(int(np.floor(z0/CS)),int(np.floor(z1/CS))+1):
            p=f"{BB}/m_{cx}_{cz}.bin"
            if not os.path.exists(p): continue
            f=os.path.basename(p); me,g=rd(p); v=np.frombuffer(g("bv"),"f4").reshape(-1,3); ix=np.frombuffer(g("bi"),"i4").reshape(-1,3); c=v[ix].mean(1); ox=0 if abs(c[:,0].mean()-cx*CS)<CS*1.2 else cx*CS; oz=0 if abs(c[:,2].mean()-cz*CS)<CS*1.2 else cz*CS
            weg=shapely.contains_xy(P,c[:,0]+ox,c[:,2]+oz); print(i,f,"Dreiecke weg",int(weg.sum()))
            un=np.setdiff1d(np.arange(len(v)),np.unique(ix[~weg])); un=un[shapely.contains_xy(P.buffer(3),v[un,0]+ox,v[un,2]+oz)]; bc=np.frombuffer(g("bc"),"u1").reshape(-1,4).copy(); print("lose Ecken",len(un)); bc[un,3]=200
            sichern(f); raus={tuple(t) for t in ix[weg].tolist()}; se={q:np.frombuffer(g(q),"u1") for q in me["_s"]}; se["bc"]=bc.reshape(-1); se["bi"]=ix[~weg].astype("i4"); me.pop("_s"); C.pack(p,me,se)
            hp=f"{BB}/h_{cx}_{cz}.bin"
            if os.path.exists(hp):
                mh,gh=rd(hp); sh={q:np.frombuffer(gh(q),"u1") for q in mh["_s"]}; print({q:len(x) for q,x in sh.items()})
                if "ki" in sh: ki=np.frombuffer(gh("ki"),"i4").reshape(-1,3); n=len(ki); sh["ki"]=np.array([t for t in ki.tolist() if tuple(t) not in raus],"i4").reshape(-1,3); print("Stoss weg",n-len(sh["ki"])); sichern(os.path.basename(hp)); mh.pop("_s"); C.pack(hp,mh,sh)
    F=[q for q in F if not (len(q["p"])==len(H[i]["p"]) and abs(q["p"][0][0]-H[i]["p"][0][0])<.05 and abs(q["p"][0][1]-H[i]["p"][0][1])<.05)]+[dict(p=H[i]["p"],hide=True)]
json.dump(F,open(fj,"w"))
