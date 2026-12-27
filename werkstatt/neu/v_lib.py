import sys,os,math; os.environ["RING"]="v"; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__))); from basis import *
def einzeln(el):   # Wiederholungen aufloesen
    r=[]
    for e in flach(el):
        q=list(e); z=q.pop() if isinstance(q[-1],dict) else {}
        r+=[[q[0],q[1]+j*z.get("dx",0)]+q[2:] for j in range(int(z.get("n",1)))]
    return r
def teil(el,a,b,dy=0):   # Ausschnitt a..b der Front als eigene Wand (x ab a); breite Teile werden geschnitten, der Rest nach Mitte verteilt
    r=[]
    for e in einzeln(el):
        e=list(e); t=e[0]; w={"F":3,"S":3,"X":3,"K":3,"Q":3,"U":3,"D":2,"G":2,"P":2,"B":3,"M":3,"T":3,"C":3,"E":3,"N":3,"L":3}.get(t)
        li=t in "CENL"; B=e[w] if w else .2; x0=e[1] if li else e[1]-B/2; x1=x0+B
        if t in "XCNL" and B>1.9:
            u,v=max(x0,a),min(x1,b)
            if v-u<.05: continue
            e[w]=round(v-u,3); e[1]=round((u if li else (u+v)/2)-a,3)
        else:
            m=(x0+x1)/2
            if not a<=m<b: continue
            e[1]=round(e[1]-a,3)
        if t not in "DGP": e[2]=round(e[2]+dy,3)
        r.append(e)
    return r

# --- Bausteine Ring i
def rolla(x,y,b,hh,zu=1.0,so="#d8d3c8",rahm="#4a3a30",art="zwei",r=.07,bank=True,ld=6,sims=None,feld=None):   # Fenster mit Rollladen (zu = Anteil geschlossen) und Rahmen
    e=[]
    if feld: e.append(["X",x,y-.18,b+.5,hh+.36,.012,feld,"putz"])
    if zu<.97: e.append(["F",x,y,b,hh,art,"kein"])
    else: e.append(["X",x,y,b,hh,.02,D(so,.9),"holz"])
    e+=[["X",x+s*(b/2+r/2),y-.02,r,hh+.04+r,.05,rahm,"metall"] for s in(-1,1)]+[["X",x,y+hh,b,r,.05,rahm,"metall"]]
    if zu>0:
        z=hh*zu; n=max(2,round(ld*zu)); d=z/n; e+=[["X",x,y+hh-z+k*d+.012,b,d-.024,.045,so,"holz"] for k in range(n)]
    if bank: e.append(["X",x,y-.1,b+2*r+.12,.08,.14,sims or rahm,"stein"])
    return e
def ort(L,ht,hf,c,xf=None,v=.42,d=.26,ue=.35):   # Ortgang: zwei schraege Bretter unter der Dachkante des Giebels
    xf=L/2 if xf is None else xf; r=[]
    for a,b in((0,xf),(L,xf)):
        s=(hf-ht)/abs(b-a); q=a-ue*(1 if b>a else -1); r.append(["Y",a if 0 else L/2,0,[[q-L/2,ht-s*ue-d],[b-L/2,hf-d],[b-L/2,hf],[q-L/2,ht-s*ue]],v,c,"holz"])
    return r
