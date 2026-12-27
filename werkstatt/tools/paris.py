# Paris um den Louvre: gleiche Backstrasse wie Baden-Baden, eigener Ursprung (Pyramide = 0,0)
import sys,os,json,math,pickle,time
import numpy as np
import common
from pyproj import Transformer
from shapely.geometry import Polygon,Point,box as Bx
SP0=common.SP; PR=SP0+"/pr"; Y=34.0
common.T=Transformer.from_crs(4326,25831,always_xy=True); _e,_n=common.T.transform(2.335846,48.861020); common.E0,common.N0=_e,_n; common.SP=PR
import bld,bake
from PIL import Image
bake.SP=PR; bake.SITES=[]; bake.ZONES=[]; bake.SKIP=[(0,0,13)]
bld.WALL=[(0.93,0.88,0.77),(0.90,0.85,0.74),(0.95,0.91,0.82),(0.88,0.82,0.70),(0.92,0.87,0.78),(0.96,0.92,0.84),(0.86,0.81,0.72),(0.94,0.89,0.80)]
ZN=[(0.42,0.46,0.51),(0.47,0.50,0.54),(0.38,0.42,0.47),(0.44,0.46,0.49)]
_ab=bld.add_building; _ex=bld.extrude
R=(-7,6,-6,6)
def off(r,d):
    a=np.roll(r,1,0); b=np.roll(r,-1,0); e1=r-a; e2=b-r; e1/=np.linalg.norm(e1,axis=1)[:,None]; e2/=np.linalg.norm(e2,axis=1)[:,None]
    n1=np.c_[e1[:,1],-e1[:,0]]; n2=np.c_[e2[:,1],-e2[:,0]]; k=1+(n1*n2).sum(1); return r+(n1+n2)/np.maximum(k,.35)[:,None]*d
def clean(r):
    r=np.asarray(r,float); 
    if np.allclose(r[0],r[-1]): r=r[:-1]
    k=np.hypot(*(r-np.roll(r,1,0)).T)>.35; r=r[k]
    if len(r)<3: return r
    a=r-np.roll(r,1,0); b=np.roll(r,-1,0)-r; s=np.abs(a[:,0]*b[:,1]-a[:,1]*b[:,0])/(np.hypot(*a.T)*np.hypot(*b.T)); return r[s>.03]
