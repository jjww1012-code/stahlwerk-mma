# Kurzschreibweisen; mach.py fuehrt b_*.py aus und schreibt SP/orte/fass_st_b.json
import sys,json; sys.path.insert(0,"/PROJEKT/werkstatt/ring_b")
ALLE={}
def _v(v,k,n): return v if not isinstance(v,tuple) else round(v[0]+(v[1]-v[0])*(k/max(1,n-1)),2)
def _r(t,xs,ps,r):
    xs=xs if isinstance(xs,(list,tuple)) else [xs]; n=len(xs); a,b=xs[0],xs[-1]
    pos=[(x-a)/(b-a)*(n-1) if b!=a else 0 for x in xs]
    return [[t,x]+[_v(p,k,n) for p in ps]+list(r) for x,k in zip(xs,pos)]
def F(xs,y,b,h,art="kreuz",um="flach",*r): return _r("F",xs,[y,b,h],[art,um,*r])
def S(xs,y,b,h,*r): return _r("S",xs,[y,b,h],r)
def B(xs,y,b,art="eisen"): return _r("B",xs,[y,b],[art])
def U(xs,y,b,h): return _r("U",xs,[y,b,h],[])
def Q(xs,y,b,h): return _r("Q",xs,[y,b,h],[])
def D(x,b,h,*r): return [["D",x,b,h,*r]]
def P(x,b,h,*r): return [["P",x,b,h,*r]]
def Ga(x,b,h): return [["G",x,b,h]]
def M(x,y,b,c): return [["M",x,y,b,c]]
def T(x,y,b,h,t,s=None,c="#f2ede0"): return [["T",x,y,b,h,t,s,c]]
def L(x,y,b,h=.2): return [["L",x,y,b,h]]
def C(x,y,b,h,c): return [["C",x,y,b,h,c]]
def E(x,y,b,h,t=.8): return [["E",x,y,b,h,t]]
def haus(id,a,col,roof,rt,typ,why,eck,el,sv=0,shop=None,**f):
    li=f.pop("li",None); g={"eck":list(eck)}
    g.update({k:v for k,v in dict(st="#cfc4b2",fr="#ecebe6",so=None,la=None,tu=None,h0=3.8,h=3.3,n=2,ax=3,w="kreuz",ws=[1.1,1.8],**{}).items()}); g.update(f); g["li"]=li or []; g["el"]=list(el) if not el or isinstance(el[0][0],str) else [e for t in el for e in t]
    for k in ("so","la","tu"):
        if g[k] is None: g.pop(k)
    ALLE[id]={"id":id,"a":a,"col":col,"roof":roof,"rt":rt,"st":typ,"sv":sv,"shop":shop,"why":why,"f":g}
def X(xs,y,b,h,vor,c="#e3dccd",mat="putz",ab=0): return _r("X",xs,[y,b,h],[vor,c,mat]+([ab] if ab else []))
def Y(x,y,pts,vor,c,mat="putz",ab=0): return [["Y",x,y,[list(p) for p in pts],vor,c,mat]+([ab] if ab else [])]
def K(xs,y,b,h,vor,c="#e3dccd"): return _r("K",xs,[y,b,h],[vor,c])
def N(x,y,b,h,c="#565c66",mat="schiefer",aus=.45): return [["N",x,y,b,h,c,mat,aus]]
def Z(xs,y): return [["Z",x,y] for x in (xs if isinstance(xs,(list,tuple)) else [xs])]
def Cm(x,y,b,h,c,mat): return [["C",x,y,b,h,c,mat]]
def reihe(a,b,n):  # n Achsen gleichmaessig zwischen Kanten a..b
    w=(b-a)/n; return [round(a+w*(k+.5),2) for k in range(n)]
