# Fotos um alle Haeuser der Liste t, einmal geladen
import sys; sys.argv=["x","-"]; exec(open(__import__("os").environ["SP"]+"/neu/o_sicht.py").read().split('if __name__')[0])
H={h["id"]:h for h in json.load(open(SP+"orte/haeuser_weit.json"))}
for i in json.load(open(SP+"strasse/liste_t.json")):
    x,z=H[i]["c"]; r=[]
    for p,v in PA.items():
        d=math.hypot(v[0]-x,v[1]-z)
        if d<38: y=YA.get(p); r.append((d,f"{p[:8]} {v[0]:.0f},{v[1]:.0f} d{d:.0f} P{math.degrees(math.atan2(x-v[0],-(z-v[1])))%360:.0f} fov{v[3]:.0f} G{y and y[3]}"))
    print(i,H[i]["a"],"|"," | ".join(q for _,q in sorted(r)[:6]))