def extrude(rs,y0,h,roof="flat"):
    rs=[c for c in (clean(r) for r in rs) if len(c)>2]
    if not rs: return None
    b=_ex(rs,y0,h,"flat")
    if not b or h<9 or h>45: return b
    O=[r[:,[0,2]].astype(float) for r in b["r"][0]]; A=Polygon(O[0]).buffer(0).area
    if A<45: return b
    for d,rh in((2.1,3.3),(1.2,2.6)):
        I=None
        for sg in(1,-1):
            try:
                J=[off(o,d*sg) for o in O]; P=Polygon(J[0],J[1:]); P0=Polygon(O[0],O[1:])
                if P.is_valid and P.area<P0.area*.97 and P.area>P0.area*.3 and P0.buffer(.01).contains(P): I=J; break
            except Exception: pass
        if I: break
    if not I: return b
    y1=y0+h; f3=lambda p,y:np.array([p[0],y,p[1]],np.float32); r=[]; X=[]
    for o,i_ in zip(O,I):
        for k in range(len(o)):
            q=(k+1)%len(o); r.append([np.array([f3(o[k],y1),f3(o[q],y1),f3(i_[q],y1+rh),f3(i_[k],y1+rh)])])
    r.append([np.array([f3(p,y1+rh) for p in i_]) for i_ in I])
    o,i_=O[0],I[0]
    for k in range(len(o)):         # Gauben
        q=(k+1)%len(o); e=o[q]-o[k]; L=np.hypot(*e)
        if L<4: continue
        e/=L; m=(i_[q]+i_[k])/2-(o[q]+o[k])/2; nn=np.array([-e[1],e[0]]); nn=nn if nn@m>0 else -nn; dd=abs(nn@m); N=int((L-2.4)//3.3)+1
        if N>40: continue
        for j in range(N):
            c=o[k]+e*(L/2+(j-(N-1)/2)*3.3)+nn*.28; w=.62; t=rh*.86; back=nn*(dd*t/rh-.28)
            p=lambda s,y,z=0.:f3(c+e*s+nn*z,y1+y)
            a0=np.array([p(-w,.28),p(w,.28),p(w,t),p(-w,t)]); X.append((a0,(.90,.87,.80)))
            g=np.array([p(-w+.17,.42,-.03),p(w-.17,.42,-.03),p(w-.17,t-.2,-.03),p(-w+.17,t-.2,-.03)]); X.append((g,(.10,.12,.15)))
            ct,cb=c+back,c; T=[f3(cb-e*(w+.1)-nn*.14,y1+t+.02),f3(cb+e*(w+.1)-nn*.14,y1+t+.02),f3(ct+e*(w+.1),y1+t+.1),f3(ct-e*(w+.1),y1+t+.1)]; X.append((np.array(T),(.36,.40,.45)))
            for s in(-w,w): X.append((np.array([p(s,.28),p(s,t),f3(ct+e*s,y1+t)]),(.42,.46,.51)))
    b["r"]=r; b["x"]=(X,A); return b
def add(M,b,boxes=(),**k):
    al=(b["w"] or b["r"])[0][0]; sd=(int(abs(al[0,0])*7)*7919^int(abs(al[0,2])*5)*104729)&0xffff; nm=b.get("name") or ""; L=b.get("lv",0)
    st=6 if b["h"]>9 and sd%5<3 else 1; w=None
    if L: st=1; w=(0.90,0.84,0.71)
    if b["h"]<7: st=0
    if b["h"]>30 and not L: st=1
    r=_ab(M,b,wallc=w,roofc=ZN[sd%4],st=st)
    for v,c in (b.get("x") or ([],0))[0]:
        t=bld.tri([v],None)
        if t is None: continue
        v,ix,n=t; cen=np.array([(al[0,0]),0,(al[0,2])])
        if n[1]<-.3: n=-n; ix=ix.reshape(-1,3)[:,[0,2,1]].reshape(-1)
        M.add(v,ix,n,v[:,:2],(0,0),bld.rgba(c,200)); 
        if len(v)==3 : M.add(v,ix.reshape(-1,3)[:,[0,2,1]].reshape(-1),-n,v[:,:2],(0,0),bld.rgba(c,200))
    return r
bld.extrude=extrude; bld.add_building=add
def prep():
    os.makedirs(PR+"/raw/osm",exist_ok=True); os.makedirs(PR+"/raw/b",exist_ok=True); d=json.load(open(SP0+"/raw/osm/paris.json"))["elements"]; F={k:[] for k in("roads","land","water","rail","poi","bld0","bld1","bld2","bld3")}; lv=None; seine=[]
    for x in d:
        t=x.get("tags",{})
        if x["type"]=="node": F["poi"].append(x); continue
        if "highway" in t and x["type"]=="way":
            if t.get("tunnel") in("yes","building_passage") or str(t.get("layer","0")).startswith("-") or t.get("indoor")=="yes" or t["highway"] in("corridor","construction","elevator","proposed"): continue
            F["roads"].append(x); continue
        if "building" in t and t["building"]!="no":
            if t.get("layer","0").startswith("-") or t.get("location")=="underground" or t.get("name")=="Carrousel du Louvre" or x["id"] in(375076234,227483542) or "Pyramide" in t.get("name",""): continue
            if x["id"]==3262297: lv=x
            try: l=float(t.get("building:levels","").split(";")[0])
            except Exception: l=None
            s=x["id"]%7
            try: h=min(38,float(t["height"].split()[0]))
            except Exception: h=(max(l-1,1)*3.2+1.2 if l and l>2 else l*3.4+.5 if l else 16.5+s*.6)
            t["height"]=str({3262297:21.0}.get(x["id"],h)); t["building:levels"]="6"; F["bld0"].append(x); continue
        if "building:part" in t:
            if t.get("name","").startswith("Pavillon"): t["building"]="yes"; t["height"]="28"; F["bld0"].append(x)
            continue
        if t.get("waterway"): 
            if t["waterway"]=="river": seine.append(x)
            continue
        F["land"].append(x)
    from pyproj import Transformer
    T=Transformer.from_crs(4326,25831,always_xy=True); ox,oy=T.transform(2.335846,48.861020); g=[]
    for lx,lz in [(-57,-58),(57,-58),(57,64),(-57,64),(-57,-58)]:
        X=-.315*lx-.949*lz; Z=.949*lx-.315*lz; lo,la=T.transform(ox+X,oy-Z,direction="INVERSE"); g.append({"lat":la,"lon":lo})
    F["roads"].append({"type":"way","id":999000001,"tags":{"highway":"pedestrian","area":"yes","name":"Cour Napoléon","surface":"paving_stones"},"geometry":g,"nodes":[1,2,3,4,1],"bounds":{"minlat":min(q["lat"] for q in g),"minlon":min(q["lon"] for q in g),"maxlat":max(q["lat"] for q in g),"maxlon":max(q["lon"] for q in g)}})
    for k,v in F.items(): json.dump({"elements":v},open(f"{PR}/raw/osm/{k}.json","w")); print(k,len(v))
    W=bake.W; H=np.full((W,W),Y,np.float32); n=1500; o0,o1=-3400.,-3000.; D=np.full((n,n),60.,np.float32); big=[]
    for x in F["land"]:
        if x["tags"].get("natural")=="water":
            rs=common.rings(x)
            if rs and sum(Polygon(r).buffer(0).area for r in rs)>30000: big.append(rs); print("wasser",x["type"],x["id"],[r.round().tolist()[:2] for r in rs][:3])
    for rs in big: p=np.concatenate(rs).astype(np.float64).copy(); common.L.poly(D,n,o0,o1,4.,p,np.array([len(q) for q in rs],np.int32),len(rs),60.)
    print("fluss",[(x["tags"].get("name"),common.geom(x)[[0,-1]].round().tolist()) for x in seine][:8]); pickle.dump(seine,open(PR+"/raw/seine.pkl","wb"))
    np.save(PR+"/raw/D.npy",D); j=int((o1-bake.O)/4); i=int((o0-bake.O)/4); H[j:j+n,i:i+n]=Y-7.0*np.clip((-D+1.0)/5.0,0,1); np.save(PR+"/raw/H4.npy",H); print("H",H.min(),H.max(),(D<0).mean())
def fill():
    """Haeuserbloecke ausserhalb des Datenrechtecks, damit die Stadt nicht aufhoert"""
    n=0; ch={}; rn=np.random.default_rng(3); D=np.load(PR+"/raw/D.npy"); x0,x1,z0,z1=[v*512 for v in R]
    for u in range(-60,60):
        for v in range(-70,70):
            a=.32; bx,bz=u*98.,v*76.; c=np.array([bx*math.cos(a)-bz*math.sin(a),bx*math.sin(a)+bz*math.cos(a)])
            if not(x0+60<c[0]<x1-60 and z0+60<c[1]<z1-60) or (-2560<c[0]<1385 and -1620<c[1]<1170): continue
            i,j=int((c[0]+3400)/4),int((c[1]+3000)/4)
            if 0<=i<1500 and 0<=j<1500 and D[j,i]<58: continue
            if -3260<c[0]<-2800 and 60<c[1]<1000: continue          # Champ de Mars
            t=(bx//600+bz//500)*.23; R2=np.array([[math.cos(a),-math.sin(a)],[math.sin(a),math.cos(a)]]); h=17+rn.random()*5
            q=lambda w,d:(np.array([[-w,-d],[w,-d],[w,d],[-w,d]])@R2.T+c)
            b=extrude([q(41,30),q(27,16)[::-1]],Y,h)
            if b: b["x"]=(b["x"][0][:0],0) if "x" in b else None; b.update(f="_1010",st=None,nr=None,name=None,h=h); ch.setdefault((int(c[0]//512),int(c[1]//512)),[]).append(b); n+=1
    for (i,j),l in ch.items(): open(f"{PR}/raw/bc/{i}_{j}.pkl","ab").write(pickle.dumps(l,4))
    print("fuellbloecke",n)
def lvmark():
    import glob
    for f in glob.glob(PR+"/raw/bc/*.pkl"):
        l=bake.rd(f)
        for b in l:
            if (b.get("name") or "")=="Palais du Louvre" or (b.get("name") or "").startswith("Pavillon"): b["lv"]=1; print("louvre",f[-10:],b["h"],len(b["w"]))
        open(f,"wb").write(pickle.dumps(l,4))
def putz():
    """Statuen, Saeulen und kleine Pyramiden sind keine Haeuser mit Fenstern"""
    import glob
    n=0
    for f in glob.glob(PR+"/raw/bc/*.pkl"):
        o=[]
        for b in bake.rd(f):
            v=np.concatenate([np.asarray(w).reshape(-1,3) for w in b["w"]]) if len(b["w"]) else None
            if v is not None:
                a,c=v.min(0),v.max(0); s=max(c[0]-a[0],c[2]-a[2]); x,z=(a[0]+c[0])/2,(a[2]+c[2])/2; nm=b.get("name") or ""
                if (s<4.3 and b["h"]<21) or nm.startswith(("Louis XIV","Obélisque","Colonne","Fontaine","Le Tibre","Le Nil","Figure","Lion")) or (s<14 and math.hypot(x,z)<75) or math.hypot(x+215,z+82)<14: n+=1; continue
            o.append(b)
        open(f,"wb").write(pickle.dumps(o,4))
    print("entfernt",n)
def chunks():
    from concurrent.futures import ProcessPoolExecutor
    out=common.OUT+"/data/paris"; os.makedirs(out,exist_ok=True); J=[(x,z,out) for x in range(R[0],R[1]) for z in range(R[2],R[3])]; t0=time.time(); rn=np.random.default_rng(1)
    b=rn.integers(-14,14,(NC*16,NC*16,1)); ov=np.clip(np.repeat(np.repeat(b,4,0),4,1)+np.array([[(132,132,130)]]),0,255).astype(np.uint8); nv=0
    with ProcessPoolExecutor(3,initializer=bake.init) as ex:
        for cx,cz,c,v in ex.map(bake.chunk,J,chunksize=2): ov[(cz+30)*64:(cz+31)*64,(cx+30)*64:(cx+31)*64]=c; nv+=v
    Image.fromarray(ov).resize((3072,3072),Image.LANCZOS).save(out+"/over.wtx","WEBP",quality=80); json.dump([],open(out+"/portals.json","w"))
    H=np.load(PR+"/raw/H4b.npy",mmap_mode="r"); common.pack(out+"/far.bin",{},{"h":np.array(H[::16,::16]).astype(np.float32)-2.5}); print("fertig",len(J),nv,time.time()-t0)
NC=common.NC
if __name__=="__main__":
    for s in sys.argv[1:]:
        t=time.time(); (globals()[s] if s in("prep","fill","chunks","lvmark","putz") else getattr(bake,s))(); print(">>",s,round(time.time()-t,1),flush=True)
