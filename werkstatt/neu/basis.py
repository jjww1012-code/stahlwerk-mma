import json,os,math
S="/PROJEKT/werkstatt/"; RING=os.environ["RING"]; OUT=S+f"orte/fass_st_{RING}.json"
M=json.load(open(S+"strasse/mass2.json")); H={h["id"]:h for h in json.load(open(S+"orte/haeuser_weit.json"))}; IDS=json.load(open(S+f"strasse/liste_{RING}.json"))
def lies(): return json.load(open(OUT)) if os.path.exists(OUT) else []
def _alt(): pass
def flach(e): return [e] if e and isinstance(e[0],str) else [y for x in e for y in flach(x)]
def zahl(L): return sum(e[-1].get("n",1) if isinstance(e[-1],dict) else 1 for e in L)
def knapp(L,mx=195):   # hoechstens mx Bauteile: erst doppelte Baenke, dann feinste Leisten weglassen
    T=[lambda e:e[0]=="X" and e[4]==.13 and e[5]==.17,lambda e:e[0]=="K" and e[3]<=.14,lambda e:e[0]=="X" and e[4]==.1 and e[5]==.14,lambda e:e[0]=="X" and isinstance(e[-1],dict) and e[3]<=.25,lambda e:e[0]=="X" and e[5]==.06]
    for t in T:
        if zahl(L)>mx: L=[e for e in L if not t(e)]
    while zahl(L)>mx:
        c=[e for e in L if e[0]=="X" and not isinstance(e[-1],dict)]
        if not c: break
        L.remove(min(c,key=lambda e:e[3]*e[4]))
    return L
def h(id,col,roof,rt,st,el,eck=None,sv=None,shop=None,**f):
    f["st"]=f.pop("gw",None); f["h"]=f.pop("oh",3.2); m=M[str(id)]; E=eck or [0,0,m["H"],m["LF"],0,m["H"],0,m["LF"]]
    f.setdefault("h0",3.8); f.setdefault("n",2); f.setdefault("ax",3); f.setdefault("w","zwei"); f.setdefault("ws",[1.1,1.8]); f.setdefault("li",[]); f.setdefault("gi",0)
    if isinstance(f["st"],type(None)): f.pop("st")
    el=[[round(v,2) if isinstance(v,float) else v for v in e] for e in flach(el)]; el=knapp(el)
    r=dict(id=id,a=H[id]["a"],col=col,roof=roof,rt=rt,st=st,sv=(id%8 if sv is None else sv),why=f"{RING}_{IDS.index(id)//3:03d}",f={"eck":E,**f,"el":el})
    if shop: r["shop"]=shop
    L=[x for x in lies() if x["id"]!=id]+[r]; json.dump(L,open(OUT,"w"),ensure_ascii=False)
def R(t,xs,*r): return [[t,x,*r] for x in xs]
def D(c,k): return "#"+"".join("%02x"%max(0,min(255,int(int(c[i:i+2],16)*k))) for i in(1,3,5))   # Farbe heller/dunkler
def kranz(x,w,y,c,s=1.0,zahn=.5,mat="putz"):     # gestaffeltes Traufgesims, Oberkante y, links x, Breite w; Zahnschnitt/Konsolen alle zahn m
    m=x+w/2; r=[["X",m,y-.72*s,w,.2*s,.1,c,mat],["X",m,y-.38*s,w,.18*s,.26,c,mat],["X",m,y-.2*s,w,.2*s,.44*max(1,s*.9),D(c,.97),mat]]
    if zahn: n=int(w/zahn); d=w/n; r.append(["X",x+d/2,y-.54*s,min(.2,d*.45),.16*s,.2,c,mat,{"n":n,"dx":round(d,3)}])
    return r
def gurt(x,w,y,c,h=.24,v=.14,mat="putz"): m=x+w/2; return [["X",m,y-h/2,w,h*.55,v*.6,c,mat],["X",m,y-h/2+h*.55,w,h*.45,v,c,mat]]
def fr(xs,y,b,h,art="kreuz",um="flach",c="#e6e2d8",bank=True,kons=False,brust=None,dach=None,ohne=False,gitter=False):   # Fensterreihe mit Bank, Konsolen, Bruestung, Verdachung
    r=[]
    for x in xs:
        r.append(["F",x,y,b,h,art,um]+(["ohne"] if ohne else []))
        if bank: r.append(["X",x,y-.2,b+.44,.13,.17,c,"stein"])
        if kons: r+=[["K",x-b/2-.05,y-.2,.13,.26,.13,c],["K",x+b/2+.05,y-.2,.13,.26,.13,c]]
        if brust: r.append(["X",x,y-.2-brust,b+.1,brust-.08,.06,c,"stein"])
        if dach=="gerade": r+=[["X",x,y+h+.2,b+.5,.1,.14,c,"stein"],["X",x,y+h+.3,b+.62,.09,.22,c,"stein"]]
        if dach=="konsole": r+=[["X",x,y+h+.34,b+.62,.12,.26,c,"stein"],["K",x-b/2-.12,y+h+.34,.14,.36,.2,c],["K",x+b/2+.12,y+h+.34,.14,.36,.2,c]]
        if dach=="giebel": r+=[["X",x,y+h+.22,b+.6,.1,.2,c,"stein"],["Y",x,y+h+.32,[[-b/2-.32,0],[b/2+.32,0],[0,.48]],.16,c,"stein"]]
        if dach=="segment": r+=[["X",x,y+h+.22,b+.6,.1,.2,c,"stein"],["Y",x,y+h+.32,[[-b/2-.32,0],[b/2+.32,0],[b/2*.7,.28],[0,.42],[-b/2*.7,.28]],.16,c,"stein"]]
        if gitter: r.append(["B",x,y+.02,b,"gitter"])
    return r
