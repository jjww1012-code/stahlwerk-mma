# nimmt die 1 m dicken "Gebaeude"-Platten auf Bruecken aus den m_-Paketen
import sys,os,glob
import numpy as np
W=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,W); sys.argv=["x"]
src=open(W+"/bruecken_neu.py").read().replace("\nmain()\n","\n"); exec(compile(src,"bn","exec"))
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components as cc
from shapely.geometry import LineString,MultiPoint
from shapely.strtree import STRtree
br,wege=lies(); L=[LineString(b["q"][:,[0,2]]) if len(b["q"])>1 else Point(b["q"][0][[0,2]]) for b in br]; T=STRtree(L); tot=0; ka=0; gr=[]
for p in sorted(glob.glob(BB+"/m_*.bin")):
    f=os.path.basename(p); cx,cz=map(int,f[2:-4].split("_"))
    from shapely.geometry import box
    if not len(T.query(box(cx*CS-20,cz*CS-20,cx*CS+CS+20,cz*CS+CS+20))): continue
    me,g=rd(quelle(f))
    if "bv" not in me["_s"] or me["_s"]["bv"][1]==0: continue
    v=np.frombuffer(g("bv"),"f4").reshape(-1,3); ix=np.frombuffer(g("bi"),"i4").reshape(-1,3)
    if not len(ix): continue
    _,inv=np.unique(np.round(v*20).astype(np.int64),axis=0,return_inverse=True); inv=inv.ravel(); t=inv[ix]; n=inv.max()+1
    k,lab=cc(coo_matrix((np.ones(len(t)*2),(np.r_[t[:,0],t[:,1]],np.r_[t[:,1],t[:,2]])),(n,n)),directed=False); lt=lab[t[:,0]]
    vl=lab[inv]; us=np.unique(ix); lo=np.full(k,1e9); hi=np.full(k,-1e9); np.minimum.at(lo,vl[us],v[us,1]); np.maximum.at(hi,vl[us],v[us,1]); weg=np.zeros(len(ix),bool)
    for c in np.where((hi-lo<9)&(hi>-1e8))[0]:
        w=np.unique(ix[lt==c]); q=v[w]; h=MultiPoint(q[:,[0,2]]).convex_hull
        if h.area<6: continue
        for j in T.query(h):
            b=br[j]; s=L[j].intersection(h)
            if s.length<min(.5*L[j].length,.5*h.length/4) : continue
            bq=b['q']; bs=np.r_[0,np.cumsum(np.hypot(*np.diff(bq[:,[0,2]],axis=0).T))]; dy=q[:,1]-np.interp([L[j].project(Point(a[0],a[2])) for a in q],bs,bq[:,1])
            if dy.max()>1.9 or dy.min()<-2.4 or np.ptp(dy)>2.6: continue
            weg|=lt==c; ka+=1; gr.append(round(h.area)); break
    if weg.any():
        sichern(f); se={q:np.frombuffer(g(q),"u1") for q in me["_s"]}; se["bi"]=ix[~weg].astype("i4"); me.pop("_s"); C.pack(p,me,se); tot+=1; hf="h"+f[1:]; raus={tuple(x) for x in ix[weg].tolist()}
        if os.path.exists(BB+"/"+hf):
            sichern(hf); mh,gh=rd(quelle(hf)); sh={q:np.frombuffer(gh(q),"u1") for q in mh["_s"]}
            if "ki" in sh: ki=np.frombuffer(gh("ki"),"i4").reshape(-1,3); sh["ki"]=np.array([x for x in ki.tolist() if tuple(x) not in raus],"i4").reshape(-1,3); mh.pop("_s"); C.pack(BB+"/"+hf,mh,sh)
print("Platten raus:",ka,"in Kacheln:",tot,"Flaechen m2:",sorted(gr)[-15:])
