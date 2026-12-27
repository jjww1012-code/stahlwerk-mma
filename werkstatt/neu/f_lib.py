import sys; sys.path.insert(0,"/PROJEKT/werkstatt/neu")
from basis import *
import numpy as np
from shapely.geometry import LineString,Polygon,box
from shapely.ops import unary_union
def um(el,ek,L,H,a0=0,U=0):
    """Rasterablesung -> echte Meter (wie haus.py): ek=[xl,ul,ol,xr,ur,or], Wand L breit, U..H hoch, Beginn a0"""
    xl,ul,ol,xr,ur,or_=ek; A=[];b=[]
    for (x,y),(X,Y) in zip([(xl,ul),(xr,ur),(xr,or_),(xl,ol)],[(a0,U),(a0+L,U),(a0+L,H),(a0,H)]): A+=[[x,y,1,0,0,0,-X*x,-X*y],[0,0,0,x,y,1,-Y*x,-Y*y]]; b+=[X,Y]
    M_=np.append(np.linalg.solve(np.array(A,float),np.array(b,float)),1).reshape(3,3)
    def ab(x,y): v=M_@[x,y,1]; return float(v[0]/v[2]),float(v[1]/v[2])
    o=[]
    for e in flach(el):
        e=list(e); z=e.pop() if isinstance(e[-1],dict) else {}
        for j in range(int(z.get("n",1))):
            q=[e[0],e[1]+j*z.get("dx",0)]+e[2:]; t,x=q[0],q[1]
            if t in "FSUQXK":
                y,w,h=q[2:5]; y0,y1=(y-h,y) if t=="K" else (y,y+h); a,c=ab(x-w/2,(y0+y1)/2)[0],ab(x+w/2,(y0+y1)/2)[0]; p,r=ab(x,y0)[1],ab(x,y1)[1]; q[1:5]=[(a+c)/2,r if t=="K" else p,c-a,r-p]
            elif t in "DGP": w,h=q[2:4]; a,c=ab(x-w/2,h/2)[0],ab(x+w/2,h/2)[0]; u=ul+(ur-ul)*(x-xl)/(xr-xl); q[1:4]=[(a+c)/2,c-a,ab(x,u+h)[1]]
            elif t in "BM": y,w=q[2:4]; a,c=ab(x-w/2,y)[0],ab(x+w/2,y)[0]; q[1:4]=[(a+c)/2,ab(x,y)[1],c-a]
            elif t=="T": y,w,h=q[2:5]; a,c=ab(x-w/2,y)[0],ab(x+w/2,y)[0]; q[1:5]=[(a+c)/2,ab(x,y)[1],c-a,ab(x,y+h/2)[1]-ab(x,y-h/2)[1]]
            elif t in "CENL": y,w,h=q[2:5]; m=x+w/2; a,c=ab(x,y+h/2)[0],ab(x+w,y+h/2)[0]; q[1:5]=[a,ab(m,y)[1],c-a,ab(m,y+h)[1]-ab(m,y)[1]]
            elif t=="Y": X,Y=ab(x,q[2]); q[3]=[[round(ab(x+a[0],q[2]+a[1])[0]-X,2),round(ab(x+a[0],q[2]+a[1])[1]-Y,2)] for a in q[3]]; q[1:3]=[X,Y]
            elif t=="Z": q[1:3]=ab(x,q[2])
            o.append(q)
    return o
