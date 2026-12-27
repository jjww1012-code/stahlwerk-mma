# nah.py foto [r]: Haeuser im Umkreis mit Bildspalte ihrer Ecken (korrigiertes Azimut)
import sys,math
A=sys.argv[1:]; sys.argv=["x"]; sys.path.insert(0,"/PROJEKT/werkstatt/orte/d_arbeit")
import ueber as u
c=u.cam(A[0]); r=float(A[1]) if len(A)>1 else 45; f=1024/math.tan(math.radians(35)); da=float(A[2]) if len(A)>2 else 0; print(c)
for h in (u.H if isinstance(u.H,list) else u.H.values()):
    q=[]
    for x,z in h["p"]:
        vx,vz=x-c[1],z-c[2]; y=(math.degrees(math.atan2(vx,-vz))-c[3]-da+180)%360-180; q.append((math.hypot(vx,vz),round(1024+f*math.tan(math.radians(y))) if abs(y)<55 else None,(round(x,1),round(z,1))))
    if min(v[0] for v in q)<r and any(v[1] is not None and 0<v[1]<2048 for v in q): print(h["id"],h["a"],"IDS" if h["id"] in u.ids else "",[ (round(v[0]),v[1],v[2]) for v in q])