def sockel(L,h_,c,v=.05,un=-.8,mat="putz"): return [["X",L/2,un,L,h_-un,v,c,mat]]
def rohr(x,H,c="#8f9496",un=.1): return [["X",x,un,.1,H-un,.13,c,"metall"]]
def rinne(L,H,c="#6b6460",v=.45): return [["X",L/2,H-.14,L+.2,.13,v,c,"metall"]]
def bz(x,y,b=.5,hh=.28,c="#3a3634",r="#8a8580"): return [["X",x,y-.04,b+.1,hh+.08,.06,r,"stein"],["X",x,y,b,hh,.07,c,"metall"]]
def gel(x,y,b,hh=1.0,c="#4a3a30",v=.3,ab=0,st=.13,o=.05): n=max(1,int(b/st)); d=b/n; return [["X",x,y,b,.05,v,c,"metall",ab],["X",x,y+hh-o,b,o,v,c,"metall",v-.06],["X",x-b/2+d/2,y,.025,hh,v,c,"metall",v-.04,{"n":n,"dx":round(d,3)}]]
def ziegel(x,y,b,hh,tief,c,n=5,ab=0): return [["X",x,y+k*hh/n,b,hh/n+.02,ab+tief*(1-k/n),D(c,.93+.05*(k%3)),"ziegel"] for k in range(n)]   # Pultdach vor der Wand
def balken(x,y,b,hh,c,v=.05): return ["X",x,y,b,hh,v,c,"holz"]
def strebe(x0,y0,x1,y1,c,b=.16,v=.045): return ["Y",0,0,[[x0-b/2,y0],[x0+b/2,y0],[x1+b/2,y1],[x1-b/2,y1]],v,c,"holz"]
def ccw(e):
    p=e[3]; s=sum(p[k][0]*p[(k+1)%len(p)][1]-p[(k+1)%len(p)][0]*p[k][1] for k in range(len(p)))
    return e if s>0 else e[:3]+[p[::-1]]+e[4:]
_ort=ort; _str=strebe
def ort(*a,**k): return [ccw(e) for e in _ort(*a,**k)]
def strebe(*a,**k): return ccw(_str(*a,**k))
def gaube(x,y,b,hh,z,c,fc="#e6e5e1",fb=None,fh=None,dach="#5b5f63",glas=False,t=2.6,ue=.12):   # Kastengaube, Front z m hinter der Wand
    fb=fb or b-.4; fh=fh or hh-.4; r=[["X",x,y,b,hh,t,c,"schiefer",-z-t],["X",x,y+hh,b+2*ue,.12,t+ue,dach,"metall",-z-t]]
    r+=[["X",x,y+.12,fb+.14,fh+.14,.04,"#f1f0ec" if not glas else fc,"holz",-z],["X",x,y+.19,fb,fh,.02,"#33404c" if glas else fc,"metall" if glas else "holz",-z+.04]]
    if not glas: r+=[["X",x,y+.19+k*fh/4,fb,.02,.015,D(fc,.8),"holz",-z+.06] for k in(1,2,3)]
    else: r.append(["X",x,y+.19,.07,fh,.03,fc,"holz",-z+.04])
    return r
def ortp(L,pts,c,v=.45,d=.28): return [ccw(["Y",L/2,0,[[x0-L/2,y0-d],[x1-L/2,y1-d],[x1-L/2,y1],[x0-L/2,y0]],v,c,"holz"]) for (x0,y0),(x1,y1) in zip(pts,pts[1:])]
def rahm(x,y,b,hh,c,r=.1,v=.06): return [["X",x+s*(b/2+r/2),y-r,r,hh+2*r,v,c,"putz"] for s in(-1,1)]+[["X",x,y+hh,b,r,v,c,"putz"],["X",x,y-r,b,r,v,c,"putz"]]
def bfen(x,y,b,hh,T,B="#8a4a2a",sh=.16,quo=True,t=.05):   # Backstein-Segmentbogenfenster
    r=[["F",x,y,b,hh-sh,"zwei","kein"],["Y",x,y+hh-sh,[[-b/2,0],[b/2,0],[b*.3,sh*.8],[0,sh],[-b*.3,sh*.8]],.03,B,"holz"],bogen(x,y+hh-sh,b,sh,T,.09,.2),["X",x,y-.14,b+.5,.14,.13,T,"backstein"]]
    r+=[["X",x+s*(b/2-.04),y,.08,hh-sh,t,B,"holz"] for s in(-1,1)]+[["X",x,y,.09,hh-sh,t,B,"holz"],["X",x,y,b,.07,t,B,"holz"]]
    if quo: r+=[["X",x+s*(b/2+(.13 if k%2 else .09)),y+k*(hh-sh)/6,.26 if k%2 else .18,(hh-sh)/6-.01,.08,T,"backstein"] for s in(-1,1) for k in range(6)]
    return r
