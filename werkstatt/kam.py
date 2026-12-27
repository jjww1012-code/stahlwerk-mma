# kam.py id[:abstand[:hoehe[:seite]]] ... -> Kamerapunkte fuer p.sh
import json,sys,math
M=json.load(open("/PROJEKT/werkstatt/strasse/mass2.json")); o=[]
for a in sys.argv[1:]:
    q=a.split(":"); m=M[q[0]]; D=float(q[1]) if len(q)>1 else 13; h=float(q[2]) if len(q)>2 else 2.2; s=float(q[3]) if len(q)>3 else 0; L=m["LF"]
    c=[m["o"][k]+m["d"][k]*(L/2+s)+m["nn"][k]*D for k in range(3)]; t=[m["o"][k]+m["d"][k]*L/2 for k in range(3)]; y=m["Y0"]+h; dx,dz=t[0]-c[0],t[2]-c[2]
    o.append("w:%.1f,%.1f,%.1f,%.3f,%.3f"%(c[0],y,c[2],math.degrees(math.atan2(-dx,-dz)),math.degrees(math.atan2(m["Y0"]+m["H"]*.45-y,math.hypot(dx,dz)))))
print(" ".join(o))
