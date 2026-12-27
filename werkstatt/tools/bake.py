# usage: bake.py prep | bake.py chunks [cx0 cx1] | with REGION=bb
from common import *
import bld,time
from sites_cfg import SITES,SK,FSH,boxes
from scipy.ndimage import gaussian_filter,map_coordinates
from concurrent.futures import ProcessPoolExecutor
W=NC*CS//4+1; O=-HALF*CS
RW={"motorway":6.0,"trunk":5.0,"primary":4.2,"secondary":3.6,"tertiary":3.2,"unclassified":2.8,"residential":2.8,"living_street":2.6,"service":1.9,"motorway_link":3,"trunk_link":3,"primary_link":3,"secondary_link":2.8,"tertiary_link":2.8,"raceway":5,"busway":3.2,"road":2.6}
PW={"pedestrian":3.0,"footway":1.1,"cycleway":1.3,"steps":1.1,"corridor":1}
TW={"track":1.45,"path":0.6,"bridleway":0.9}
SPD={"motorway":120,"trunk":90,"primary":60,"secondary":55,"tertiary":45,"unclassified":45,"residential":30,"living_street":12,"service":12,"motorway_link":60,"trunk_link":50,"primary_link":45,"secondary_link":45,"tertiary_link":40}
def samp(H,p):
    p=np.asarray(p,float); f=np.clip((p[...,1]-O)/4,0,W-1.001); g=np.clip((p[...,0]-O)/4,0,W-1.001); j=f.astype(np.int64); i=g.astype(np.int64); f=f-j; g=g-i
    return (H[j,i]*(1-g)+H[j,i+1]*g)*(1-f)+(H[j+1,i]*(1-g)+H[j+1,i+1]*g)*f
def dens(g,step=4.0):
    d=np.hypot(*np.diff(g,axis=0).T); out=[g[:1]]
    for i,l in enumerate(d):
        k=max(1,int(math.ceil(l/step))); t=np.arange(1,k+1)[:,None]/k; out.append(g[i]+(g[i+1]-g[i])*t)
    return np.concatenate(out)
def ways0():
    ways=[]; nid={}
    for w in load("roads"):
        h=w["tags"]["highway"]; t=w["tags"]
        k="r" if h in RW else "p" if h in PW else "t" if h in TW else None
        if not k: continue
        g=geom(w); hw={**RW,**PW,**TW}[h]
        area=t.get("area")=="yes" and len(g)>3
        try: hw=min(12,max(1.2,float(t["width"].replace(",",".").split()[0])/2)) if "width" in t and k=="r" else hw
        except Exception: pass
        if k=="r" and "lanes" in t:
            try: hw=max(hw,int(t["lanes"])*1.65)
            except Exception: pass
        if k=="r" and h in("residential","unclassified","tertiary") and t.get("oneway")=="yes": hw=min(hw,2.4)
        ow={"yes":1,"-1":-1}.get(t.get("oneway"),1 if h in("motorway","motorway_link") or t.get("junction")=="roundabout" else 0)
        lay=1 if t.get("bridge") not in(None,"no") else -1 if t.get("tunnel") in("yes","building_passage") and t.get("tunnel")!="building_passage" else 0
        ways.append(dict(id=w["id"],k=k,h=h,g=g,hw=hw,n=w["nodes"],area=area,ow=ow,lay=lay,name=t.get("name") or t.get("ref") or "",sf=t.get("surface",""),sp=SPD.get(h,20),bus=t.get("access") in("private","no")))
    pickle.dump(ways,open(SP+"/raw/ways0.pkl","wb"),4); print("ways0",len(ways),flush=True)
