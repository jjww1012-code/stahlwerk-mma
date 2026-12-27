from common import *
from PIL import Image
Image.open(OUT+"/data/bb/over.wtx").convert("RGB").resize((1000,1000)).save(SP+"/ov.jpg")
n=0;bad=[]
for el in load("land"):
    t=el["tags"]
    if t.get("landuse")=="forest" or t.get("natural")=="wood":
        n+=1
        if el["type"]=="relation":
            rs=rings(el); nm=sum(1 for m in el["members"] if m.get("geometry")); nulls=sum(1 for m in el["members"] if m.get("geometry") for p in m["geometry"] if not p)
            bad.append((el["id"],t.get("name"),len(el["members"]),nm,nulls,len(rs),max([len(r) for r in rs],default=0),sum(np.allclose(r[0],r[-1]) for r in rs)))
print(n); bad.sort(key=lambda b:-b[2]); print(*bad[:12],sep="\n")
