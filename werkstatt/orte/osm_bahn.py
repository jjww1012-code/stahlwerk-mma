import sys; sys.path.insert(0,"/PROJEKT/werkstatt/tools")
from common import *
H=np.load(SP+"/raw/H4.npy",mmap_mode="r")
def h(x,z): return float(H[int(round((z+HALF*CS)/4)),int(round((x+HALF*CS)/4))])
for e in load("rail"):
    t=e.get("tags",{}); g=geom(e)
    if g is None: continue
    if t.get("railway") in("funicular","platform","station","stop") or "erkur" in str(t):
        c=g.mean(0)
        if abs(c[0]-2400)<1200 and abs(c[1]+500)<800:
            print(e["id"],t,len(g)); print([(round(a,1),round(b,1),round(h(a,b),1)) for a,b in g])
print("--- wege in der Naehe")
for e in load("roads"):
    g=geom(e)
    if g is None: continue
    d=np.hypot(g[:,0]-3047,g[:,1]+596).min(); d2=np.hypot(g[:,0]-1953,g[:,1]+366).min()
    if d<70 or d2<60: print(e["id"],{k:v for k,v in e["tags"].items() if k in("highway","name","surface","width","bridge","tunnel","layer")},[(round(a),round(b)) for a,b in g][:14], "B" if d<70 else "T")
for e in load("poi"):
    a=ll(e["lon"],e["lat"])
    if (abs(a[0]-3080)<120 and abs(a[1]+560)<120) or (abs(a[0]-1960)<90 and abs(a[1]+350)<90) or (abs(a[0]-1645)<60 and abs(a[1]+216)<60): print("P",a.round(1),e["tags"])
