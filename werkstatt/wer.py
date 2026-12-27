import sys,os,glob
import numpy as np
W=os.path.dirname(os.path.abspath(__file__)); a=[float(x) for x in sys.argv[1:5]]; sys.argv=["x"]
src=open(W+"/bruecken_neu.py").read().replace("\nmain()\n","\n"); exec(compile(src,"bn","exec"))
cx,cz=int(a[0]//CS),int(a[2]//CS)
for f in "mnh":
    p=f"{BB}/{f}_{cx}_{cz}.bin"
    if not os.path.exists(p): continue
    me,g=rd(p)
    for k in me["_s"]:
        try: v=np.frombuffer(g(k),"f4").reshape(-1,3)
        except Exception: continue
        for ox,oz in((0,0),(cx*CS,cz*CS)):
            m=(v[:,0]+ox>a[0])&(v[:,0]+ox<a[1])&(v[:,2]+oz>a[2])&(v[:,2]+oz<a[3])&(v[:,1]>164)&(v[:,1]<190)
            if m.any(): print(f,k,(ox,oz),m.sum(),np.unique(np.round(v[m],1),axis=0)[:12].tolist())
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components as cc
me,g=rd(f"{BB}/m_{cx}_{cz}.bin"); v=np.frombuffer(g("bv"),"f4").reshape(-1,3); ix=np.frombuffer(g("bi"),"i4").reshape(-1,3)
_,inv=np.unique(np.round(v*20).astype(np.int64),axis=0,return_inverse=True); inv=inv.ravel(); t=inv[ix]; n=inv.max()+1
k,lab=cc(coo_matrix((np.ones(len(t)*2),(np.r_[t[:,0],t[:,1]],np.r_[t[:,1],t[:,2]])),(n,n)),directed=False)
m=(v[:,0]>a[0])&(v[:,0]<a[1])&(v[:,2]>a[2])&(v[:,2]<a[3])
for l in np.unique(lab[inv[m]]):
    w=np.where(lab[inv]==l)[0]; w=w[np.isin(w,np.unique(ix))]
    if len(w): print("teil",l,len(w),v[w].min(0).round(1),v[w].max(0).round(1), np.unique(np.round(v[w][:,[0,2]],1),axis=0).tolist()[:16])
