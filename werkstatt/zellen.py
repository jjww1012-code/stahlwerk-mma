# teilt die Foto-Haeuser jeder Kachel (h_*.bin) in 64-m-Stuecke mit zwei Fernstufen; nach jedem haus.py --schreiben laufen lassen
import glob,struct,json,sys,os,numpy as np
from compression import zstd
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__))+"/tools")
from common import pack
Z=64; n0=n1=n2=0
for f in sorted(glob.glob("data/bb/h_*.bin")):
    raw=open(f,"rb").read(); r=zstd.decompress(raw[4:]); n=struct.unpack("<I",r[:4])[0]; m=json.loads(r[4:4+n]); o=4+n; s=m.pop("_s")
    if "hz" in s: continue
    B={k:r[o+a:o+a+l] for k,(a,l) in s.items()}; g=lambda k,t,c:np.frombuffer(B[k],t).reshape(-1,c)
    V=g("hv","f4",3); A={"hv":V,"hn":g("hn","f4",3),"hu":g("hu","f4",2),"hw":g("hw","f4",2),"hc":g("hc","u1",4)}; I=g("hi","i4",3)
    P=V[I]; fl=np.linalg.norm(np.cross(P[:,1]-P[:,0],P[:,2]-P[:,0]),axis=1)/2; st=np.where(fl>=.35,0,np.where(fl>=.05,1,2)); c=np.floor(P.mean(1)[:,[0,2]]/Z).astype(int)
    O={k:[] for k in A}; J=[]; H=[]; v0=i0=0
    for q in np.unique(c,axis=0):
        t=np.where((c==q).all(1))[0]; t=t[np.argsort(st[t],kind="stable")]; u,inv=np.unique(I[t],return_inverse=True); inv=inv.reshape(-1,3)
        for k in A: O[k].append(A[k][u])
        J.append(inv.astype(np.int32)); a=int((st[t]==0).sum()); b=int((st[t]<=1).sum()); H.append([v0,len(u),i0,len(t)*3,b*3,a*3]); v0+=len(u); i0+=len(t)*3; n0+=len(t); n1+=b; n2+=a
    S={k:np.frombuffer(B[k],"u1") for k in B if k not in A and k!="hi"}
    for k in A: S[k]=np.concatenate(O[k])
    S["hi"]=np.concatenate(J); S["hz"]=np.array(H,np.int32); pack(f+".neu",m,S); os.replace(f+".neu",f)
print("Dreiecke nah/mittel/fern",n0,n1,n2)
