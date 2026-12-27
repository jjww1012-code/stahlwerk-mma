# fuellt Baulueckenen entlang der Strassen mit zusaetzlichen Haeusern (nur Wohn-/Gewerbegebiet, nichts auf Wegen, Plaetzen, Wasser, Parks)
import sys,os,json,struct,math,glob,time
import numpy as np
from PIL import Image,ImageDraw
from compression import zstd
sys.path.insert(0,os.path.dirname(__file__)); import bld, bake
from common import pack,rings,CS,SP
G=os.environ["GAME"]; SRC=os.environ.get("SRC",G+"/data/bb"); OUT=SP+"/infill"; RAD=5200
def rd(f):
    b=open(f,"rb").read(); r=zstd.decompress(b[4:]); n=struct.unpack("<I",r[:4])[0]; m=json.loads(r[4:4+n]); body=r[4+n:]; S=m.pop("_s"); return m,{k:body[o:o+l] for k,(o,l) in S.items()}
TY={"v":(np.float32,3),"n":(np.float32,3),"u":(np.float32,2),"w":(np.float32,2),"c":(np.uint8,4),"i":(np.int32,1)}
_L={}
def init():
    z=np.load(SP+"/infill_land.npz",allow_pickle=True); _L["ok"]=z["ok"]; _L["no"]=z["no"]
def land():
    ok=[];no=[]
    for x in json.load(open(SP+"/raw/osm/land.json"))["elements"]:
        t=x.get("tags",{}); lu=t.get("landuse"); le=t.get("leisure"); na=t.get("natural")
        bad=le in("park","pitch","playground","golf_course","track","sports_centre","stadium","swimming_pool","garden","dog_park","miniature_golf") or na in("wood","water","wetland","bare_rock","cliff") or lu in("cemetery","forest","allotments","recreation_ground","railway","basin","vineyard","military","quarry","village_green","plant_nursery") or t.get("amenity") or t.get("tourism") or t.get("highway") or t.get("historic")
        good=lu in("residential","commercial","retail")
        if not good and not bad: continue
        for r in rings(x):
            if np.hypot(*r.mean(0))>RAD+3000: continue
            (ok if good else no).append(r)
    a=np.empty(len(ok),object); a[:]=ok; b=np.empty(len(no),object); b[:]=no; np.savez(SP+"/infill_land.npz",ok=a,no=b); print("flaechen",len(ok),len(no),flush=True)
def ras(polys,x0,z0,M):
    im=Image.new("L",(CS+2*M,CS+2*M)); d=ImageDraw.Draw(im)
    for r in polys:
        if r[:,0].max()<x0-M or r[:,0].min()>x0+CS+M or r[:,1].max()<z0-M or r[:,1].min()>z0+CS+M: continue
        d.polygon([(float(p[0]-x0+M),float(p[1]-z0+M)) for p in r],fill=1)
    return np.asarray(im).astype(bool)
def dil(a,r):
    from scipy.ndimage import distance_transform_edt as E
    return E(~a)<=r