# Buchstaben als Koerper (fuer Schriften, die vor der Wand haengen): Striche im Feld 0..0.6 x 0..1
STR={"A":[[(0,0),(.3,1),(.6,0)],[(.12,.32),(.48,.32)]],"B":[[(0,0),(0,1),(.45,.95),(.5,.72),(.38,.53),(0,.53)],[(.38,.53),(.58,.28),(.45,.03),(0,0)]],"C":[[(.6,.8),(.4,1),(.15,.95),(0,.7),(0,.3),(.15,.05),(.4,0),(.6,.2)]],"D":[[(0,0),(0,1),(.35,.95),(.6,.65),(.6,.35),(.35,.05),(0,0)]],"E":[[(.55,1),(0,1),(0,0),(.55,0)],[(0,.52),(.45,.52)]],"F":[[(.55,1),(0,1),(0,0)],[(0,.52),(.45,.52)]],"G":[[(.6,.8),(.4,1),(.15,.95),(0,.7),(0,.3),(.15,.05),(.4,0),(.6,.15),(.6,.45),(.35,.45)]],"H":[[(0,0),(0,1)],[(.6,0),(.6,1)],[(0,.5),(.6,.5)]],"I":[[(.12,0),(.12,1)]],"K":[[(0,0),(0,1)],[(.58,1),(0,.42)],[(.2,.6),(.6,0)]],"L":[[(0,1),(0,0),(.5,0)]],"M":[[(0,0),(0,1),(.35,.35),(.7,1),(.7,0)]],"N":[[(0,0),(0,1),(.6,0),(.6,1)]],"O":[[(.3,0),(.08,.18),(0,.5),(.08,.82),(.3,1),(.52,.82),(.6,.5),(.52,.18),(.3,0)]],"P":[[(0,0),(0,1),(.45,.95),(.55,.72),(.42,.48),(0,.45)]],"R":[[(0,0),(0,1),(.45,.95),(.55,.72),(.42,.5),(0,.47)],[(.3,.48),(.6,0)]],"S":[[(.56,.85),(.35,1),(.1,.92),(.05,.7),(.3,.52),(.55,.33),(.5,.08),(.25,0),(0,.15)]],"T":[[(0,1),(.6,1)],[(.3,1),(.3,0)]],"U":[[(0,1),(0,.25),(.15,.03),(.45,.03),(.6,.25),(.6,1)]],"V":[[(0,1),(.3,0),(.6,1)]],"W":[[(0,1),(.2,0),(.4,.7),(.6,0),(.8,1)]],"X":[[(0,0),(.6,1)],[(0,1),(.6,0)]],"Y":[[(0,1),(.3,.5),(.6,1)],[(.3,.5),(.3,0)]],"Z":[[(0,1),(.6,1),(0,0),(.6,0)]]}
def buch(t,x,y,b,h,c,ab=0,vor=.03,dick=.17,mat="putz"):
    """Text t, Mitte x, Unterkante y, Gesamtbreite b, Hoehe h, je Buchstabe ein Koerper, ab = Abstand vor der Wand"""
    br=lambda z:{"I":.24,"M":.7,"W":.8}.get(z,.6); g=sum(.45 if z==" " else br(z)+.26 for z in t)-.26; s=b/g; X=x-b/2; r=[]
    for z in t:
        if z==" ": X+=.45*s; continue
        G=unary_union([LineString([(p[0]*s,p[1]*h) for p in l]).buffer(dick*h/2,cap_style=2,join_style=2,mitre_limit=2) for l in STR[z]])
        while G.geom_type=="Polygon" and G.interiors:
            q=Polygon(G.interiors[0]).representative_point(); G=G.difference(box(q.x-.004,q.y,q.x+.004,h*2) if z!="A" else box(q.x-.004,-h,q.x+.004,q.y)); G=max(G.geoms,key=lambda k:k.area) if G.geom_type!="Polygon" else G
        G=G.simplify(.004); r.append(["Y",round(X,3),y,[[round(a,3),round(d,3)] for a,d in list(G.exterior.coords)[:-1]],vor,c,mat,ab]); X+=(br(z)+.26)*s
    return r
