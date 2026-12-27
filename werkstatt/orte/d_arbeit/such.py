import json,math,os,sys
SP="/PROJEKT/werkstatt/"
from pyproj import Transformer
from shapely.geometry import Polygon,LineString,Point
from shapely.strtree import STRtree
Q=SP+"strasse/"
T=Transformer.from_crs(4326,25832,always_xy=True)
H=json.load(open(SP+"orte/haeuser_weit.json")); M={int(k):v for k,v in json.load(open(Q+"mass2.json")).items()}
P=[Polygon(h["p"]).buffer(0) for h in H]; tree=STRtree(P); IX={h["id"]:n for n,h in enumerate(H)}
z0={**json.load(open(Q+"zuord.json")),**json.load(open(Q+"zuord_weit.json"))}
sd={f[:-4] for f in os.listdir(Q+"sd") if f.endswith(".jpg")}
W=json.load(open(Q+"weit.json"))
try:
    pa=json.load(open(Q+"alle.json")); W={**(pa if isinstance(pa,dict) else {}),**W}
except Exception as e: print(e)
C=[]
AZ=json.load(open(SP+"orte/d_arbeit/az_neu.json"))
LOK=len(sys.argv)<2
for i in (sd if LOK else W):
    b=W.get(i)
    if not b or b.get("az") is None or b.get("fov") is None: continue
    e,n=T.transform(*b["c"]); C.append((i,e-444000,-(n-5401000),float(AZ[i][0] if i in AZ else b["az"]),float(b["fov"])))
print("Kameras lokal",len(C),"von",len(sd))
ids=[int(x) for x in open(SP+"orte/d_arbeit/ids.txt").read().split()]
out={}
for i in ids:
    m=M.get(i)
    if not m or i not in IX: print("ohne Masse",i); continue
    n_=IX[i]; nn=m["nn"]; r=[]
    S=[]
    for g in m["seg"]:
        L=math.hypot(g[2]-g[0],g[3]-g[1]); k=max(1,int(L/2)); S+=[(g[0]+(g[2]-g[0])*(t+.5)/k,g[1]+(g[3]-g[1])*(t+.5)/k) for t in range(k)]
    for c in C:
        mx,mz=S[len(S)//2]; d=math.hypot(c[1]-mx,c[2]-mz)
        if d>60 or d<4: continue
        fr=((c[1]-mx)*nn[0]+(c[2]-mz)*nn[2])/d
        if fr<.3: continue
        sicht=0
        for x,z in S:
            br=math.degrees(math.atan2(x-c[1],-(z-c[2]))); rel=(br-c[3]+180)%360-180
            if c[4]<300 and abs(rel)>c[4]/2-2: continue
            l=LineString([(c[1],c[2]),(x+nn[0]*.6,z+nn[2]*.6)])
            if any(P[q].intersects(l) for q in tree.query(l)): continue
            sicht+=1
        dd=math.hypot(c[1]-S[0][0],c[2]-S[0][1])
        r.append((round(sicht/len(S)*fr*(1-abs(d-18)/70),3),c[0],round(c[1],1),round(c[2],1),c[3],c[4],round(d,1),round(sicht/len(S),2)))
    r.sort(key=lambda q:-q[0]); alt=[q[1] for q in z0.get(str(i),[])]
    out[i]=dict(alt=alt,neu=[q for q in r if q[0]>.05][:6])
json.dump(out,open(SP+"orte/d_arbeit/"+("kand.json" if LOK else "kand_alle.json"),"w"))
for i,v in out.items(): print(i,H[IX[i]]["a"],"|",[(q[0],q[1][:6]+("*" if q[1] in v["alt"] else "")+("" if q[1] in sd else "-fehlt"),q[6],q[7]) for q in v["neu"][:4]])
