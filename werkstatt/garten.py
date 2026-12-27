# Wohngebiete: Rasen statt Pflaster, Einfahrten, Terrassenrand, Gartenbaeume, Hecken.   GAME=... garten.py cx,cz ... | --alle
import sys,os,json,math,time,shutil,glob; import numpy as np
T="/PROJEKT/werkstatt"; G=os.environ["GAME"]; ARG=sys.argv[1:]; sys.argv=sys.argv[:1]; sys.path.insert(0,T+"/tools")
import bake; from bake import L,rd,enc,CS,SP; from common import pack; from infill import rd as lies
from scipy.spatial import cKDTree; from scipy.ndimage import map_coordinates
D=G+"/data/bb/"; ORIG=T+"/orte/orig_n/"; N=514
def init():
    global HS,C,A,KD,HK
    HS=json.load(open(T+"/orte/haeuser_weit.json")); C=np.array([h["c"] for h in HS]); A=np.array([h["ar"] for h in HS],float); KD=cKDTree(C)
    F=json.load(open(D+"fass.json")); hc=[np.mean(np.array(x["p"])[:,:2],0) for x in F if x.get("hide")]; S=json.load(open(D+"sites.json")); HK=cKDTree(np.array(hc)); 
def mach(k):
    cx,cz=k; f=f"n_{cx}_{cz}.bin"; src=ORIG+f
    if not os.path.exists(D+f): return 0,0,0
    if not os.path.exists(src): shutil.copy2(D+f,src)
    m,s=lies(src); 
    if "map" not in s: return 0,0,0
    x0,z0=cx*CS,cz*CS; ox,oz=x0-.5,z0-.5; mid=[x0+256,z0+256]
    if math.hypot(mid[0]-131,mid[1]+122)<450: return 0,0,0
    mp=np.frombuffer(s["map"],np.uint8).reshape(N,N,4).copy(); alt=(127.5-mp[...,1].astype(np.float32))/20
    ix=[i for i in KD.query_ball_point(mid,430) if A[i]>28]
    if not ix or alt.min()>0: return 0,0,0
    # Gewicht Wohngebiet auf 8-m-Raster: kleine Haeuser im Umkreis
    g=np.arange(-8,CS+17,8.); X,Z=np.meshgrid(x0+g,z0+g); sa=np.zeros_like(X); sn=np.zeros_like(X)
    for i in ix:
        w=np.exp(-((X-C[i][0])**2+(Z-C[i][1])**2)/(2*38.**2)); sa+=w*A[i]; sn+=w
    mw=sa/np.maximum(sn,1e-6); st=lambda a,b,x:np.clip((x-a)/(b-a),0,1)
    W=(1-st(270,380,mw))*st(650,850,np.hypot(X-131,Z+122))*(sn>1e-3)
    d,_=HK.query(np.c_[X.ravel(),Z.ravel()]); W*=st(45,70,d.reshape(X.shape))
    if W.max()<.3: return 0,0,0
    q=(np.arange(N)-.5+8)/8; W=map_coordinates(W,np.meshgrid(q,q,indexing="ij"),order=1,mode="nearest").astype(np.float32)
    dB=np.full((N,N),12.,np.float32)
    def S(g,q,hw,r=12.):
        a=np.c_[q[:-1],q[1:],np.full(len(q)-1,hw)].astype(np.float64).copy(); L.segs(g,N,ox,oz,1.,a,len(a),r)
    def Pl(g,rs,r=12.):
        p=np.concatenate(rs).astype(np.float64).copy(); L.poly(g,N,ox,oz,1.,p,np.array([len(q) for q in rs],np.int32),len(rs),r)
    ws,ar=[rd(f"{SP}/raw/sp/{t}_{cx}_{cz}.pkl") for t in "wa"]; R=[]
    for a in ar:
        if a[0]=="paved": Pl(dB,a[1])
    for w in ws:
        g=w["q"][:,[0,2]].astype(float)
        if w["lay"]!=0 or w["area"]: continue
        if w["k"]=="r":
            if w["h"] in("motorway","trunk","motorway_link","trunk_link","raceway"): continue
            ne=KD.query(g[len(g)//2])[0]<45; se=w["h"]!="service" and ne
            if se: S(dB,g,w["hw"]+(2.4 if w["h"]!="living_street" else 1.4))
            R.append((g,w["hw"],se))
        elif w["k"]=="p" and ((w["sf"] not in("gravel","fine_gravel","ground","dirt","compacted","unpaved") and w["h"]!="footway") or w["sf"] in("asphalt","paving_stones","sett","concrete","paved") or w["h"]=="pedestrian"): S(dB,g,w["hw"])
    gw=lambda x,z:W[min(513,max(0,int(z-z0+1))),min(513,max(0,int(x-x0+1)))]
    seg=np.concatenate([np.c_[g[:-1],g[1:]] for g,_,_ in R]) if R else np.zeros((0,4)); hof=np.full((N,N),12.,np.float32); nd=0
    for i in ix:
        c=C[i]
        if not(x0-30<c[0]<x0+CS+30 and z0-30<c[1]<z0+CS+30) or gw(*c)<.5: continue
        P=np.array(HS[i]["p"],float); S(hof,P,.55)          # Traufstreifen
        if len(seg) and A[i]>45:
            a=seg[:,:2]; b=seg[:,2:]-a; t=np.clip(((c-a)*b).sum(1)/np.maximum((b*b).sum(1),1e-6),0,1); p=a+b*t[:,None]; dd=np.hypot(*(p-c).T); j=int(dd.argmin())
            if dd[j]<34: S(hof,np.array([c,p[j]]),1.35 if HS[i]["id"]%3 else 2.3); nd+=1
    frei=np.minimum(dB,alt+16*W); neu=np.minimum(frei,np.where(W>.4,hof,12.)); neu=np.where(W>.02,neu,alt); mp[...,1]=enc(neu)
    way=np.minimum((127.5-mp.astype(np.float32)).min(-1)/20,neu); rn=np.random.default_rng((cx+99)*1000+cz+99)
    at=lambda F,x,z:F[min(513,max(0,int(z-z0+1))),min(513,max(0,int(x-x0+1)))]; h=np.frombuffer(s["h"],np.float32).reshape(129,129) if "h" in s else np.frombuffer(lies(D+f"m_{cx}_{cz}.bin")[1]["h"],np.float32).reshape(129,129)
    hs=lambda x,z:float(map_coordinates(h,[[(z-z0)/4],[(x-x0)/4]],order=1,mode="nearest")[0]); inn=lambda x,z:x0+1<x<x0+CS-1 and z0+1<z<z0+CS-1
    import shapely; from shapely.strtree import STRtree
    PO=[shapely.Polygon(HS[i]["p"]).buffer(0) for i in ix]; TR=STRtree(PO); weit=lambda x,z,r:len(TR.query(shapely.Point(x,z),predicate="dwithin",distance=r))==0
    tr=[]; hk=[]
    for i in ix:            # Baeume im Garten
        c=C[i]
        if not inn(*c) or gw(*c)<.6 or A[i]<60 or rn.random()>.55: continue
        for _ in range(6):
            r=rn.uniform(8,17); a=rn.uniform(0,6.28); x,z=c[0]+r*math.cos(a),c[1]+r*math.sin(a)
            if inn(x,z) and at(way,x,z)>1.6 and weit(x,z,3.6): tr+=[x,hs(x,z),z,1. if rn.random()<.18 else 0.]; break
    for g,hw,se in R:       # Hecken hinter dem Gehweg, Haus fuer Haus
        if len(g)<2: continue
        q=bake.dens(g,2.); v=np.diff(q,axis=0); l=np.hypot(*v.T)
        for sg in(-1,1):
            for a,e,ll in zip(q[:-1],v,l):
                if ll<.8: continue
                nn=np.array([-e[1],e[0]])/ll*sg; o=hw+(2.4 if se else 0)+.75; p=a+e/2+nn*o
                if not inn(*p) or at(W,*p)<.7 or at(way,*p)<.42: continue
                dd,j=KD.query(p+nn*7)
                if dd>17 or HS[j]["id"]%7<3 or not weit(p[0],p[1],1.1): continue      # etwa jedes zweite Grundstueck
                hk.append((p[0],p[1],math.atan2(e[1],e[0]),ll+.12,[.95,1.25,1.6,1.1][HS[j]["id"]%4]))
    sec={t:np.frombuffer(b,np.uint8) for t,b in s.items()}; sec["map"]=mp; sec["tr"]=np.concatenate([np.frombuffer(s.get("tr",b""),np.float32),np.array(tr,np.float32)]); sec["hk"]=np.array(hk,np.float32).reshape(-1)
    pack(D+f+".neu",m,sec); os.replace(D+f+".neu",D+f); return nd,len(tr)//4,len(hk)
if __name__=="__main__":
    os.makedirs(ORIG,exist_ok=True)
    K=[tuple(int(q) for q in os.path.basename(f)[2:-4].split("_")) for f in sorted(glob.glob(D+"n_*.bin"))] if ARG==["--alle"] else [tuple(map(int,a.split(","))) for a in ARG]; t=time.time()
    from concurrent.futures import ProcessPoolExecutor as X
    with X(3,initializer=init) as ex: r=np.array(list(ex.map(mach,K,chunksize=8 if len(K)>20 else 1)))
    print("Kacheln",len(K),"geaendert",int((r.sum(1)>0).sum()),"Einfahrten, Baeume, Hecken",r.sum(0).tolist(),round(time.time()-t),"s")
