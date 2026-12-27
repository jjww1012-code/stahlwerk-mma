import sys,math,json,collections; sys.path.insert(0,"/PROJEKT/werkstatt/orte/d_arbeit"); sys.argv=["x"]
import ueber as u, numpy as np
from scipy.spatial import cKDTree
A=collections.defaultdict(list)
for i,b in u.BW.items():
    if b.get("az") is None or not b.get("fov") or b["fov"]>300 or not b.get("pr"): continue
    A[(b["t"],b["pr"][0])].append((i,b))
R={}
for key,L in sorted(A.items(),key=lambda q:-len(q[1])):
    if len(L)<60: continue
    ll=np.array([b["c"] for _,b in L]); e,n=u.T.transform(ll[:,0],ll[:,1]); X=np.c_[e-444000,-(n-5401000)]; az=np.array([float(b["az"]) for _,b in L]); t=cKDTree(X); br=np.full(len(L),np.nan)
    for k,x in enumerate(X):
        N=[j for j in t.query_ball_point(x,28) if np.hypot(*(X[j]-x))>3 and abs((az[j]-az[k]+180)%360-180)<20]
        if len(N)<2: continue
        d=X[N]-x; a=np.arctan2(d[:,0],-d[:,1]); w=1/np.hypot(d[:,0],d[:,1]); z=(w*np.exp(2j*a)).sum()/w.sum()
        if abs(z)>.85: br[k]=math.degrees(np.angle(z)/2)%180
    ok=~np.isnan(br); 
    if ok.sum()<40: continue
    aa=np.radians(az[ok]); tt=np.radians(br[ok]); best=None
    for kk in np.r_[0,np.arange(.2,3.01,.1)]:
        for ka in np.arange(0,360,6 if kk else 400):
            e_=[]
            for s in (0,math.pi):
                m=np.angle(np.exp(1j*(tt+s))+kk*np.exp(1j*math.radians(ka))); e_.append(np.abs(np.angle(np.exp(1j*(aa-m)))))
            er=np.minimum(*e_); v=np.median(er)+.3*np.mean(er)
            if best is None or v<best[0]: best=(v,kk,ka,math.degrees(np.median(er)))
    v,kk,ka,med=best; e_=[np.abs(np.angle(np.exp(1j*(aa-np.angle(np.exp(1j*(tt+s))+kk*np.exp(1j*math.radians(ka))))))) for s in(0,math.pi)]
    ein=np.mean(np.abs(e_[0]-e_[1])>.35); roh=np.degrees(np.median(np.minimum(np.abs(np.angle(np.exp(1j*(aa-tt)))),np.abs(np.angle(np.exp(1j*(aa-tt-math.pi)))))))
    print(key,len(L),"Kompass roh Median-Fehler %.0f"%roh,"-> Modell k=%.1f richtung=%.0f Fehler %.0f, eindeutig %.0f%%"%(kk,ka,med,100*ein))
    j=0
    for q in np.where(ok)[0]:
        s=0 if e_[0][j]<e_[1][j] else 180; R[L[q][0]]=[round((br[q]+s)%360,1),round(float(abs(e_[0][j]-e_[1][j])),2)]; j+=1
json.dump(R,open(u.SP+"orte/d_arbeit/fahrt.json","w")); print(len(R))