def kreis(r,n=14,ry=None): return [[round(r*math.cos(2*math.pi*k/n),3),round((ry or r)*math.sin(2*math.pi*k/n),3)] for k in range(n)]
def rahm(xs,y,b,h,c="#f2f1ee",d=.2,v=.08,bank=True,ab=0):   # breiter glatter Putzrahmen um Fenster
    r=[]
    for x in xs: r+=[["X",x-b/2-d/2,y-.02,d,h+.04,v,c,"putz"],["X",x+b/2+d/2,y-.02,d,h+.04,v,c,"putz"],["X",x,y+h,b+2*d,d,v,c,"putz"]]+([["X",x,y-d*.8,b+2*d+.14,d*.8,v+.1,c,"stein"]] if bank else [])
    return r
def fe(xs,y,b,h,art="kreuz"): return [["F",x,y,b,h,art,"kein","ohne"] for x in xs]
def schraeg(x0,y0,x1,y1,dick,vor,c,mat="stein",ab=0):   # schraege Leiste (Gelaender, Treppenwange)
    L=math.hypot(x1-x0,y1-y0); nx,ny=-(y1-y0)/L*dick/2,(x1-x0)/L*dick/2; return ["Y",x0,y0,[[nx,ny],[-nx,-ny],[round(x1-x0-nx,3),round(y1-y0-ny,3)],[round(x1-x0+nx,3),round(y1-y0+ny,3)]],vor,c,mat,ab]
def glasdach(x,y,w,hh=.75,t=1.1,n=6,c="#39443f",g="#8fa19e",rib=3):   # Glasvordach mit Eisenrippen: Oberkante y an der Wand, faellt hh auf Tiefe t
    d=(w-.08)/n; r=[["N",x-w/2,y-hh+.22,w,hh-.22,g,"metall",t],["X",x,y-.05,w,.12,.14,c,"metall"],["X",x,y-hh-.12,w,.2,.06,c,"metall",t-.03]]
    for k in range(rib): r.append(["X",x-w/2+.04,round(y-hh*(k+1)/rib+.02,3),.055,round(hh/rib+.03,3),round(t/rib,3),c,"metall",round(t/rib*k+.02,3),{"n":n+1,"dx":round(d,3)}])
    return r
def markise(x,y,w,hh,t,c,vol=.35,text=None,tb=0,tf="#f2efe8",dunkel=None):   # Stoffmarkise: Oberkante y, faellt hh auf Tiefe t, Volant vorn mit Schrift
    r=[["N",x-w/2,y-hh+.22,w,hh-.22,c,"putz",t],["X",x,y-.08,w,.16,.18,dunkel or D(c,.4),"metall"],["X",x,y-hh-vol,w,vol+.04,.04,c,"putz",t-.02],["X",x,y-hh,w+.04,.06,.08,D(c,.7),"metall",t-.05]]
    if text: r+=buch(text,x,y-hh-vol*.82,tb or w*.6,vol*.68,tf,ab=t+.02)
    return r
def kletter(pts,c="#3f5a2c",v=.18,n=None):   # Efeuflaeche als freier Umriss
    x0,y0=pts[0]; return ["Y",x0,y0,[[round(a-x0,2),round(b-y0,2)] for a,b in pts],v,c,"putz"]
def bfen(xs,y,b,hh,c,v=.12,d=.17,bank=True):   # Rundbogenfenster mit Steinbogen und Gewaende
    r=[]
    for x in xs:
        k=y+hh-b/2; r+=[["F",x,y,b,hh,"bogen","kein","ohne"],bogen(x,k,b,b/2,c,v,d),["X",x-b/2-d/2,y,d,hh-b/2,v,c,"stein"],["X",x+b/2+d/2,y,d,hh-b/2,v,c,"stein"]]
        if bank: r.append(["X",x,y-.16,b+.5,.15,.2,c,"stein"])
    return r
def fuge(x0,x1,ys,c,v=.02,h=.045): return [["X",(x0+x1)/2,y,x1-x0,h,v,c,"stein"] for y in ys]   # Quaderfuge
def btuer(x,y,b,hh,c,rah,v=.1): # Bogentuer an beliebiger Hoehe (Blatt aus Koerpern)
    n=10; o=[[-b/2,0],[b/2,0]]+[[round(math.cos(math.pi*k/n)*b/2,3),round(hh-b/2+math.sin(math.pi*k/n)*b/2,3)] for k in range(n+1)]
    return [["Y",x,y,o,.05,c,"holz"],bogen(x,y+hh-b/2,b,b/2,rah,v,.2),["X",x-b/2-.1,y,.2,hh-b/2,v,rah,"stein"],["X",x+b/2+.1,y,.2,hh-b/2,v,rah,"stein"]]
