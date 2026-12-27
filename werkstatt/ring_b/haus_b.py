# 3D-Haeuser nach Foto-Massen.  haus.py --schreiben | --bild <id> [ordner]   (aus stahlwerk/ starten)
import sys,json,glob,struct,os,math,re; sys.path.insert(0,'/PROJEKT/werkstatt/tools')
import numpy as np, shapely, shapely.affinity
from compression import zstd
from shapely.geometry import Polygon,Point,box
from shapely.ops import unary_union
from shapely.strtree import STRtree
SP="/PROJEKT/werkstatt"; D="data/bb/"; CS=512; CELL=42.67
T=["old","arch","new","wide","ind","church","door","garage","shop","awn","sign","balc","shut","corn","eave","band","gut","pipe","quoin","fk","fz","fe","fs","uf","ug","up","sb","balg","bals","rail","gau","pil","sock","fuge","dglas","arf","sf","tafel","later"]
lin=lambda h:[(lambda c:c/12.92 if c<=.04045 else ((c+.055)/1.055)**2.4)(int(h[1+2*k:3+2*k],16)/255) for k in range(3)]
wcol=lambda h:[int(min(1,(x/.74)**(1/3))*255) for x in lin(h)]          # Wandfarbe im Kartennetz
icol=lambda h:[min(1,(x/.82)**(1/3)) for x in lin(h)]                     # Farbe eines Bauteils ueber COLOR
def pk(h): r,g,b=[int(round(min(1,x**.5)*63)) for x in lin(h)]; return r*4096+g*64+b
def rd(fn):
    r=zstd.decompress(open(fn,"rb").read()[4:]); n=struct.unpack("<I",r[:4])[0]; m=json.loads(r[4:4+n]); o=4+n
    return m,lambda k,t:np.frombuffer(r[o+m["_s"][k][0]:o+sum(m["_s"][k][:2])],t)
class Kachel:
    def __init__(s,a,b):
        m,g=rd(f"{D}m_{a}_{b}.bin"); s.a,s.b=a,b; s.h=g("h","f4").reshape(129,129); s.ok="bv" in m["_s"]
        if s.ok: s.v=g("bv","f4").reshape(-1,3); s.n=g("bn","f4").reshape(-1,3); s.u=g("bu","f4").reshape(-1,2); s.w=g("bw","f4").reshape(-1,2); s.c=g("bc","u1").reshape(-1,4); s.i=g("bi","i4").reshape(-1,3)
_K={}
def kachel(a,b):
    if (a,b) not in _K: _K[(a,b)]=Kachel(a,b) if os.path.exists(f"{D}m_{a}_{b}.bin") else None
    return _K[(a,b)]
