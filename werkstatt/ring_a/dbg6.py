exec(open("/PROJEKT/werkstatt/ring_a/pruef.py").read().split("import sicht")[0])
x0,z0,x1,z1=[float(v) for v in os.environ["B"].split(",")]
for a in range(int(x0//CS),int(x1//CS)+1):
    for b in range(int(z0//CS),int(z1//CS)+1):
        k=kachel(a,b)
        if not(k and k.ok): continue
        for t in k.i:
            q=k.v[t]; n=k.n[t[0]]
            if (q[:,0]>x0).all() and (q[:,0]<x1).all() and (q[:,2]>z0).all() and (q[:,2]<z1).all() and q[:,1].max()-q[:,1].min()+np.ptp(q[:,0])>4: print("W" if abs(n[1])<.3 else "D",[[round(float(c),1) for c in p] for p in q],"n",[round(float(c),2) for c in n],"c",k.c[t[0]])
