# n_nah.py foto-praefix ... [@id Radius]: Lage der Kamera und Nachbarhaeuser (Peilung, Abstand)
from k_schau import *
for a in sys.argv[1:]:
    f=[i for i in F if i.startswith(a)][0]; p=F[f][0]; r=[]
    for h in HL:
        P=h["p"] if "p" in h else h["poly"]; c=(sum(q[0] for q in P)/len(P),sum(q[1] for q in P)/len(P)); d=math.hypot(c[0]-p[0],c[1]-p[1])
        if d<38: r.append((round(math.degrees(math.atan2(c[0]-p[0],-(c[1]-p[1])))%360),round(d),h["id"],h["a"]))
    print(a,[round(float(x),1) for x in p]); [print("  ",x) for x in sorted(r)]
