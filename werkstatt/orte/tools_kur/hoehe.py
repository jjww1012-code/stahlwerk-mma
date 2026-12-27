import json,struct,sys,array
from compression import zstd
W=sys.argv[1]; H={}; M={}
for i in (-1,0,1):
    for j in (-2,-1,0):
        try: b=open(f"{W}/data/bb/m_{i}_{j}.bin","rb").read()
        except FileNotFoundError: continue
        r=zstd.decompress(b[4:]); L=struct.unpack("<I",r[:4])[0]; m=json.loads(r[4:4+L]); o,n=m["_s"]["h"]; a=array.array("f"); a.frombytes(r[4+L+o:4+L+o+n]); H[f"{i},{j}"]=list(a); M[f"{i},{j}"]={k:v for k,v in m["_s"].items()}
json.dump(H,open("/PROJEKT/werkstatt/orte/tools_kur/h.json","w")); print(M["-1,-1"]); print(M["0,-1"])
