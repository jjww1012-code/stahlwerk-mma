import sys
S="/PROJEKT/werkstatt/"
sys.path.insert(0,S)
for fn in ("haus.py","ring_c/haus_probe.py"):
    src=open(S+fn).read().replace("__file__","'"+S+"haus.py'"); a=src.index('    if sys.argv[1]=="--mass":'); sys.argv=["h","--x"]; g={"__name__":"__main__"}
    exec(compile(src[:a],fn,"exec"),g)
    for i in (265135316,):
        s=g["S"][i]
        for o in sorted(g["orte"](s)):
            r=g["bau"](s,g["kachel"](*o)); print(fn,i,o,s["_m"]["LF"],[(round(e[0]-e[2]/2,2),round(e[2],2),e[5]) for e in r[4]][:4])
