# Listen aus den Haeusern von mehr.py: von allen sicher ausgerichteten Fotos das mit der freiesten Front.  wahl2.py <n> <namen>
import json,glob,os,sys,math; os.chdir(os.path.dirname(os.path.abspath(__file__))); sys.path.insert(0,"."); os.environ["YAW"]="1"
import numpy as np, gerade
from multiprocessing import get_context
H={h["id"]:h for h in json.load(open("../orte/haeuser_weit.json"))}
AUS={x["id"] for f in glob.glob("../orte/fass_aus_*.json") for x in json.load(open(f))}
FER={x.get("id") for f in glob.glob("../orte/fass_*.json") if "_aus_" not in f for x in json.load(open(f))}
L={i for f in glob.glob("liste_*.json") if f[6:-5] not in sys.argv[2:] for i in json.load(open(f))}
R=[i for i in AUS-FER-L if i in gerade.Z and i in gerade.M]
def gut(i,q):   # steht das Foto (nachgerechnet) wirklich vor der Front?
    m=gerade.M[i]; LF,HH=m["LF"],m["H"]; o,d,nn=m["o"],m["d"],m["nn"]
    if LF<6 or HH<3.5 or LF>42 or gerade.Y[q[1]][3]<GY: return 0
    vx,vz=q[2]-o[0]-d[0]*LF/2,q[3]-o[2]-d[2]*LF/2; D=math.hypot(vx,vz); dn=vx*nn[0]+vz*nn[2]
    if dn<5.5 or dn>25 or dn/max(D,.1)<.72 or dn<LF*.32: return 0
    return dn/D*min(1,(2.1+dn*1.73)/HH)*(1-max(0,dn-15)*.015)
GY=float(os.environ.get("GY",".46"))
def frei(a):
    i,k=a
    try: im,_=gerade.ortho(i,k,10,[0,0,0])
    except Exception: return i,k,0
    a=np.asarray(im.convert("RGB"),float); h,w=a.shape[:2]; a=a[35:h-16,15:w-15]
    if a.size<900: return i,k,0
    r,g,b=a[...,0],a[...,1],a[...,2]; gr=(g>r*1.04)&(g>b*1.08); hi=(b>r*1.12)&(b>120)&(a.mean(-1)>150); we=(r>250)&(g>250)&(b>250); du=a.max(-1)<30
    return i,k,1-float((gr|hi|we).mean())-.6*float(du.mean())
if __name__=="__main__":
    J=[(i,k) for i in R for k in range(len(gerade.Z[i])) if os.path.exists(f"sd/{gerade.Z[i][k][1]}.jpg")]
    with get_context("fork").Pool(3) as P: E=P.map(frei,J,4)
    B={}
    for i,k,f in E: q=gerade.Z[i][k]; g=gut(i,q); g and B.setdefault(i,[]).append((round(f*g,3),round(f,2),q[1]))
    ZW=json.load(open("zuord_weit.json")); hist=np.histogram([max(v)[1] for v in B.values()],[-9,.3,.4,.5,.6,.7,.8,1.1]); print("Haeuser",len(R),"mit Foto",len(B),"Freiheit",hist[0].tolist())
    for i,v in B.items():
        w={p:s for s,f,p in v}
        for q in ZW[str(i)]:
            q[0]=w.get(q[1],-1)
        ZW[str(i)].sort(key=lambda q:-(w.get(q[1],-1)))
    json.dump(ZW,open("zw.neu","w")); os.replace("zw.neu","zuord_weit.json")
    K=json.load(open("kal3.json")); K={k:v for k,v in K.items() if int(k.split("_")[0]) not in B}; json.dump(K,open("k.neu","w")); os.replace("k.neu","kal3.json")
    G=[i for i,v in B.items() if max(v)[1]>float(os.environ.get("FREI",".5"))]; G.sort(key=lambda i:math.hypot(H[i]["c"][0]-131,H[i]["c"][1]+168)); N=int(sys.argv[1])
    for j,n in enumerate(sys.argv[2:]):
        q=G[j*N:(j+1)*N]
        if q: json.dump(q,open(f"liste_{n}.json","w")); print(n,len(q))
