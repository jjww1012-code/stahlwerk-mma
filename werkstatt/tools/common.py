import json,os,sys,math,ctypes,pickle,struct
import numpy as np
from pyproj import Transformer
SP="/PROJEKT/werkstatt"
OUT=os.environ.get("GAME","")
E0,N0=444000,5401000; CS=512; NC=60; HALF=30  # chunks -30..29
T=Transformer.from_crs(4326,25832,always_xy=True)
def ll(lon,lat):
    e,n=T.transform(np.asarray(lon,float),np.asarray(lat,float)); return np.stack([e-E0,-(n-N0)],-1)   # -> x,z
L=ctypes.CDLL(SP+"/tools/raster.dylib"); D=ctypes.c_double; I=ctypes.c_int
fp=np.ctypeslib.ndpointer(np.float32,flags="C"); dp=np.ctypeslib.ndpointer(np.float64,flags="C"); ip=np.ctypeslib.ndpointer(np.int32,flags="C")
L.segs.argtypes=[fp,I,D,D,D,dp,I,D]; L.poly.argtypes=[fp,I,D,D,D,dp,ip,I,D]; L.burn.argtypes=[fp,fp,I,I,D,D,D,dp,I,D,D,D]
for f in(L.segs,L.poly,L.burn): f.restype=None
def geom(el):
    g=el.get("geometry")
    if not g: return None
    return ll([p["lon"] for p in g],[p["lat"] for p in g])
def rings(el):
    """way or multipolygon -> list of rings (x,z)"""
    if el["type"]=="way":
        g=geom(el); return [g] if g is not None and len(g)>3 else []
    segs=[]; 
    for m in el.get("members",[]):
        if m["type"]=="way" and m.get("geometry"):
            pts=[(p["lon"],p["lat"]) for p in m["geometry"] if p]
            if len(pts)>1: segs.append(pts)
    out=[]
    while segs:
        r=segs.pop()
        ch=True
        while r[0]!=r[-1] and ch:
            ch=False
            for i,s in enumerate(segs):
                if s[0]==r[-1]: r=r+s[1:]
                elif s[-1]==r[-1]: r=r+s[::-1][1:]
                elif s[-1]==r[0]: r=s+r[1:]
                elif s[0]==r[0]: r=s[::-1]+r[1:]
                else: continue
                segs.pop(i); ch=True; break
        if len(r)>3: a=np.array(r); out.append(ll(a[:,0],a[:,1]))
    return out
def load(k): return json.load(open(f"{SP}/raw/osm/{k}.json"))["elements"]
def pack(path,meta,secs):
    from compression import zstd
    body=b"";idx={}
    for k,a in secs.items():
        b=np.ascontiguousarray(a).tobytes(); idx[k]=[len(body),len(b)]; body+=b
    meta=dict(meta); meta["_s"]=idx; mj=json.dumps(meta,separators=(",",":"),ensure_ascii=False).encode()
    raw=struct.pack("<I",len(mj))+mj+body
    c=zstd.compress(raw,level=12)
    open(path,"wb").write(struct.pack("<I",len(raw))+c)
