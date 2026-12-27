# Kanten eines Hauses: ed.py id...  Nr, Laenge, Normale nach aussen, Punkte links->rechts (von aussen gesehen)
import sys; sys.path.insert(0,"/PROJEKT/werkstatt/ring_b")
from ids import *
def kanten(i):
    p=[list(map(float,q)) for q in H[i]["p"]]; 
    if p[0]!=p[-1]: p.append(p[0])
    A=sum(a[0]*b[1]-b[0]*a[1] for a,b in zip(p,p[1:])); r=[]
    for a,b in zip(p,p[1:]):
        L=math.dist(a,b); 
        if L<.05: continue
        n=((b[1]-a[1])/L,-(b[0]-a[0])/L); 
        if A<0: n=(-n[0],-n[1])
        # links von aussen: Blick nach -n, rechts = (-n)x... in x/z (z nach unten)
        d=((b[0]-a[0])/L,(b[1]-a[1])/L); rr=(n[1],-n[0]); l,q=(a,b) if d[0]*rr[0]+d[1]*rr[1]>0 else (b,a)
        r.append((round(L,1),(round(n[0],2),round(n[1],2)),[round(v,2) for v in l],[round(v,2) for v in q]))
    return r
if __name__=="__main__":
    for a in sys.argv[1:]:
        i=int(a); print(i,H[i]["a"])
        for n,k in enumerate(kanten(i)): 
            if k[0]>1: print("  ",n,*k)
