# echte Frontmasse je Haus mit kante -> masse.json
import sys,json,os; sys.argv=["x","--nix"]
exec(open("/PROJEKT/werkstatt/ring_a/haus_a.py").read().split('if __name__')[0])
src=src.replace('if sys.argv[1]=="--mass":','if False:').split('    if sys.argv[1]=="--bild":')[0].replace("    H,S=lade()","    global_=1; H,S=lade()")
from kante import K
exec(compile(src,"h","exec"))
M={}
for i in K:
    s=dict(id=i,a="",col="#ffffff",f=dict(kante=K[i],el=[])); b=None
    for o in orte(s):
        k=kachel(*o)
        if k and k.ok:
            try: bau(s,k)
            except Exception as e: print(i,repr(e)[:80]); continue
            if "_m" in s and (b is None or s["_m"]["LF"]>b): b=s["_m"]["LF"]; M[i]=dict(s["_m"])
json.dump(M,open(SP+"/ring_a/masse.json","w"))
for i,m in M.items(): print(i,H[i]["a"],"LF",m["LF"],"H",m["H"],[round(math.hypot(g[2]-g[0],g[3]-g[1]),1) for g in m["seg"]])