def fr(xs,y,b,h,art="kreuz",um="flach",c="#e3dccd",bank=.14,ueber=.3,kon=False,br=False,ohne=False):
    """Fensterreihe mit Fensterbank, auf Wunsch Konsoelchen und Bruestungsfeld"""
    r=F(xs,y,b,h,art,um,*(["ohne"] if ohne else [])); r+=X(xs,y-.16 if not isinstance(y,tuple) else y,b+ueber,.16,bank,c)
    xs=xs if isinstance(xs,(list,tuple)) else [xs]
    if kon: r+=K([v for x in xs for v in (x-b/2+.05,x+b/2-.05)],y-.16,.14,.28,bank*.8,c)
    if br: r+=X(xs,y-.75,b+.1,.52,.05,c)
    return r
def verd(xs,y,b,c="#e3dccd",vor=.22):  # gerade Verdachung ueber dem Fenster, gestaffelt
    return X(xs,y,b,.12,vor*.5,c)+X(xs,y+.12,b+.16,.12,vor,c)
def gieb(xs,y,b,c="#e3dccd",vor=.2,h=.42):  # Dreiecksgiebel
    r=X(xs,y,b,.12,vor,c)
    for x in xs: r+=Y(x,y+.12,[(-b/2,0),(b/2,0),(0,h)],vor*.9,c)
    return r
def gs(x0,x1,y,c="#e3dccd",vor=.45,s=1.0,zahn=False,kon=0):
    """Traufgesims in Stufen, y = Oberkante"""
    m=(x0+x1)/2; b=x1-x0; r=X(m,y-.16*s,b,.16*s,vor,c)+X(m,y-.32*s,b,.16*s,vor*.68,c)+X(m,y-.56*s,b,.24*s,vor*.36,c)+X(m,y-.95*s,b,.12*s,vor*.2,c)
    if zahn: n=int(b/.42); r+=[["X",round(x0+.2,2),round(y-.5*s,2),.2,.18*s,vor*.6,c,"putz",{"n":n,"dx":round((b-.4)/(n-1),3)}]]
    if kon: r+=[["K",round(x0+.35,2),round(y-.32*s,2),.2,.42*s,vor*.8,c,{"n":kon,"dx":round((b-.7)/(kon-1),3)}]]
    return r
def gurt(x0,x1,y,c="#e3dccd",vor=.16,h=.34):
    m=(x0+x1)/2; b=x1-x0; return X(m,y,b,h*.55,vor*.6,c)+X(m,y+h*.55,b,h*.45,vor,c)
def balk(xs,y,b,art="eisen",c="#e3dccd",kt=.75):  # Balkon mit Platte und Konsolen
    xs=xs if isinstance(xs,(list,tuple)) else [xs]
    return B(xs,y,b,art)+K([v for x in xs for v in (x-b/2+.3,x+b/2-.3)],y-.16,.2,.5,kt,c)
def laden(x0,x1,n,y1,h=None,c="#d8cbb4",rahmen="#3a3532",so="#8f857a",pf=.42,pv=.16,tuer=None,ybr=.45,mat="stein",bogen=False,tb=1.1):
    """Ladenfront x0..x1 mit n Feldern bis Hoehe y1: Sockel, Pfeiler mit Kaempfer, Schaufenster; tuer = Liste der Felder (ab 0) mit Tuer"""
    w=(x1-x0)/n; r=[]; tuer=tuer or []
    for k in range(n):
        xm=round(x0+w*(k+.5),2); b=round(w-pf,2)
        if k in tuer: r+=D(xm,min(b,tb if b>tb+1.2 else b),y1-.12,"glas",rahmen) if b<=2.2 else D(xm,2.0,y1-.12,"glas",rahmen)
        else: r+=S(xm,ybr,b,round(y1-ybr-.1,2),*(["bogen"] if bogen else []))+(X(xm,.02,b,ybr-.02,.08,so,"stein") if ybr>.1 else [])
    for k in range(n+1):
        xp=round(min(max(x0+w*k,x0+pf/2),x1-pf/2),2); r+=X(xp,0,pf,y1+.05,pv,c,mat)+X(xp,0,pf+.1,.5,pv+.06,so,"stein")+X(xp,y1-.18,pf+.12,.14,pv+.07,c,mat)
    return r
