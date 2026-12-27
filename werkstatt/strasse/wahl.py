# waehlt die naechsten Haeuser nach aussen, deren Front wirklich gerade und ganz im Foto ist:  wahl.py <anzahl je liste> <name> <name> ...
import json,math,glob,os,sys
os.chdir(os.path.dirname(os.path.abspath(__file__))); Z=json.load(open("zuord_weit.json")); M=json.load(open("mass2.json")); H={h["id"]:h for h in json.load(open("../orte/haeuser_weit.json"))}
S=set()
for f in glob.glob("../orte/fass_*.json"):
    for x in json.load(open(f)): S.add(x.get("id"))
if os.environ.get("NEU"):   # die schnell gebauten Aussenhaeuser noch einmal richtig machen
    AUS={x["id"] for f in glob.glob("../orte/fass_aus_*.json") for x in json.load(open(f))}; S={i for f in glob.glob("../orte/fass_*.json") if "_aus_" not in f for i in [x.get("id") for x in json.load(open(f))]}|(set(H)-AUS)
for f in glob.glob("liste_*.json"):
    if f[6:-5] not in sys.argv[2:]: S|=set(json.load(open(f)))
def gut(m,q):
    sc,pid,cx,cz,az,fov,di=q[:7]; LF,HH=m["LF"],m["H"]; o,d,nn=m["o"],m["d"],m["nn"]
    if fov<300: return 0   # 70-Grad-Fotos: Kompass falsch
    if LF<6.5 or HH<4.5 or LF>45: return 0
    P=[(o[0]+d[0]*LF*t,o[2]+d[2]*LF*t) for t in (0,.25,.5,.75,1)]; c=P[2]; vx,vz=cx-c[0],cz-c[1]; D=math.hypot(vx,vz); fr=(vx*nn[0]+vz*nn[2])/max(D,.1); dn=vx*nn[0]+vz*nn[2]
    if fr<.72 or dn<6 or dn>26: return 0
    n=0
    for x,z in P:
        a=math.degrees(math.atan2(x-cx,-(z-cz)))-az; a=(a+180)%360-180
        if fov>300 or abs(a)<fov/2-1: n+=1
    vf=60 if fov>300 else math.degrees(math.atan(math.tan(math.radians(fov/2))*.75)); top=min(1,(2.1+dn*math.tan(math.radians(vf)))/HH)
    return fr*(n/5)*top if n>=4 and top>.8 else 0
R=[]
for k,v in Z.items():
    i=int(k)
    if i in S or i not in H or k not in M: continue
    b=max(gut(M[k],q) for q in v)
    if b>.62: h=H[i]; R.append((math.hypot(h["c"][0]-131,h["c"][1]+168),i,h.get("a") or "",h["c"],round(b,2)))
R.sort(); print("vor Bildpruefung",len(R)); R=R[:int(os.environ.get("VOR","260"))]
import subprocess,time,numpy as np,concurrent.futures as cf; from PIL import Image; sys.path.insert(0,"."); A=json.load(open("weit.json")); 
best={r[1]:max(range(len(Z[str(r[1])])),key=lambda k:gut(M[str(r[1])],Z[str(r[1])][k])) for r in R}
def lade(p):
    f=f"sd/{p}.jpg"
    if os.path.exists(f) and os.path.getsize(f)>5000: return 1
    for t in range(5):
        if subprocess.run(["curl","-sSfL","-m","40","-A","curl","-o",f+".tmp",A[p]["a"].get("sd") or A[p]["a"]["hd"]],capture_output=True).returncode==0: os.rename(f+".tmp",f); time.sleep(.2); return 1
        time.sleep(4*(t+1))
    return 0
with cf.ThreadPoolExecutor(2) as ex: print("Fotos",sum(ex.map(lade,sorted({Z[str(i)][best[i]][1] for i in best}))),"von",len(best),flush=True)
import kipp; kipp.alle([Z[str(i)][best[i]][1] for i in best if os.path.exists(f"sd/{Z[str(i)][best[i]][1]}.jpg")]); import yaw; os.environ["YAW"]="1"; Y=yaw.alle([Z[str(i)][best[i]][1] for i in best]); import gerade
neu=[]
for r in R:   # nur Haeuser, deren Foto eine sichere Richtung hat und damit immer noch gerade davor steht
    i=r[1]; pid=Z[str(i)][best[i]][1]; k=[n for n,q in enumerate(gerade.Z.get(i,[])) if q[1]==pid]
    if k and gut(M[str(i)],gerade.Z[i][k[0]])>.6: best[i]=k[0]; neu.append(r)
print("mit sicherer Richtung",len(neu),"von",len(R),flush=True); R=neu
def frei(i):   # Anteil der Front, der nicht Laub, Himmel oder schwarz ist
    try: im,_=gerade.ortho(i,best[i],12)
    except Exception: return 0
    a=np.asarray(im.convert("RGB"),float); h,w=a.shape[:2]; m=M[str(i)]; a=a[int(3.5*12):h-int(1.6*12),int(1.5*12):w-int(1.5*12)]; r,g,b=a[...,0],a[...,1],a[...,2]
    gruen=(g>r*1.04)&(g>b*1.08); him=(b>r*1.12)&(b>120); weiss=(r>236)&(g>236)&(b>236); dunkel=a.max(-1)<38
    return 1-float((gruen|him|weiss).mean())-.6*float(dunkel.mean())
R=[r+(round(frei(r[1]),2),) for r in R]; R=[r for r in R if r[5]>float(os.environ.get("FREI",".72"))]
N=int(sys.argv[1]); L=sys.argv[2:]; print("Kandidaten",len(R)); Q=R[:N*len(L)]; Q.sort(key=lambda r:math.atan2(r[3][1]+168,r[3][0]-131))
for j,n in enumerate(L):
    q=Q[j*N:(j+1)*N]; json.dump([r[1] for r in q],open(f"liste_{n}.json","w")); print(n,len(q),sorted({r[2].rstrip("0123456789abc -/") for r in q}),int(min(r[0] for r in q)),int(max(r[0] for r in q)))