def boden(x,z):
    k=kachel(int(x//CS),int(z//CS))
    if not k: return -1e9
    fx=min(127.99,(x%CS)/4); fz=min(127.99,(z%CS)/4); i,j=int(fx),int(fz); fx-=i; fz-=j; h=k.h
    return (h[j,i]*(1-fx)+h[j,i+1]*fx)*(1-fz)+(h[j+1,i]*(1-fx)+h[j+1,i+1]*fx)*fz
MAT={"stein":13,"schiefer":14,"backstein":15,"quader":16,"holz":17,"metall":18,"putz":19,"licht":20,"ziegel":21}
class Netz:
    def __init__(s): s.v=[];s.n=[];s.u=[];s.w=[];s.c=[];s.i=[]
    def poly(s,P,n,U,W,C):
        k=len(s.v); s.v+=P; s.n+=[n]*len(P); s.u+=U; s.w+=[W]*len(P); s.c+=[C]*len(P); return k
    def quad(s,P,n,U,W,C):
        a,b,c=[np.asarray(p) for p in P[:3]]; k=s.poly(P,n,U,W,C)
        s.i+=[k,k+2,k+1,k,k+3,k+2] if np.dot(np.cross(b-a,c-a),n)>0 else [k,k+1,k+2,k,k+2,k+3]   # Godot: im Uhrzeigersinn = vorn
def loch(x,y,hw,hh,art):   # Oeffnung als Polygon, Mitte x,y
    if art not in("bogen","flachbogen"): return box(x-hw,y-hh,x+hw,y+hh)
    r=min(hw,hh) if art=="bogen" else min(hw*.42,hh); y0=y+hh-r; return Polygon([(x-hw,y-hh),(x+hw,y-hh)]+[(x+hw*math.cos(a),y0+r*math.sin(a)) for a in np.linspace(0,math.pi,15)])
def ring(N,hp,at,nn,col,L,ev,br=.13,tf=.07):   # Steinrahmen genau in der Form der Oeffnung
    x_,y_,X_,Y_=hp.bounds; R=hp.buffer(br,join_style=2).difference(hp).intersection(box(x_-1,y_,X_+1,Y_+1)); C=col+[104]
    for G in [g for g in ([R] if R.geom_type=="Polygon" else R.geoms) if g.geom_type=="Polygon" and g.area>1e-3]:
        for t in shapely.constrained_delaunay_triangles(G).geoms:
            q=list(t.exterior.coords)[:3]; p=[at(*v)+nn*tf for v in q]; i0=N.poly(p,nn,[list(v) for v in q],[L,ev],C); N.i+=[i0,i0+2,i0+1] if np.dot(np.cross(p[1]-p[0],p[2]-p[0]),nn)>0 else [i0,i0+1,i0+2]
        q=list(shapely.geometry.polygon.orient(G,1).exterior.coords); dd=at(1,0)-at(0,0)
        for a,b in zip(q,q[1:]):
            e=np.array([b[0]-a[0],b[1]-a[1]]); l=np.hypot(*e)
            if l>.005: N.quad([at(*a),at(*b),at(*b)+nn*tf,at(*a)+nn*tf],dd*e[1]/l-np.array([0,e[0]/l,0]),[list(a),list(b),list(b),list(a)],[L,ev],C)
    sx=(x_+X_)/2; q=[(sx-.09,Y_-.02),(sx+.09,Y_-.02),(sx+.12,Y_+br+.08),(sx-.12,Y_+br+.08)]; N.quad([at(*v)+nn*(tf+.05) for v in q],nn,[list(v) for v in q],[L,ev],C)
    for a,b in zip(q,q[1:]+q[:1]): e=np.array([b[0]-a[0],b[1]-a[1]]); l=np.hypot(*e); N.quad([at(*a)+nn*tf,at(*b)+nn*tf,at(*b)+nn*(tf+.05),at(*a)+nn*(tf+.05)],dd*e[1]/l-np.array([0,e[0]/l,0]),[list(a),list(b),list(b),list(a)],[L,ev],C)
ZU={}
for q in ("zuord.json","zuord_weit.json"):
    if os.path.exists(f"{SP}/strasse/{q}"): ZU.update({int(k):v for k,v in json.load(open(f"{SP}/strasse/{q}")).items()})
def haus(s,poly,nachbar,k,tri):
    """s: Fassadenliste-Eintrag mit f; tri: Dreiecke des Hauses in Kachel k -> Netz, Teile, Schilder, benutzte Dreiecke"""
    f=s["f"]; N=Netz(); P=[]; LA=[]; used=[]; ANS=[]
    wst=wcol(f.get("st") or "#b5a48c"); col=wcol(s["col"]); st_=pk(f.get("st") or "#b5a48c"); fr=pk(f.get("fr") or "#f2f0ea"); ce=wcol(f["ce"]) if f.get("ce") else col; ic=icol(s["col"])
    li=f.get("li") or ""; li=li if isinstance(li,str) else ",".join(li); al=19*8
    # Waende sammeln
    W={}
    for t in tri:
        a=k.i[t][0]
        if k.c[a,3]>=200: continue
        nn=k.n[a]; d=np.array([nn[2],0,-nn[0]]); o=k.v[a]-d*k.u[a,0]-np.array([0,k.u[a,1],0]); W.setdefault((tuple(np.round(o,1)),tuple(np.round(nn,2)),round(float(k.w[a,0]),2)),[o.astype(float),nn.astype(float),d.astype(float),float(k.w[a,0]),float(k.w[a,1]),[]])[5].append(t)
    W=list(W.values())
    for w in W:
        q=unary_union([Polygon([k.u[v] for v in k.i[t]]).buffer(.002) for t in w[5]]).buffer(-.002); w.append(q if q.geom_type=="Polygon" or q.is_empty else max(q.geoms,key=lambda g:g.area))
    XT=s.get("_x") or set(); lose=lambda w:any(t in XT for t in w[5])
    W=[w for w in W if not w[6].is_empty]; ch=True   # Wandstuecke in einer Ebene zusammenlegen
    while ch:
        ch=False
        for A_ in W:
            for B_ in W:
                if A_ is B_ or A_[1]@B_[1]<.9995 or lose(A_)!=lose(B_): continue
                v=B_[0]-(A_[0]+A_[2]*A_[3])
                if math.hypot(v[0],v[2])>.06: continue
                q=unary_union([A_[6].buffer(.03,join_style=2),shapely.affinity.translate(B_[6],A_[3]+0.0,v[1]).buffer(.03,join_style=2)]).buffer(-.03,join_style=2)
                if q.geom_type!="Polygon": continue
                A_[6]=q; A_[4]=max(A_[4],B_[4]+v[1]); A_[3]+=B_[3]; A_[5]+=B_[5]; W=[w for w in W if w is not B_]; ch=True; break
            if ch: break
    WX=[w for w in W if lose(w)]; W=[w for w in W if not lose(w)]
    if not W: return N,P,LA,used,ANS
    e=(ZU.get(s["id"]) or [[0]*8])[0][7]; F=None
    if e: F=np.array([e[1][0]-e[0][0],0,e[1][1]-e[0][1]]); F=np.array([-F[2],0,F[0]])/np.linalg.norm(F)
    if F is None or not any(abs(w[1]@F)>.7 for w in W): F=max(W,key=lambda w:w[3]*w[4])[1]
    if sum(w[3]*w[4] for w in W if w[1]@F>.7)<sum(w[3]*w[4] for w in W if w[1]@F<-.7) and e:
        x,z=(np.array(e[0])+np.array(e[1]))/2
        if poly.contains(Point(x+F[0]*.6,z+F[2]*.6)): F=-F
    elif e:
        x,z=(np.array(e[0])+np.array(e[1]))/2
        if poly.contains(Point(x+F[0]*.6,z+F[2]*.6)): F=-F
    front=sorted([w for w in W if w[1]@F>.7 and w[3]>1.2],key=lambda w:(w[0][0]*F[2]-w[0][2]*F[0]))
    if f.get("kante"):   # Strassenfront von Hand: Linienzug links->rechts, darf um Ecken gehen
        KL=shapely.LineString(f["kante"]); fk=[]
        for tol in (.6,1.6,3.6):
            for w in sorted(W,key=lambda w:-w[3]*w[4]):
                p0=w[0][[0,2]]; p1=p0+w[2][[0,2]]*w[3]; m_=(p0+p1)/2; a_,b_=KL.project(Point(p0)),KL.project(Point(p1))
                if w[3]>.6 and KL.distance(Point(m_))<tol and b_-a_>w[3]*.8 and not any(w is q[2] for q in fk) and all(b_<u+.6 or a_>v-.6 for u,v,_ in fk): fk.append((a_,b_,w))
        for w in list(W):   # doppelte Wand in derselben Ebene (zwei Gebaeudeteile uebereinander gelegt)
            if any(w is q[2] for q in fk): continue
            p0=w[0][[0,2]]; p1=p0+w[2][[0,2]]*w[3]; m_=(p0+p1)/2; a_,b_=KL.project(Point(p0)),KL.project(Point(p1)); l_,h_=w[0][1]+w[6].bounds[1],w[0][1]+w[6].bounds[3]
            for u,v,q in fk:
                if KL.distance(Point(m_))<.6 and w[1]@q[1]>.95 and min(b_,v)-max(a_,u)>(b_-a_)*.6 and min(h_,q[0][1]+q[6].bounds[3])-max(l_,q[0][1]+q[6].bounds[1])>(h_-l_)*.5: used+=w[5]; W=[z for z in W if z is not w]; break
        if fk: front=[q[2] for q in sorted(fk,key=lambda q:q[0])]; F=max(front,key=lambda w:w[3])[1]
        if fk and f.get("glatt",True):   # kleine Vor- und Ruecksprünge (<0,8 m) zu einer Wandebene zusammenfassen
            gr=[]
            for w in front:
                g=gr[-1] if gr else None; v=(w[0]-g[0][0]) if g else None
                if g and w[1]@g[0][1]>.985 and abs(v@g[0][1])<.8 and abs((w[0]+w[2]*w[3]-g[0][0])@g[0][1])<.8 and v@g[0][2]-max((q[0]-g[0][0])@g[0][2]+q[3] for q in g)<1.3: g.append(w)
                else: gr.append([w])
            front=[]
            for g in gr:
                if len(g)==1: front.append(g[0]); continue
                lg=max(g,key=lambda w:w[3]); nn=lg[1]; d=lg[2]; of=max((w[0]-lg[0])@nn for w in g); s0=min((w[0]-lg[0])@d for w in g); s1=max((w[0]-lg[0])@d+w[3] for w in g); o=lg[0]+nn*of+d*s0
                q=unary_union([shapely.affinity.translate(w[6],(w[0]-o)@d,w[0][1]-o[1]).buffer(.7,join_style=2) for w in g]).buffer(-.7,join_style=2); L_=s1-s0
                if q.geom_type!="Polygon": front+=g; continue
                q=q.intersection(box(0,-50,L_,200)); nw=[o,nn,d,float(L_),lg[4],[t for w in g for t in w[5]],q]; W=[w for w in W if not any(w is z for z in g)]+[nw]; front.append(nw)
    if not front: front=[max(W,key=lambda w:w[3]*w[4])]; F=front[0][1]
    LF=sum(w[3] for w in front); m=max(front,key=lambda w:w[3]); c=m[0]+m[2]*m[3]/2+m[1]*.8; Y0=max(m[0][1],boden(c[0],c[2])); H=m[0][1]+m[4]-Y0   # Traufhoehe ueber Gehweg
    n=int(f.get("n",2)); gf=float(f.get("h0",3.6)); fh=float(f.get("h",3.2)); n=max(0,min(n,12)); rest=.55 if s.get("st") in(1,6) else .3
    if n: q=(H-rest)/(gf+n*fh); q=q if .6<q<1.6 else 1; gf*=q; fh*=q
    else: gf=min(gf,H-.2)
    ax=f.get("ax",3); ax=ax if isinstance(ax,list) else [ax]*max(1,n); ax=[max(0,int(a)) for a in ax]; ax+=[ax[-1]]*(n-len(ax)); amax=max(ax+[1])
    eg=re.sub(r"[^SWDGAPB]","",str(f.get("eg") or "W"*amax)) or "B"; ww,wh=(f.get("ws") or [1.1,1.7]); wt=f.get("w","zwei"); um=f.get("um","kein"); um=um if isinstance(um,list) else [um]*max(1,n); um+=[um[-1]]*(n-len(um)); alt=s.get("st") in(1,6)
    # Ablesung im Foto-Raster -> echte Meter: 4 Hausecken (links x, unten, Traufe; rechts x, unten, Traufe[; Meter von, bis])
    EH=None; ek_=f.get("eck")
    if ek_:
        xl,ul,ol,xr,ur,or_=[float(v) for v in ek_[:6]]; a0,a1=(float(ek_[6]),float(ek_[7])) if len(ek_)>7 else (0.0,LF); A_=[];b_=[]
        for (x,y),(X,Y) in zip([(xl,ul),(xr,ur),(xr,or_),(xl,ol)],[(a0,0),(a1,0),(a1,H),(a0,H)]): A_+=[[x,y,1,0,0,0,-X*x,-X*y],[0,0,0,x,y,1,-Y*x,-Y*y]]; b_+=[X,Y]
        EH=np.append(np.linalg.solve(np.array(A_),np.array(b_)),1).reshape(3,3)
    def ab(x,y): v=EH@[x,y,1]; return v[0]/v[2],v[1]/v[2]
    def wandle(e):
        t,x=e[0],e[1]; e=list(e)
        if t in "FSUQ": y,w,h=e[2:5]; a,b=ab(x-w/2,y+h/2)[0],ab(x+w/2,y+h/2)[0]; y0_,y1_=ab(x,y)[1],ab(x,y+h)[1]; e[1:5]=[(a+b)/2,y0_,b-a,y1_-y0_]
        elif t in "DGP": w,h=e[2:4]; u_=ab(x,0)[1]; a,b=ab(x-w/2,h/2)[0],ab(x+w/2,h/2)[0]; e[1:4]=[(a+b)/2,b-a,ab(x,(ek_[1]+(ek_[4]-ek_[1])*(x-ek_[0])/(ek_[3]-ek_[0]))+h)[1]]
        elif t in "BM": y,w=e[2:4]; a,b=ab(x-w/2,y)[0],ab(x+w/2,y)[0]; e[1:4]=[(a+b)/2,ab(x,y)[1],b-a]
        elif t=="T": y,w,h=e[2:5]; a,b=ab(x-w/2,y)[0],ab(x+w/2,y)[0]; e[1:5]=[(a+b)/2,ab(x,y)[1],b-a,ab(x,y+h/2)[1]-ab(x,y-h/2)[1]]
        elif t in "LV": y,w=e[2:4]; m_=x+w/2; a,b=ab(x,y)[0],ab(x+w,y)[0]; e[1:4]=[a,ab(m_,y)[1],b-a]
        elif t=="X": y,w,h=e[2:5]; a,b=ab(x-w/2,y+h/2)[0],ab(x+w/2,y+h/2)[0]; y0_,y1_=ab(x,y)[1],ab(x,y+h)[1]; e[1:5]=[(a+b)/2,y0_,b-a,y1_-y0_]
        elif t=="K": y,w,h=e[2:5]; a,b=ab(x-w/2,y)[0],ab(x+w/2,y)[0]; y1_,y0_=ab(x,y)[1],ab(x,y-h)[1]; e[1:5]=[(a+b)/2,y1_,b-a,y1_-y0_]
        elif t=="Y": y=e[2]; X_,Y_=ab(x,y); e[3]=[[ab(x+a[0],y+a[1])[0]-X_,ab(x+a[0],y+a[1])[1]-Y_] for a in e[3]]; e[1:3]=[X_,Y_]
        elif t=="Z": e[1:3]=ab(x,e[2])
        elif t in "CEN": y,w,h=e[2:5]; m_=x+w/2; a,b=ab(x,y+h/2)[0],ab(x+w,y+h/2)[0]; y0_,y1_=ab(m_,y)[1],ab(m_,y+h)[1]; e[1:5]=[a,y0_,b-a,y1_-y0_]
        return e
    def put(t,p,d,nn,sx,sy,C=None,cu=None,rahmen=False):
        C=C or ic; u=cu or [0,0,0,0]; P.append((t,[d[0]*sx,0,nn[0],p[0],0,sy,0,p[1],d[2]*sx,0,nn[2],p[2],C[0],C[1],C[2],2.0+fr if rahmen else 1.0]+u))
    sv=(8+st_)/8; sc=(1 if alt else 0)/16
    def wand(o,nn,d,L,ev,Q,vorn,x0,erk=False,offen=True,innen=None):
        """o Fusspunkt links, Q Wandflaeche als Polygon in (x,y); x0 = Beginn in der Gesamtfront"""
        y0=Y0-o[1]; H_=[]; hid=int(L*7)%97/97; at=lambda x,y:o+d*x+np.array([0,y,0])
        gr=[boden(*(o+d*(L*t)+nn*.6)[[0,2]])-o[1] for t in(.05,.5,.95)]; gb=lambda x:np.interp(x/L,[.05,.5,.95],gr)
        def fen(x,y,w,h,art,fl,u_,cw,la=True):
            hw,hh=w/2,h/2
            if y-hh<gb(x)+.15 or y+hh>ev+3 or not Q.buffer(-.12).contains(box(x-hw,y-hh,x+hw,y+hh)): return
            H_.append((loch(x,y,hw,hh,art),.22,10)); c=at(x,y); cu=[(x*7.13+fl*3.7+hid)%1,sv,sc,min(1,max(w,1.2)/10)]; ANS.append((x0+x,y+o[1]-Y0,w,h,art,"F"))
            put({"kreuz":"fk","zwei":"fz","eins":"fe","bogen":"fz","band":"fz","sprossen":"fs"}.get(art,"fz"),c,d,nn,w,h/1.8,None,cu,True); put("sb",at(x,y-hh),d,nn,w+.2,1,None,cu)
            if art=="bogen": ring(N,H_[-1][0],at,nn,wst,L,ev)
            elif u_ in("flach","gesims","giebel"): put({"flach":"uf","gesims":"ug","giebel":"up"}[u_],c,d,nn,w,h/1.8,None,cu)
            if f.get("la") and la and fl>=0 and cw>w*1.75: put("shut",c,d,nn,w/1.24,h/1.36,icol(f["la"]),[0,sv,7/16,0])
        def genau(EL):
            ek=[]; auf=[]
            for q in EL:
                q=list(q); t=q[0]; nx,dx=1,0
                if isinstance(q[-1],dict): z_=q.pop(); nx,dx=int(z_.get("n",1)),float(z_.get("dx",0))
                for j in range(nx):
                    e_=[t,float(q[1])+j*dx]+q[2:]
                    if EH is not None and innen is None: e_=wandle(e_)
                    e_[1]-=x0; auf.append(e_)
            for q in auf:
                if q[0]=="E":   # Erker: x links, y unten, Breite, Hoehe, Tiefe
                    xa,yb,B,h,dp=q[1],y0+q[2],q[3],q[4],(q[5] if len(q)>5 else .8); xb=xa+B
                    if xa<-.2 or xb>L+.2: continue
                    xa=max(xa,.05); xb=min(xb,L-.05); yt=yb+h; ek.append((xa,xb,yb,yt)); inn=[[e_[0],e_[1]-xa]+e_[2:] for e_ in auf if e_[0]=="F" and xa<e_[1]<xb and yb<y0+e_[2]<yt]
                    for (p0,dd,no,B_,el_) in ((at(xa,yb)+nn*dp,d,nn,xb-xa,inn),(at(xa,yb),nn,-d,dp,[]),(at(xb,yb)+nn*dp,-nn,d,dp,[])):
                        q0=p0.copy(); q0[1]=o[1]; EK.append((q0,no,dd,B_,box(0,yb,B_,yt),el_,xa))
                    for y,no,al2 in((yb,[0,-1,0],al),(yt,[0,1,0],216)):
                        e_=.12 if al2>=200 else 0; pp=[at(xa-e_,y),at(xb+e_,y),at(xb+e_,y)+nn*(dp+e_),at(xa-e_,y)+nn*(dp+e_)]; N.quad(pp,no,[[0,0],[1,0],[1,1],[0,1]],[1,1],(col+[al]) if al2<200 else [120,118,116,216])
                    put("corn",at(xa,yt)+nn*dp,d,nn,xb-xa,.6,None,[hid,sv,sc,0]); put("band",at(xa,yb)+nn*dp,d,nn,xb-xa,1.2,None,[hid,sv,sc,0]); ANS.insert(0,(x0+(xa+xb)/2,q[2]+h/2,B,h,"","E"))
            for q in auf:
                t,x=q[0],q[1]
                if t in "FSDPGBMT" and not -.3<x<L+.3: continue
                K=[(x*3.1+hid)%1,sv,sc,.12]
                if t in "FSDGP":   # am Rand eines Wandstuecks hineinruecken statt weglassen
                    iw=3 if t in "FS" else 2
                    if not 0<=x<L or L<.7: continue
                    q[iw]=min(q[iw],L-.3); x=min(max(x,q[iw]/2+.14),L-q[iw]/2-.14)
                if t=="F":
                    w,h=q[3],q[4]; y=y0+q[2]+h/2
                    if any(a<x<b and c<y<e_ for a,b,c,e_ in ek): continue
                    fen(x,y,w,h,q[5] if len(q)>5 else wt,2 if q[2]>2.6 else 0,q[6] if len(q)>6 else "kein",w*2,not(len(q)>7 and q[7]=="ohne"))
                elif t=="S":
                    w,h=min(q[3],2*min(x,L-x)-.05),q[4]; y=y0+max(q[2],gb(x)-y0+.05); a_=len(q)>5 and q[5]=="bogen"; g_=loch(x,y+h/2,w/2,h/2,"flachbogen" if a_ else "")
                    if not Q.contains(g_): continue
                    H_.append((g_,.3,11)); m_=1 if a_ else max(1,round(w/1.7)); sw=w/m_
                    if a_: ring(N,g_,at,nn,wst,L,ev)
                    for m0 in range(m_): put("sf",at(x-w/2+(m0+.5)*sw,y),d,nn,sw,h,None,[K[0],sv,6/16,min(1,sw/10)],True)
                    ANS.append((x0+x,q[2]+h/2,w,h,"","S"))
                elif t=="D":
                    w,h=q[2],q[3]; y=max(y0,gb(x)); g_=box(x-w/2,y+.02,x+w/2,y+h)
                    if not Q.buffer(.02).contains(g_): continue
                    H_.append((g_,.3,12)); gl=len(q)>4 and q[4]=="glas"; c_=q[5] if len(q)>5 else f.get("tu"); put("dglas" if gl else "door",at(x,y+h/2),d,nn,w/1.24,h/2.3,icol(c_) if c_ else None,[(hid*3+.2)%1,sv,(7 if c_ else 1)/16,.124]); ANS.append((x0+x,h/2,w,h,"","D"))
                elif t=="G":
                    w,h=q[2],q[3]; y=max(y0,gb(x)); g_=box(x-w/2,y+.02,x+w/2,y+h)
                    if Q.buffer(.02).contains(g_): H_.append((g_,.24,12)); put("garage",at(x,y+h/2),d,nn,w/2,h/2.1,None,K); ANS.append((x0+x,h/2,w,h,"","G"))
                elif t=="P":
                    w,h=q[2],q[3]; y=max(y0,gb(x)); g_=loch(x,y+h/2+.02,w/2,h/2,"bogen" if len(q)>4 and q[4]=="bogen" else "")
                    if Q.buffer(.02).contains(g_): H_.append((g_,1.6,12)); len(q)>4 and q[4]=="bogen" and ring(N,g_,at,nn,wst,L,ev,.2); ANS.append((x0+x,h/2,w,h,"","P"))
                elif t=="B":   # Balkon: x Mitte, y Platte oben, Breite, Art
                    w=q[3]; m_=max(1,round(w/1.96)); bw=w/m_; ty={"eisen":"balc","glas":"balg","stein":"bals","gitter":"rail"}.get(q[4] if len(q)>4 else "eisen","balc")
                    for m0 in range(m_): put(ty,at(x-w/2+(m0+.5)*bw,y0+q[2]),d,nn,bw/1.96,1,None,K)
                    ANS.append((x0+x,q[2]+.5,w,1.0,"","B"))
                elif t=="M":   # Markise: x Mitte, y Oberkante, Breite, Farbe
                    w=q[3]; m_=max(1,round(w/2.4)); bw=w/m_
                    for m0 in range(m_): put("awn",at(x-w/2+(m0+.5)*bw,y0+q[2]-3.4),d,nn,bw/2,1,icol(q[4] if len(q)>4 else "#7a2030"),[hid,0,7/16,bw/10])
                    ANS.append((x0+x,q[2]-.3,w,.6,q[4] if len(q)>4 else "#7a2030","M"))
                elif t=="T":   # Schild: x Mitte, y Mitte, Breite, Hoehe, Text, Farbe oder null, Schriftfarbe
                    w,h=q[3],q[4]; tx=str(q[5] if len(q)>5 else ""); c_=q[6] if len(q)>6 else None; sf=q[7] if len(q)>7 else "#f2ede0"
                    if c_: put("tafel",at(x,y0+q[2]),d,nn,w,h,icol(c_),[hid,sv,7/16,0])
                    if tx: g=at(x,y0+q[2])+nn*(.13 if c_ else .05); LA.append([round(float(v),2) for v in g]+[round(math.atan2(nn[0],nn[2]),4),round(w,2),tx[:40],round(h,2),sf])
                    ANS.append((x0+x,q[2],w,h,(c_ or "",tx,sf),"T"))
                elif t in "LV":   # Gesims / Gurt: x links, y, Breite, Hoehe
                    xa=max(0,x); xb=min(L,x+q[3])
                    if xb-xa>.2: h=q[4] if len(q)>4 else .2; put("corn" if h>.3 else "band",at(xa,y0+q[2]),d,nn,xb-xa,h/(.41 if h>.3 else .17),None,K); ANS.append((x0+(xa+xb)/2,q[2],xb-xa,h,"","L"))
                elif t=="Q":   # Pilaster: x Mitte, y unten, Breite, Hoehe
                    if 0<x<L: put("pil",at(x,y0+q[2]),d,nn,q[3]/.4,q[4],None,K); ANS.append((x0+x,q[2]+q[4]/2,q[3],q[4],"","L"))
                elif t=="C":   # Farbfeld: x links, y unten, Breite, Hoehe, Farbe
                    xa,xb=max(0,x),min(L,x+q[3])
                    if xb>xa: CF.append((box(xa,y0+q[2],xb,y0+q[2]+q[4]),wcol(q[5])+([MAT[q[6]]*8] if len(q)>6 and q[6] in MAT else []))); ANS.insert(0,(x0+(xa+xb)/2,q[2]+q[4]/2,xb-xa,q[4],q[5],"C"))
                elif t=="X":   # Quader: x Mitte, y unten, Breite, Hoehe, vor (m), Farbe, Material, ab (m)
                    w,h,v_=q[3],q[4],q[5]; co=q[6] if len(q)>6 else (f.get("st") or "#b5a48c"); mt=q[7] if len(q)>7 else "stein"; a_=float(q[8]) if len(q)>8 else 0
                    if -.4<x<L+.4: koerper(N,[(x-w/2,y0+q[2]),(x+w/2,y0+q[2]),(x+w/2,y0+q[2]+h),(x-w/2,y0+q[2]+h)],a_,a_+v_,at,nn,L,ev,co,mt,min(.02,v_*.3)); ANS.append((x0+x,q[2]+h/2,w,h,co,"X"))
                elif t=="Y":   # freie Form: x,y Bezug, [[dx,dy],...], vor, Farbe, Material, ab
                    pts=[(x+a[0],y0+q[2]+a[1]) for a in q[3]]; v_=q[4]; co=q[5] if len(q)>5 else (f.get("st") or "#b5a48c"); mt=q[6] if len(q)>6 else "stein"; a_=float(q[7]) if len(q)>7 else 0
                    if -.4<x<L+.4: koerper(N,pts,a_,a_+v_,at,nn,L,ev,co,mt,min(.015,v_*.3)); ANS.append((x0+x,0,0,0,([(x0+a,b-y0) for a,b in pts],co),"Y"))
                elif t=="K":   # Konsole: x Mitte, y oben, Breite, Hoehe, vor, Farbe
                    w,h,v_=q[3],q[4],q[5]; co=q[6] if len(q)>6 else (f.get("st") or "#b5a48c")
                    if 0<x<L:
                        for i_,(a,b) in enumerate(((0,.34),(.34,.68),(.68,1))): koerper(N,[(x-w/2*(1-.12*i_),y0+q[2]-h*b),(x+w/2*(1-.12*i_),y0+q[2]-h*b),(x+w/2*(1-.12*i_),y0+q[2]-h*a),(x-w/2*(1-.12*i_),y0+q[2]-h*a)],0,v_*(1,.62,.3)[i_],at,nn,L,ev,co,"stein",.015)
                        ANS.append((x0+x,q[2]-h/2,w,h,co,"X"))
                elif t=="N":   # Mansarde: x links, y unten, Breite, Hoehe, Farbe, Material, Ausladung unten
                    xa,xb=max(0,x),min(L,x+q[3]); u=float(q[7]) if len(q)>7 else .45; mt=q[6] if len(q)>6 else "schiefer"; C=wcol(q[5])+[MAT.get(mt,14)*8]
                    if xb-xa>.3:
                        yu,yo=y0+q[2]-.22,y0+q[2]+q[4]; n2=nn*(yo-yu)+np.array([0,u,0]); n2=n2/np.linalg.norm(n2); N.quad([at(xa,yu)+nn*u,at(xb,yu)+nn*u,at(xb,yo)+nn*.03,at(xa,yo)+nn*.03],n2,[[xa,yu],[xb,yu],[xb,yo],[xa,yo]],[L,ev],C)
                        for x_,s_ in((xa,-1),(xb,1)):
                            k0=len(N.v); p3=[at(x_,yu),at(x_,yu)+nn*u,at(x_,yo)+nn*.03]; n3=d*s_; N.poly(p3,n3,[[0,yu],[u,yu],[0,yo]],[L,ev],C); N.i+=[k0,k0+2,k0+1] if np.dot(np.cross(p3[1]-p3[0],p3[2]-p3[0]),n3)>0 else [k0,k0+1,k0+2]
                        MA_.append((xa,xb,yu,yo,u)); ANS.insert(0,(x0+(xa+xb)/2,q[2]+q[4]/2,xb-xa,q[4],q[5],"C"))
                elif t=="Z":   # Wandlaterne: x, y, Farbe
                    if 0<x<L: put("later",at(x,y0+q[2]),d,nn,1,1,None,K); ANS.append((x0+x,q[2],.3,.6,"#222222","X"))
                elif t=="U":   # Gaube: x Mitte, y unten, Breite, Hoehe
                    v_=max([0]+[u*(1-(y0+q[2]-yu)/max(.1,yo-yu)) for xa,xb,yu,yo,u in MA_ if xa<=x<=xb and yu<=y0+q[2]<=yo])
                    if 0<x<L: put("gau",at(x,y0+q[2])+nn*v_,d,nn,q[3]/1.4,q[4]/1.5,None,K,True); ANS.append((x0+x,q[2]+q[4]/2,q[3],q[4],"","F"))
        EK=[]; CF=[]; MA_=[]
        ge=[]   # Stellen, an denen ein Erker sitzt
        if vorn and not erk:
            for q in f.get("erk") or []:
                a,b,f0,f1=[int(v) for v in q[:4]]; dp=float(q[4]) if len(q)>4 else .8; A=ax[max(0,min(f0,n)-1)] or 1; cw=LF/A; xa,xb=(a-1)*cw+.15-x0,b*cw-.15-x0
                if xa<-.3 or xb>L+.3 or f0<1 or f0>n: continue
                xa=max(xa,.1); xb=min(xb,L-.1); yb=y0+gf+(f0-1)*fh-.25; yt=min(ev-.15,y0+gf+min(f1,n)*fh); ge.append((xa,xb,f0,f1)); k_=max(1,b-a+1)
                for (p0,dd,no,B,k2) in ((at(xa,yb)+nn*dp,d,nn,xb-xa,k_),(at(xa,yb),nn,-d,dp,0),(at(xb,yb)+nn*dp,-nn,d,dp,0)):
                    q0=p0.copy(); q0[1]=o[1]; wand(q0,no,dd,B,ev,box(0,yb,B,yt),k2,x0+xa,True)
                for y,no,al2 in((yb,[0,-1,0],al),(yt,[0,1,0],200+16)):
                    e_=.12 if al2>=200 else 0; pp=[at(xa-e_,y),at(xb+e_,y),at(xb+e_,y)+nn*(dp+e_),at(xa-e_,y)+nn*(dp+e_)]; N.quad(pp,no,[[0,0],[1,0],[1,1],[0,1]],[1,1],(col+[al]) if al2<200 else [120,118,116,216])
                put("corn",at(xa,yt)+nn*dp,d,nn,xb-xa,.7,None,[hid,sv,sc,0]); put("band",at(xa,yb)+nn*dp,d,nn,xb-xa,1.2,None,[hid,sv,sc,0])
        EL=f.get("el") if vorn and not erk else None
        if innen is not None: EL=[e_ for e_ in innen]; x0_=x0; EL=[[e_[0],e_[1]+x0]+e_[2:] for e_ in EL]
        if EL is not None: genau(EL)
        for fl in range(1,n+1) if EL is None else []:
            yb=y0+gf+(fl-1)*fh
            if yb+1.2>ev+.6: break
            A=ax[fl-1]
            if erk: A=vorn if vorn else 0
            elif vorn: A=max(0,round(A*L/LF)) if len(front)>1 else A
            else: A=min(round(L/max(2.2,LF/max(1,A or 2))),12) if offen and L>2 else 0
            if not A: continue
            cw=L/A; w=min(ww,cw*.82); art=wt if wt!="band" else "zwei"; w=cw*.86 if wt=="band" else w; h=min(wh,fh-.75); si=max(.35,min(.95 if not alt else .7,(fh-h)*.55)); off=set()
            for q in (f.get("bal") or []) if vorn and not erk else []:
                if int(q[0])!=fl: continue
                A0=ax[fl-1]; a,b=int(q[1]),int(q[2]); xa=(a-1)*LF/A0-x0+.1; xb=b*LF/A0-x0-.1; xa,xb=max(xa,.1),min(xb,L-.1)
                if xb-xa<.8: continue
                ty={"eisen":"balc","glas":"balg","stein":"bals","gitter":"rail"}.get(q[3] if len(q)>3 else "eisen","balc"); m_=max(1,round((xb-xa)/1.96)); bw=(xb-xa)/m_
                for j in range(m_): put(ty,at(xa+(j+.5)*bw,yb+.14),d,nn,bw/1.96,1,None,[hid,sv,sc,0])
                ANS.append((x0+(xa+xb)/2,yb+.6+o[1]-Y0,xb-xa,1.0,"","B")); off|={j for j in range(A) if xa-.2<(j+.5)*cw<xb+.2}
            for j in range(A):
                x=(j+.5)*cw
                if any(a<x<b and f0<=fl<=f1 for a,b,f0,f1 in ge): continue
                h_=h; s_=si
                if j in off: h_=min(fh-.6,h+si-.14); s_=.14
                fen(x,yb+s_+h_/2,w,h_,art,fl,um[fl-1] if (vorn or offen) else "kein",cw,j not in off)
        # Giebel
        gy=y0+gf+n*fh; top=Q.bounds[3]
        if top-ev>2.2 and not erk and offen:
            m_=int(f.get("gi",2 if L>7 else 1)); hh=min(1.5,(top-ev)*.45)
            for j in range(m_): fen(L/2+(j-(m_-1)/2)*min(2.4,L/(m_+1.6)),max(gy,ev)+.75+hh/2-.3,min(ww,1.05),hh,"zwei",n+1,um[-1] if alt else "kein",2)
        # Erdgeschoss
        if EL is None and not erk and ev-y0>2.2:
            if vorn:
                a=int(round(x0/LF*len(eg))); b=int(round((x0+L)/LF*len(eg))); E=eg[a:b] or eg[a:a+1]
            else: E="W"*min(12,int(L/max(2.4,LF/max(1,amax)))) if offen and L>2.4 else ""
            if vorn and L<1.4: E=""
            cw=L/max(1,len(E)); ys=gf/4.3; j=0
            while j<len(E):
                z=E[j]; x=(j+.5)*cw; g=gb(x); y1=max(y0,g); room=min(gf,ev-.3)-(y1-y0)
                if z in "SA" and room>2.5:
                    sy=room/4.3; hw=cw/2-.16; cu=[(x*3.1+hid)%1,sv,6/16,min(1,cw/10)]
                    if hw<.45: j+=1; continue
                    if z=="S": H_.append((box(x-hw,y1+.42*sy,x+hw,y1+3.28*sy),.32,11)); put("shop",at(x,y1),d,nn,hw,sy,None,cu)
                    else: H_.append((loch(x,y1+(.4+3.4)*sy/2,hw,1.5*sy,"flachbogen"),.32,11)); ring(N,H_[-1][0],at,nn,wst,L,ev)
                    ANS.append((x0+x,y1-y0+1.85*sy,hw*2,2.9*sy,"bogen" if z=="A" else "","S"))
                    if f.get("sch") and z=="S": put("sign",at(x,y1+room-3.68*1-.42),d,nn,cw/2,1,icol(f["sch"]),[hid,sv,7/16,0])
                    if f.get("mk"): put("awn",at(x,y1+(room-3.9)),d,nn,cw/2-.05,1,icol(f["mk"]),[hid,0,7/16,cw/10]); ANS.append((x0+x,y1-y0+room-1.0,cw-.1,.5,"","M"))
                elif z=="D":
                    hh=min(2.5,room-.5)/2; mod=not alt and f.get("dt")!="holz"; H_.append((box(x-.62,y1+.02,x+.62,y1+hh*2),.3,12)); put("dglas" if mod else "door",at(x,y1+.02+hh),d,nn,1,hh/1.15,icol(f["tu"]) if f.get("tu") else None,[(hid*3+.2)%1,sv,(7 if f.get("tu") else 1)/16,.124]); ANS.append((x0+x,y1-y0+hh,1.24,hh*2,"","D"))
                elif z=="G": hw=min(cw/2-.15,2.6); hh=min(2.4,room-.3)/2; H_.append((box(x-hw,y1+.02,x+hw,y1+hh*2),.24,12)); put("garage",at(x,y1+.02+hh),d,nn,hw,hh/1.05,None,[hid,sv,0,0]); ANS.append((x0+x,y1-y0+hh,hw*2,hh*2,"","G"))
                elif z=="P": hw=min(cw/2-.2,1.9); hh=min(3.2,room-.4)/2; H_.append((loch(x,y1+hh+.02,hw,hh,"bogen" if alt else ""),1.6,12)); ANS.append((x0+x,y1-y0+hh,hw*2,hh*2,"bogen","P"))
                elif z=="W": h=min(wh,room-1.15); fen(x,y0+max(.95,(gf-h)*.42)+h/2,min(ww,cw*.8),h,wt if wt!="band" else "zwei",0,um[0] if vorn else "kein",cw)
                j+=1
            if vorn and s.get("shop") and re.search("[SA]",E) and s["shop"] not in [q[5] for q in LA]:
                i_=re.search("[SA]+",E); xm=(i_.start()+i_.end())/2*cw; g=at(xm,max(y0,gb(xm))+min(gf,ev-.3)-.40)+nn*.21; LA.append([round(float(v),2) for v in g]+[round(math.atan2(nn[0],nn[2]),4),round((i_.end()-i_.start())*cw,1),s["shop"]])
        # Wandflaeche mit Loechern
        alle=unary_union([q[0] for q in H_]) if H_ else None; R=Q.difference(alle) if alle is not None else Q; ye=y0+gf
        teile=[(R,col)] if ce==col or erk else [(R.intersection(box(-1,-50,L+1,ye)),ce),(R.intersection(box(-1,ye,L+1,200)),col)]
        for fl_,co_ in CF:
            neu=[]
            for G,co in teile: neu+=[(G.difference(fl_),co),(G.intersection(fl_),co_)]
            teile=neu
        for G,co in teile:
            for t in [t for g in ([G] if G.geom_type=="Polygon" else getattr(G,"geoms",[])) if g.geom_type=="Polygon" and g.area>1e-4 for t in shapely.constrained_delaunay_triangles(g).geoms]:
                if t.area<1e-4: continue
                q=list(t.exterior.coords)[:3]; p=[at(*v) for v in q]; i0=N.poly(p,nn,[list(v) for v in q],[L,ev],(co+[al])[:4]); N.i+=[i0,i0+2,i0+1] if np.dot(np.cross(p[1]-p[0],p[2]-p[0]),nn)>0 else [i0,i0+1,i0+2]
        for hp,tf,art in H_:
            hp=shapely.geometry.polygon.orient(hp.simplify(.004),1); q=list(hp.exterior.coords); co=ce if hp.centroid.y<ye else col; x_,y_,X_,Y_=hp.bounds
            for a,b in zip(q,q[1:]):
                e_=np.array([b[0]-a[0],b[1]-a[1]]); l_=np.hypot(*e_)
                if l_<.01: continue
                no=-d*e_[1]/l_*1.0+np.array([0,e_[0]/l_,0]); N.quad([at(*a),at(*b),at(*b)-nn*tf,at(*a)-nn*tf],no,[list(a),list(b),[b[0]+tf,b[1]],[a[0]+tf,a[1]]],[L,ev],co+[al])
            w_,h_=X_-x_,Y_-y_; pp=[at(x_,y_)-nn*tf,at(X_,y_)-nn*tf,at(X_,Y_)-nn*tf,at(x_,Y_)-nn*tf]; N.quad(pp,nn,[[0,0],[w_,0],[w_,h_],[0,h_]],[w_,h_],[int(fr>>12)*4,int(fr>>6&63)*4,int(fr&63)*4,art*8+int(hid*7.99)])
        for q0,no,dd,B_,fl_,el_,xa in EK: wand(q0,no,dd,B_,ev,fl_,True,x0+xa,True,True,el_)
        # Schmuck
        if offen and not erk and L>1.2:
            K=[hid,sv,sc,0]; bo=o.copy(); hb=y0+gf
            if "gesims" in li and ev-y0>4: put("eave",at(0,ev),d,nn,L,1,None,K)
            else: put("gut",at(0,ev),d,nn,L,1,None,K)
            if "gurt" in li and EL is None:
                for fl in range(1,n+1):
                    if y0+gf+(fl-1)*fh<ev-1: put("corn" if fl==1 and alt else "band",at(0,y0+gf+(fl-1)*fh),d,nn,L,1,None,K)
            if f.get("so"): put("sock",at(0,min(gr)-.3),d,nn,L,.8+max(gr)-min(gr),None,[hid,(8+pk(f["so"]))/8,sc,0])
            if "rustika" in li and vorn:
                y=y0+.8
                while y<hb-.3:
                    for a_,b_ in luecken(y,[q[0] for q in H_],L): put("fuge",at(a_,y),d,nn,b_-a_,1,None,K)
                    y+=.44
            if "quader" in li and L>2.5:
                y=y0+(.5 if "rustika" not in li else gf+.2)
                while y+.9<ev-.5: put("quoin",at(0,y),d,nn,1,1,None,K); put("quoin",at(L,y),-d,nn,1,1,None,K); y+=.9
            if "pilaster" in li and vorn and n and EL is None:
                A=max(1,round(ax[0]*L/LF)); 
                for j in range(A+1): put("pil",at(min(max(j*L/A,.25),L-.25),hb),d,nn,1,ev-hb-.6,None,K)
            if L>6: put("pipe",at(.18,0),d,nn,1,ev-.1,None,K)
            if vorn and f.get("gau") and EL is None:
                g=int(f["gau"]); m_=max(0,round(g*L/LF)) if len(front)>1 else g
                for j in range(m_): put("gau",at((j+.5)*L/m_,ev+.45),d,nn,1,1,None,[hid,sv,sc,.12],True); ANS.append((x0+(j+.5)*L/m_,ev-y0+1.2,1.4,1.5,"","F"))
    def seite(L):   # modellierte Vorderseite auf eine andere Strassenseite uebertragen
        a_=0; best=(0,0)
        for w in front:
            if w[3]>best[1]: best=(a_,w[3])
            a_+=w[3]
        sa,ls=best; E_=[]
        for q in f["el"]:
            q=list(q); t=q[0]; nx=1; dx=0
            if t in "TEDPGZ": continue
            if isinstance(q[-1],dict): z_=q.pop(); nx,dx=int(z_.get("n",1)),float(z_.get("dx",0))
            for j in range(nx):
                e_=[t,float(q[1])+j*dx]+q[2:]; e_=wandle(e_) if EH is not None else e_
                xl=e_[1] if t in "LVCN" else e_[1]-(e_[3]/2 if t in "XFSBMQUK" else 0); xr=xl+(e_[3] if t!="Y" else 0)
                if sa<=(xl+xr)/2<=sa+ls or (xl<sa+ls*.4 and xr>sa+ls*.6): E_.append((e_,xl-sa,xr-sa))
        cs=[]
        for c in sorted((a+b)/2 for e_,a,b in E_ if e_[0]=="F" and e_[2]>gf*.8):
            if not cs or c-cs[-1]>.9: cs.append(c)
        if len(cs)<2: return None
        sp=float(np.median(np.diff(cs)))
        if L>=ls*.8: st,le,re_=0.0,ls,max(1,round(L/ls))
        else: k_=max(1,min(len(cs),round(L/sp))); i_=(len(cs)-k_)//2; st=max(0,cs[i_]-sp/2); le=min(ls,cs[i_+k_-1]+sp/2)-st; re_=1
        sx=L/(le*re_); out=[]
        for z in range(re_):
            for e_,a,b in E_:
                a2,b2=max(a,st),min(b,st+le); e_=list(e_)
                if e_[0] in "LVCNX" and b-a>sp*.6:
                    if b2-a2<.15: continue
                    q0,q1=((a2-st)+z*le)*sx,((b2-st)+z*le)*sx; e_[3]=q1-q0; e_[1]=q0 if e_[0]!="X" else (q0+q1)/2
                else:
                    c=(a+b)/2
                    if not st<=c<=st+le: continue
                    c=(c-st+z*le)*sx; e_[1]=c if e_[0] not in "LVCN" else c-e_[3]/2
                out.append(e_)
        return out
    if f.get("kante") and f.get("voll",True):   # Loecher der Karte (Arkaden) schliessen, sonst fallen Schaufenster weg
        for w in front: w[6]=Polygon(w[6].exterior)
    x0=0; fr_=[id(w) for w in front]; vorne=set(fr_)
    for w in front+[w for w in W+WX if id(w) not in vorne]:
        o,nn,d,L,ev,ts,Q=w
        used+=ts; v=id(w) in vorne; zu=0; m_=0
        na=len(ANS); AN0=list(ANS)
        for t in(.12,.3,.5,.7,.88):
            p=o+d*L*t; m_+=1; zu+=any(nachbar(p[0]+nn[0]*r,p[2]+nn[2]*r) for r in(.3,.9,1.6))
        ub=seite(L) if not v and not f.get("nurfront") and f.get("el") and zu*2<=m_ and L>2.4 and nn@F>-.5 else None
        if os.environ.get("WAENDE") and L>1: print(f'  Wand b=[{nn[0]:.2f},{nn[2]:.2f}] L={L:.1f} Hoehe={o[1]+ev-Y0:.1f} {"FRONT" if v else "frei" if zu*2<=m_ else "verdeckt (Nachbarhaus)"} Boden={boden(*(o+nn*1.2)[[0,2]])-Y0:.1f}..{boden(*(o+d*L+nn*1.2)[[0,2]])-Y0:.1f} oben={o[1]+Q.bounds[3]-Y0:.1f}')
        for e2 in f.get("el2") or []:   # eigene Elemente fuer eine andere Wand, in echten Metern
            if e2["b"][0]*nn[0]+e2["b"][1]*nn[2]>.96 and abs(e2["L"]-L)<.6:
                ub=[]
                for q in e2["el"]:
                    q=list(q); z_=q.pop() if isinstance(q[-1],dict) else {}
                    for j in range(int(z_.get("n",1))): ub.append([q[0],float(q[1])+j*float(z_.get("dx",0))]+q[2:])
        wand(o,nn,d,L,ev,Q,v,x0 if v else 0,False,zu*2<=m_,ub)
        if any(e2['b'][0]*nn[0]+e2['b'][1]*nn[2]>.96 and abs(e2['L']-L)<.6 for e2 in f.get('el2') or []): s.setdefault('_E',[]).append((L,o[1]+ev-Y0,ANS[na:]))
        if v: x0+=L
        else: ANS[:]=AN0
    s["_m"]=dict(o=[round(float(v),2) for v in front[0][0]],d=[round(float(v),4) for v in front[0][2]],nn=[round(float(v),4) for v in front[0][1]],Y0=round(float(Y0),2),seg=[[round(float(v),2) for v in list(w[0][[0,2]])+list((w[0]+w[2]*w[3])[[0,2]])] for w in front],LF=round(LF,1),H=round(H,1),gf=round(gf,2),fh=round(fh,2),n=n); return N,P,LA,used,ANS
def koerper(N,pts,z0,z1,at,nn,L,ev,co,mat,fase=0.0):
    """frei geformtes Relief: Umriss pts in (x,y), von Tiefe z0 bis z1 vor der Wand, mit Fase"""
    G=Polygon(pts).buffer(0)
    if G.is_empty or G.geom_type!="Polygon": return
    G=shapely.geometry.polygon.orient(G,1); dd=at(1,0)-at(0,0); C=wcol(co)+[MAT.get(mat,13)*8]; I=G
    if fase>0:
        q=G.buffer(-fase,join_style=2)
        if q.geom_type=="Polygon" and not q.is_empty and len(q.exterior.coords)==len(G.exterior.coords): I=shapely.geometry.polygon.orient(q,1)
        else: fase=0
    for t in shapely.constrained_delaunay_triangles(I).geoms:
        q=list(t.exterior.coords)[:3]; p=[at(*v)+nn*z1 for v in q]; i0=N.poly(p,nn,[list(v) for v in q],[L,ev],C); N.i+=[i0,i0+2,i0+1] if np.dot(np.cross(p[1]-p[0],p[2]-p[0]),nn)>0 else [i0,i0+1,i0+2]
    A=list(G.exterior.coords); B=list(I.exterior.coords)
    if fase>0: k=min(range(len(B)-1),key=lambda k:math.hypot(B[k][0]-A[0][0],B[k][1]-A[0][1])); B=B[k:-1]+B[:k]; B.append(B[0])
    for j in range(len(A)-1):
        a,b=A[j],A[j+1]; e=np.array([b[0]-a[0],b[1]-a[1]]); l=np.hypot(*e)
        if l<.004: continue
        no=dd*e[1]/l-np.array([0,e[0]/l,0]); zf=z1-fase; N.quad([at(*a)+nn*z0,at(*b)+nn*z0,at(*b)+nn*zf,at(*a)+nn*zf],no,[[a[0]+z0,a[1]],[b[0]+z0,b[1]],[b[0]+zf,b[1]],[a[0]+zf,a[1]]],[L,ev],C)
        if fase>0: n2=(no+nn); n2=n2/np.linalg.norm(n2); N.quad([at(*a)+nn*zf,at(*b)+nn*zf,at(*B[j+1])+nn*z1,at(*B[j])+nn*z1],n2,[list(a),list(b),list(B[j+1]),list(B[j])],[L,ev],C)
def luecken(y,L_,L):
    b=sorted((q.bounds[0]-.05,q.bounds[2]+.05) for q in L_ if q.bounds[1]-.05<y<q.bounds[3]+.05); x=0; o=[]
    for a,e in b+[(L,L)]:
        if a-x>.15: o.append((x,a))
        x=max(x,e)
    return o
def lade(nur=None):
    H={h["id"]:h for h in json.load(open(SP+"/orte/haeuser_weit.json"))}; S={}
    for fn in sorted(glob.glob(SP+"/orte/fass_*.json")):
        for s in json.load(open(fn)):
            if s.get("id") in H and s.get("f"): S[s["id"]]=s
    return H,S
if __name__=="__main__":
    H,S=lade(); HL=list(H.values()); PO=[Polygon(h["p"]).buffer(0) for h in HL]; TR=STRtree(PO); IX={h["id"]:n for n,h in enumerate(HL)}
    def nb(i): return lambda x,z:any(j!=i and PO[j].contains(Point(x,z)) for j in TR.query(Point(x,z)))
    def dreiecke(k,pj,ka=None,j0=None):
        R=dreiecke0(k,pj)
        if not ka: return R
        m=k.v[k.i].mean(1); N=k.n[k.i[:,0]]; D=set(R)   # Wand der amtlichen Karte steht weiter vorn als der Grundriss
        for (x0,z0),(x1,z1) in zip(ka,ka[1:]):
            L=math.hypot(x1-x0,z1-z0)
            if L<4: continue
            dx,dz=(x1-x0)/L,(z1-z0)/L; nx,nz=-dz,dx; of=(m[:,0]-x0)*nx+(m[:,2]-z0)*nz; sl=(m[:,0]-x0)*dx+(m[:,2]-z0)*dz
            for t in np.where((N[:,0]*nx+N[:,2]*nz>.97)&(of>.4)&(of<3.6)&(sl>.3)&(sl<L-.3)&(k.c[k.i[:,0],3]<200))[0]:
                w=k.w[k.i[t][0],0]; pt=Point(m[t,0]-nx*.45,m[t,2]-nz*.45)
                if t not in D and w>L*.6 and w<L*1.3 and not any(j!=j0 and PO[j].contains(pt) for j in TR.query(pt)): R.append(t); D.add(t)
        return R
    def dreiecke0(k,pj):
        m=k.v[k.i].mean(1); N=k.n[k.i[:,0]]; q=m-N*np.array([.45,0,.45]); a,b,c,d=pj.bounds; I=np.where((q[:,0]>a)&(q[:,0]<c)&(q[:,2]>b)&(q[:,2]<d))[0]; return [t for t in I if pj.contains(Point(q[t,0],q[t,2]))]
    def lose_(k,i,tri):   # Waende, deren Einzug (.45) neben jedem Grundriss liegt: naechstes Haus dahinter
        P_=PO[i]; m=k.v[k.i].mean(1); N=k.n[k.i[:,0]]; a,b,c,d=P_.buffer(4).bounds; T_=set(tri); r=[]
        for t in np.where((m[:,0]>a)&(m[:,0]<c)&(m[:,2]>b)&(m[:,2]<d)&(abs(N[:,1])<.2)&(k.c[k.i[:,0],3]<200))[0]:
            if t in T_: continue
            q=m[t]-N[t]*.45
            if any(PO[j].buffer(.05).contains(Point(q[0],q[2])) for j in TR.query(Point(q[0],q[2]).buffer(.1))): continue
            for e in (.9,1.4,2.0,2.8):
                q=m[t]-N[t]*e; ow=[j for j in TR.query(Point(q[0],q[2])) if PO[j].contains(Point(q[0],q[2]))]
                if ow: break
            if ow and ow[0]==i: r.append(t)
        return r
    def bau(s,k): i=IX[s["id"]]; tri=dreiecke(k,PO[i].buffer(.05),s["f"].get("kante"),i); x=lose_(k,i,tri); s["_x"]=set(x); r=haus(s,PO[i],nb(i),k,list(tri)+x); s.pop("_x"); return r
    def orte(s):
        a,b,c,d=PO[IX[s["id"]]].buffer(.5).bounds; return {(x,y) for x in range(int(a//CS)-(a%CS<30),int(c//CS)+1+(c%CS>CS-30)) for y in range(int(b//CS)-(b%CS<30),int(d//CS)+1+(d%CS>CS-30))}
    if sys.argv[1]=="--mass":
        fm=SP+"/strasse/mass2.json"; M=json.load(open(fm)) if os.path.exists(fm) and "neu" not in sys.argv else {}
        for i in list(ZU)+(json.load(open(SP+"/strasse/mehr.json")) if os.path.exists(SP+"/strasse/mehr.json") else []):
            if i not in H or str(i) in M: continue
            s=dict(id=i,a="",col="#ffffff",f={}); b=None
            for o in orte(s):
                k=kachel(*o)
                if k and k.ok:
                    try: bau(s,k)
                    except Exception: continue
                    if "_m" in s and (b is None or s["_m"]["LF"]*s["_m"]["H"]>b[0]*b[1]): b=(s["_m"]["LF"],s["_m"]["H"]); mm=dict(s["_m"])
            if b: M[i]=mm
        json.dump(M,open(SP+"/strasse/mass2.json","w")); print("Masse",len(M),"von",len(ZU)); sys.exit()
    if sys.argv[1]=="--bild":
        os.chdir(os.getcwd()); from PIL import Image,ImageDraw,ImageFont
        cwd=os.getcwd(); ziel=sys.argv[3] if len(sys.argv)>3 else SP+"/strasse/pruef"; os.makedirs(ziel,exist_ok=True); fo=ImageFont.truetype("/System/Library/Fonts/Helvetica.ttc",17); B=[]
        for i in [int(x) for x in sys.argv[2].split(",")]:
            if i not in S: print(i,"kein f-Eintrag"); continue
            s=S[i]; best=None
            BM=None; s.pop("_E",None); EE=[]
            for o in orte(s):
                k=kachel(*o)
                if k and k.ok:
                    s.pop("_m",None); r=bau(s,k); EE+=s.pop("_E",[])
                    if "_m" in s and (BM is None or s["_m"]["LF"]*s["_m"]["H"]>BM["LF"]*BM["H"]): BM=dict(s["_m"]); best=r
            if BM: s["_m"]=BM
            im=Image.new("RGB",(920,480),(150,175,205)); dr=ImageDraw.Draw(im)
            if best and "_m" in s:
                m=s["_m"]; z=min(440/m["LF"],420/(m["H"]+3)); X=lambda x:470+x*z+(440-m["LF"]*z)/2; Y=lambda y:455-y*z; hx=lambda h:tuple(int(h[1+2*q:3+2*q],16) for q in range(3)); f=s["f"]
                dr.rectangle([X(0),Y(m["H"]),X(m["LF"]),Y(0)],fill=hx(s["col"])); dr.rectangle([X(0),Y(m["gf"]),X(m["LF"]),Y(0)],fill=hx(f.get("ce") or s["col"])); dr.polygon([(X(-.4),Y(m["H"])),(X(1.2),Y(m["H"]+2.6)),(X(m["LF"]-1.2),Y(m["H"]+2.6)),(X(m["LF"]+.4),Y(m["H"]))],fill=hx(s.get("roof") or "#6a5a52"))
                for x,y,w,h,a,t in best[4]:
                    r=[X(x-w/2),Y(y+h/2),X(x+w/2),Y(y-h/2)]; st=hx(f.get("st") or "#b5a48c"); rf=hx(f.get("fr") or "#ffffff")
                    if t=="B": dr.rectangle(r,outline=(15,15,15),width=2); [dr.line([(q,r[1]),(q,r[3])],fill=(15,15,15)) for q in np.arange(r[0],r[2],4)]
                    elif t=="L": dr.rectangle(r,fill=st)
                    elif t=="X": dr.rectangle(r,fill=hx(a),outline=(70,62,55))
                    elif t=="Y": dr.polygon([(X(q[0]),Y(q[1])) for q in a[0]],fill=hx(a[1]),outline=(70,62,55))
                    elif t in "CE": dr.rectangle(r,fill=hx(a) if a else hx(s["col"]),outline=(90,80,70) if t=="E" else None)
                    elif t=="M": dr.rectangle(r,fill=hx(a if a[:1]=="#" else f.get("mk") or "#aa3333"))
                    elif t=="T":
                        if a[0]: dr.rectangle(r,fill=hx(a[0]))
                        dr.text(((r[0]+r[2])/2,(r[1]+r[3])/2),a[1],fill=hx(a[2]),font=fo,anchor="mm")
                    elif t in "FS":
                        dr.rectangle([r[0]-3,r[1]-3,r[2]+3,r[3]+3],fill=st) if t=="F" and f.get("st") else None; dr.rectangle(r,fill=(40,50,62) if t=="F" else (70,90,105),outline=rf,width=2)
                        if t=="F" and a!="eins": dr.line([((r[0]+r[2])/2,r[1]),((r[0]+r[2])/2,r[3])],fill=rf,width=2)
                        if a in("kreuz","sprossen"): dr.line([(r[0],r[1]*.68+r[3]*.32),(r[2],r[1]*.68+r[3]*.32)],fill=rf,width=2)
                    else: dr.rectangle(r,fill={"D":(80,50,30),"G":(150,150,145),"P":(20,20,20)}.get(t,(200,0,200)))
                dr.text((476,4),f"{i} {s['a']} LF{m['LF']} H{m['H']} gf{m['gf']} fh{m['fh']} n{m['n']}",fill=(0,0,0),font=fo)
            else: dr.text((480,200),f"{i}: keine Waende gefunden",fill=(200,0,0),font=fo)
            try:
                os.chdir(SP+"/strasse"); sys.path.insert(0,SP+"/strasse"); sys.path.insert(0,SP+'/ring_b'); import ein; im.paste(ein.vorschau(i),(0,10))
            except Exception as ex: dr.text((10,200),str(ex)[:60],fill=(200,0,0),font=fo)
            os.chdir(cwd); B.append(im)
            for L_,H_,A_ in EE:
                im=Image.new("RGB",(920,480),(150,175,205)); dr=ImageDraw.Draw(im)
                if 1:
                    m=dict(s["_m"]); m["LF"],m["H"]=round(L_,1),round(H_,1); z=min(440/m["LF"],420/(m["H"]+3)); X=lambda x:470+x*z+(440-m["LF"]*z)/2; Y=lambda y:455-y*z; hx=lambda h:tuple(int(h[1+2*q:3+2*q],16) for q in range(3)); f=s["f"]
                    dr.rectangle([X(0),Y(m["H"]),X(m["LF"]),Y(0)],fill=hx(s["col"])); dr.rectangle([X(0),Y(m["gf"]),X(m["LF"]),Y(0)],fill=hx(f.get("ce") or s["col"])); dr.polygon([(X(-.4),Y(m["H"])),(X(1.2),Y(m["H"]+2.6)),(X(m["LF"]-1.2),Y(m["H"]+2.6)),(X(m["LF"]+.4),Y(m["H"]))],fill=hx(s.get("roof") or "#6a5a52"))
                    for x,y,w,h,a,t in A_:
                        r=[X(x-w/2),Y(y+h/2),X(x+w/2),Y(y-h/2)]; st=hx(f.get("st") or "#b5a48c"); rf=hx(f.get("fr") or "#ffffff")
                        if t=="B": dr.rectangle(r,outline=(15,15,15),width=2); [dr.line([(q,r[1]),(q,r[3])],fill=(15,15,15)) for q in np.arange(r[0],r[2],4)]
                        elif t=="L": dr.rectangle(r,fill=st)
                        elif t=="X": dr.rectangle(r,fill=hx(a),outline=(70,62,55))
                        elif t=="Y": dr.polygon([(X(q[0]),Y(q[1])) for q in a[0]],fill=hx(a[1]),outline=(70,62,55))
                        elif t in "CE": dr.rectangle(r,fill=hx(a) if a else hx(s["col"]),outline=(90,80,70) if t=="E" else None)
                        elif t=="M": dr.rectangle(r,fill=hx(a if a[:1]=="#" else f.get("mk") or "#aa3333"))
                        elif t=="T":
                            if a[0]: dr.rectangle(r,fill=hx(a[0]))
                            dr.text(((r[0]+r[2])/2,(r[1]+r[3])/2),a[1],fill=hx(a[2]),font=fo,anchor="mm")
                        elif t in "FS":
                            dr.rectangle([r[0]-3,r[1]-3,r[2]+3,r[3]+3],fill=st) if t=="F" and f.get("st") else None; dr.rectangle(r,fill=(40,50,62) if t=="F" else (70,90,105),outline=rf,width=2)
                            if t=="F" and a!="eins": dr.line([((r[0]+r[2])/2,r[1]),((r[0]+r[2])/2,r[3])],fill=rf,width=2)
                            if a in("kreuz","sprossen"): dr.line([(r[0],r[1]*.68+r[3]*.32),(r[2],r[1]*.68+r[3]*.32)],fill=rf,width=2)
                        else: dr.rectangle(r,fill={"D":(80,50,30),"G":(150,150,145),"P":(20,20,20)}.get(t,(200,0,200)))
                    dr.text((476,4),f"{i} el2 LF{m['LF']} H{m['H']} gf{m['gf']} fh{m['fh']} n{m['n']}",fill=(0,0,0),font=fo)
                B.append(im)
        o=Image.new("RGB",(1850,(len(B)+1)//2*490)); [o.paste(b,((n%2)*930,n//2*490)) for n,b in enumerate(B)]; fn=f"{ziel}/{sys.argv[2].split(',')[0]}.jpg"; o.save(fn,quality=80); print(fn); sys.exit()
    from common import pack
    TL={}; ges=0; gut=set()
    for s in S.values():
        for o in orte(s): TL.setdefault(o,[]).append(s)
    for (a,b),ss in sorted(TL.items()):
        k=kachel(a,b)
        if not k or not k.ok: continue
        A=Netz(); P=[]; LA=[]; weg=set(); z=0
        for s in ss:
            try: N,p,l,u,_=bau(s,k)
            except Exception as ex: print("FEHLER",s["id"],s["a"],repr(ex)[:120]); continue
            if not u: continue
            gut.add(s["id"])
            i0=len(A.v); A.v+=N.v;A.n+=N.n;A.u+=N.u;A.w+=N.w;A.c+=N.c;A.i+=[x+i0 for x in N.i]; P+=p; LA+=l; weg|=set(int(t) for t in u); z+=1
        if not z: continue
        ges+=z; keep=np.ones(len(k.i),bool); keep[list(weg)]=False; run={}
        for t,q in P: run.setdefault((min(11,max(0,int((q[3]-a*CS)/CELL))),min(11,max(0,int((q[11]-b*CS)/CELL))),T.index(t)),[]).append(q)
        R=[[*key,len(q)] for key,q in run.items()]; F=np.array([x for q in run.values() for x in q],np.float32)
        pack(f"{D}h_{a}_{b}.bin",{"r":R,"la":LA},dict(ki=k.i[keep].astype(np.int32),hv=np.array(A.v,np.float32),hn=np.array(A.n,np.float32),hu=np.array(A.u,np.float32),hw=np.array(A.w,np.float32),hc=np.array(A.c,np.uint8),hi=np.array(A.i,np.int32),p=F))
        print(f"h_{a}_{b}",z,"Haeuser",len(A.i)//3,"Dreiecke",len(P),"Bauteile",os.path.getsize(f"{D}h_{a}_{b}.bin")//1024,"KB")
    json.dump([dict(p=H[i]["p"],hide=True) for i in S if i in gut],open(D+"haus.json","w")); print("Haeuser in 3D:",ges)
