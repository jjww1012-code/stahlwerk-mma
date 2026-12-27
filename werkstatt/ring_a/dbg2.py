import sys
exec(open("/PROJEKT/werkstatt/ring_a/haus_a.py").read().split('if __name__')[0])
src=src.split('if __name__=="__main__":')[0]; exec(compile(src,"h","exec"))
from kante import K
H={h["id"]:h for h in json.load(open(SP+"/orte/haeuser_weit.json"))}; M={int(k):v for k,v in json.load(open(SP+"/ring_a/masse.json")).items()}
ids=list(map(int,sys.argv[1:])) or list(K)
for i in ids:
    pj=Polygon(H[i]["p"]).buffer(0).buffer(.05); 
    for (x0,z0),(x1,z1) in zip(K[i],K[i][1:]):
        L=math.hypot(x1-x0,z1-z0)
        if L<2.5: continue
        d=np.array([(x1-x0)/L,(z1-z0)/L]); nn=np.array([-d[1],d[0]]); mx,mz=(x0+x1)/2,(z0+z1)/2; R={}
        for o in {(int((mx+e)//CS),int((mz+g)//CS)) for e in(-9,9) for g in(-9,9)}:
            k=kachel(*o)
            if not k or not k.ok: continue
            m=k.v[k.i].mean(1); N=k.n[k.i[:,0]]; I=np.where((abs(m[:,0]-mx)<L/2+4)&(abs(m[:,2]-mz)<L/2+4)&(N[:,0]*nn[0]+N[:,2]*nn[1]>.97))[0]
            for t in I:
                off=(m[t,0]-x0)*nn[0]+(m[t,2]-z0)*nn[1]; s=(m[t,0]-x0)*d[0]+(m[t,2]-z0)*d[1]
                if abs(off)<5 and -1<s<L+1:
                    q=m[t]-N[t]*[.45,0,.45]; v=k.i[t][0]; R.setdefault((round(float(off),1),round(float(k.w[v,0]),1),round(float(k.w[v,1]),1),pj.contains(Point(q[0],q[2]))),[]).append(round(float(s),1))
        print(i,H[i]["a"],f"L{L:.1f}",{k:(min(v),max(v)) for k,v in R.items()})
