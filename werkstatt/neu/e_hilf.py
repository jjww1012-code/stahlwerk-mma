import os,sys; sys.path.insert(0,os.environ["SP"]+"/neu"); os.environ.setdefault("RING","e")
from basis import *
def hs(id,L,Hr,kante,col,roof,rt,st,el,**f): h(id,col,roof,rt,st,el,eck=[0,0,Hr,L,0,Hr],kante=kante,**f)   # L = Rasterbreite, Hr = Traufhoehe im Raster
def X(x,y,w,hh,v,c,m="stein",ab=None): return [["X",a,y,w,hh,v,c,m]+([ab] if ab else []) for a in (x if isinstance(x,list) else [x])]
def rahm(xs,y,b,hh,c,d=.17,v=.1,bank=.2,sturz=None):   # Fenstergewaende aus 3 Balken und Bank
    r=[]
    for x in (xs if isinstance(xs,list) else [xs]):
        r+=[["X",x-b/2-d/2,y-.02,d,hh+.04,v,c,"stein"],["X",x+b/2+d/2,y-.02,d,hh+.04,v,c,"stein"],["X",x,y+hh,b+2*d,sturz or d,v+.02,c,"stein"]]+([["X",x,y-.16,b+2*d+.14,.14,bank,c,"stein"]] if bank else [])
    return r
def F(xs,y,b,hh,art="zwei",um="kein"): return [["F",x,y,b,hh,art,um,"ohne"] for x in (xs if isinstance(xs,list) else [xs])]
def rohr(x,H,c="#7b7f80",y=0): return [["X",x,y,.11,H-y,.13,c,"metall"]]
def sims(L,y,c,s=((.12,.1),(.14,.2),(.1,.3)),x=0):   # gestaffeltes Gesims von unten nach oben (Hoehe, Ausladung)
    r=[]
    for a,v in s: r.append(["X",x+L/2,y,L,a,v,c,"stein"]); y+=a
    return r
def zahn(L,y,d,b,hh,v,c,x=0,m="stein"): n=max(1,int(L/d)); q=L/n; return [["X",x+q/2,y,b,hh,v,c,m,{"n":n,"dx":round(q,3)}]]
def fenster(x,y,b,hh,rahmen="#3a3c3e",teil=1,v=.12,d=.07):   # Schaufenster mit Rahmenprofilen und Teilung
    r=[["S",x,y,b,hh],["X",x,y-d,b+2*d,d,v,rahmen,"metall"],["X",x,y+hh,b+2*d,d,v,rahmen,"metall"],["X",x-b/2-d/2,y,d,hh,v,rahmen,"metall"],["X",x+b/2+d/2,y,d,hh,v,rahmen,"metall"]]
    return r+[["X",x-b/2+b*k/teil,y,.06,hh,v*.8,rahmen,"metall"] for k in range(1,teil)]
def lad(x,y,hh,c,b=.5,v=.06): return [["X",x,y,b,hh,v,c,"holz"],["X",x,y+.12,b-.14,.05,v+.02,D(c,.8),"holz",{"n":1}],["X",x,y+hh/2,b-.14,.05,v+.02,D(c,.8),"holz"]]
def halb(x,y,b,hh,c,v=.05,m="metall",n=10): return [["Y",x,y,[[round(math.cos(math.pi*k/n)*b/2,2),round(math.sin(math.pi*k/n)*hh,2)] for k in range(n+1)],v,c,m]]
def kreis(x,y,rx,ry,c,v=.06,m="stein",n=14): return [["Y",x,y,[[round(math.cos(2*math.pi*k/n)*rx,2),round(math.sin(2*math.pi*k/n)*ry,2)] for k in range(n)],v,c,m]]
def giebel(x,y,b,hh,c,v=.16,m="stein"): return [["Y",x,y,[[-b/2,0],[b/2,0],[0,hh]],v,c,m]]
def gaube(x,y,b,hh,c="#8a8f92",art="giebel",dach="#5c6166"):   # Dachgaube mit Giebel oder Segment
    r=[["U",x,y,b,hh]]
    if art=="giebel": r+=[["Y",x,y+hh,[[-b/2-.18,0],[b/2+.18,0],[0,b*.32]],.55,c,"holz"]]
    if art=="segment": r+=[["Y",x,y+hh,[[round(math.cos(math.pi*k/8)*(b/2+.15),2),round(math.sin(math.pi*k/8)*b*.24,2)] for k in range(9)],.55,c,"holz"]]
    return r
def fugen(L,y0,y1,d,c,x=0,v=.02,h_=.03): return [["X",x+L/2,round(y0+d*i,2),L,h_,v,c,"stein"] for i in range(int((y1-y0)/d)+1)]
def glas(x,y,b,hh,v,c="#f4f3ee",teil=2,quer=True):   # Fenster vor einem Kasten (Gaube, Erker): Glas und Sprossen als Kaesten in Tiefe v
    r=[["X",x,y,b,hh,v+.02,"#2c3743","metall"],["X",x,y+hh,b+.14,.08,v+.06,c,"holz"],["X",x,y-.08,b+.2,.08,v+.1,c,"holz"],["X",x-b/2-.03,y,.08,hh,v+.06,c,"holz"],["X",x+b/2+.03,y,.08,hh,v+.06,c,"holz"]]
    return r+[["X",x-b/2+b*k/teil,y,.05,hh,v+.05,c,"holz"] for k in range(1,teil)]+([["X",x,y+hh*.62,b,.05,v+.05,c,"holz"]] if quer else [])

