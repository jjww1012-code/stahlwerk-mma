# Bausteine fuer die Haeuser von Ring a; alle Masse in echten Metern, x je Flaeche ab linker Ecke
import json,math,sys
sys.path.insert(0,"/PROJEKT/werkstatt/ring_a")
from kante import K as KANTE
SP="/PROJEKT/werkstatt"; MA={int(k):v for k,v in json.load(open(SP+"/ring_a/masse.json")).items()}
OUT=SP+"/orte/fass_st_a.json"
def L_(x): return x if isinstance(x,(list,tuple)) else [x]
def fe(xs,y,b,h,art="kreuz",um="flach",ohne=False): return [["F",x,y,b,h,art,um]+(["ohne"] if ohne else []) for x in L_(xs)]
def ges(x0,x1,y,st,col,mat="stein"):   # gestaffeltes Gesims von unten nach oben: [(hoehe,vor),...]
    o=[]
    for h,v in st: o.append(["X",(x0+x1)/2,y,x1-x0,h,v,col,mat]); y+=h
    return o
def kons(xs,y,b,h,v,col): return [["K",x,y,b,h,v,col] for x in L_(xs)]
def bogen(x,y,b,h,s,v,col,mat="stein",beine=True):   # Bogenrahmen: lichte Breite b, lichte Hoehe h (Scheitel), Staerke s
    r=min(b/2,h); n=12; A=[]; B=[]; yk=h-r
    for k in range(n+1): a=math.pi*k/n; A.append([(b/2+s)*math.cos(a),yk+(r+s)*math.sin(a)]); B.append([b/2*math.cos(a),yk+r*math.sin(a)])
    P=([[b/2+s,0]] if beine and yk>0 else [])+A+([[-b/2-s,0],[-b/2,0]] if beine and yk>0 else [])+B[::-1]+([[b/2,0]] if beine and yk>0 else [])
    return [["Y",x,y,P,v,col,mat]]
def stich(x,y,b,h,f,s,v,col,mat="stein"):   # Segment-/Korbbogen: Kaempferhoehe y, Breite b, Stichhoehe h
    n=12; A=[[ (b/2+s)*math.cos(math.pi*k/n),(h+s)*math.sin(math.pi*k/n)] for k in range(n+1)]; B=[[b/2*math.cos(math.pi*k/n),h*math.sin(math.pi*k/n)] for k in range(n+1)]
    return ([["Y",x,y,B,.03,f,"metall"]] if f else [])+[["Y",x,y,A+B[::-1],v,col,mat]]
def scha(x0,x1,y0,y1,rc="#26262a",r=.09,t=(),k=None,v=.07):   # Schaufenster mit Rahmen, Sprossen bei t, Kaempfer bei k
    b=x1-x0; m=(x0+x1)/2; o=[["S",m,y0,b,y1-y0],["X",m,y0-r*.6,b+2*r,r*1.2,v+.03,rc,"metall"],["X",m,y1-r*.6,b+2*r,r*1.2,v,rc,"metall"],["X",x0,y0,r,y1-y0,v,rc,"metall"],["X",x1,y0,r,y1-y0,v,rc,"metall"]]
    for q in t: o.append(["X",q,y0,r*.8,y1-y0,v*.8,rc,"metall"])
    if k: o.append(["X",m,k,b,r*.9,v*.8,rc,"metall"])
    return o
def tuer(x,b,h,rc="#26262a",glas=True,farbe=None,k=None,v=.07,r=.09):
    o=[["D",x,b,h,"glas",farbe or rc] if glas else ["D",x,b,h]+(["holz",farbe] if farbe else [])]
    o+=[["X",x-b/2,0,r,h,v,rc,"metall"],["X",x+b/2,0,r,h,v,rc,"metall"],["X",x,h-r*.4,b+2*r,r,v,rc,"metall"]]
    return o
def rahm(x,y,b,h,s,v,col,mat="stein",unten=True):   # Rahmen um Oeffnung (lichtes Mass b x h), ein Umriss
    o=[["Y",x,y,[[b/2,0],[b/2+s,0],[b/2+s,h+s],[-b/2-s,h+s],[-b/2-s,0],[-b/2,0],[-b/2,h],[b/2,h]],v,col,mat]]
    return o+([["X",x,y-s*.8,b+2.6*s,s*.8,v*1.6,col,mat]] if unten else [])
def fen(xs,y,b,h,art,s,v,col,unten=True):   # Fenster mit Rahmen
    o=[]
    for x in L_(xs): o+=fe(x,y,b,h,art,"kein",True)+rahm(x,y,b,h,s,v,col,"stein",unten)
    return o
