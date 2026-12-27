import struct,json,sys
try: from compression import zstd; dec=zstd.decompress
except ImportError:
    import zstandard; dec=lambda b: zstandard.ZstdDecompressor().decompress(b)
import numpy as np
r=open(sys.argv[1],'rb').read(); raw=dec(r[4:]); n=struct.unpack('<I',raw[:4])[0]; m=json.loads(raw[4:4+n]); body=raw[4+n:]
print({k:v for k,v in m['_s'].items()}, [ (k,str(v)[:200]) for k,v in m.items() if k!='_s'])
for k in ('pr','trees','tr','props'):
    if k in m['_s']:
        o,l=m['_s'][k]; a=np.frombuffer(body[o:o+l],np.float32); print(k,a.size)
        for s in (5,4):
            if a.size%s==0:
                b=a.reshape(-1,s); 
                for q in b:
                    x,z=(q[1],q[3]) if s==5 else (q[0],q[2])
                    if 105<x<190 and -205<z<-138: print([round(float(v),1) for v in q])
                break
