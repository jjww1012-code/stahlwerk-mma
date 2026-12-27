# k_fit.py foto "gelesen(v0-Skala):id:ecke" ... : Standort/Richtung aus Hausecken, speichert in k_pose.json (Summe); "-" vor foto = nur zeigen.  k_fit.py ecken id ..: Ecken listen
from k_schau import *
from scipy.optimize import least_squares
if sys.argv[1]=="ecken":
    for i in sys.argv[2:]: print(i,H[int(i)]["a"],M.get(i,{}).get("H"),[(k,round(c[0],1),round(c[1],1)) for k,c in enumerate(list(poly(int(i)).exterior.coords)[:-1])])
    sys.exit()
n=sys.argv[1]; nur=n[0]=="-"; f=[i for i in F if i.startswith(n.strip("-"))][0]; p,az=F[f]; q0=POSE.get(f,[0,0,0]); p=p-np.array(q0[:2]); w=lambda a:(a+180)%360-180; C=[]
for a in sys.argv[2:]: g,i,k=a.split(":"); C.append((float(g),poly(int(i)).exterior.coords[int(k)]))
R=lambda v:[w(math.degrees(math.atan2(c[0]-p[0]-v[0],-(c[1]-p[1]-v[1])))-v[2]-g)/.6 for g,c in C]+[v[0]/5,v[1]/2.5,v[2]/40]
b=min((least_squares(R,[x,0,a],loss="soft_l1") for a in(-50,-25,0,25,50) for x in(-4,4)),key=lambda r:r.cost); print(f[:5],"dx %.1f dz %.1f daz %.1f"%tuple(b.x),"Rest",[float(round(r*.6,1)) for r in R(b.x)[:len(C)]])
if not nur: POSE[f]=[round(float(v),2) for v in b.x]; json.dump(POSE,open(PF,"w"))