def packen(el):   # gleiche Teile mit gleichem Abstand zu einer Wiederholung zusammenfassen
    G={}; o=[]
    for n,e in enumerate(el):
        if isinstance(e[-1],dict): o.append((n,e)); continue
        G.setdefault(json.dumps([e[0]]+runde(e[2:])),[]).append((e[1],n,e))
    for L in G.values():
        L=sorted(L,key=lambda q:q[0]); i=0
        while i<len(L):
            j=i+1
            if j<len(L):
                d=L[j][0]-L[i][0]
                while j+1<len(L) and abs(L[j+1][0]-L[j][0]-d)<.012: j+=1
                if j-i>=2 and d>.05: d=(L[j][0]-L[i][0])/(j-i); o.append((min(q[1] for q in L[i:j+1]),list(L[i][2])+[{"n":j-i+1,"dx":round(d,4)}])); i=j+1; continue
            o.append((L[i][1],L[i][2])); i+=1
    return [e for n,e in sorted(o,key=lambda q:q[0])]
def bruest(xs,y,b,h,col,rand=None):   # Bruestungsfeld unter Fenster: Platte mit Rand und Mittelraute
    o=[]
    for x in L_(xs): o+= [["X",x,y,b,h,.05,rand or col,"stein"],["X",x,y+h*.15,b*.84,h*.7,.03,col,"stein",.05],["Y",x,y+h/2,[[-h*.28,0],[0,-h*.28],[h*.28,0],[0,h*.28]],.03,rand or col,"stein",.08]]
    return o
def pfl(xs,y0,y1,b,v,col,kap=.18,bas=.25,mat="stein",dc=None):   # Pfeiler mit Basis und Kapitell
    o=[]
    for x in L_(xs): o+=[["X",x,y0,b,y1-y0,v,col,mat],["X",x,y0,b+.12,bas,v+.05,dc or col,mat],["X",x,y1-kap,b+.12,kap,v+.06,dc or col,mat]]
    return o
def sch(x,y,b,h,text,c=None,s="#f2ede0",rand=None): return ([["X",x,y-h/2-.05,b+.1,h+.1,.06,rand,"metall"]] if rand else [])+[["T",x,y,b,h,text,c,s]]
def mk(x0,x1,y,c): return [["M",(x0+x1)/2,y,x1-x0,c]]
def zinnen(x0,x1,y,n,b,h,v,col): return [["X",x0+(k+.5)*(x1-x0)/n,y,b,h,v,col,"stein"] for k in range(n)]   # Zahnschnitt / Sparrenkoepfe
import math as m_
def oval(x,y,a,b,v,c,mat="stein",ab=0,n=14): return [["Y",x,y,[[a*m_.cos(2*m_.pi*k/n),b*m_.sin(2*m_.pi*k/n)] for k in range(n)],v,c,mat,ab]]
def block(x0,x1,y0,y1,tief,c,mat="putz"): return [["X",(x0+x1)/2,y0,x1-x0,y1-y0,tief+.02,c,mat,-tief]]   # Aufbau ueber der Kartenwand
def fenO(x,y,b,h,art,s,v,col,glas="#4f5d69",ab=.02,rk="#f2f2ee",unten=True):   # Fenster auf einem Aufbau (keine Kartenwand dahinter)
    o=[["X",x,y,b,h,.03,glas,"metall",ab]]+[["X",x+d,y,.06,h,.05,rk,"holz",ab] for d in((0,) if art in("zwei","kreuz") else ())]+[["X",x+d*(b/2-.03),y,.06,h,.05,rk,"holz",ab] for d in(-1,1)]+[["X",x,y+h-.06,b,.06,.05,rk,"holz",ab],["X",x,y,b,.06,.05,rk,"holz",ab]]
    if art=="kreuz": o+=[["X",x,y+h*.68,b,.06,.05,rk,"holz",ab]]
    for q in rahm(x,y,b,h,s,v,col,unten=unten): o.append(q+[ab] if q[0]=="Y" else q+[ab])
    return o
def laden(x,y,b,h,c,ab=0):   # offene Klapplaeden mit Lamellen
    o=[]
    for d in(-1,1):
        q=x+d*(b/2+.32); o+=[["X",q,y,.56,h,.05,c,"holz",ab],["X",q,y+h/2-.04,.56,.08,.07,"#cfcfca","holz",ab]]+[["X",q,y+.12+(h-.24)*k/7,.42,.05,.08,"#c9c9c3","holz",ab] for k in range(8)]
    return o
def ring(x,y,a,b,v,c,ab=0,s=.05,n=14):   # Zierring eines Eisengelaenders
    A=[[a*m_.cos(2*m_.pi*k/n),b*m_.sin(2*m_.pi*k/n)] for k in range(n+1)]; B=[[(a-s)*m_.cos(2*m_.pi*k/n),(b-s)*m_.sin(2*m_.pi*k/n)] for k in range(n+1)]
    A[-1]=[a,-.004]; B[-1]=[a-s,-.004]; return [["Y",x,y,A+B[::-1],v,c,"metall",ab]]
