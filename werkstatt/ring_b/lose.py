# Hauswaende, die haus.py keinem Haus zuordnet (Einzug .45 reicht nicht bis in den OSM-Grundriss)
from ids import ids as IDS
from front import *; ids=IDS
R={}
for i in ids:
    P=PO[IX[i]]
    for o in orte(dict(id=i)):
        k=kachel(*o)
        if not (k and k.ok): continue
        m=k.v[k.i].mean(1); N=k.n[k.i[:,0]]; a,b,c,d=P.buffer(4).bounds; D={}
        for t in np.where((m[:,0]>a)&(m[:,0]<c)&(m[:,2]>b)&(m[:,2]<d)&(abs(N[:,1])<.2))[0]:
            nn=N[t]; q=m[t]-nn*.45
            if any(PO[j].buffer(.05).contains(Point(q[0],q[2])) for j in TR.query(Point(q[0],q[2]).buffer(.1))): continue
            for e in (.9,1.4,2.0,2.8):
                q=m[t]-nn*e; ow=[j for j in TR.query(Point(q[0],q[2])) if PO[j].contains(Point(q[0],q[2]))]
                if ow: break
            if not ow or HL[ow[0]]["id"]!=i: continue
            v=k.v[k.i[t]]; ar=np.linalg.norm(np.cross(v[1]-v[0],v[2]-v[0]))/2; w=round(float(k.w[k.i[t][0],0]),1); key=(round(float(nn[0]),2),round(float(nn[2]),2),w); D[key]=D.get(key,0)+float(ar)
        for x,y in D.items():
            if y>12: R.setdefault(i,[]).append((x,round(y)))
print(len(R)); [print(i,H[i]["a"],v) for i,v in R.items()]
