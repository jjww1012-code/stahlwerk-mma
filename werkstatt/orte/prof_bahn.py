import json,struct,os,sys
import numpy as np
from compression import zstd
W=os.getcwd()+"/data/bb/"
_c={}
def pk(f):
    if f in _c: return _c[f]
    b=open(W+f,"rb").read(); r=zstd.decompress(b[4:]); n=struct.unpack("<I",r[:4])[0]; m=json.loads(r[4:4+n]); _c[f]=(m,r,4+n); return _c[f]
def sec(f,k,t):
    m,r,o=pk(f); a,l=m["_s"][k]; return np.frombuffer(r[o+a:o+a+l],t)
def h(x,z):
    kx,kz=int(np.floor(x/512)),int(np.floor(z/512)); H=sec(f"m_{kx}_{kz}.bin","h",np.float32).reshape(129,129)
    fx=min((x-kx*512)/4,127.999); fz=min((z-kz*512)/4,127.999); i,j=int(fx),int(fz); fx-=i; fz-=j
    return (H[j,i]*(1-fx)+H[j,i+1]*fx)*(1-fz)+(H[j+1,i]*(1-fx)+H[j+1,i+1]*fx)*fz
P=[(1962.5,-370.4),(2448.8,-544.6),(2525.1,-559.7),(2533.3,-561.0),(2568.7,-563.7),(3037.4,-595.9)]
P=np.array(P); d=np.diff(P,axis=0); L=np.hypot(*d.T); S=np.r_[0,L.cumsum()]
def pt(s):
    i=min(max(np.searchsorted(S,s,"right")-1,0),len(L)-1); u=d[i]/L[i]; p=P[i]+u*(s-S[i]); return p,u
if __name__=="__main__":
    print("S",S.round(1))
    for s in np.arange(-24,S[-1]+30,12):
        p,u=pt(s); n=np.array([-u[1],u[0]])
        r=[h(*(p+n*o)) for o in (-12,-8,-5,-3,0,3,5,8,12)]
        print(f"{s:6.0f} {p[0]:7.1f} {p[1]:7.1f} | "+" ".join(f"{v:6.1f}" for v in r))
