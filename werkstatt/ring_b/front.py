# zeigt Frontabschnitte: Versatz, Laenge, Unterkante/Oberkante der Wand ueber Gehweg, verdeckt?
import sys,os,re
SP="/PROJEKT/werkstatt"
os.chdir("/PROJEKT/werkstatt/sandkasten")
src=open(SP+"/haus.py").read().split('if __name__=="__main__":')
src[0]=src[0].replace("    x0=0; fr_=[id(w) for w in front]","    s['_front']=[(w[0].copy(),w[1].copy(),w[2].copy(),w[3],w[4],w[6]) for w in front]; s['_W']=[(w[0].copy(),w[1].copy(),w[2].copy(),w[3],w[4],w[6]) for w in W]; s['_Y0']=Y0\n    x0=0; fr_=[id(w) for w in front]")
exec(src[0]); body=src[1].split('    if sys.argv[1]=="--mass":')[0]; exec("if 1:"+body)
def zeig(i,alle=False):
    s=dict(id=i,a="",col="#ffffff",f={}); best=None
    for o in orte(s):
        k=kachel(*o)
        if k and k.ok:
            try: bau(s,k)
            except Exception as e: continue
            if "_front" in s and (best is None or sum(w[3]*w[4] for w in s["_front"])>best[0]): best=(sum(w[3]*w[4] for w in s["_front"]),list(s["_front"]),s["_Y0"],list(s["_W"]))
    print(i,H[i]["a"],H[i]["n"]); P0=PO[IX[i]]; x0=0
    def zeile(o,nn,d,L,ev,Q,Y0,x0):
        b=Q.bounds; hid=[]
        for r in (.6,2,4,8):
            m=o+d*L/2+nn*r; hid.append("E" if P0.contains(Point(m[0],m[2])) else "N" if nb(IX[i])(m[0],m[2]) else ".")
        return f"  x {x0:.1f}-{x0+L:.1f} L{L:.1f} unten {o[1]+b[1]-Y0:.1f} Traufe {o[1]+ev-Y0:.1f} oben {o[1]+b[3]-Y0:.1f} blick({nn[0]:.2f},{nn[2]:.2f}) davor {''.join(hid)}"
    for o,nn,d,L,ev,Q in best[1]: print(zeile(o,nn,d,L,ev,Q,best[2],x0)); x0+=L
    if alle:
        print("  alle Waende:"); [print(zeile(*w,best[2],0)) for w in sorted(best[3],key=lambda w:-w[3]*w[4]) if w[3]>2]
if __name__=="__main__":
    for a in sys.argv[1:]: zeig(int(a.strip("+")),"+" in a)