def balk(x,y,w,c="#d9d2c2",art="eisen",k=2,t=.7):      # Balkon mit Plattenrand und Konsolen
    r=[["B",x,y,w,art],["X",x,y-.2,w+.12,.12,.95,c,"stein"],["X",x,y-.32,w-.1,.12,.8,c,"stein"]]
    for j in range(k): r.append(["K",x-w/2+.35+j*(w-.7)/max(1,k-1),y-.32,.24,.62,t,D(c,.95)])
    return r
def laden(x0,x1,h,feld,c,so="#8b8580",mat="stein",pw=.34,rahm="#2c2e31",kampf=True,br=.38):
    """Ladenfront: feld = Liste (Breitenanteil, art) art S Schaufenster, B bogen, D Glastuer, H Holztuer, W Wand; Pfeiler dazwischen, Sockel, Kaempfer"""
    r=[]; ges=sum(f[0] for f in feld); W=x1-x0; x=x0
    for j,f in enumerate(feld+[None]):
        px=x if 0<j<len(feld) else (x+pw/2 if j==0 else x-pw/2)
        r+=[["X",px,0,pw,h,.14,c,mat],["X",px,0,pw+.12,.42,.2,so,"stein"]]
        if kampf: r+=[["X",px,h-.3,pw+.1,.1,.2,c,mat]]
        if f is None: break
        b=W*f[0]/ges; m=x+b/2; w=b-pw-.04-(pw/2 if j==0 else 0)-(pw/2 if j==len(feld)-1 else 0); m+=(pw/4 if j==0 else 0)-(pw/4 if j==len(feld)-1 else 0); a=f[1]
        if a in "SB":
            r.append(["S",m,br,w,h-br-.08]+(["bogen"] if a=="B" else [])); r.append(["X",m,.0,w,br,.1,so,"stein"]); r.append(["X",m,br,w,.07,.14,rahm,"metall"])
        elif a=="D": r.append(["D",m,min(w,2.0),h-.12,"glas",rahm])
        elif a=="H": r.append(["D",m,min(w,1.5),h-.3])
        x+=b
    return r
def schild(x,y,w,hh,t,bg,fg,rand=None): # Schildkasten mit Rand, y = Mitte
    return ([["X",x,y-hh/2-.05,w+.12,hh+.1,.08,rand,"metall"]] if rand else [])+[["T",x,y,w,hh,t,bg,fg]]
def mans(x,w,y,hh,us=(),c="#565c66",mat="schiefer",aus=.45,ug=None,rinne="#5a5f63"):  # Mansarde mit Gauben us=[(x,b,h)], Giebel darauf
    r=[["N",x,y,w,hh,c,mat,aus],["X",x+w/2,y-.05,w,.12,aus+.08,rinne,"metall"],["X",x+w/2,y+hh-.08,w,.14,.12,rinne,"metall"]]
    for u in us:
        r.append(["U",u[0],y+.35,u[1],u[2]])
        if ug: r.append(["Y",u[0],y+.35+u[2],[[-u[1]/2-.15,0],[u[1]/2+.15,0],[0,.42]],.5,ug,"putz"])
    return r

def w2(b,L,el): return {"b":b,"L":L,"el":knapp([[round(v,2) if isinstance(v,float) else v for v in e] for e in flach(el)])}   # eigene Wand (el2)
def bogen(x,y,b,hh,c,v=.14,d=.2):
    import math; n=10; a=[[math.cos(math.pi*k/n)*(b/2+d),math.sin(math.pi*k/n)*(hh+d)] for k in range(n+1)]; i=[[math.cos(math.pi*k/n)*b/2,math.sin(math.pi*k/n)*hh] for k in range(n,-1,-1)]
    return ["Y",x,y,[[round(p,2),round(q,2)] for p,q in a+i],v,c,"stein"]
def quoin(x,y,h,c,b=.5,v=.08,dy=.5): return [["X",x+(.06 if k%2 else -.06),y+k*dy,b if k%2 else b*.7,dy-.05,v,c,"stein"] for k in range(int(h/dy))]   # Eckquader
def loggia(x,y,w,c="#e9e9e6",art="glas",hh=2.5): return [["B",x,y,w,art],["X",x,y-.22,w+.1,.2,1.0,c,"putz"]]   # moderner Balkon
def verschiebe(el,dx): return [[e[0],round(e[1]+dx,3)]+list(e[2:]) for e in flach(el)]