_H=[]
def flaechen(i):
    x=0; o=[]; m=MA[i]
    for g in m["seg"]:
        l=math.hypot(g[2]-g[0],g[3]-g[1]); w=math.degrees(math.atan2(g[3]-g[1],g[2]-g[0]))
        if o and abs((w-o[-1][2]+180)%360-180)<15: o[-1][1]+=l
        else: o.append([x,l,w])
        x+=l
    return o
def runde(v): return round(v,3) if isinstance(v,float) else [runde(q) for q in v] if isinstance(v,(list,tuple)) else {k:runde(q) for k,q in v.items()} if isinstance(v,dict) else v
def haus(i,a,col,roof,rt,typ,sv,F,shop=None,why="Panoramax-Ansichten",**f):
    """F: {flaeche:[elemente]}"""
    m=MA[i]; FL=flaechen(i); el=[]
    for k,L in F.items():
        L2=[]
        for e in L:   # niedrige franzoesische Gitter (0,45 m) statt halbhoher Kaesten
            if e[0]=="B" and e[-1]=="gitter":
                x,y,b=e[1:4]; c="#26282a"; n=max(4,round(b/.16)); L2+=[["X",x,y+.05,b+.06,.035,.12,c,"metall",.07],["X",x,y+.44,b+.06,.045,.13,c,"metall",.07],["X",x-b/2,y+.05,.022,.42,.11,c,"metall",.08,{"n":n+1,"dx":round(b/n,4)}]]
            else: L2.append(e)
        L=L2; O_=[]   # flache Fugen (Hoehe<=.05, vor<=.025) um alle Oeffnungen herum teilen
        for e in L:
            n_=e[-1]["n"] if isinstance(e[-1],dict) else 1; dx_=e[-1]["dx"] if n_>1 else 0
            if e[0] in "FS": O_+=[(e[1]+j*dx_-e[3]/2-.05,e[1]+j*dx_+e[3]/2+.05,e[2]-.03,e[2]+e[4]+.03) for j in range(n_)]
            elif e[0]=="D": O_+=[(e[1]-e[2]/2-.05,e[1]+e[2]/2+.05,-.1,e[3]+.03)]
        L2=[]
        for e in L:
            if e[0]=="X" and not isinstance(e[-1],dict) and e[4]<=.05 and e[5]<=.025 and e[3]>1.2:
                T_=[(e[1]-e[3]/2,e[1]+e[3]/2)]
                for oa,ob,oc,od in O_:
                    if oc<e[2]+e[4] and od>e[2]: T_=[q for u,v in T_ for q in ((u,min(v,oa)),(max(u,ob),v)) if q[1]-q[0]>.08]
                L2+=[e[:1]+[(u+v)/2,e[2],v-u]+e[4:] for u,v in T_]
            else: L2.append(e)
        L=L2
        for e in L:
            if isinstance(e[0],list): raise ValueError(e)
            e=list(e); e[1]=e[1]+FL[k][0]; el.append(e)
    B=[]; c=0   # breite Kaesten an den Knicken der Front teilen, sonst stehen sie in der Luft
    for q in m["seg"][:-1]: c+=math.hypot(q[2]-q[0],q[3]-q[1]); B.append(c)
    E_=[]
    for e in el:
        if e[0]!="X" or isinstance(e[-1],dict): E_.append(e); continue
        xa_,xb_=e[1]-e[3]/2,e[1]+e[3]/2; S_=[xa_]+[u for u in B if xa_+.12<u<xb_-.12]+[xb_]
        for u,v in zip(S_,S_[1:]): E_.append(e[:1]+[(u+v)/2,e[2],v-u]+e[4:])
    el=E_
    g=dict(eck=[0,0,m["H"],m["LF"],0,m["H"]],kante=KANTE[i],nurfront=True,st="#c9b8a0",fr="#f2f0ea",h0=4.2,h=3.4,n=3,ax=4,w="kreuz",ws=[1.1,1.9],li=[],so="#8f8a84"); g.update(f); g["el"]=packen(el)
    _H.append(runde(dict(id=i,a=a,col=col,roof=roof,rt=rt,st=typ,sv=sv,shop=shop,why=why,f=g)))
def schreib():
    import os
    A={h["id"]:h for h in (json.load(open(OUT)) if os.path.exists(OUT) else [])}; A.update({h["id"]:h for h in _H}); json.dump(list(A.values()),open(OUT+".tmp","w"),ensure_ascii=False); os.replace(OUT+".tmp",OUT)
    print("geschrieben",[h["a"] for h in _H],"gesamt",len(A),"Elemente",[len(h["f"]["el"]) for h in _H])
