import sys,struct,json,glob; import numpy as np; from compression import zstd
def rd(f):
    r=zstd.decompress(open(f,"rb").read()[4:]); n=struct.unpack("<I",r[:4])[0]; m=json.loads(r[4:4+n]); s=m["_s"]; o=4+n
    g=lambda k,t:np.frombuffer(r[o+s[k][0]:o+s[k][0]+s[k][1]],t)
    return (g("bv",np.float32).reshape(-1,3),g("bn",np.float32).reshape(-1,3),g("bc",np.uint8).reshape(-1,4),g("bi",np.int32).reshape(-1,3),g("bw",np.float32).reshape(-1,2)) if "bv" in s else None
for f in sys.argv[1:]:
    d=rd(f)
    if d is None: continue
    v,n,c,i,w=d; k=np.cross(v[i[:,1]]-v[i[:,0]],v[i[:,2]]-v[i[:,0]]); ar=np.linalg.norm(k,axis=1)/2; s=np.einsum("ij,ij->i",k,n[i[:,0]]); wa=c[i[:,0],3]<200
    p=(s>0)&wa&(ar>.5); q=(s<0)&wa&(ar>.5)
    print(f[-14:],"Waende im Uhrzeigersinn",q.sum(),"gegen",p.sum(),"Flaeche",round(ar[q].sum()),round(ar[p].sum()), "Dach",((s<0)&~wa&(ar>.5)).sum(),((s>0)&~wa&(ar>.5)).sum())
    m=(p if p.sum()<q.sum() else q)
    if m.sum(): t=np.where(m)[0][:4]; print("   Beispiele",[v[i[x]].mean(0).round(1).tolist() for x in t])
