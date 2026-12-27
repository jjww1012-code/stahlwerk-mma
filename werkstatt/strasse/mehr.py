# sucht fuer die noch groben Haeuser ALLE 360-Grad-Fotos vor der Front (nicht nur zwei), laedt sie, rechnet die Richtung nach
# und traegt die sicheren vorn in zuord_weit.json ein.   MAXF=5 venv/bin/python strasse/mehr.py
import json,glob,os,sys,math,time,subprocess,collections,concurrent.futures as cf
os.chdir(os.path.dirname(os.path.abspath(__file__))); sys.path.insert(0,".")
import numpy as np
Z=json.load(open("zuord_weit.json"));A=json.load(open("weit.json"));M=json.load(open("mass2.json"))
AUS={x["id"] for f in glob.glob("../orte/fass_aus_*.json") for x in json.load(open(f))}
FER={x.get("id") for f in glob.glob("../orte/fass_*.json") if "_aus_" not in f for x in json.load(open(f))}
L={i for f in glob.glob("liste_*.json") for i in json.load(open(f))}
R=[i for i in AUS-FER-L if str(i) in M and str(i) in Z]
from pyproj import Transformer
T=Transformer.from_crs(4326,25832,always_xy=True); P=[p for p in A if (A[p].get("fov") or 0)>300 and A[p].get("c") and A[p].get("az") is not None]
e,n=T.transform([A[p]["c"][0] for p in P],[A[p]["c"][1] for p in P]); X=np.array(e)-444000; Y_=-(np.array(n)-5401000); print("grob",len(R),"360-Fotos",len(P),flush=True)
def guete(m,cx,cz):
    LF,HH=m["LF"],m["H"]; o,d,nn=m["o"],m["d"],m["nn"]
    if LF<6 or HH<4 or LF>45: return 0
    c=(o[0]+d[0]*LF/2,o[2]+d[2]*LF/2); vx,vz=cx-c[0],cz-c[1]; D=math.hypot(vx,vz); dn=vx*nn[0]+vz*nn[2]; fr=dn/max(D,.1)
    if fr<.66 or dn<5.5 or dn>30: return 0
    return fr*min(1,(2.1+dn*math.tan(math.radians(60)))/HH)*(1-max(0,dn-16)*.012)
K={}; MAXF=int(os.environ.get("MAXF","5"))
for i in R:
    m=M[str(i)]; c=(m["o"][0]+m["d"][0]*m["LF"]/2,m["o"][2]+m["d"][2]*m["LF"]/2); j=np.where(np.hypot(X-c[0],Y_-c[1])<36)[0]
    q=sorted(((guete(m,X[k],Y_[k]),P[k],float(X[k]),float(Y_[k])) for k in j),reverse=True); q=[x for x in q if x[0]>.6]; w=[]
    for x in q:   # Standorte verteilen
        if all(math.hypot(x[2]-y[2],x[3]-y[3])>2.5 for y in w): w.append(x)
        if len(w)>=MAXF: break
    if w: K[i]=w
F=sorted({x[1] for w in K.values() for x in w}); print("Haeuser mit 360-Foto davor",len(K),"Fotos",len(F),"fehlen",sum(not os.path.exists(f"sd/{p}.jpg") for p in F),collections.Counter(len(w) for w in K.values()),flush=True)
if os.environ.get("NUR"): sys.exit()
def lade(p):
    f=f"sd/{p}.jpg"
    if os.path.exists(f) and os.path.getsize(f)>5000: return 1
    for t in range(5):
        if subprocess.run(["curl","-sSfL","-m","40","-A","curl","-o",f+".tmp",A[p]["a"].get("sd") or A[p]["a"]["hd"]],capture_output=True).returncode==0: os.rename(f+".tmp",f); time.sleep(.2); return 1
        time.sleep(4*(t+1))
    return 0
with cf.ThreadPoolExecutor(2) as ex: print("geladen",sum(ex.map(lade,F)),"von",len(F),flush=True)
F=[p for p in F if os.path.exists(f"sd/{p}.jpg")]
import kipp; kipp.alle(F); import yaw; V=yaw.alle(F); n=0; weg=set()
for i,w in K.items():
    g=[]
    for s,p,x,z in w:
        v=V.get(p)
        if v and v[3]>.42:
            s2=guete(M[str(i)],x+v[0],z+v[1])
            if s2>.6: c=M[str(i)]; d=math.hypot(c["o"][0]+c["d"][0]*c["LF"]/2-x,c["o"][2]+c["d"][2]*c["LF"]/2-z); g.append([round(s2,3),p,round(x,2),round(z,2),A[p]["az"],A[p]["fov"],round(d,1)])
    if g: g.sort(key=lambda q:-q[0]-.4*V[q[1]][3]); Z[str(i)]=g+[q for q in Z[str(i)] if q[1] not in {h[1] for h in g}]; weg.add(str(i)); n+=1
print("Haeuser mit sicherem Foto",n,"von",len(R))
import shutil; shutil.copy("zuord_weit.json","../alt2/zuord_weit_vor_mehr.json"); shutil.copy("kal3.json","../alt2/kal3_vor_mehr.json")
json.dump(Z,open("zuord_weit.json.neu","w")); os.replace("zuord_weit.json.neu","zuord_weit.json")
Q=json.load(open("kal3.json")); Q={k:v for k,v in Q.items() if k.split("_")[0] not in weg}; json.dump(Q,open("kal3.json.neu","w")); os.replace("kal3.json.neu","kal3.json")