def chunk(k):
    cx,cz=k; f=f"{SRC}/m_{cx}_{cz}.bin"; g=f"{SRC}/n_{cx}_{cz}.bin"
    if not(os.path.exists(f) and os.path.exists(g)): return 0
    m,s=rd(f); mn,sn=rd(g)
    if "map" not in sn: return 0
    x0,z0=cx*CS,cz*CS; M=24; ok=~ras(_L["no"],x0,z0,M)
    if not ok.any(): return 0
    # vorhandene Haeuser, auch aus Nachbarkacheln
    im=Image.new("L",(CS+2*M,CS+2*M)); d=ImageDraw.Draw(im)
    for a in(-1,0,1):
        for b in(-1,0,1):
            q=f"{SRC}/m_{cx+a}_{cz+b}.bin"
            if not os.path.exists(q): continue
            t=s if(a,b)==(0,0) else rd(q)[1]
            if "bv" not in t: continue
            v=np.frombuffer(t["bv"],np.float32).reshape(-1,3)[:,[0,2]]-[x0-M,z0-M]; T=v[np.frombuffer(t["bi"],np.int32)].reshape(-1,3,2)
            T=T[(T.max((1,2))>0)&(T.min(1)<CS+2*M).all(1)&(T.max(1)>0).all(1)]
            for p in T: d.polygon([tuple(w) for w in p.tolist()],fill=1,outline=1)
    built=np.asarray(im).astype(bool); near=dil(built,2.6)
    mp=127.5-np.frombuffer(sn["map"],np.uint8).reshape(514,514,4).astype(np.float32); way=(mp/20).min(-1)      # Abstand zu Strasse, Platz, Weg, Wasser
    blk=np.ones((CS+2*M,)*2,bool); blk[M:M+CS,M:M+CS]=way[1:513,1:513]<1.0; blk|=near|~ok
    pr=np.frombuffer(sn.get("pr",b""),np.float32).reshape(-1,5)
    for p in pr:
        i,j=int(p[3]-z0+M),int(p[1]-x0+M)
        if 3<=i<CS+2*M-3 and 3<=j<CS+2*M-3: blk[i-2:i+3,j-2:j+3]=True
    h=np.frombuffer(s["h"],np.float32).reshape(129,129)
    from scipy.ndimage import map_coordinates
    B=bld.Mesh(); n=0; rn=np.random.default_rng((cx+99)*1000+cz+99); DR=("primary","secondary","tertiary","unclassified","residential","living_street")
    dens=built[M:-M,M:-M].mean()
    for e in mn["g"]:
        if e["h"] not in DR or e.get("l"): continue
        P=np.array(e["p"],float).reshape(-1,3)[:,[0,2]]
        for a,b in zip(P[:-1],P[1:]):
            L=np.hypot(*(b-a))
            if L<7: continue
            u=(b-a)/L; 
            for sg in(1,-1):
                nn=np.array([-u[1],u[0]])*sg; s0=3.0
                while s0<L-2:
                    c0=a+u*s0; town=np.hypot(c0[0]-150,c0[1]+100)<1000 or dens>.24
                    w=(rn.uniform(12,18) if town else rn.uniform(9.5,14)); dp=(rn.uniform(10.5,13) if town else rn.uniform(8.5,11)); done=False
                    for sb in((2.6,4.,6.,9.) if town else(4.,6.,9.,13.)):
                        for ww in(w,w*.78):
                            q0=e["w"]+sb; c=c0+u*0+nn*(q0+dp/2)
                            if not(x0+dp<c[0]<x0+CS-dp and z0+dp<c[1]<z0+CS-dp): continue
                            gx,gy=np.meshgrid(np.linspace(-ww/2,ww/2,int(ww)+2),np.linspace(-dp/2,dp/2,int(dp)+2)); pts=c+gx[...,None]*u+gy[...,None]*nn; I=(pts[...,1]-z0+M).astype(int); J=(pts[...,0]-x0+M).astype(int)
                            if blk[I,J].any() or bake.inzone(c[0],c[1],16.): continue
                            co=np.array([c-u*ww/2-nn*dp/2,c+u*ww/2-nn*dp/2,c+u*ww/2+nn*dp/2,c-u*ww/2+nn*dp/2]); hh=map_coordinates(h,[(co[:,1]-z0)/4,(co[:,0]-x0)/4],order=1)
                            if hh.max()-hh.min()>3.4: continue
                            ht=float(rn.choice([10.2,13.2,13.6,16.4]) if town else rn.choice([5.8,6.2,8.6,8.9]))+float(hh.max()-hh.min())*.6
                            r=bld.extrude([co],float(hh.min())-.3,ht,("mansard" if town else "gable")); r["f"]="_1010"; bld.add_building(B,r); n+=1; done=True
                            im=Image.new("L",(CS+2*M,)*2); ImageDraw.Draw(im).polygon([(float(p[0]-x0+M),float(p[1]-z0+M)) for p in co],fill=1); blk|=dil(np.asarray(im).astype(bool),3.4); break
                        if done: break
                    s0+=w+4 if done else 5
    if not n: return 0
    new=B.secs("b"); sec={}
    for k,v in s.items():
        if k[0]=="b" and k[1:] in TY: continue
        sec[k]=np.frombuffer(v,np.uint8)
    off=len(s["bv"])//12 if "bv" in s else 0
    for t,(dt,_) in TY.items():
        o=np.frombuffer(s.get("b"+t,b""),dt); a=new["b"+t].reshape(-1); sec["b"+t]=np.concatenate([o,a+off if t=="i" else a]).astype(dt)
    pack(f"{OUT}/m_{cx}_{cz}.bin",m,sec); return n
if __name__=="__main__":
    from concurrent.futures import ProcessPoolExecutor
    t=time.time(); os.makedirs(OUT,exist_ok=True)
    if not os.path.exists(SP+"/infill_land.npz"): land()
    K=[(x,z) for x in range(-11,11) for z in range(-11,11) if math.hypot(x+.5,z+.5)*CS<RAD]
    if len(sys.argv)>1: K=[tuple(map(int,a.split(","))) for a in sys.argv[1:]]
    with ProcessPoolExecutor(3,initializer=init) as ex: r=list(ex.map(chunk,K,chunksize=2))
    print("neue Haeuser",sum(r),"in",sum(1 for q in r if q),"Kacheln",round(time.time()-t,1),"s",max(r))
