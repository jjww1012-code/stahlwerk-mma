# e_bo.py id: amtliche Waende nahe am Grundriss mit Oberkante, Fuss und Bodenhoehe (links, Mitte, rechts) absolut
import sys,os,json; import math
SP=os.environ["SP"]; os.chdir(SP+"/sandkasten"); sys.argv[1:]=sys.argv[1:]
src=open(SP+"/haus.py").read().split("def haus(s,poly")[0]; exec(src)
H={h["id"]:h for h in json.load(open(os.environ["SP"]+"/orte/haeuser_weit.json"))}
for i in sys.argv[1].split(","):
    h=H[int(i)]; P=Polygon(h["p"]).buffer(3); print("==",i,h["a"]); W={}; a,b,c,d=P.bounds
    for x in range(int(a//CS),int(c//CS)+1):
        for z in range(int(b//CS),int(d//CS)+1):
            k=Kachel(x,z)
            if not k.ok: continue
            for t in range(len(k.i)):
                v=k.v[k.i[t]]; n=k.n[k.i[t][0]]
                if abs(n[1])>.2 or k.c[k.i[t][0],3]>=200 or not P.contains(Point(v[:,0].mean(),v[:,2].mean())): continue
                w=float(k.w[k.i[t][0],0]); dd=np.array([n[2],0,-n[0]]); o=v[0]-dd*k.u[k.i[t][0],0]; q=W.setdefault((round(float(o[0]),1),round(float(o[2]),1),round(float(n[0]),2),round(float(n[2]),2),round(w,1)),[999,-999]); q[0]=min(q[0],float(v[:,1].min())); q[1]=max(q[1],float(v[:,1].max()))
    for (x,z,nx,nz,w),(u,o) in sorted(W.items()):
        if w>2: print([x,z],"->",[round(x+nz*w,1),round(z-nx*w,1)],"n",nx,nz,"L",w,"Wand %.1f..%.1f"%(u,o),"Boden",[round(float(boden(x+nz*w*s+nx*.8,z-nx*w*s+nz*.8)),1) for s in(.05,.5,.95)])
