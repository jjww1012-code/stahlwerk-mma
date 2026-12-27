# listet alle Bruecken/Tunnel im Spiel mit Lage und Hoehen (aus den n_-Paketen)
import glob,json,subprocess,struct,math,sys
import numpy as np
try: import zstandard as z; dec=lambda b,n: z.ZstdDecompressor().decompress(b,max_output_size=n)
except ImportError:
    def dec(b,n): return subprocess.run(["zstd","-dc"],input=b,capture_output=True).stdout
def pack(p):
    b=open(p,"rb").read(); d=dec(b[4:],struct.unpack("<I",b[:4])[0]); n=struct.unpack("<I",d[:4])[0]; m=json.loads(d[4:4+n]); o=4+n
    return m,lambda k: d[o+m["_s"][k][0]:o+m["_s"][k][0]+m["_s"][k][1]] if k in m["_s"] else b""
if __name__=="__main__":
    R=[]
    for p in glob.glob("data/bb/n_*.bin"):
        m,g=pack(p)
        for w in m.get("g",[]):
            if w.get("l",0)>0:
                q=np.array(w["p"]).reshape(-1,3); L=float(np.hypot(*np.diff(q[:,[0,2]],axis=0).T).sum()); R.append((float(np.hypot(*q[len(q)//2][[0,2]])),w["t"],w["h"],round(L),w["w"],q[0].tolist(),q[len(q)//2].tolist(),q[-1].tolist()))
    R.sort(); print(len(R),"Bruecken"); json.dump(R,open("../werkstatt/bruecken.json","w"))
    for r in R[:26]: print(round(r[0]),*r[1:])