def schild(x,y,b,h,t,s,c="#f2ede0",rand="#2b2826",vor=.07): return X(x,y-h/2-.07,b+.16,h+.14,vor,rand,"metall")+T(x,y,b,h,t,s,c)
def schrift(x,y,b,h,t,c): return T(x,y,b,h,t,None,c)
_MA=json.load(open("/PROJEKT/werkstatt/strasse/mass2.json"))
def haus2(id,a,LF,Hh,col,roof,rt,typ,why,el,**k):
    """Masse in echten Metern; lange Kaesten an Knicken der Front teilen"""
    m=_MA[str(id)]; assert abs(LF-m["LF"])<.15 and abs(Hh-m["H"])<.15,(id,LF,Hh,m["LF"],m["H"])
    kn=[0]
    for g in m["seg"]: kn.append(kn[-1]+((g[2]-g[0])**2+(g[3]-g[1])**2)**.5)
    neu=[]
    for e in el:
        if e[0] in "XBM" and not isinstance(e[-1],dict):
            iw=3; a0,a1=e[1]-e[iw]/2,e[1]+e[iw]/2; ks=[v for v in kn[1:-1] if a0+.15<v<a1-.15]
            if ks:
                p=[a0]+ks+[a1]; ov=min(.3,e[5]*.5) if e[0]=="X" else 0
                for u,v in zip(p,p[1:]):
                    u2=u-(ov if u!=a0 else 0); v2=v+(ov if v!=a1 else 0); f=list(e); f[1]=round((u2+v2)/2,3); f[iw]=round(v2-u2,3); neu.append(f)
                continue
        neu.append(e)
    el=neu; k.setdefault("gi",0)
    haus(id,a,col,roof,rt,typ,why,[0,0,Hh,LF,0,Hh],el,**k)
def fx(xs,y,b,h,c="#cfc4b2",rahmen="#ecebe6",vor=.14,ab=0,glas="#2b3644"):
    """Fenster als Kaesten (fuer Stellen ohne echte Wand, z.B. Attika, Giebel ueber der Traufe)"""
    r=X(xs,y-.13,b+.26,h+.26,vor,c,"putz",ab)+X(xs,y,b,h,vor+.03,rahmen,"holz",ab)
    xs=xs if isinstance(xs,(list,tuple)) else [xs]
    return r+X([v for x in xs for v in (x-b/4+.01,x+b/4-.01)],y+.07,b/2-.12,h-.14,vor+.05,glas,"metall",ab)
import math
def aufbau(x0,x1,y0,y1,c,t=3.0,mat="putz",vor=.05):
    """fehlendes Geschoss ueber der Traufe als Kasten (Fenster darauf mit fx(...,ab=vor))"""
    return X((x0+x1)/2,y0,x1-x0,y1-y0,t+vor,c,mat,-t)
def kreis(r,n=12): return [(round(r*math.cos(i*2*math.pi/n),3),round(r*math.sin(i*2*math.pi/n),3)) for i in range(n)]
def bogen(xs,y,b,c="#e3dccd",vor=.14,d=.2,h=None):
    """Bogenleiste ueber Fenster: y = Kaempferhoehe, b = lichte Breite, h = Stich (sonst Halbkreis)"""
    h=h or b/2; r=[]; R=b/2+d
    p=[(R*math.cos(a),(h+d)*math.sin(a)) for a in [i*math.pi/12 for i in range(13)]]+[(-b/2*math.cos(a),h*math.sin(a)) for a in [i*math.pi/12 for i in range(13)]]
    p=[(round(u,3),round(v,3)) for u,v in p]
    for x in (xs if isinstance(xs,(list,tuple)) else [xs]): r+=Y(x,y,p,vor,c)
    return r
