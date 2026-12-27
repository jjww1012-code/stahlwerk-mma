import json,struct,numpy as np,glob,sys
from compression import zstd
from concurrent.futures import ProcessPoolExecutor
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components
def do(f):
    b=open(f,"rb").read(); r=zstd.decompress(b[4:]); L=struct.unpack("<I",r[:4])[0]; m=json.loads(r[4:4+L]); B=bytearray(r[4+L:])
    if "bv" not in m["_s"]: return 0
    o,n=m["_s"]["bv"]; v=np.frombuffer(B,np.float32,offset=o,count=n//4).reshape(-1,3).copy()
    if len(v)==0: return 0
    o2,n2=m["_s"]["bi"]; i=np.frombuffer(B,np.int32,offset=o2,count=n2//4).reshape(-1,3)
    u,inv=np.unique(np.round(v[:,[0,2]]*4),axis=0,return_inverse=True); inv=inv.ravel(); a=inv[i]
    e=np.r_[a[:,[0,1]],a[:,[1,2]]]; k,lab=connected_components(coo_matrix((np.ones(len(e)),(e[:,0],e[:,1])),shape=(len(u),len(u))),directed=False); lv=lab[inv]
    ord_=np.argsort(lv); cut=np.r_[0,np.flatnonzero(np.diff(lv[ord_]))+1,len(lv)]; c=0
    for s,t in zip(cut,cut[1:]):
        q=ord_[s:t]; p=v[q]; h=np.ptp(p[:,1]); w=max(np.ptp(p[:,0]),np.ptp(p[:,2]))
        if h>22 and 1.6<w<10.5 and h/w>3.6:
            y=(p[:,1]-p[:,1].min())/h; ce=(p.max(0)+p.min(0))/2; f_=np.where(y>.5,.10,.30)*(5.0/max(w,5.0)); v[q,0]=ce[0]+(p[:,0]-ce[0])*f_; v[q,2]=ce[2]+(p[:,2]-ce[2])*f_; c+=1
    if c and len(sys.argv)>1:
        B[o:o+n]=v.tobytes(); raw=r[:4+L]+bytes(B); open(f,"wb").write(struct.pack("<I",len(raw))+zstd.compress(raw,level=12))
    return c
if __name__=="__main__":
    F=glob.glob("data/bb/m_*.bin")
    with ProcessPoolExecutor(4) as ex: R=list(ex.map(do,F,chunksize=40))
    print("masten",sum(R),"kacheln",sum(x>0 for x in R))