def ka(x0,z0,x1,z1,s=.7):   # Strassenwand steht vor dem Grundriss: Kante um s nach innen setzen, damit haus.py die Wand als Front nimmt
    L=math.hypot(x1-x0,z1-z0); nx,nz=-(z1-z0)/L,(x1-x0)/L; return [[round(x0-nx*s,2),round(z0-nz*s,2)],[round(x1-nx*s,2),round(z1-nz*s,2)]]

def hoch(el,k):   # Hoehen eines Elementsatzes strecken (el2 an die gestreckte Front angleichen)
    r=[]
    for e in flach(el):
        e=list(e); t=e[0]
        if t in "FSXCEN": e[2]=round(e[2]*k,3); e[4]=round(e[4]*k,3)
        elif t in "BMTKUY": e[2]=round(e[2]*k,3)
        r.append(e)
    return r
def efeu(x0,y0,x1,y1,frei=(),d=.85,seed=3,rand=None):   # Efeu: unregelmaessige Flecken, frei=[(x,y,b,h)] bleibt offen, rand(x,y)->bool begrenzt
    import random; Z=random.Random(seed); r=[]; j=0; y=y0+d*.4
    while y<y1:
        x=x0+d*(.4 if j%2 else .75)
        while x<x1:
            a,b=x+Z.uniform(-.12,.12),y+Z.uniform(-.12,.12)
            if not any(abs(a-fx)<fb/2+d*.42 and fy-d*.42<b<fy+fh+d*.42 for fx,fy,fb,fh in frei) and (rand is None or rand(a,b)):
                r.append(["Y",round(a,2),round(b,2),[[round(math.cos(k*math.pi/4)*d*Z.uniform(.5,.78),2),round(math.sin(k*math.pi/4)*d*Z.uniform(.5,.78),2)] for k in range(8)],round(Z.uniform(.1,.26),2),Z.choice(["#2f5a2c","#3a6a32","#274d28","#467a3a","#335f30"]),"holz"])
            x+=d*1.02
        y+=d*.92; j+=1
    return r
def sprossen(x,y,b,hh,nx,ny,c="#f3f1ea",v=.07): return [["X",round(x-b/2+b*k/nx,2),y,.05,hh,v,c,"holz"] for k in range(1,nx)]+[["X",x,round(y+hh*k/ny,2),b,.05,v,c,"holz"] for k in range(1,ny)]

I="#26282a"
def git(xs,y,b,hh=.32,v=.14,c=I): return [[["X",x,y+hh,b,.04,v,c,"metall"],["X",x,y+.05,b,.04,v,c,"metall"],["X",round(x-b/2+.05,2),y+.05,.03,hh,v-.02,c,"metall",{"n":max(2,int(b/.14)),"dx":.14}]] for x in (xs if isinstance(xs,list) else [xs])]
def leuchte(x,y,v=.9): return [X(x,y,.05,.06,v,I,"metall"),X(x,y-.35,.05,.38,.35,I,"metall"),X(x,y+.08,.26,.42,.24,"#e9e2c4","licht",v-.2),X(x,y+.5,.34,.1,.32,I,"metall",v-.24),X(x,y+.6,.14,.16,.14,I,"metall",v-.15)]
def gir(p,far=("#2f5131","#a3202c","#d98a9a","#7c1f2b","#3d6a3b","#efe6da")):   # Girlande: versetzte kleine Kaesten entlang eines Linienzugs
    r=[];k=0
    for (a,b),(c,d) in zip(p,p[1:]):
        n=max(1,round(math.hypot(c-a,d-b)/.56))
        for j in range(n): t=(j+.5)/n; r.append(["X",round(a+(c-a)*t+(.05 if k%2 else -.05),2),round(b+(d-b)*t-.2,2),.5,.62,.2+.05*(k%3),far[(0,1,4,2)[k%4]] ,"holz"]); r.append(["X",round(a+(c-a)*t+(-.1 if k%2 else .12),2),round(b+(d-b)*t-.1,2),.3,.27,.34,far[(5,4,1,0)[k%4]],"holz"]); k+=1
    return r
def fug(L,ys,oeff,c,v=.025,hh=.03):   # Putzfugen, an Oeffnungen (x,b,y0,y1) unterbrochen
    r=[]
    for y in ys:
        x=0
        for a,b in sorted((ox-ob/2,ox+ob/2) for ox,ob,o0,o1 in oeff if o0-.02<y+hh and y<o1+.02)+[(L,L)]:
            if a-x>.12: r.append(["X",round((x+min(a,L))/2,2),round(y,2),round(min(a,L)-x,2),hh,v,c,"stein"])
            x=max(x,b)
    return r
def rep(A,y,w,hh,v,c,m="stein",ab=None):   # gleichmaessige Reihe als ein Bauteil
    if len(A)<2: return X(A,y,w,hh,v,c,m,ab)
    return [["X",A[0],y,w,hh,v,c,m]+([ab] if ab else [])+[{"n":len(A),"dx":round((A[-1]-A[0])/(len(A)-1),3)}]]