# --- Bausteine Liste k/m
def F2(x,y,b,hh,c="#e9e8e3",v=.05,art=2,gl="#39434c",r=.09,bank=True,quer=0):   # Fenster aus Kaesten (sichtbar auf Verkleidung): art = Zahl der Fluegel
    e=[["X",x,y,b,hh,v+.02,gl,"metall"],["X",x,y+hh-.05,b,.05,v+.05,"#eceae4","holz"],["X",x,y,b,.05,v+.05,"#eceae4","holz"]]+[["X",x-b/2+k*b/art,y,.07,hh,v+.05,"#eceae4","holz"] for k in range(art+1)]
    if quer: e.append(["X",x,y+hh*quer,b,.05,v+.05,"#eceae4","holz"])
    if r: e+=[["X",x+s*(b/2+r/2),y-r,r,hh+2*r,v+.07,c,"putz"] for s in(-1,1)]+[["X",x,y+hh,b,r,v+.07,c,"putz"]]
    if bank: e.append(["X",x,y-r-.02,b+2*r+.06,r+.02,v+.12,c,"putz"])
    return e
def lad(x,y,b,hh,c,lb=None,r=.09,v=.05,n=0):   # Klapplaeden beidseits
    lb=lb or b/2; e=[]
    for s in(-1,1):
        u=x+s*(b/2+r+lb/2+.02); e+=[["X",u,y-.03,lb,hh+.06,v+.05,c,"holz"],["X",u,y+.06,lb-.14,hh*.44,v+.065,D(c,.82),"holz"],["X",u,y+hh*.53,lb-.14,hh*.42,v+.065,D(c,.82),"holz"]]
    return e
def lat(L,ta,hf,xf,y0,y1,c,st=.3,v=.075,tb=None,b=.03):   # senkrechte Fugen einer Giebelverschalung, oben am Dach gekappt
    tb=ta if tb is None else tb; r=[]
    for k in range(1,int(L/st)):
        x=k*st; o=min(y1,(ta+(hf-ta)*x/xf if x<xf else tb+(hf-tb)*(L-x)/(L-xf))-.12)
        if o-y0>.15: r.append(["X",x,y0,b,round(o-y0,2),v,c,"holz"])
    return r
def giebel(L,ta,hf,xf,y0,c,v=.05,tb=None,mat="holz",y1=None):   # Verkleidung des Giebels ab y0
    tb=ta if tb is None else tb; p=[[0,y0],[L,y0]]
    if tb>y0: p.append([L,tb])
    if y1: p+=[[L-(L-xf)*(y1-tb)/(hf-tb),y1],[xf*(y1-ta)/(hf-ta),y1]]
    else: p.append([xf,hf])
    if ta>y0: p.append([0,ta])
    return ccw(["Y",L/2,0,[[round(a-L/2,3),b] for a,b in p],v,c,mat])
def RW(x,y,b,hh,zu=.6,art=2,w="#e9eae8",so="#cfcfca",r=0,rc="#dddddd",si="#8d8a84",v=0,ld=.13,ka=.0,sv=.13):   # Fenster: Glas, Rahmen w, Rollladen so (Anteil zu), Fasche r in Farbe rc, Sims si, ka = Rollladenkasten
    n=int(round((hh-ka)*zu/ld)); e=[["X",x,y,b,hh,v+.02,"#3a454d","metall"]]
    if zu<.95: g=(hh-ka)-n*ld; e+=[["X",x-b/2+.03+k*(b-.06)/art,y,.07,max(.05,g),v+.045,w,"holz"] for k in range(art+1)]+[["X",x,y,b,.07,v+.045,w,"holz"]]
    if n: d=(hh-ka)*zu/n; e+=[["X",x,y+hh-ka-(k+1)*d,b,d-.022,v+.05,so,"metall"] for k in range(n)]
    if ka: e.append(["X",x,y+hh-ka,b,ka,v+.09,w,"metall"])
    if r: e+=[["X",x+s*(b/2+r/2),y,r,hh+r,v+.075,rc,"putz"] for s in(-1,1)]+[["X",x,y+hh,b,r,v+.075,rc,"putz"]]
    if si: e.append(["X",x,y-.08,b+2*r+.14,.08,v+sv,si,"stein"])
    return e
def pfette(x,y,c="#5b4433",b=.18,hh=.22,v=.22): return ["X",x,y,b,hh,v,c,"holz"]
def ybx(x,y,p,t,c,mat,z=0): return ccw(["Y",x,y,p,t,c,mat,-z-t+0.0])   # Koerper mit Umriss p, Vorderseite z m hinter der Wand, t tief
