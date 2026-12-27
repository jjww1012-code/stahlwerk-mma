# waa.py id -> alle Waende mit Koordinaten
import json,sys,os
S='/PROJEKT/werkstatt/'; i=int(sys.argv[1]); os.chdir("/PROJEKT/werkstatt/sandkasten")
s=dict(id=i,a="",col="#ffffff",roof="#555555",rt=None,st=1,sv=0,f={"el":[["Z",.5,1]]}); sys.path.insert(0,S); os.environ["WAENDE"]="1"
src=open(S+"ring_c/haus_probe.py").read().replace("print(f'  Wand b","print([round(float(v),1) for v in (o[0],o[2],o[0]+d[0]*L,o[2]+d[2]*L)],'fuss',round(float(o[1]-Y0),1),'boden',[round(float(boden(*(o+d*(L*t)+nn*.6)[[0,2]])-Y0),1) for t in(.05,.95)],f'  Wand b"); a=src.index('    if sys.argv[1]=="--mass":'); g={"__name__":"__main__"}; sys.argv=["h","--x"]; exec(compile(src[:a],"h","exec"),g)
for o in sorted(g["orte"](s)):
    k=g["kachel"](*o)
    if k and k.ok: print(o); s.pop("_m",None); g["bau"](s,k); print("Y0",s.get("_m",{}).get("Y0"))
