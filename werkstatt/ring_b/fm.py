import sys; sys.path.insert(0,"/PROJEKT/werkstatt/ring_b")
from hilf import front,_KA
from ed import kanten
for a in sys.argv[1:]:   # id | id:a-b (Punkte der Auto-Linie) | id:k0,k1 (Polygonkanten, links->rechts)
    p=a.split(":"); i=int(p[0]); k=(tuple(int(v) for v in p[1].split("-")) if "-" in p[1] else [q for n,j in enumerate(p[1].split(",")) for q in kanten(i)[int(j)][2 if n==0 else 3:]]) if len(p)>1 else None
    kk,r=front(i,k)
    if not r: print(a,"NONE"); continue
    print(a,"LF",r["m"]["LF"],"H",r["m"]["H"],[p[:5]+[p[6]] for p in r["pr"]])
