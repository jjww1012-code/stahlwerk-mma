import struct,json,numpy as np
from compression import zstd
b=open("data/bb/roads.bin","rb").read(); r=zstd.decompress(b[4:]); L=struct.unpack("<I",r[:4])[0]; m=json.loads(r[4:4+L]); B=r[4+L:]
g=lambda k,t:np.frombuffer(B,t,offset=m["_s"][k][0],count=m["_s"][k][1]//np.dtype(t).itemsize)
p=g("p",np.float32).reshape(-1,2); i=g("i",np.int32); c=g("c",np.uint8); o=[]
for k in range(len(c)):
    q=p[i[k]:i[k+1]]; l=np.hypot(*np.diff(q,axis=0).T).sum(); s=np.hypot(*(q[-1]-q[0]))
    if l>650 and s/l>.997: o.append((int(l),int(c[k]),q[0].round().tolist(),q[-1].round().tolist()))
o.sort(key=lambda x:-x[0]); print(*[x for x in o if x[1]<3][:12],sep="\n")