def lis(xs,y0,y1,b,c,vor=.1,mat="putz",sockel=True):   # Lisene mit Basis und Kapitell
    r=X(xs,y0,b,y1-y0,vor,c,mat)
    return r+(X(xs,y0,b+.12,.3,vor+.05,c,mat)+X(xs,y1-.28,b+.14,.28,vor+.06,c,mat) if sockel else [])
def glasdach(x0,x1,y,t=1.1,c="#a9c4c4"): m=(x0+x1)/2; return X(m,y,x1-x0,.07,t,c,"metall")+X(m,y-.1,x1-x0,.1,.12,"#5d6266","metall")
def ohne(id,a,col,roof,rt,typ,why,**k):  # Front verdeckt: nur Farben und Fenstermasse
    m=_MA[str(id)]; k.setdefault("gi",0); haus(id,a,col,roof,rt,typ,why,[0,0,m["H"],m["LF"],0,m["H"]],[],**k); ALLE[id]["f"].pop("el")
def seite2(id,b,L,el):   # eigene Elemente fuer eine andere Wand, echte Meter
    ALLE[id]["f"].setdefault("el2",[]).append({"b":list(b),"L":L,"el":el})
_WD="/PROJEKT/stahlwerk"
_RB="/PROJEKT/werkstatt/ring_b/"
_KA=json.load(open(_RB+"kauto.json")); _KM=json.load(open(_RB+"kmass.json")); _KC=None
def front(id,k=None):
    """Masse der Front fuer Linienzug k (None = automatisch, (a,b) = Punkte a..b des automatischen)"""
    global _KC; import os
    v=_KA[str(id)]["k"]
    if k is None: return v,_KM[str(id)]
    if isinstance(k,str):   # "k0,k1": Kanten des Grundrisses, links->rechts
        from ed import kanten; e=kanten(id); k=[q for n,j in enumerate(k.split(",")) for q in e[int(j)][2 if n==0 else 3:]]
    if isinstance(k,tuple): k=v[k[0]:k[1]+1]
    if _KC is None: _KC=json.load(open(_RB+"kcache.json")) if os.path.exists(_RB+"kcache.json") else {}
    s=f"{id}:{json.dumps(k)}"
    if s not in _KC:
        cw=os.getcwd(); import kmass; os.chdir(_WD); r=kmass.mass(id,k); os.chdir(cw); _KC[s]=r; json.dump(_KC,open(_RB+"kcache.json","w"))
    return k,_KC[s]
def haus3(id,a,k,col,roof,rt,typ,why,el,**kw):
    k,r=front(id,k); LF,Hh=r["m"]["LF"],r["m"]["H"]; kn=[p[1] for p in r["pr"][:-1]]; neu=[]
    for e in el:
        if e[0] in "XBM" and not isinstance(e[-1],dict):
            a0,a1=e[1]-e[3]/2,e[1]+e[3]/2; ks=[v for v in kn if a0+.15<v<a1-.15]
            if ks:
                p=[a0]+ks+[a1]; ov=min(.3,e[5]*.5) if e[0]=="X" else 0
                for u,v in zip(p,p[1:]):
                    u2=u-(ov if u!=a0 else 0); v2=v+(ov if v!=a1 else 0); f=list(e); f[1]=round((u2+v2)/2,3); f[3]=round(v2-u2,3); neu.append(f)
                continue
        neu.append(e)
    kw.setdefault("gi",0); haus(id,a,col,roof,rt,typ,why,[0,0,Hh,LF,0,Hh],neu,**kw); ALLE[id]["f"]["kante"]=k
def ver(el,dx):   # Elemente seitlich verschieben
    return [[e[0],round(e[1]+dx,3)]+list(e[2:]) for e in el]
def quad(x,y0,y1,b,c,vor=.07,h=.46,mat="quader",kurz=.7):   # Eckquaderung, abwechselnd lang/kurz
    n=int((y1-y0)/h); return [["X",x,round(y0+h*i,2),b if i%2 else round(b*kurz,2),h-.03,vor,c,mat] for i in range(n)]