_h,_w2=h,w2
def h(id,col,roof,rt,st,el,*a,**k): print(id,"Teile",zahl(flach(el)),"Seiten",[len(w["el"]) for w in k.get("el2",[])]); _h(id,col,roof,rt,st,el,*a,**k)
def w2(b,L,el):
    if zahl(flach(el))>195: print("   Seite",b,"zu viele",zahl(flach(el)))
    return _w2(b,L,el)
def balu(x0,x1,y,c,hh=.75,ab=-.3,dx=.3):   # Steinbaluster-Bruestung als Dachrand
    w=x1-x0; n=max(2,int(w/dx)); return [["X",(x0+x1)/2,y,w,.12,.3,c,"stein",ab],["X",(x0+x1)/2,y+hh-.13,w,.13,.34,c,"stein",ab-.02],["X",x0+w/n/2,y+.1,.13,hh-.2,.16,c,"stein",ab+.07,{"n":n,"dx":round(w/n,3)}]]
def urne(x,y,c="#a4604a",ab=-.35): return [["X",x,y,.36,.12,.36,c,"stein",ab],["Y",x,y+.12,[[-.1,0],[.1,0],[.24,.3],[.2,.42],[-.2,.42],[-.24,.3]],.36,c,"stein",ab],["Y",x,y+.52,[[-.24,0],[.24,0],[.2,.28],[0,.42],[-.22,.26]],.34,"#4b6a38","putz",ab]]
def laub(x,y,r,c,v=.3,ab=0,s=0):   # unregelmaessiges Laubpolster
    k=[1,.93,1.06,.88,1,.95,1.08,.9]; return ["Y",x,y,[[round(r*k[(j+s)%8]*math.cos(math.pi*j/4),2),round(r*.75*k[(j+s)%8]*math.sin(math.pi*j/4),2)] for j in range(8)],v,c,"putz",ab]
def gel(x0,x1,y,c="#4a4d50",hh=.95,ab=0,d=.14): w=x1-x0; n=int(w/d); return [["X",(x0+x1)/2,y+hh,w,.05,.06,c,"metall",ab],["X",(x0+x1)/2,y+.08,w,.04,.04,c,"metall",ab],["X",x0+w/n/2,y+.1,.03,hh-.1,.03,c,"metall",ab+.01,{"n":n,"dx":round(w/n,3)}]]
def glas_(x,y,b,hh,rah,v=.06,nx=2,ny=3,gl="#33404a"):   # Sprossenfenster aus Koerpern
    r=[["X",x,y,b,hh,v,rah,"holz"]]; bw=(b-.08)/nx; bh=(hh-.08)/ny
    return r+[["X",x-b/2+.04+bw*(i+.5),y+.04+bh*j+.025,bw-.05,bh-.05,v+.02,gl,"glas"] for i in range(nx) for j in range(ny)]
def rah_(x,y,b,hh,c,d=.16,v=.1): return [["X",x-b/2-d/2,y-.02,d,hh+.04,v,c,"stein"],["X",x+b/2+d/2,y-.02,d,hh+.04,v,c,"stein"],["X",x,y+hh,b+2*d,d,v,c,"stein"],["X",x,y-d,b+2*d+.12,d,v+.08,c,"stein"]]
def hoch(el,dy,dx=0): return [[e[0],round(e[1]+dx,3),round(e[2]+dy,3)]+list(e[3:]) for e in flach(el)]   # alles um dy heben, um dx schieben
def E_(H,L): return [0,0,H,L,0,H,0,L]
