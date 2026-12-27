# Strassenfront je Haus aus OSM-Kanten + Kamerasicht -> kauto.json {id:{k:kante,m:masse,cams:[pid..],prof:[...]}}
from ids import *
import numpy as np, shapely
from shapely.geometry import Polygon,LineString,Point
from wahl import CAM,PO,HL,TR,IX
CC=[(p,q[2],q[3],q[4],q[5]) for p,q in CAM.items()]
def sieht(c,m,nn,j0,dmax=45):
    vx,vz=c[1]-m[0],c[2]-m[1]; d=math.hypot(vx,vz)
    if d>dmax or d<1.5: return 0
    co=(vx*nn[0]+vz*nn[1])/d
    if co<.22: return 0
    if c[4]<300 and abs((math.degrees(math.atan2(-vx,vz))-c[3]+180)%360-180)>c[4]/2: return 0
    l=LineString([(m[0]+nn[0]*.5,m[1]+nn[1]*.5),(c[1],c[2])])
    if any(l.intersection(PO[j]).length>.8 for j in TR.query(l)): return 0
    return min(1,co/.6)*math.exp(-abs(math.log(max(d,3)/11))*.6)
def kanten(i):
    p=[tuple(q) for q in H[i]["p"]]; p=p[:-1] if p[0]==p[-1] else p
    P=Polygon(p); 
    if P.exterior.is_ccw: p=p[::-1]
    n=len(p); E=[]
    for k in range(n):
        a,b=p[k],p[(k+1)%n]; L=math.hypot(b[0]-a[0],b[1]-a[1])
        if L<.05: continue
        d=((b[0]-a[0])/L,(b[1]-a[1])/L); nn=(-d[1],d[0]); m=((a[0]+b[0])/2,(a[1]+b[1])/2)
        if P.contains(Point(m[0]+nn[0]*.05,m[1]+nn[1]*.05)): nn=(d[1],-d[0])
        S={}
        for c in CC:
            s=max(sieht(c,(a[0]+(b[0]-a[0])*t,a[1]+(b[1]-a[1])*t),nn,i) for t in ((.5,) if L<4 else (.25,.5,.75)))
            if s>0: S[c[0]]=s
        E.append(dict(a=a,b=b,L=L,nn=nn,S=S,li=d[0]*nn[1]-d[1]*nn[0]))
    return E
def kette(i):
    E=kanten(i); n=len(E); lr=E[0]["li"]>0
    if not lr: E=[dict(e,a=e["b"],b=e["a"]) for e in E[::-1]]
    gut=[bool(e["S"]) and max(e["S"].values())>.12 for e in E]; best=None
    for s in range(n):
        if not gut[s] or (gut[s-1] and not all(gut)): continue
        ch=[]; k=s
        while len(ch)<n and (gut[k%n] or (E[k%n]["L"]<1.2 and gut[(k+1)%n])): ch.append(E[k%n]); k+=1
        w=sum(e["L"]*max(e["S"].values() or [0]) for e in ch if e["S"])
        if best is None or w>best[0]: best=(w,ch)
    return best,E
if __name__=="__main__":
    R={}
    for i in ids:
        b,E=kette(i)
        if not b: print(i,H[i]["a"],"KEINE SICHT"); continue
        ch=b[1]; k=[ch[0]["a"]]+[e["b"] for e in ch]; sc={}
        for e in ch:
            for c,s in e["S"].items(): sc[c]=sc.get(c,0)+s*min(e["L"],15)
        R[i]=dict(k=[[round(v,2) for v in q] for q in k],e=[[round(e["L"],1),[round(v,2) for v in e["nn"]],sorted(((round(s,2),c) for c,s in e["S"].items()),reverse=True)[:4]] for e in ch],c=sorted(((round(s,1),c) for c,s in sc.items()),reverse=True)[:8])
    json.dump(R,open(G.SP+"ring_b/kauto.json","w")); print(len(R))
