# plan.py id:kante(x,z;x,z;..)  -> Frontstuecke, Traufhoehen, Gelaende je Stueck (nichts wird gespeichert)
import sys,os,math
S="/PROJEKT/werkstatt/"; W="/PROJEKT/werkstatt/sandkasten"
A=sys.argv[1:]; os.chdir(W); sys.path.insert(0,S); 
src=open(S+"ring_c/haus_probe.py").read(); a=src.index('    if sys.argv[1]=="--mass":'); src=src.replace('s["_m"]=dict(','s["_q"]=[(w[6],float(w[0][1]-Y0),float(w[3])) for w in front]; s["_m"]=dict('); a=src.index('    if sys.argv[1]=="--mass":'); g={"__name__":"__main__"}; sys.argv=["h","--x"]; exec(compile(src[:a],"h","exec"),g)
from shapely.geometry import LineString
def top(w):
    r=[]
    for u in(.04,.2,.35,.5,.65,.8,.96):
        z=w[0].intersection(LineString([(w[2]*u,-50),(w[2]*u,90)])); r.append(None if z.is_empty else round(z.bounds[3]+w[1],1))
    return r
for t in A:
    i,_,k=t.partition(":"); i=int(i); f={"el":[["Z",.5,1]],"nurfront":True}
    if k: f["kante"]=[[float(v) for v in p.split(",")] for p in k.split(";")]
    s=dict(id=i,a="",col="#ffffff",roof="#555555",rt=None,st=1,sv=0,f=f)
    for o in sorted(g["orte"](s)):
        kk=g["kachel"](*o)
        if not kk or not kk.ok: continue
        s.pop("_m",None); print("==",i,o)
        try: g["bau"](s,kk)
        except Exception as e: print("FEHLER",repr(e)); continue
        m=s.get("_m")
        if not m: print("keine Wand"); continue
        x=0; print("LF",m["LF"],"H",m["H"],"Y0",m["Y0"])
        for q in m["seg"]:
            L=math.dist(q[:2],q[2:]); nx,nz=-(q[3]-q[1])/L,(q[2]-q[0])/L; print(f"  x {x:.1f}..{x+L:.1f} {q} n=({nx:.2f},{nz:.2f}) Boden",[round(float(g['boden'](q[0]+(q[2]-q[0])*u+nx*.6,q[1]+(q[3]-q[1])*u+nz*.6)-m['Y0']),1) for u in(.05,.5,.95)],"Oberkante",top(s["_q"][m["seg"].index(q)])); x+=L