def laeden_(xs,y,b,h,c,vor=.07):   # Klapplaeden als Kaesten (sichtbar auch ohne "la")
    xs=xs if isinstance(xs,(list,tuple)) else [xs]; lb=round(b*.48,2)
    return X([round(v,2) for x in xs for v in (x-b/2-lb/2-.12,x+b/2+lb/2+.12)],y-.03,lb,h+.06,vor,c,"holz")
def sg(xs,y,b,h,c,d=.26,v=.09,bank=True,kopf=None):
    """breite Steinumrahmung mit Fugen (Quader) um Fenster/Tuer"""
    xs=xs if isinstance(xs,(list,tuple)) else [xs]
    r=X([round(q,3) for x in xs for q in (x-b/2-d/2,x+b/2+d/2)],y,d,h,v,c,"quader")+X(xs,y+h,b+2*d,kopf or d,v,c,"quader")
    return r+(X(xs,y-.2,b+2*d+.12,.2,v+.1,c,"stein") if bank else [])
def tuer(x,y,b,h,c="#5a3a28",glas=None,bogen_=False,vor=.05,f=None):
    """Tuer als Kasten ab Hoehe y (wo das Gelaende unter 0 liegt): Blatt, Fuellungen, Oberlicht"""
    f=f or c
    if bogen_:
        r_=b/2; p=[(-r_,0),(r_,0)]+[(round(r_*math.cos(a),3),round(h-r_+r_*math.sin(a),3)) for a in [i*math.pi/10 for i in range(11)]]
        r=Y(x,y,p,vor,c,"holz")
    else: r=X(x,y,b,h,vor,c,"holz")
    hh=h-(b/2 if bogen_ else 0); r+=X([round(x-b*.23,3),round(x+b*.23,3)],y+.15,b*.34,hh*.32,vor+.03,f,"holz")
    if glas: r+=X([round(x-b*.23,3),round(x+b*.23,3)],y+.25+hh*.36,b*.34,hh*.5,vor+.03,glas,"metall")
    else: r+=X([round(x-b*.23,3),round(x+b*.23,3)],y+.25+hh*.36,b*.34,hh*.48,vor+.03,f,"holz")
    return r+X(x,y,.05,hh,vor+.04,c,"holz")
def blum(x,y,b,c="#5b7a3c",bl=None):
    r=X(x,y,b,.2,.4,c,"putz")+X([round(x-b*.33,3),round(x+b*.05,3),round(x+b*.3,3)],y+.16,b*.22,.12,.44,"#6f9147","putz")
    return r+(X([round(x-b*.18,3),round(x+b*.18,3)],y+.2,.13,.12,.46,bl,"putz") if bl else [])
def laeden_l(xs,y,b,h,c,c2,n=5,vor=.07):   # Klapplaeden mit Lamellen
    xs=xs if isinstance(xs,(list,tuple)) else [xs]; lb=round(b*.48,2); d=b/2+lb/2+.12
    return laeden_(xs,y,b,h,c,vor)+[["X",round(xx,3),round(y+h*.12,2)+round(i*h*.8/n,2),round(lb*.78,2),.05,vor+.03,c2,"holz"] for x in xs for xx in (x-d,x+d) for i in range(n)]

def gi(x,y,b,h,c="#4b4640"):   # Fenstergitter
    return [["X",round(x-b/2+.08,2),y,.03,h,.05,c,"metall",0,{"n":max(2,int(b/.14)),"dx":.14}],["X",x,round(y+.2,2),b,.03,.05,c,"metall",0]]
def gesims(a,b,y,c,st=((.12,.1),(.14,.24),(.14,.42),(.1,.56)),rinne="#5a5350",zahn=None):
    """Gesims in Stufen (Hoehe, Ausladung) ab Unterkante y; zahn = Farbe fuer Zahnschnitt"""
    r=[]; m=(a+b)/2
    for i,(h,v) in enumerate(st): r+=X(m,round(y,3),b-a,h,v,rinne if rinne and i==len(st)-1 else c,"metall" if rinne and i==len(st)-1 else "putz"); y+=h
    if zahn: r+=[["X",round(a+.15,2),round(y-sum(h for h,_ in st[1:]),2),.13,st[1][0]*.95,st[1][1]+.1,zahn,"putz",0,{"n":int((b-a-.2)/.3),"dx":.3}]]
    return r