def burn():
    t0=time.time(); H=np.load(SP+"/raw/H4.npy"); ways=pickle.load(open(SP+"/raw/ways0.pkl","rb"))
    # node heights : raw terrain; tunnel/bridge interior nodes by laplace
    nh={}; free=set(); fixed=set()
    for w in ways:
        for n in w["n"]: (free if w["lay"] else fixed).add(n)
    for w in ways:
        for n,p in zip(w["n"],w["g"]): nh.setdefault(n,p)
    ks=list(nh); P=np.array([nh[k] for k in ks]); hh=samp(H,P); idx={k:i for i,k in enumerate(ks)}; hh=hh.astype(float)
    deg={}
    for w in ways:
        if w["lay"]:
            for n in(w["n"][0],w["n"][-1]): deg[n]=deg.get(n,0)+1
    fr=np.array([ (k in free and k not in fixed and not(deg.get(k)==1)) for k in ks])
    E_=[]
    for w in ways:
        if w["lay"]:
            for a,b,p,q in zip(w["n"],w["n"][1:],w["g"],w["g"][1:]): E_.append((idx[a],idx[b],1/max(.5,np.hypot(*(p-q)))))
    import scipy.sparse as ss, scipy.sparse.linalg as sl
    if E_ and fr.any():
        E_=np.array(E_); a,b,wt=E_[:,0].astype(int),E_[:,1].astype(int),E_[:,2]; N=len(ks)
        A=ss.coo_matrix((np.r_[wt,wt],(np.r_[a,b],np.r_[b,a])),(N,N)).tocsr(); Dg=ss.diags(np.asarray(A.sum(1)).ravel()+1e-9); Lp=(Dg-A).tocsr()
        f=np.where(fr)[0]; x=np.where(~fr)[0]; hh[f]=sl.spsolve(Lp[f][:,f].tocsc(),-Lp[f][:,x]@hh[x])
    print("ways",len(ways),"laplace",fr.sum(),time.time()-t0,flush=True)
    # profiles + burn
    segs={"r":[],"p":[],"t":[]}
    for w in ways:
        yn=hh[[idx[n] for n in w["n"]]]; g=w["g"]; d=np.r_[0,np.cumsum(np.hypot(*np.diff(g,axis=0).T))]
        q=dens(g,6.0); dq=np.r_[0,np.cumsum(np.hypot(*np.diff(q,axis=0).T))]; 
        if w["lay"] or len(q)<3: y=np.interp(dq,d,yn)
        else:
            y=samp(H,q); y[0]=yn[0]; y[-1]=yn[-1]
            for _ in range(3): y[1:-1]=(y[:-2]+2*y[1:-1]+y[2:])/4
        w["q"]=np.c_[q[:,0],y,q[:,1]].astype(np.float32); w["yn"]=yn.astype(np.float32)
        if w["lay"]==0 and not w["area"] and w["k"]!="p" and w["h"] not in("path",):
            for a,b in zip(w["q"],w["q"][1:]): segs[w["k"]].append((a[0],a[2],a[1],b[0],b[2],b[1],w["hw"]))
    split("w",ways,lambda w:w["g"]); del ways
    r=np.array(segs["r"]+segs["t"],np.float64).copy(); del segs
    out=np.lib.format.open_memmap(SP+"/raw/H4b.npy","w+",np.float32,(W,W)); st=960
    for j in range(0,W,st):           # Streifen, damit wenig RAM gebraucht wird
        j1=min(W,j+st); h=np.array(H[j:j1]); h2=h.copy(); B=np.full(h.shape,1e9,np.float32); z0=O+j*4.
        m=(np.minimum(r[:,1],r[:,4])<z0+(j1-j)*4+20)&(np.maximum(r[:,1],r[:,4])>z0-20); q=r[m].copy()
        if len(q): L.burn(h2,B,W,j1-j,O,z0,4.0,q,len(q),2.,5.5,0.)
        w=np.clip((5.5-B)/3.0,0,1); out[j:j1]=h*(1-w)+h2*w
    out.flush(); print("burn",time.time()-t0,flush=True)
