import json,struct,math,sys,numpy as np
from compression import zstd
W="/PROJEKT/werkstatt/sandkasten/data/bb/"
def rd(k,t='m'):
    r=zstd.decompress(open(W+f"{t}_{k[0]}_{k[1]}.bin","rb").read()[4:]); n=struct.unpack("<I",r[:4])[0]; m=json.loads(r[4:4+n]); return m,r[4+n:]
def sec(m,b,k,t): o,l=m["_s"][k]; return np.frombuffer(b[o:o+l],t)
def walls(k):
    m,b=rd(k); v=sec(m,b,'bv',np.float32).reshape(-1,3); n=sec(m,b,'bn',np.float32).reshape(-1,3); i=sec(m,b,'bi',np.int32).reshape(-1,3); c=sec(m,b,'bc',np.uint8).reshape(-1,4); return v,n,i,c
def hgt(x,z,C={}):
    k=(math.floor(x/512),math.floor(z/512))
    if k not in C: m,b=rd(k); C[k]=sec(m,b,'h',np.float32).reshape(129,129)
    h=C[k]; fx=min((x-k[0]*512)/4,127.999); fz=min((z-k[1]*512)/4,127.999); i=int(fx); j=int(fz); fx-=i; fz-=j
    return float((h[j,i]*(1-fx)+h[j,i+1]*fx)*(1-fz)+(h[j+1,i]*(1-fx)+h[j+1,i+1]*fx)*fz)
def near(o,u,r,k=None,uv=None):
    k=k or (math.floor(o[0]/512),math.floor(o[1]/512)); v,n,i,c=walls(k); u=np.array(u,float); u/=np.linalg.norm(u); w=np.array([-u[1],u[0]]); S=set()
    for t in i:
        if n[t[0]][1]>.1: continue
        p=v[t]; q=p[:,[0,2]]-o; a=q@u; b=q@w
        if np.hypot(a,b).min()>r: continue
        S.add((round(float(a.min()),1),round(float(a.max()),1),round(float(b.min()),1),round(float(b.max()),1),round(float(p[:,1].min()),1),round(float(p[:,1].max()),1),int(c[t[0]][3])//8))
    return sorted(S)
if __name__=='__main__':
    o=np.array([-11006.1,-2180.6]); 
    for s in near(o,(.5394,-.8420),60): print(s)
    for a in(0,-90,90): print(a,[round(hgt(*(o+np.array([.5394,-.842])*a+np.array([.842,.5394])*b)),2) for b in(-1,2,6,10,15,20,30,45,60)])
