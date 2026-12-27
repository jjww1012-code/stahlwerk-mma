# g_nah.py id [rand]: alle senkrechten Wandflaechen im Kartennetz nahe am Haus (auch solche, die haus.py nicht zuordnet)
import sys,os,json,math; S=os.path.dirname(os.path.abspath(__file__))+"/../"; os.chdir(S+"sandkasten"); a=sys.argv[:]; sys.argv=["x"]; sys.path.insert(0,S)
import importlib.util; sp=importlib.util.spec_from_file_location("haus",S+"haus.py"); hs=importlib.util.module_from_spec(sp); sp.loader.exec_module(hs); import numpy as np
H={h["id"]:h for h in json.load(open(S+"orte/haeuser_weit.json"))}; h=H[int(a[1])]; r=float(a[2]) if len(a)>2 else 3; P=h["p"]; print(a[1],h.get("a"),[[round(x,1),round(z,1)] for x,z in P]); xs=[p[0] for p in P]; zs=[p[1] for p in P]; W={}
for A in range(int((min(xs)-r)//512),int((max(xs)+r)//512)+1):
    for B in range(int((min(zs)-r)//512),int((max(zs)+r)//512)+1):
        k=hs.kachel(A,B)
        if not k or not k.ok: continue
        m=k.v[k.i].mean(1); N=k.n[k.i[:,0]]
        for t in np.where((m[:,0]>min(xs)-r)&(m[:,0]<max(xs)+r)&(m[:,2]>min(zs)-r)&(m[:,2]<max(zs)+r)&(abs(N[:,1])<.2)&(k.c[k.i[:,0],3]<200))[0]:
            v=k.i[t][0]; nn=k.n[v]; d=np.array([nn[2],0,-nn[0]]); o=k.v[v]-d*k.u[v,0]-np.array([0,k.u[v,1],0]); L,E=float(k.w[v,0]),float(k.w[v,1]); W[(A,B)+tuple(np.round(o,1))+tuple(np.round(nn,2))+(round(L,1),round(E,1))]=(o,d,L)
for q,(o,d,L) in W.items():
    if L>1: e=o+d*L; print(f" Kachel {q[0]},{q[1]} ({o[0]:.1f},{o[2]:.1f})->({e[0]:.1f},{e[2]:.1f}) b=[{q[5]:.2f},{q[7]:.2f}] L={L:.1f} fuss={o[1]:.1f} oben={o[1]+q[9]:.1f}")