def lad(x,y,b,h,lb,c,c2,seiten=(-1,1),lam=True):   # schmale Klappladenfluegel: Fuellung unten, Lamellen oben
    r=[]
    for q in seiten:
        m=round(x+q*(b/2+lb/2+.05),3); r+=X(m,y,lb,h,.08,c,"holz")+X(m,round(y+h*.07,2),round(lb*.7,2),round(h*.3,2),.1,c2,"holz")
        r+=[["X",m,round(y+h*.45+i*h*.48/6,2),round(lb*.7,2),.05,.11,c2,"holz"] for i in range(6)] if lam else X(m,round(y+h*.5,2),round(lb*.7,2),round(h*.42,2),.1,c2,"holz")
    return r
def rollo(xs,y,b,h,t=.4,c="#dcdad3"):   # halb geschlossener Rollladen oben im Fenster
    return X(xs,round(y+h*(1-t),2),round(b-.08,2),round(h*t,2),.03,c,"metall")

def turm(x,y,stufen,c,mat="metall",vorn=.8):   # Haube aus gestapelten Kaesten: stufen=[(Breite,Hoehe),...]
    r=[]
    for b,h in stufen: r+=X(x,round(y,2),b,h,b,c,mat,round(vorn-(stufen[0][0]+b)/2,2)); y+=h
    return r
def sbalk(xs,y,b,c="#d8c9a8",vor=1.0,h=.95,n=None):   # Steinbalkon: Platte, Docken, Handlauf, Konsolen
    r=[]
    for x in (xs if isinstance(xs,(list,tuple)) else [xs]):
        k=n or max(4,int(b/.24)); d=(b-.5)/(k-1)
        r+=X(x,round(y-.18,2),b,.18,vor,c)+X(x,y,b-.06,.1,.12,c,"putz",round(vor-.14,2))+X(x,round(y+h-.12,2),b,.12,.18,c,"putz",round(vor-.18,2))+X([round(x-b/2+.1,3),round(x+b/2-.1,3)],y,.2,h,.2,c,"putz",round(vor-.2,2))
        r+=[["X",round(x-b/2+.25+d*.0,3),round(y+.1,2),.12,round(h-.22,2),.1,c,"putz",round(vor-.13,2),{"n":k,"dx":round(d,3)}]]+X([round(x-b/2+.04,3),round(x+b/2-.04,3)],y,.08,h,vor-.1,c)+K([round(x-b/2+.35,3),round(x+b/2-.35,3)],round(y-.18,2),.26,.7,vor*.85,c)
    return r

def efeu(punkte,r=.75,c=("#47702f","#557f3a","#648f45","#3d6329"),vor=.3,saat=3):   # Efeu aus vielen kleinen Buescheln entlang eines Linienzugs
    import random; z=random.Random(saat); o=[]
    for (x0,y0),(x1,y1) in zip(punkte,punkte[1:]):
        n=max(1,int(math.hypot(x1-x0,y1-y0)/(r*.85)))
        for i in range(n):
            t=(i+z.random()*.6)/n; q=r*(.7+z.random()*.6); x=x0+(x1-x0)*t+(z.random()-.5)*r; y=y0+(y1-y0)*t+(z.random()-.5)*r*.5
            o+=Y(round(x,2),round(y,2),[(round(q*(.75+z.random()*.4)*math.cos(a),2),round(q*(.75+z.random()*.4)*math.sin(a),2)) for a in [j*math.pi/4+.2 for j in range(8)]],round(vor+z.random()*.3,2),c[z.randrange(len(c))])
    return o
