# zeigt je Kachel die Frontstuecke eines Hauses (Kachelgrenzen-Pruefung); ruft haus.py nur lesend auf
import sys,re
S="/PROJEKT/werkstatt/"
src=open(S+"haus.py").read()
a=src.index('    if sys.argv[1]=="--mass":')
sys.path.insert(0,S); ids=[int(x) for x in sys.argv[1].split(",")]; sys.argv=[S+"haus.py","--x"]
g={"__name__":"__main__","__file__":S+"haus.py"}
exec(compile(src[:a],S+"haus.py","exec"),g)
for i in ids:
    s=g["S"].get(i)
    if not s: print(i,"fehlt"); continue
    for o in sorted(g["orte"](s)):
        k=g["kachel"](*o)
        if not k or not k.ok: continue
        s.pop("_m",None)
        try: r=g["bau"](s,k)
        except Exception as e: print(i,o,"FEHLER",e); continue
        m=s.get("_m")
        if m: print(i,o,"LF",m["LF"],"H",m["H"],"Y0",m["Y0"],"Teile",len(r[4]),m["seg"])
