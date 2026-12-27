# traegt die von Fotos abgelesenen Fassaden in die Kartenkacheln ein:  fass.py [--schreiben]
import sys,json,glob,struct,os,shutil; sys.path.insert(0,'/PROJEKT/werkstatt/tools')
import numpy as np
from compression import zstd
from shapely.geometry import Polygon,Point
from shapely.strtree import STRtree
from common import pack,CS
SP="/PROJEKT/werkstatt"; D="data/bb/"; ORIG=SP+"/orte/orig_m/"; os.makedirs(ORIG,exist_ok=True)
H={h["id"]:h for h in json.load(open(SP+"/orte/haeuser_weit.json"))}
S={}
for f in sorted(glob.glob(SP+"/orte/fass_*.json")):
    for s in json.load(open(f)):
        if s.get("id") in H and s.get("col"): S[s["id"]]={**S.get(s["id"],{}),**s}
        else: print("unbekannt",f,s.get("id"),s.get("a"))
import re
HIDE=set()
for f in glob.glob("scripts/ort_*.gd"):
    m=re.search(r"const HIDE\s*:?=\s*\[([^\]]*)\]",open(f).read())
    if m: HIDE|={int(x) for x in re.findall(r"\d+",m.group(1))}
# Haeuser ohne Foto: Farbe von echten Nachbarhaeusern gleicher Bauart, sonst aus allen abgelesenen
from scipy.spatial import cKDTree
import colorsys
HA=list(H.values()); HP=[Polygon(h["p"]).buffer(.05) for h in HA]; HT=STRtree(HP); alt=lambda st:st in(1,6,8)
PAL={}
for a in (True,False):
    q=[(H[i]["c"],s["col"]) for i,s in S.items() if alt(s.get("st",0))==a]; PAL[a]=(cKDTree([x[0] for x in q]),[x[1] for x in q]) if len(q)>5 else None
def nachbarfarbe(i,st):
    q=PAL[alt(st)] or PAL[not alt(st)]; c=H[i]["c"]; r=(i*2654435761)%4294967296/4294967296; d,j=q[0].query(c,k=6); j=[b for a,b in zip(d,j) if a<350]; h=q[1][j[int(r*len(j))]] if len(j)>1 else q[1][int(r*len(q[1]))]
    v=[int(h[1+2*k:3+2*k],16)/255 for k in range(3)]; H_,L_,S_=colorsys.rgb_to_hls(*v); r2=(r*977)%1; L_=min(.93,max(.42,L_+(r2-.5)*.10)); S_=min(S_,.55); return "#%02x%02x%02x"%tuple(int(x*255) for x in colorsys.hls_to_rgb(H_,L_,S_))
ids=list(set(S)|HIDE); P=[Polygon(H[i]["p"]).buffer(.05) for i in ids if i in H]; ids=[i for i in ids if i in H]; T=STRtree(P)
lin=lambda h:np.array([(lambda c:c/12.92 if c<=.04045 else ((c+.055)/1.055)**2.4)(int(h[1+2*k:3+2*k],16)/255) for k in range(3)])
tiles={}
for i,p in zip(ids,P):
    x0,z0,x1,z1=p.bounds
    for a in range(int(x0//CS),int(x1//CS)+1):
        for b in range(int(z0//CS),int(z1//CS)+1): tiles.setdefault((a,b),set()).add(i)
# ein Haus kann in der Nachbarkachel gespeichert sein: Nachbarn mitnehmen
nb={(a+i,b+j) for a,b in tiles for i in(-1,0,1) for j in(-1,0,1)}
if "--alle" in sys.argv: nb={tuple(int(x) for x in os.path.basename(f)[2:-4].split("_")) for f in glob.glob(D+"m_*.bin")}
FR=0
wr="--schreiben" in sys.argv; hit={}
for (a,b) in sorted(nb):
    fn=f"m_{a}_{b}.bin"
    if not os.path.exists(D+fn): continue
    if not os.path.exists(ORIG+fn): shutil.copy2(D+fn,ORIG+fn)
    raw=open(ORIG+fn,"rb").read(); r=zstd.decompress(raw[4:]); n=struct.unpack("<I",r[:4])[0]; m=json.loads(r[4:4+n]); o=4+n; sec=m.pop("_s")
    A={k:np.frombuffer(r[o+v[0]:o+v[0]+v[1]],{"h":np.float32,"lc":np.uint8,"bv":np.float32,"bn":np.float32,"bu":np.float32,"bw":np.float32,"bc":np.uint8,"bi":np.int32}.get(k,np.uint8)).copy() for k,v in sec.items()}
    if "bv" not in A: continue
    v=A["bv"].reshape(-1,3); nn=A["bn"].reshape(-1,3); c=A["bc"].reshape(-1,4); ix=A["bi"].reshape(-1,3); keep=np.ones(len(ix),bool); ch=0
    m0=v[ix].mean(1); N=nn[ix[:,0]]; q=m0-N*np.array([.45,0,.45]); pts=[Point(x,z) for x,z in q[:,[0,2]]]
    I,J=T.query(pts,predicate="within")
    if "--alle" in sys.argv:
        wt=np.where(c[ix[:,0],3]<200)[0]; I2,J2=HT.query([pts[t] for t in wt],predicate="within"); ft={}
        for t,j in zip(I2,J2):
            i=HA[j]["id"]
            if i in S or i in HIDE: continue
            st=int(c[ix[wt[t],0],3])//8
            if st in(4,5,7,9): continue
            if i not in ft: ft[i]=np.clip((lin(nachbarfarbe(i,st))/.74)**(1/3),0,1)*255; FR+=1
            c[ix[wt[t]],:3]=ft[i]; ch+=1
    done=set()
    for t,j in zip(I,J):
        i=ids[j]
        if i in HIDE: keep[t]=False; ch+=1; hit[i]=hit.get(i,0)+1; continue
        s=S[i]; hit[i]=hit.get(i,0)+1; ch+=1
        for w in ix[t]:
            if w in done: continue
            done.add(w); al=int(c[w,3])
            if al<200:
                c[w,:3]=np.clip((lin(s["col"])/.74)**(1/3),0,1)*255
                if al//8 not in(4,7,9): c[w,3]=int(s.get("st",al//8))*8+int(s.get("sv",al%8))
            else:
                if s.get("roof") and al//8!=25: c[w,:3]=np.clip((lin(s["roof"])/.72)**.5,0,1)*255
                if s.get("rt") and (al-200)//8 in(1,2): c[w,3]=200+8*(1 if s["rt"]=="ziegel" else 2)+al%8
    if not ch: continue
    if not keep.all(): A["bi"]=ix[keep].reshape(-1)
    if wr: pack(D+fn,m,A)
    if "--alle" not in sys.argv: print(fn,ch,"Dreiecke",(~keep).sum(),"entfernt")
print("Nachbarfarbe:",FR,"Haeuser"); print("Haeuser",len(ids),"getroffen",len(hit),"ohne Treffer",[H[i]["a"] or i for i in ids if i not in hit][:20])
out=[dict(p=H[i]["p"],bal=s.get("bal"),awn=s.get("awn"),shop=s.get("shop")) for i,s in S.items() if i not in HIDE]
out+=[dict(p=H[i]["p"],hide=True) for i in HIDE if i in H]
if wr: json.dump(out,open(D+"fass.json","w"),ensure_ascii=False)
