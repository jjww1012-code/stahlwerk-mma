# Uebersicht: je Haus bis zu 3 Perspektiven aus den besten Panoramen, mit Koordinaten fuer Klicks.  e_ueb.py ziel id[,id..] [n]
import sys,os,json,math; sys.path.insert(0,os.environ["SP"]+"/neu"); from e_sicht import *
Z=json.load(open(Q+"zuord.json")); H={h["id"]:h for h in json.load(open(SP+"orte/haeuser_weit.json"))}
n=int(sys.argv[3]) if len(sys.argv)>3 else 3
for i in sys.argv[2].split(","):
    h=H[int(i)]; e=Z[i][0][7]; m=((e[0][0]+e[1][0])/2,(e[0][1]+e[1][1])/2); P=[q[1] for q in Z[i]]; r=sorted((math.hypot(v[0]-m[0],v[1]-m[1]),p) for p,v in PA.items() if os.path.exists(f"{Q}sd/{p}.jpg")); P+=[p for d,p in r if p not in P and d>5]; B=[]
    for p in P[:n]:
        v=PA[p]; d=math.hypot(v[0]-m[0],v[1]-m[1]); az=round(math.degrees(math.atan2(m[0]-v[0],-(m[1]-v[1])))); fov=100 if d<13 else 84 if d<20 else 66; ho=22 if d<13 else 14 if d<20 else 9
        im=persp(p,az,fov,ho,800,800); D=ImageDraw.Draw(im); D.text((4,4),f"{i} {h['a']} pid {p[:4]} az{az} fov{fov} hoch{ho} d{d:.0f}",fill=(255,255,0),font=F,stroke_width=2,stroke_fill=(0,0,0)); B.append(im)
    neben(B,f"{sys.argv[1]}/u_{i}.jpg")
