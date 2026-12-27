# poly.py id foto.. : Grundriss mit Kantenlaengen, Kameras
import sys,math
A=sys.argv[1:]; sys.argv=["x"]; sys.path.insert(0,"/PROJEKT/werkstatt/orte/d_arbeit")
import ueber as u
HL={h["id"]:h for h in (u.H if isinstance(u.H,list) else u.H.values())}
for a in A:
    if a.isdigit():
        h=HL[int(a)]; p=h["p"]; print(a,{k:v for k,v in h.items() if k!="p" and len(str(v))<120})
        for q,r in zip(p,p[1:]+p[:1]):
            L=math.hypot(r[0]-q[0],r[1]-q[1])
            if L>.3: print("  (%.1f,%.1f)->(%.1f,%.1f) L %.1f"%(*q,*r,L))
    else: print(a,[round(v,1) if isinstance(v,float) else v for v in u.cam(a)])
