import sys; sys.path[:0]=["/PROJEKT/werkstatt/orte","/PROJEKT/werkstatt/tools"]
from prof_bahn import *
from common import load,geom
for i in load("roads"):
    if i["id"] in(25795389,36741663,36741666,40990377): print(i["id"],geom(i).round(1).tolist())
for k in((4,-2),(5,-2),(3,-1),(4,-1)):
    f="n_%d_%d.bin"%k; m,_,_=pk(f); print(k,list(m["_s"]), {q:len(m[q]) for q in m if q!="_s" and hasattr(m[q],"__len__")})
    if "rv" in m["_s"]:
        v=sec(f,"rv",np.float32).reshape(-1,3)
        for s in(557,955,1012):
            p,u=pt(s); d=(v[:,[0,2]]-p)@u; e=(v[:,[0,2]]-p)@np.array([-u[1],u[0]]); w=v[(abs(d)<12)&(abs(e)<16)]
            if len(w):
                q=np.c_[(w[:,[0,2]]-p)@u,(w[:,[0,2]]-p)@np.array([-u[1],u[0]]),w[:,1]]; print(s,len(w),"gelaende",round(h(*p),1)); print(np.unique(q.round(1),axis=0)[:40].tolist())
    for q in m.get("sites",[])[:3]: print(q)
    a=sec(f,"tr",np.float32) if "tr" in m["_s"] else []; print("tr",len(a)//4)
    a=sec(f,"pr",np.float32) if "pr" in m["_s"] else []; print("pr",len(a)); 
    if k in((3,-1),(5,-2)): print(np.array(a).reshape(-1,6)[:30].round(1).tolist() if len(a)%6==0 else a[:60])
