import struct,json,sys
from compression import zstd
def rd(p):
    b=open(p,"rb").read(); r=zstd.decompress(b[4:]); n=struct.unpack("<I",r[:4])[0]; return json.loads(r[4:4+n]),r[4+n:]
if __name__=="__main__":
    m,_=rd("data/human/targets.bin"); d={}
    for k in m["t"]: a,b=k.split("/",1); d.setdefault(a,[]).append(b)
    for a,b in d.items(): print(a,len(b),b if a not in("hgt",) else b[:4])
    m,_=rd("data/human/anims.bin"); print({k:v for k,v in m.items() if k!="_s"})
    m,_=rd("data/human/a_short01.bin"); print(m)
