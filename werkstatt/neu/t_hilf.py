# Zusatzbausteine fuer Liste o
import sys,os; os.environ["RING"]="t"; sys.path.insert(0,os.environ["SP"]+"/neu"); from e_hilf import *
def band(p,q,b,v,c,m="holz",rauf=False):   # schraeges Brett von p nach q (Meter), Breite b, nach unten (rauf: nach oben)
    s=b if rauf else -b; x,y=p; return [["Y",x,y,[[0,0],[round(q[0]-x,2),round(q[1]-y,2)],[round(q[0]-x,2),round(q[1]-y+s,2)],[0,s]],v,c,m]]
def ort(L,yl,xg,yg,yr,b=.28,v=.2,c="#4a3a30",m="holz"): return band((0,yl),(xg,yg),b,v,c,m)+band((xg,yg),(L,yr),b,v,c,m)   # Ortgangbretter am Giebel
def flaeche(p,v,c,m="ziegel"): x,y=p[0]; return [["Y",x,y,[[round(a-x,2),round(b-y,2)] for a,b in p],v,c,m]]   # freies Feld aus Eckpunkten
def rollo(x,y,b,hh,c="#c3c4c1",n=5,kasten="#ecebe6",v=.05):   # heruntergelassener Rollladen mit Kasten
    return [["X",x,y,b,hh,v,c,"metall"]]+[["X",x,round(y+hh*k/n,2),b,.03,v+.012,D(c,.82),"metall"] for k in range(1,n)]+([["X",x,y+hh-.2,b+.04,.2,v+.05,kasten,"metall"]] if kasten else [])
def schlag(x,y,b,hh,c="#dcdbd3",spalt=True,v=.08):   # geschlossene Klapplaeden mit Lamellenschlitzen
    r=[]
    for s in(-1,1):
        w=b/2-(.03 if spalt else .01); m=x+s*(b/4+.01); r+=[["X",m,y,w,hh,v,c,"holz"],["X",m,y+hh*.22,w-.16,hh*.36,v+.015,D(c,.62),"holz"],["X",m,y+hh*.64,w-.16,hh*.26,v+.015,D(c,.62),"holz"]]
    return r+([["X",x,y,.05,hh,v-.02,"#1c1d20","holz"]] if spalt else [])
def bogfen(x,y,b,hh,c,d=.2,v=.1,fl="#22282e"):   # Rundbogenfenster: hh bis Kaempfer, darueber Halbkreis
    return [["F",x,y,b,hh,"zwei","kein","ohne"]]+halb(x,y+hh,b,b/2,fl,.03)+[bogen(x,y+hh,b,b/2,c,v,d),["X",x-b/2-d/2,y,d,hh,v,c,"stein"],["X",x+b/2+d/2,y,d,hh,v,c,"stein"]]
def reihe(L,ys,n,b,hh,c,rand=1.0,bank=True):   # schlichte Fensterreihen fuer nicht fotografierte Seiten, Achsen wie an der Front
    r=[]; d=(L-2*rand)/max(1,n)
    for y in ys:
        for k in range(n): x=rand+d*(k+.5); r+=F(x,y,b,hh)+rahm(x,y,b,hh,c)
    return r
def gb_(x,y,b,hh,c="#ecebe6",dach="#45484c",t=.62,rl=None,g=True):   # Gaube als Kasten mit Fenster und Giebeldach
    r=[X(x,y,b,hh,t,c,"holz"),glas(x,y+.12,b-.34,hh-.24,t,"#f2f1ec",2 if b>1 and not rl else 1,False)]
    if rl: r.append(X(x,y+.14,b-.38,hh-.28,t+.03,rl,"metall"))
    if g: r+=[["Y",x,y+hh,[[-b/2-.12,0],[b/2+.12,0],[0,b*.4]],t+.1,c,"holz"],band((x-b/2-.2,y+hh+.0),(x,y+hh+b*.46),.09,t+.2,dach,"schiefer",True),band((x,y+hh+b*.46),(x+b/2+.2,y+hh),.09,t+.2,dach,"schiefer",True)]
    else: r+=X(x,y+hh,b+.16,.1,t+.12,dach,"schiefer")
    return r
def balkon(x,y,w,c,bh=1.1,t=1.3,slat=.4,pl="#cfc8bb",m="holz",cs=.72):   # Balkon mit geschlossener Bruestung und senkrechten Fugen
    n=int(w/slat); return [X(x,y-.16,w,.18,t,pl,"putz"),X(x,y+.02,w,bh,.07,c,m,t-.07),X(x-w/2+.04,y+.02,.07,bh,t-.05,c,m),X(x+w/2-.04,y+.02,.07,bh,t-.05,c,m),X(x,y+bh+.02,w+.06,.06,.12,D(c,.6),m,t-.1),rep([x-w/2+slat*(k+.5) for k in range(n)],y+.06,.05 if slat<.5 else slat/2,bh-.08,.02,D(c,cs if slat<.5 else .86),m,t)]
