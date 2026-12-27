import sys,os,json; S="/PROJEKT/werkstatt/"; W="/PROJEKT/werkstatt/sandkasten"
os.chdir(W); sys.path.insert(0,S)
import haus as B, numpy as np
from shapely.geometry import Polygon,Point
H={h["id"]:h for h in json.load(open(S+"orte/haeuser_weit.json"))}
M=json.load(open(S+"strasse/mass2.json")); ids=json.load(open(S+"ring_c/ids.json"))
if len(sys.argv)>1: ids=[int(x) for x in sys.argv[1].split(",")]
for i in ids:
    m=M[str(i)]; Y0=m["Y0"]; t=[]; p=Polygon(H[i]["p"]).buffer(.05); nn=m["nn"]
    for s in m["seg"]:
        L=((s[2]-s[0])**2+(s[3]-s[1])**2)**.5; mx,mz=(s[0]+s[2])/2,(s[1]+s[3])/2; k=B.kachel(int(mx//512),int(mz//512)); 
        # Dreiecke nahe dieser Wand
        V=k.v[k.i]; q=V.mean(1); N=k.n[k.i[:,0]]; n_=np.array([-(s[3]-s[1])/L,(s[2]-s[0])/L]); D=abs((q[:,0]-s[0])*n_[0]+(q[:,2]-s[1])*n_[1]); u=((q[:,0]-s[0])*(s[2]-s[0])+(q[:,2]-s[1])*(s[3]-s[1]))/L
        I=(D<.15)&(u>0)&(u<L)&(abs(N[:,1])<.2)&(N[:,0]*nn[0]+N[:,2]*nn[2]>.6)
        g=[B.boden(s[0]+(s[2]-s[0])*a+nn[0]*.6,s[1]+(s[3]-s[1])*a+nn[2]*.6)-Y0 for a in(.05,.95)]
        ys=V[I][:,:,1]; ev=np.median([k.w[a,1]+k.v[a,1]-k.u[a,1]-Y0 for a in k.i[I][:,0]]) if I.any() else 0
        t.append(f"{L:.1f}:tr{ev:.1f} top{(ys.max()-Y0) if I.any() else 0:.1f} bod{g[0]:.1f}..{g[1]:.1f}")
    print(i,H[i]["a"],"LF",m["LF"],"H",m["H"]," | ".join(t))