def split(k,objs,gf,pad=20):
    d={}
    for i,o in enumerate(objs):
        g=gf(o); a,b=g.min(0)-pad,g.max(0)+pad
        for x in range(int(a[0]//CS),int(b[0]//CS)+1):
            for z in range(int(a[1]//CS),int(b[1]//CS)+1):
                if -30<=x<30 and -30<=z<30: d.setdefault((x,z),[]).append(i)
    os.makedirs(SP+"/raw/sp",exist_ok=True)
    for (x,z),l in d.items(): pickle.dump([objs[i] for i in l],open(f"{SP}/raw/sp/{k}_{x}_{z}.pkl","wb"),4)
def areas():
    t0=time.time(); ways=[w for w in pickle.load(open(SP+"/raw/ways0.pkl","rb")) if w["area"]]
    # areas
    A=[]
    for el in (e for k_ in ("land","water","rail") for e in load(k_)):
        t=el["tags"]; k=None; lu=t.get("landuse"); na=t.get("natural"); le=t.get("leisure"); ae=t.get("aeroway")
        if na=="water" or t.get("waterway")=="riverbank" or lu in("basin","reservoir") or le=="swimming_pool": k="water"
        elif lu=="forest" or na=="wood": k="forest"
        elif lu in("vineyard","orchard"): k="vine"
        elif lu in("farmland",): k="farm"
        elif lu in("residential","commercial","retail","allotments") or le=="garden": k="town"
        elif lu in("industrial",): k="ind"
        elif ae in("apron",) or t.get("amenity")=="parking" and el["type"]=="way": k="asphalt"
        elif lu=="railway": k="gravel"
        elif lu in("quarry",) or na in("bare_rock","scree","sand") : k="rock"
        elif na in("scrub","heath"): k="scrub"
        elif le in("pitch","track"): k="pitch"
        elif le in("park","golf_course","dog_park","playground") or lu in("grass","village_green","cemetery","recreation_ground","meadow","flowerbed","greenfield") or na in("grassland","shrubbery"): k="park"
        if k:
            rs=rings(el)
            if rs: A.append((k,rs))
        elif el["type"]=="way":
            g=geom(el); wv=t.get("waterway"); rl=t.get("railway")
            if g is None or len(g)<2 or t.get("tunnel") in("yes","culvert"): continue
            if wv in("river","stream","canal","ditch"): A.append(("wline",g,{"river":4.5,"canal":4,"stream":0.9,"ditch":.5}[wv]*(1 if wv!="river" else (6 if t.get("name") in("Rhein","Rhin") else 2.2 if t.get("name")=="Murg" else 1))))
            elif rl in("rail","light_rail","tram","funicular"): A.append(("rail",g,1.9,rl,t.get("bridge") not in(None,"no")))
            elif ae in("runway","taxiway"): A.append(("aero",g,22.5 if ae=="runway" else 9))
            elif t.get("barrier") in("wall","fence","hedge","retaining_wall","city_wall"): A.append(("bar",g,t["barrier"]))
    for w in ways:
        if w["area"]: A.append(("paved",[w["g"]]))
    split("a",A,lambda a:a[1][0] if isinstance(a[1],list) else a[1]); P=load("poi"); pp=ll([p["lon"] for p in P],[p["lat"] for p in P]); split("p",[(p["tags"],c,p["id"]) for p,c in zip(P,pp)],lambda q:q[1][None],0)
    print("areas",len(A),time.time()-t0,flush=True)
def blds():
    t0=time.time(); H=np.load(SP+"/raw/H4.npy",mmap_mode="r")
    # buildings to chunks
    import glob,shutil
    shutil.rmtree(SP+"/raw/bc",ignore_errors=True); os.makedirs(SP+"/raw/bc"); n=0; occ=np.zeros((NC*8,NC*8),bool); K=set()
    def flush(ch):
        for (i,j),l in ch.items():
            K.add((i,j)); open(f"{SP}/raw/bc/{i}_{j}.pkl","ab").write(pickle.dumps(l,4))
            for b in l:
                c=(b["w"] or b["r"])[0][0][0]; u,v=int((c[0]-O)//64),int((c[2]-O)//64)
                if 0<=u<NC*8 and 0<=v<NC*8: occ[max(0,v-1):v+2,max(0,u-1):u+2]=True
    for f in glob.glob(SP+"/raw/b/*.pkl"):
        ch={}
        for b in pickle.load(open(f,"rb")):
            for k in("w","r"):
                b[k]=[[np.stack([r[:,0],r[:,2],-r[:,1]],1) for r in (rr[:-1] if len(rr)>1 else rr for rr in R)] for R in b[k]]
                b[k]=[R for R in b[k] if len(R[0])>=3]
            a=np.concatenate([R[0] for R in (b["w"] or b["r"])]) if (b["w"] or b["r"]) else None
            if a is None: continue
            c=a.mean(0); ch.setdefault((int(c[0]//CS),int(c[2]//CS)),[]).append(b); n+=1
        flush(ch)
    ch={}
    m=0
    for q in range(4):
        for el in load(f"bld{q}"):
            rs=rings(el)
            if not rs: continue
            c=rs[0].mean(0); i,j=int((c[0]-O)//64),int((c[1]-O)//64)
            if not(0<=i<NC*8 and 0<=j<NC*8) or occ[j,i]: continue
            t=el["tags"]
            try: h=float(t.get("height","").split()[0])
            except Exception:
                try: h=float(t["building:levels"])*3+.5
                except Exception: h=3 if t["building"] in("garage","garages","shed") else 6
            y=float(samp(H,rs[0]).min())
            b=bld.extrude(rs,y,h,"gable" if h<14 else "flat")
            if b: b.update(f={"garage":"_2463","garages":"_2463","shed":"_2723","industrial":"_2112","church":"_3041"}.get(t["building"],"_1010"),st=t.get("addr:street"),nr=t.get("addr:housenumber"),name=t.get("name"),h=h); ch.setdefault((int(c[0]//CS),int(c[1]//CS)),[]).append(b); m+=1
    flush(ch); print("buildings",n,"osm",m,"chunks",len(K),time.time()-t0,flush=True)
def cover():
    """Bebauungsdichte (4 m Raster, weichgezeichnet)"""
    import glob; from PIL import Image,ImageDraw
    im=Image.new("L",(W,W)); dr=ImageDraw.Draw(im)
    for f in glob.glob(SP+"/raw/bc/*.pkl"):
        for b in rd(f):
            for R in b["r"]:
                q=(R[0][:,[0,2]]-O)/4
                if len(q)>2: dr.polygon([tuple(v) for v in q.tolist()],fill=255)
    a=np.asarray(im).astype(np.float32); np.save(SP+"/raw/cov.npy",gaussian_filter(a,4.5).astype(np.uint8)); print("cover ok",flush=True)
_G={}
def init(): _G["H"]=np.load(SP+"/raw/H4b.npy",mmap_mode="r"); _G["C"]=np.load(SP+"/raw/cov.npy",mmap_mode="r")
ZONES=[(s["o"],s["d"],s["box"][0],s["box"][1],-s["box"][2],0.) for s in SITES]+[(FSH["o"],FSH["d"],-56.,56.,-78.,4.)]
def flat(h,x0,z0):
    X,Z=np.meshgrid(x0+np.arange(h.shape[1])*4.,z0+np.arange(h.shape[0])*4.)
    for (ox,oy,oz),(nx,nz),a,b,c,d in ZONES:
        if abs(ox-x0-256)>420 or abs(oz-z0-256)>420: continue
        u=(X-ox)*nz-(Z-oz)*nx; v=(X-ox)*nx+(Z-oz)*nz; q=np.maximum(np.maximum(a-u,u-b),np.maximum(c-v,v-d))
        h=np.where(q<.6,oy-.16,np.where(q<5.2,np.minimum(h,oy-.05),h))
    return h
def inzone(x,z,m=0.):
    for (ox,oy,oz),(nx,nz),a,b,c,d in ZONES:
        u=(x-ox)*nz-(z-oz)*nx; v=(x-ox)*nx+(z-oz)*nz
        if a-m<u<b+m and c-m<v<d+m: return True
    return False
def rd(f):
    o=[]
    if os.path.exists(f):
        with open(f,"rb") as h:
            while True:
                try: o+=pickle.load(h)
                except EOFError: break
    return o
def enc(d): return np.clip(np.round(127.5-d*20),0,255).astype(np.uint8)
def chunk(a):
    cx,cz,out=a; G=_G; x0,z0=cx*CS,cz*CS; H=G["H"]; i,j=(cx+HALF)*128,(cz+HALF)*128
    h=flat(np.array(H[j:j+129,i:i+129]),x0,z0); ws,ar,ps=[rd(f"{SP}/raw/sp/{k}_{cx}_{cz}.pkl") for k in "wap"]
    bs=rd(f"{SP}/raw/bc/{cx}_{cz}.pkl")
    hs=lambda x,z:float(map_coordinates(h,[[(z-z0)/4],[(x-x0)/4]],order=1,mode="nearest")[0])
    N=514; ox,oz=x0-.5,z0-.5
    dA,dB,dC,dD,dP=[np.full((N,N),12.,np.float32) for _ in range(5)]
    M4=130; lo=x0-2,z0-2
    lc=[np.full((M4,M4),40.,np.float32) for _ in range(4)]   # forest, farm, town, vine
    def S(g,q,hw,r=12.):
        s=np.c_[q[:-1],q[1:],np.full(len(q)-1,hw)].astype(np.float64).copy(); L.segs(g,N,ox,oz,1.,s,len(s),r)
    def Pl(g,n,o0,o1,c,rs,r):
        p=np.concatenate(rs).astype(np.float64).copy(); L.poly(g,n,o0,o1,c,p,np.array([len(q) for q in rs],np.int32),len(rs),r)
    # built-up test
    bc=np.array([(b["w"] or b["r"])[0][0][0][[0,2]] for b in bs]) if bs else np.zeros((0,2))
    segm=[];mk=[];props=[];graph=[];br=bld.Mesh()
    for a in ar:
        k=a[0]
        if k=="wline": S(dD,a[1],a[2])
        elif k=="rail": S(dC,a[1],a[2])
        elif k=="aero": S(dA,a[1],a[2])
        elif k=="water": Pl(dD,N,ox,oz,1.,a[1],12.)
        elif k=="asphalt": Pl(dA,N,ox,oz,1.,a[1],12.)
        elif k=="paved": Pl(dB,N,ox,oz,1.,a[1],12.)
        elif k=="park": Pl(dP,N,ox,oz,1.,a[1],12.)
        elif k in("gravel",): Pl(dC,N,ox,oz,1.,a[1],12.)
        n={"forest":0,"farm":1,"town":2,"ind":2,"vine":3,"scrub":3}.get(k)
        if n is not None: Pl(lc[n],M4,lo[0],lo[1],4.,a[1],40.)
    for w in ws:
        g=w["q"][:,[0,2]].astype(float)
        inc=((g[:,0]>=x0)&(g[:,0]<x0+CS)&(g[:,1]>=z0)&(g[:,1]<z0+CS))
        if w["lay"]==0 and not w["area"]:
            if w["k"]=="r":
                S(dA,g,w["hw"]); 
                if w["h"] not in("motorway","trunk","motorway_link","trunk_link","service","raceway") and len(bc):
                    m=g[len(g)//2]; dd=np.min(np.hypot(bc[:,0]-m[0],bc[:,1]-m[1]))
                    if dd<45: S(dB,g,w["hw"]+(2.4 if w["h"]!="living_street" else 1.4)); w=dict(w); w["side"]=1
            elif w["k"]=="p": S(dB if (w["sf"] not in("gravel","fine_gravel","ground","dirt","compacted","unpaved") and w["h"]!="footway") or w["sf"] in("asphalt","paving_stones","sett","concrete","paved") or w["h"]=="pedestrian" else dC,g,w["hw"])
            else: S(dA if w["sf"]=="asphalt" else dC,g,w["hw"])
        elif w["lay"]!=0 and w["k"] in("r","p","t") and (g[:,0].min()//CS,g[:,1].min()//CS)==(cx,cz): bridge(br,w,H)
        if w["k"]=="r" and inc.any():
            graph.append(dict(i=w["id"],a=w["n"][0],b=w["n"][-1],n=w["n"],p=np.c_[w["g"],w["yn"]][:,[0,2,1]].round(1).ravel().tolist(),o=w["ow"],s=w["sp"],w=round(w["hw"],1),h=w["h"],t=w["name"],l=w["lay"],pv=int(w["bus"])))
            # markings
            if w["lay"]==0 and w["h"] in("motorway","trunk","primary","secondary","tertiary") and w["hw"]>=2.8:
                q=dens(w["g"],3.); d=np.diff(q,axis=0); l=np.hypot(d[:,0],d[:,1]); 
                dash=(np.arange(len(d))//(2))%2==0
                for s,(p,dd,ll_) in enumerate(zip(q[:-1],d,l)):
                    if ll_<.2 or not(x0<=p[0]<x0+CS and z0<=p[1]<z0+CS): continue
                    nn=np.array([-dd[1],dd[0]])/ll_
                    if not w["ow"] and dash[s]: mk.append((p,p+dd,nn*0.07,0))
                    if w["h"] in("motorway","trunk") or (w["h"]=="primary" and not w.get("side")):
                        for sg in(-1,1): mk.append((p+nn*sg*(w["hw"]-.35),p+dd+nn*sg*(w["hw"]-.35),nn*.07,0))
                        if w["ow"] and dash[s]: mk.append((p,p+dd,nn*.07,0))
            # lamps + parked cars
            if w["lay"]==0 and w.get("side"):
                q=dens(w["g"],1.); 
                for s in range(8,len(q)-6,1):
                    p=q[s]; 
                    if not(x0<=p[0]<x0+CS and z0<=p[1]<z0+CS): continue
                    dd=q[s+1]-p if s+1<len(q) else p-q[s-1]; l=np.hypot(*dd)
                    if l<.1: continue
                    nn=np.array([-dd[1],dd[0]])/l; ro=math.atan2(dd[0],dd[1]); hsh=(w["id"]*31+s*17)%97
                    if s%32==8: sg=1 if (s//32)%2 else -1; props.append((1,p+nn*sg*(w["hw"]+1.9),ro+(math.pi/2 if sg>0 else -math.pi/2)))
                    elif s%7==3 and w["h"] in("residential","unclassified","living_street") and w["hw"]>=2.3 and hsh<34: props.append((2,p+nn*(w["hw"]+.4),ro+(math.pi if hsh%2 else 0)))
    # dichte Innenstadt: Hoefe gepflastert
    cc=np.array(G["C"][max(0,j-1):j+130,max(0,i-1):i+130]).astype(np.float32)/255
    if cc.max()>.3 and cc.shape==(131,131):
        g=(np.arange(N)-.5)/4+1; dd=map_coordinates(cc,np.meshgrid(g,g,indexing="ij"),order=1); pv=np.maximum((.31-dd)*22,-dP); pv=np.maximum(pv,-dD+.3); dB=np.minimum(dB,pv).astype(np.float32)
    # crossings
    wn={}
    for w in ws:
        if w["k"]=="r":
            for t,n in enumerate(w["n"]): wn[n]=(w,t)
    MKV=[];MKI=[]
    trees=[]; pois=[]
    TY={"bench":3,"waste_basket":4,"post_box":5,"recycling":6,"vending_machine":7,"bicycle_parking":8,"parking_meter":9}
    for t,c,pid in ps:
        am=t.get("amenity"); hw=t.get("highway")
        if t.get("natural")=="tree": trees.append((c[0],c[1],1.0 if t.get("leaf_type")=="needleleaved" else 0.0))
        elif hw=="crossing" and pid in wn and t.get("crossing") in("zebra","marked","uncontrolled","traffic_signals"):
            w,k=wn[pid]; g=w["g"]; a=g[max(0,k-1)];b=g[min(len(g)-1,k+1)]; d=(b-a)/max(.1,np.hypot(*(b-a))); nn=np.array([-d[1],d[0]])
            for s in np.arange(-w["hw"]+.4,w["hw"]-.2,1.0): mk.append((c+nn*s-d*1.6,c+nn*s+d*1.6,nn*.25,0))
        elif am in TY: 
            ro=math.radians(float(t["direction"])) if t.get("direction","").replace(".","").isdigit() else None
            if ro is None:
                best=None
                for w in ws:
                    dd=np.hypot(w["g"][:,0]-c[0],w["g"][:,1]-c[1]); q=int(dd.argmin())
                    if best is None or dd[q]<best[0]: best=(dd[q],w["g"],q)
                if best is not None:
                    g,q=best[1],best[2]; e=g[min(q+1,len(g)-1)]-g[max(q-1,0)]; nn=np.array([-e[1],e[0]]); nn=nn if nn@(g[q]-c)>0 else -nn; ro=math.atan2(nn[0],nn[1])
                else: ro=0
            props.append((TY[am],c,ro))
        elif hw=="bus_stop":
            best=None
            for w in ws:
                if w["k"]!="r": continue
                q=dens(w["g"],2.); dd=np.hypot(q[:,0]-c[0],q[:,1]-c[1]); k=int(dd.argmin())
                if best is None or dd[k]<best[0]: best=(dd[k],q,k)
            ro=0
            if best:
                q,k=best[1],best[2]; e=q[min(k+1,len(q)-1)]-q[max(k-1,0)]; nn=np.array([-e[1],e[0]]); nn=nn if nn@(q[k]-c)>0 else -nn; ro=math.atan2(nn[0],nn[1])
            props.append((10 if t.get("shelter")!="no" else 11,c,ro)); pois.append(dict(k="stop",n=t.get("name",""),p=[round(float(v),1) for v in c]))
        elif hw=="traffic_signals": props.append((12,c,0))
        elif am=="hunting_stand": props.append((13,c,(pid%628)/100))
        elif am=="fountain": props.append((14,c,0)); 
        elif t.get("natural")=="rock": props.append((15,c,(pid%628)/100))
        if t.get("name") and (am or t.get("shop") or t.get("tourism") or t.get("natural")=="peak" or t.get("place") or t.get("leisure") or t.get("historic")):
            pois.append(dict(k=am or t.get("shop") or t.get("tourism") or t.get("natural") or t.get("place") or t.get("leisure") or t.get("historic"),n=t["name"],p=[round(float(v),1) for v in c]))
    # buildings
    M=bld.Mesh(); names=[]
    skip=[s for s in SKIP if s[0]//CS-1<=cx<=s[0]//CS+1]
    addr=[]; SB=[q for s_ in SITES if abs(s_["o"][0]-x0-256)<330 and abs(s_["o"][2]-z0-256)<330 for q in boxes(s_)]
    for b in bs:
        al=(b["w"] or b["r"]); q=np.concatenate([r[0] for r in al]); c=q.mean(0)
        if any(math.hypot(c[0]-s[0],c[2]-s[1])<s[2] for s in skip): continue
        st=None
        if b.get("name") in SK and abs(c[0]+415)<90 and abs(c[2]+850)<90: continue
        inf=bld.add_building(M,b,boxes=SB)
        if b.get("name"): names.append(dict(n=b["name"],p=[round(float(v),1) for v in(inf["c"][0],inf["base"],inf["c"][1])],h=round(float(inf["h"]),1)))
        if b.get("nr") and b.get("st"): addr.append([b["st"]+" "+b["nr"],round(float(inf["c"][0]),1),round(float(inf["c"][1]),1)])
    # marking mesh
    if mk:
        a=np.array([[p-o,p+o,q+o,q-o] for p,q,o,_ in mk]).reshape(-1,2)
        y=map_coordinates(h,[(a[:,1]-z0)/4,(a[:,0]-x0)/4],order=1,mode="nearest")+.035
        MKV=np.c_[a[:,0],y,a[:,1]].astype(np.float32).round(3); k=np.arange(len(mk))[:,None]*4; MKI=(k+np.array([[0,1,2,0,2,3]])).reshape(-1).astype(np.int32)
    lcw=[np.clip(.5-d/10,0,1) for d in lc]
    # no forest on roads
    mp=np.stack([enc(d) for d in(dA,dB,dC,dD)],-1)
    dk=[(s_["o"][0]+s_["d"][1]*s_["op"][0][0]+s_["d"][0]*2,s_["o"][2]-s_["d"][0]*s_["op"][0][0]+s_["d"][1]*2) for s_ in SITES]
    props=[p for p in props if not inzone(p[1][0],p[1][1],.4) and not any(math.hypot(p[1][0]-a,p[1][1]-b)<4.5 for a,b in dk)]; trees=[t for t in trees if not inzone(t[0],t[1],2)]
    pr=np.array([(t,c[0],hs(c[0],c[1]),c[1],r) for t,c,r in props],np.float32) if props else np.zeros((0,5),np.float32)
    tr=np.array([(x,hs(x,z),z,k) for x,z,k in trees],np.float32) if trees else np.zeros((0,4),np.float32)
    md={"h":h.astype(np.float32).round(2)}; md.update(M.secs("b")); md["lc"]=(np.stack(lcw,-1)*255).astype(np.uint8)
    pack(f"{out}/m_{cx}_{cz}.bin",dict(names=names,pois=pois),md)
    hd={"map":mp,"pr":pr,"tr":tr}; hd.update(br.secs("r"))
    if len(mk): hd["kv"]=MKV; hd["ki"]=MKI
    pack(f"{out}/n_{cx}_{cz}.bin",dict(g=graph,ad=addr),hd)
    # overview colour 8 px per 64 m => 64x64 per chunk
    f=lambda a,s:a.reshape(64,s,64,s).mean((1,3))
    fo,fa,to,vi=[f(l[1:129,1:129],2) for l in lcw]; ro=f((dA[1:513,1:513]<0)*1.,8); wa=f((dD[1:513,1:513]<0)*1.,8); pa=f((dB[1:513,1:513]<0)*1.,8)
    col=np.full((64,64,3),(88,112,52),float)
    for wgt,c in((fa,(142,132,82)),(vi,(104,120,56)),(to,(112,120,84)),(fo,(34,54,28)),(np.clip(pa*1.2,0,1),(130,126,118)),(np.clip(ro*1.6,0,1),(92,92,94)),(np.clip(wa*1.5,0,1),(44,70,82))): col=col*(1-wgt[...,None])+np.array(c)*wgt[...,None]
    if M.k:
        V=np.concatenate(M.v); C=np.concatenate(M.c); r=C[:,3]>=200; px=((V[r]-(x0,0,z0))/8).astype(int); k=(px[:,0]>=0)&(px[:,0]<64)&(px[:,2]>=0)&(px[:,2]<64)
        col[px[k,2],px[k,0]]=C[r][k,:3]*.9
    return cx,cz,col.astype(np.uint8),M.k
def bridge(br,w,H):
    q=w["q"].astype(float); hw=w["hw"]+(.8 if w["lay"]>0 else 1.0); d=np.gradient(q[:,[0,2]],axis=0); d/=np.maximum(np.hypot(d[:,0],d[:,1]),1e-6)[:,None]; n=np.c_[-d[:,1],d[:,0]]
    s=np.r_[0,np.cumsum(np.hypot(*np.diff(q[:,[0,2]],axis=0).T))]
    P=lambda o,y:np.c_[q[:,0]+n[:,0]*o,q[:,1]+y,q[:,2]+n[:,1]*o]
    def strip(A,B,c,st):   # quad strip, A->B across; two-sided not needed: normal from cross
        for i in range(len(q)-1):
            v=np.array([A[i],B[i],B[i+1],A[i+1]]); nn=np.cross(v[1]-v[0],v[3]-v[0]); l=np.linalg.norm(nn)
            if l<1e-6: continue
            nn/=l; wd=np.linalg.norm(A[i]-B[i]); br.add(v,np.array([0,1,2,0,2,3]),nn,np.array([[0,s[i]],[wd,s[i]],[wd,s[i+1]],[0,s[i+1]]]),(wd,0),[int(k*255) for k in c]+[st])
    R=w["hw"]
    if w["lay"]>0:
        strip(P(R,.03),P(-R,.03),(.3,.3,.31),1)
        for a in(1,-1):
            I_,O_=P(a*R,.03),P(a*hw,.03); T0,T1=P(a*(hw-.25),1.05),P(a*hw,1.05); U=P(a*hw,-1.0); In=P(a*(hw-.25),.03)
            f=(lambda x,y,c,t: strip(x,y,c,t) if a>0 else strip(y,x,c,t))
            f(In,P(a*R,.03),(.55,.54,.52),2); f(T0,In,(.6,.58,.55),2); f(T1,T0,(.6,.58,.55),2); f(U,T1,(.6,.58,.55),2)
        strip(P(-hw,-1.0),P(hw,-1.0),(.5,.49,.47),2)
    else:
        Hc=5.4 if w["k"]=="r" else 2.8
        strip(P(hw,.03),P(-hw,.03),(.27,.27,.28),1)
        for a in(1,-1):
            f=(lambda x,y,c,t: strip(x,y,c,t) if a>0 else strip(y,x,c,t))
            f(P(a*hw,Hc*.62),P(a*hw,.03),(.80,.78,.72),3); f(P(a*hw*.72,Hc*.93),P(a*hw,Hc*.62),(.62,.61,.58),3)
        strip(P(-hw*.72,Hc*.93),P(hw*.72,Hc*.93),(.5,.5,.48),4)
SKIP=[]
if os.path.exists(SP+"/raw/skip.json"): SKIP=json.load(open(SP+"/raw/skip.json"))
if __name__=="__main__":
    if sys.argv[1] in("ways0","burn","areas","blds","cover"): globals()[sys.argv[1]]()
    else:
        out=OUT+"/data/bb"; os.makedirs(out,exist_ok=True)
        R=[int(v) for v in sys.argv[2:6]] if len(sys.argv)>5 else [-30,30,-30,30]
        J=[(x,z,out) for x in range(R[0],R[1]) for z in range(R[2],R[3]) if math.hypot(max(abs(x+.5)-.5,0)*CS,max(abs(z+.5)-.5,0)*CS)<15600]
        if len(sys.argv)>6: J=[j for j in J if not os.path.exists(f"{out}/n_{j[0]}_{j[1]}.bin")]
        json.dump(dict(sites=SITES,fsh=FSH),open(out+"/sites.json","w"))
        t0=time.time(); ov=np.load(SP+"/raw/ov.npy") if os.path.exists(SP+"/raw/ov.npy") else np.full((NC*64,NC*64,3),(60,80,40),np.uint8)
        nv=0
        with ProcessPoolExecutor(int(os.environ.get('NP','3')),initializer=init) as ex:
            for k,(cx,cz,c,v) in enumerate(ex.map(chunk,J,chunksize=4)):
                ov[(cz+HALF)*64:(cz+HALF)*64+64,(cx+HALF)*64:(cx+HALF)*64+64]=c; nv+=v
                if k%300==0: print(k,len(J),int(time.time()-t0),"s",nv,flush=True)
        np.save(SP+"/raw/ov.npy",ov); print("done",len(J),nv,time.time()-t0)