def lk(x,y,b,hh,c="#1f6a45",v=.07): return X(x,y,b,hh,v,c,"holz")+X(x,y+hh*.18,b-.16,hh*.3,v+.015,D(c,.72),"holz")+X(x,y+hh*.58,b-.16,hh*.28,v+.015,D(c,.72),"holz")   # Klappladen offen an der Wand
# Plastische Buchstaben: haus.py setzt T-Texte nur 5 bis 13 cm vor die Wand, hinter tieferen Kaesten sind sie unsichtbar. Je Buchstabe ein Umriss (Y) mit frei waehlbarem Abstand.
_B={"A":[[(0,0),(.35,1),(.7,0)],[(.14,.33),(.56,.33)]],"B":[[(0,0),(0,1),(.5,1),(.6,.88),(.6,.62),(.5,.52),(0,.52)],[(.5,.52),(.66,.4),(.66,.12),(.54,0),(0,0)]],"C":[[(.66,.85),(.5,1),(.16,1),(0,.84),(0,.16),(.16,0),(.5,0),(.66,.15)]],"D":[[(0,0),(0,1),(.42,1),(.66,.78),(.66,.22),(.42,0),(0,0)]],"E":[[(.6,1),(0,1),(0,0),(.6,0)],[(0,.52),(.5,.52)]],"F":[[(.6,1),(0,1),(0,0)],[(0,.52),(.5,.52)]],"G":[[(.66,.85),(.5,1),(.16,1),(0,.84),(0,.16),(.16,0),(.5,0),(.66,.16),(.66,.46),(.38,.46)]],"H":[[(0,0),(0,1)],[(.64,0),(.64,1)],[(0,.52),(.64,.52)]],"I":[[(0,0),(0,1)]],"K":[[(0,0),(0,1)],[(.62,1),(.04,.45)],[(.24,.62),(.66,0)]],"L":[[(0,1),(0,0),(.56,0)]],"M":[[(0,0),(0,1),(.4,.3),(.8,1),(.8,0)]],"N":[[(0,0),(0,1),(.62,0),(.62,1)]],"O":[[(.18,0),(0,.18),(0,.82),(.18,1),(.5,1),(.68,.82),(.68,.18),(.5,0),(.18,0)]],"P":[[(0,0),(0,1),(.5,1),(.64,.86),(.64,.6),(.5,.46),(0,.46)]],"R":[[(0,0),(0,1),(.5,1),(.64,.86),(.64,.6),(.5,.46),(0,.46)],[(.34,.46),(.66,0)]],"S":[[(.62,.86),(.48,1),(.14,1),(0,.86),(0,.64),(.12,.53),(.5,.47),(.62,.36),(.62,.14),(.48,0),(.14,0),(0,.14)]],"T":[[(0,1),(.7,1)],[(.35,1),(.35,0)]],"U":[[(0,1),(0,.16),(.16,0),(.48,0),(.64,.16),(.64,1)]],"V":[[(0,1),(.34,0),(.68,1)]],"W":[[(0,1),(.24,0),(.48,.8),(.72,0),(.96,1)]],"Z":[[(0,1),(.62,1),(0,0),(.62,0)]],"X":[[(0,0),(.64,1)],[(0,1),(.64,0)]],"Y":[[(0,1),(.34,.5),(.68,1)],[(.34,.5),(.34,0)]],"-":[[(0,.45),(.4,.45)]],"&":[[(.68,0),(.12,.72),(.12,.9),(.24,1),(.4,.9),(.4,.76),(0,.3),(0,.12),(.14,0),(.4,0),(.66,.34)]]}
def wort(x,y,hh,t,c,v=.05,ab=0,b=None,st=.17,m="metall"):   # Text mittig bei x, Unterkante y, Hoehe hh, Gesamtbreite b (sonst natuerlich)
    from shapely.geometry import LineString,box
    from shapely.ops import unary_union
    G=[];cx=0
    for z in t:
        if z==" ": cx+=.5; continue
        u={"Ä":"A","Ö":"O","Ü":"U"}.get(z,z); W=max(p[0] for l in _B[u] for p in l); g=unary_union([LineString(l).buffer(st/2,cap_style=2,join_style=2,mitre_limit=1.6) for l in _B[u]])
        for q in list(getattr(g,"interiors",[])): mx,my=q.centroid.x,q.centroid.y; g=g.difference(box(mx-.012,-1,mx+.012,my)) if u in "ADOPR" and not(u=="A") else g.difference(box(mx,my-.012,3,my+.012))
        if g.geom_type!="Polygon": g=max(g.geoms,key=lambda a:a.area)
        G.append((cx,g)); 
        if u!=z: G+=[(cx,box(W*.18,1.12,W*.18+.16,1.27)),(cx,box(W*.82-.16,1.12,W*.82,1.27))]
        cx+=W+st+.13
    ges=cx-.13-st; fx=(b/ges) if b else hh; r=[]
    for o,g in G:
        g=g.simplify(.012); c0=g.bounds; ax=(o+c0[0])*fx-ges*fx/2+x; r.append(["Y",round(ax,3),y,[[round((p-c0[0])*fx,3),round(q*hh,3)] for p,q in list(g.exterior.coords)[:-1]],v,c,m,ab])
    return r
def mark(x,y,b,ab=0,c="#e9e8e2",t=1.6,n=4,fall=.55,st="#cfcdc6"):   # Markise als Stufen, haengt bei Abstand ab an der Wand, y = Oberkante
    return [X(x,y-fall*(k+1)/n,b,.1,t/n+.02,c,"holz",ab+t*k/n) for k in range(n)]+[X(x,y-fall-.2,b,.24,.03,st,"holz",ab+t)]
