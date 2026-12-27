# baut alle Bruecken neu: liest die alten Decks aus den n_-Paketen (Sicherung alt2/bruecken_alt), schreibt neue Geometrie in "rv..ri"
# Oberflaechen (Kanal a): 1 Asphalt, 2 Beton, 5 Gehweg, 6 Gelaender (Stab-Muster), 7 Sandstein, 8 Holz; 3/4 = Tunnel, bleiben
import sys,os,glob,json,math,shutil,struct
import numpy as np
W=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,W+"/tools"); os.chdir(W)
import common as C
from bruecken import pack as rd
from shapely.geometry import Polygon,Point
BB=W+"/../stahlwerk/data/bb"; ALT=W+"/alt2/bruecken_alt"; os.makedirs(ALT,exist_ok=True); CS=512
def quelle(f): a=f"{ALT}/{f}"; return a if os.path.exists(a) else f"{BB}/{f}"
def sichern(f):
    if not os.path.exists(f"{ALT}/{f}"): shutil.copy2(f"{BB}/{f}",f"{ALT}/{f}")
_h={}
def kh(cx,cz):
    k=(cx,cz)
    if k not in _h:
        f=quelle(f"m_{cx}_{cz}.bin"); _h[k]=None
        if os.path.exists(f): m,g=rd(f); _h[k]=np.frombuffer(g("h"),"f4").reshape(129,129)
    return _h[k]
def grd(x,z):
    cx,cz=int(x//CS),int(z//CS); h=kh(cx,cz)
    if h is None: return -999.
    u,v=(x-cx*CS)/4,(z-cz*CS)/4; i,j=min(int(u),127),min(int(v),127); a,b=u-i,v-j
    # Dreiecke wie im Spiel sind nicht bekannt: unteres der beiden Diagonal-Ergebnisse waere Haarspalterei -> bilinear
    return float((h[j,i]*(1-a)+h[j,i+1]*a)*(1-b)+(h[j+1,i]*(1-a)+h[j+1,i+1]*a)*b)
class M:
    def __init__(s): s.v=[];s.n=[];s.u=[];s.w=[];s.c=[];s.i=[];s.k=0
    def quad(s,a,b,c,d,col,st,uv,w2=(0,0)):
        a,b,c,d=[np.asarray(q,float) for q in(a,b,c,d)]; n=np.cross(b-a,d-a); l=np.linalg.norm(n)
        if l<1e-9: n=np.cross(c-b,d-c); l=np.linalg.norm(n)
        if l<1e-9: return
        s.v+=[a,b,c,d]; s.n+=[n/l]*4; s.u+=uv; s.w+=[w2]*4; s.c+=[[int(q*255) for q in col]+[st]]*4; s.i+=[s.k,s.k+1,s.k+2,s.k,s.k+2,s.k+3]; s.k+=4
    def band(s,A,B,S,col,st,w2=(0,0),wd=None):   # Flaeche zwischen zwei Linien
        for i in range(len(A)-1):
            wa=np.linalg.norm(A[i]-B[i]) if wd is None else wd; s.quad(A[i],B[i],B[i+1],A[i+1],col,st,[(0,S[i]),(wa,S[i]),(wa,S[i+1]),(0,S[i+1])],w2)
    def box(s,c,x,z,hx,hy,hz,col,st):
        c=np.asarray(c,float); x=np.asarray(x,float)*hx; z=np.asarray(z,float)*hz; y=np.array([0,hy,0.])
        P=lambda a,b,d:c+x*a+y*b+z*d
        for q,u,v in(((P(-1,-1,1),P(1,-1,1),P(1,1,1),P(-1,1,1)),hx,hy),((P(1,-1,-1),P(-1,-1,-1),P(-1,1,-1),P(1,1,-1)),hx,hy),((P(1,-1,1),P(1,-1,-1),P(1,1,-1),P(1,1,1)),hz,hy),((P(-1,-1,-1),P(-1,-1,1),P(-1,1,1),P(-1,1,-1)),hz,hy),((P(-1,1,1),P(1,1,1),P(1,1,-1),P(-1,1,-1)),hx,hz)): s.quad(*q,col,st,[(0,0),(0,2*u),(2*v,2*u),(2*v,0)])
AS,BE,GW,GE,SA,HO=(.3,.3,.31),(.60,.59,.56),(.52,.51,.49),(.13,.16,.15),(.66,.52,.44),(.42,.30,.20)
def norm(q):
    d=np.gradient(q[:,[0,2]],axis=0); d/=np.maximum(np.hypot(d[:,0],d[:,1]),1e-6)[:,None]; return d,np.c_[-d[:,1],d[:,0]]
def dicht(q,st=1.):
    s=np.r_[0,np.cumsum(np.hypot(*np.diff(q[:,[0,2]],axis=0).T))]; n=max(2,int(math.ceil(s[-1]/st))+1); t=np.linspace(0,s[-1],n); return np.c_[[np.interp(t,s,q[:,k]) for k in range(3)]].T
# ---------------------------------------------------------------- einlesen
def lies():
    br=[]; wege=[]
    for f in sorted(os.path.basename(p) for p in glob.glob(BB+"/n_*.bin")):
        m,g=rd(quelle(f)); cx,cz=map(int,f[2:-4].split("_"))
        for w in m.get("g",[]): wege.append(dict(i=w["i"],q=np.array(w["p"],float).reshape(-1,3),w=w["w"],h=w["h"],l=int(w.get("l") or 0),t=w.get("t") or "",pv=w.get("pv")))
        if "rv" not in m["_s"]: continue
        v=np.frombuffer(g("rv"),"f4").reshape(-1,3); c=np.frombuffer(g("rc"),"u1").reshape(-1,4); u=np.frombuffer(g("ru"),"f4").reshape(-1,2)
        dk=np.where((c==(76,76,79,1)).all(1))[0]; cur=None
        for a in range(0,len(dk),4):
            k=dk[a:a+4]
            if len(k)<4: break
            A,B,B2,A2=v[k]; R=float(np.hypot(*(A-B)[[0,2]]))/2; p,p2=(A+B)/2,(A2+B2)/2
            if cur is None or u[k[0],1]<1e-4 or np.hypot(*(cur["q"][-1]-p)[[0,2]])>.4: cur=dict(f=f,R=R,q=[p]); br.append(cur)
            cur["q"].append(p2)
    for b in br: b["q"]=np.array(b["q"],float); b["q"][:,1]-=.03; b["R"]=round(b["R"],1)
    return br,wege
def art(br,wege):
    from collections import defaultdict
    G=defaultdict(list)
    for w in wege:
        for p in(w["q"][0],w["q"][-1]): G[(round(p[0]/2),round(p[2]/2))].append((w,p))
    def bei(p):
        o=[]; a,b=round(p[0]/2),round(p[2]/2)
        for i in(-1,0,1):
            for j in(-1,0,1): o+=[(w,q) for w,q in G.get((a+i,b+j),[]) if np.hypot(*(q-p)[[0,2]])<.7]
        return o
    for b in br:
        e0,e1=bei(b["q"][0]),bei(b["q"][-1]); ids={id(w):w for w,_ in e0 if w["l"]>0}; hit=[w for w,_ in e1 if id(w) in ids]
        b["h"],b["t"]=(hit[0]["h"],hit[0]["t"]) if hit else ("fuss" if b["R"]<1.7 else "service",""); b["ans"]=[[w for w,_ in e if w["l"]==0] for e in(e0,e1)]
# ---------------------------------------------------------------- bauen
FW={"residential","unclassified","tertiary","secondary","living_street","primary"}
GR={"motorway","motorway_link","trunk","trunk_link"}
def weiter(b,k,weit):   # Punkte jenseits des Endes k (0/1), der Anschlussstrasse nach
    q=b["q"]; e=q[0] if k==0 else q[-1]; d=(q[0]-q[1]) if k==0 else (q[-1]-q[-2]); d=d[[0,2]]; d=d/max(np.hypot(*d),1e-6); best=None
    for w in b["ans"][k]:
        p=w["q"]; p=p if np.hypot(*(p[0]-e)[[0,2]])<.7 else p[::-1]; x=(p[1]-p[0])[[0,2]]; x=x/max(np.hypot(*x),1e-6); c=float(x@d)
        if c>.5 and (best is None or c>best[0]): best=(c,p)
    if best is not None:
        p=dicht(best[1],1.)[1:]; s=np.cumsum(np.r_[np.hypot(*(p[0]-e)[[0,2]]),np.hypot(*np.diff(p[:,[0,2]],axis=0).T)]) if len(p)>1 else np.array([1.]); return p[s<=weit]
    n=int(min(weit,4)); return np.array([[e[0]+d[0]*i,grd(e[0]+d[0]*i,e[1+1]+d[1]*i),e[2]+d[1]*i] for i in range(1,n+1)])
HB=[]
def baue(m,b,alle,wege_unten):
    R=b["R"]; h=b["h"]; fuss=R<1.7 or h=="fuss"; q0=dicht(b["q"],1.); side=list(b.get("side",[1.55 if h in FW else .3 if not fuss else .12]*2)); offen=b.get("offen",[False,False])
    dq,nq=norm(q0); sq=np.r_[0,np.cumsum(np.hypot(*np.diff(q0[:,[0,2]],axis=0).T))]; hub_=np.array([max(grd(a[0]+n_[0]*o,a[2]+n_[1]*o) for o in(-R,0,R))+.10-a[1] for a,n_ in zip(q0,nq)]); hub_=np.where(hub_>4,0,hub_)
    if len(q0)>2: hub_[0]=min(hub_[0],0);hub_[-1]=min(hub_[-1],0); q0[:,1]+=np.maximum(0,np.max(hub_[None,:]-.09*np.abs(sq[:,None]-sq[None,:]),axis=1)); HB.append(float(hub_.max()))
    if fuss and len(q0)>3 and sq[-1]>3: # Stege: gerade Linie mit einem flachen Bogen statt Wellen
        u=sq/sq[-1]; lin=q0[0,1]+(q0[-1,1]-q0[0,1])*u; bg=4*u*(1-u); mi=(u>.15)&(u<.85); gd=np.array([max(grd(a[0]+n_[0]*o,a[2]+n_[1]*o) for o in(-R,0,R))+.10 for a,n_ in zip(q0,nq)]); nz=np.where(gd-lin>4,0,gd-lin); st_=max(0.,float(np.max(nz[mi]/bg[mi]))) if mi.any() else 0.
        if st_<=max(.10,.07*sq[-1]): q0[:,1]=lin+st_*bg
    ex=[]
    for k in(0,1):
        p=weiter(b,k,8.) if not b["naht"][k] else np.zeros((0,3)); e=q0[0] if k==0 else q0[-1]; keep=[]
        for j,x in enumerate(p):
            g=grd(x[0],x[2]); y=e[1]+(p[-1][1]-e[1])*(j+1)/len(p) if len(p) else e[1]; dd=(x-(keep[-1] if keep else e))[[0,2]]; dd=dd/max(np.hypot(*dd),1e-6); r=R+max(side)
            gs=min(grd(x[0]-dd[1]*o,x[2]+dd[0]*o) for o in(-r,-R,0,R,r)); keep.append(np.array([x[0],max(g,y),x[2]]))
            if gs>keep[-1][1]-.14: keep[-1][1]=g-.05; break
        else:
            if keep: keep[-1][1]=grd(keep[-1][0],keep[-1][2])-.05
        ex.append(np.array(keep).reshape(-1,3))
    n0=len(ex[0]); q=np.vstack([ex[0][::-1],q0,ex[1]]); n1=n0+len(q0); N=len(q); d,n=norm(q); S=np.r_[0,np.cumsum(np.hypot(*np.diff(q[:,[0,2]],axis=0).T))]
    P=lambda o,y:np.c_[q[:,0]+n[:,0]*o,q[:,1]+y,q[:,2]+n[:,1]*o]
    # Deck: n zeigt nach "links gedreht": P(-R) x P(R) -> Normale nach oben pruefen
    def flach(A,B,col,st,w2=(0,0),oben=True):
        nn=np.cross(B[0]-A[0],A[1]-A[0]); 
        if (nn[1]>0)!=oben: A,B=B,A
        m.band(A,B,S,col,st,w2)
    mk=1 if h in GR or h in("primary","secondary","tertiary") and R>=2.8 else 0
    flach(P(-R,.03),P(R,.03),HO if fuss and h in("track","path","fuss") else AS,8 if fuss and h!="cycleway" else 1,(2*R,mk))
    if b.get("nurdeck"): return
    Wl=[R+side[0],R+side[1]]   # a=-1, +1
    ks=.13 if side[0]>1 or side[1]>1 else .05; rampe=np.clip(np.minimum(np.arange(N)-0,N-1-np.arange(N))/1.5,0,1)*ks if n0 or n1<N else np.full(N,ks)
    def Q(o,y): r=P(o,0.); r[:,1]+=y; return r
    G=np.array([[grd(q[i,0]+n[i,0]*o,q[i,2]+n[i,1]*o) for o in(-Wl[0],0,Wl[1])] for i in range(N)]); G=np.where(G<-900,q[:,1:2],G); cl=q[:,1]-G.min(1)
    frei=[i for i in range(n0,n1) if q[i,1]-G[i].min()>1.0]; bot=np.empty((N,2)); bot[:,0]=np.minimum(G[:,0]-.6,q[:,1]-.45); bot[:,1]=np.minimum(G[:,2]-.6,q[:,1]-.45)
    bogen=False
    if frei:
        a,z=frei[0],frei[-1]; L=max(S[z]-S[a],.1); mc=float(np.max(cl[a:z+1])); bogen=not fuss and h not in GR and L<30 and mc<9
        if bogen: t=.42; hub=min(.62*max(mc-t,.2),.27*L,2.6)
        else: t=(.28 if L<14 else .5) if fuss else min(max(L/20,.55),1.7); hub=0
        for i in range(a,z+1):
            u=(S[i]-S[a])/L; y=q[i,1]-t-hub*(1-math.sqrt(max(0,1-(2*u-1)**2))); bot[i]=(y,y)
    stein=bogen; col,st=(SA,7) if stein else ((HO,8) if fuss and h in("track","path","fuss") and frei and (S[frei[-1]]-S[frei[0]])<16 else (BE,2))
    if frei:
        a,z=frei[0],frei[-1]; U0=Q(-Wl[0],0.);U1=Q(Wl[1],0.);U0[:,1]=bot[:,0];U1[:,1]=bot[:,1]; m.band(U0[a:z+1],U1[a:z+1],S[a:z+1],tuple(c*.8 for c in col),st)
        for i in(a,z):
            A0=U0[i].copy();A1=U1[i].copy();B0=A0.copy();B1=A1.copy();y=G[max(a,min(z,i))].min()-1.2;B0[1]=B1[1]=min(y,A0[1]-.05); w=np.linalg.norm(A0-A1); m.quad(A0,A1,B1,B0,tuple(c*.85 for c in col),st,[(0,0),(0,w),(A0[1]-B0[1],w),(A0[1]-B0[1],0)])
        L=S[z]-S[a]
        if not bogen and L>26:   # Pfeiler
            k=int(round(L/22)); 
            for j in range(1,k):
                i=int(np.argmin(abs(S-(S[a]+L*j/k)))); p=Point(q[i,0],q[i,2])
                if any(l.distance(p)<w_+1.6 for l,w_ in wege_unten(q[i],b)): continue
                y0=G[i].min()-1; y1=bot[i,0]+.05
                if y1-y0<1.5: continue
                m.box((q[i,0],(y0+y1)/2,q[i,2]),(d[i,0],0,d[i,1]),(n[i,0],0,n[i,1]),.45,(y1-y0)/2,(R+.2)*.8,BE,2)
    for a_,k in((-1,0),(1,1)):
        w=Wl[k]; x=a_*w
        if side[k]>1 or not fuss:
            flach(Q(a_*R,.03+0*rampe),Q(a_*R,.03+rampe),(.62,.61,.58),2); flach(Q(a_*R,.03+rampe),Q(x,.03+rampe),GW if side[k]>1 else BE,5 if side[k]>1 else 2,(side[k],0))
        elif fuss: flach(Q(a_*R,.03),Q(x,.03),col,st)
        T=Q(x,.03+rampe); U=Q(x,0.); U[:,1]=np.minimum(bot[:,k],T[:,1]-.05); wd=T[:,1]-U[:,1]
        for i in range(N-1):
            V=(T[i],U[i],U[i+1],T[i+1]) if a_>0 else (T[i+1],U[i+1],U[i],T[i]); uv=[(0,S[i]),(wd[i],S[i]),(wd[i+1],S[i+1]),(0,S[i+1])]; m.quad(*V,col,st,uv if a_>0 else uv[::-1])
        if offen[k]: continue
        # Gelaender nur wo es wirklich runtergeht, auf der Bruecke immer
        ab=[i for i in range(N) if n0<=i<n1 or T[i,1]-G[i][0 if k==0 else 2]>.7]; i0,i1=min(ab),max(ab)+1
        if i1-i0<2: continue
        sl=slice(i0,i1); so=.20 if not fuss else .06; hh=1.0; xi=a_*(w-.28) if not fuss else a_*(w-.10); xm=a_*(w-.14) if not fuss else a_*(w-.05)
        a,b_=Q(xi,.03+rampe)[sl],Q(xi,.03+rampe+so)[sl]; c=Q(x+a_*.05,.03+rampe+so)[sl]; e=Q(x+a_*.05,.03+rampe-.16)[sl]; s=S[sl]
        f=(lambda A,B,cc,ss:m.band(A,B,s,cc,ss)) if a_>0 else (lambda A,B,cc,ss:m.band(B,A,s,cc,ss)); sc,ss=(tuple(v*1.08 for v in SA),7) if stein else (col if fuss else BE,st if fuss else 2)
        f(b_,a,sc,ss); f(c,b_,sc,ss); f(e,c,sc,ss)
        r0,r1=Q(xm,.03+rampe+so)[sl],Q(xm,.03+rampe+so+hh)[sl]
        for i in range(len(s)-1): m.quad(r0[i],r0[i+1],r1[i+1],r1[i],HO if st==8 else GE,6,[(0,s[i]),(0,s[i+1]),(hh,s[i+1]),(hh,s[i])],(1 if st==8 else 0,0))
        g0,g1,g2,g3=[Q(xm+a_*o,.03+rampe+so+hh+y)[sl] for o,y in((-.045,0),(-.045,.06),(.045,.06),(.045,0))]
        for A,B in((g1,g0),(g2,g1),(g3,g2)): f(A,B,HO if st==8 else GE,8 if st==8 else 2)
        if stein:
            for i in(i0,i1-1): p=Q(xm,0.)[i]; y=q[i,1]+rampe[i]; m.box((p[0],y+.62,p[2]),(d[i,0],0,d[i,1]),(n[i,0],0,n[i,1]),.24,.72,.24,tuple(v*1.05 for v in SA),7); m.box((p[0],y+1.39,p[2]),(d[i,0],0,d[i,1]),(n[i,0],0,n[i,1]),.31,.06,.31,tuple(v*1.12 for v in SA),7)
def nachbarn(br):
    from shapely.geometry import LineString
    from shapely.strtree import STRtree
    L=[LineString(b["q"][:,[0,2]]) if len(b["q"])>1 else Point(b["q"][0][[0,2]]) for b in br]; T=STRtree(L); weg=0
    ends={}
    for i,b in enumerate(br):
        for k,p in((0,b["q"][0]),(1,b["q"][-1])): ends.setdefault((round(p[0],0),round(p[2],0)),[]).append(i)
    for i,b in enumerate(br):
        b["naht"]=[any(j!=i for a in(-1,0,1) for c in(-1,0,1) for j in ends.get((round(p[0],0)+a,round(p[2],0)+c),[]) if min(np.hypot(*(br[j]["q"][e]-p)[[0,2]]) for e in(0,-1))<.5) for p in(b["q"][0],b["q"][-1])]
        fu=b["R"]<1.7; b["side"]=[1.55 if b["h"] in FW else .3 if not fu else .12]*2; b["offen"]=[False,False]
    for i in sorted(range(len(br)),key=lambda i:-br[i]["R"]):
        b=br[i]
        if b.get("weg") or b["R"]<1.7: continue
        mi=L[i].interpolate(.5,normalized=True); mi=np.array([mi.x,mi.y]); d=b["q"][-1][[0,2]]-b["q"][0][[0,2]]; d/=max(np.hypot(*d),1e-6); n=np.array([-d[1],d[0]])
        for j in T.query(L[i].buffer(9)):
            o=br[j]
            if j==i or o.get("weg"): continue
            e=o["q"][-1][[0,2]]-o["q"][0][[0,2]]; e/=max(np.hypot(*e),1e-6)
            if abs(e@d)<.93: continue
            x=L[j].interpolate(L[j].project(Point(mi))); v=np.array([x.x,x.y])-mi
            if abs(v@d)>2.5: continue
            off=float(v@n); k=1 if off>0 else 0; lu=abs(off)-b["R"]-o["R"]
            if abs(o["q"][:,1].mean()-b["q"][:,1].mean())>1.2: continue
            if o["R"]<1.7:
                if lu<2.2: o["weg"]=True; weg+=1; b["side"][k]=max(b["side"][k],abs(off)+o["R"]+.25-b["R"])
            elif lu<3.4: b["side"][k]=max(.02,min(b["side"][k],lu/2)); b["offen"][k]=lu<2.6
    print("Fussstege in Strassenbruecken aufgenommen:",weg)
def main():
    from shapely.geometry import LineString
    from shapely.strtree import STRtree
    from collections import Counter,defaultdict
    br,wege=lies(); art(br,wege); print(len(br),"Bruecken",Counter(b["h"] for b in br).most_common(14)); nachbarn(br)
    U=[w for w in wege if w["l"]<=0 and len(w["q"])>1]; UL=[LineString(w["q"][:,[0,2]]) for w in U]; UT=STRtree(UL)
    def unten(p,b): return [(UL[j],U[j]["w"]) for j in UT.query(Point(p[0],p[2]).buffer(12))]
    neu=defaultdict(M)
    for b in br:
        neu[b["f"]]
        if b.get("weg"): continue
        mi=b["q"][len(b["q"])//2]; b["nurdeck"]=np.hypot(mi[0]-1262,mi[2]-1477)<9
        baue(neu[b["f"]],b,br,unten)
    ges=0
    for f,m in neu.items():
        sichern(f); me,g=rd(quelle(f)); idx=me["_s"]; se={k:np.frombuffer(g(k),"u1") for k in idx if k not in("rv","rn","ru","rw","rc","ri")}
        v,n,u,w=[np.frombuffer(g(k),"f4").reshape(-1,s) for k,s in(("rv",3),("rn",3),("ru",2),("rw",2))]; c=np.frombuffer(g("rc"),"u1").reshape(-1,4); ix=np.frombuffer(g("ri"),"i4").reshape(-1,3)
        alt=np.zeros(len(v),bool)
        for k in((76,76,79),(140,137,132),(153,147,140),(127,124,119)): alt|=(c[:,:3]==k).all(1)
        ix=ix[~alt[ix[:,0]]]; us=np.unique(ix); mp=np.full(len(v),-1); mp[us]=np.arange(len(us)); k0=len(us)
        V=np.array(m.v,"f4").reshape(-1,3)
        se.update(rv=np.vstack([v[us],V]).astype("f4"),rn=np.vstack([n[us],np.array(m.n,"f4").reshape(-1,3)]).astype("f4"),ru=np.vstack([u[us],np.array(m.u,"f4").reshape(-1,2)]).astype("f4"),rw=np.vstack([w[us],np.array(m.w,"f4").reshape(-1,2)]).astype("f4"),rc=np.vstack([c[us],np.array(m.c,"u1").reshape(-1,4)]).astype("u1"),ri=np.r_[mp[ix].ravel(),np.array(m.i,int)+k0].astype("i4"))
        me.pop("_s"); C.pack(f"{BB}/{f}",me,se); ges+=len(m.i)//3
    print("angehoben",sum(h>.1 for h in HB),max(HB)); print("Kacheln",len(neu),"Dreiecke",ges)
    # Bruecken, die als Gebaeude in der Karte liegen, herausnehmen
    for fn in("bld0","bld1","bld2","bld3"):
        for x in C.load(fn):
            if x["id"] not in(1462033575,1462033578,1374684233,382000750): continue
            po=Polygon(C.geom(x)).buffer(.4); x0,z0,x1,z1=po.bounds
            for k in {(int(a//CS),int(b//CS)) for a in(x0,x1) for b in(z0,z1)}:
                f=f"m_{k[0]}_{k[1]}.bin"; me,g=rd(quelle(f)); sichern(f); v=np.frombuffer(g("bv"),"f4").reshape(-1,3); ix=np.frombuffer(g("bi"),"i4").reshape(-1,3); s=np.array([po.contains(Point(p[0],p[2])) for p in v]) if len(v)<4e5 else None
                raus=s[ix].all(1); 
                if not raus.any(): continue
                se={q:np.frombuffer(g(q),"u1") for q in me["_s"]}; se["bi"]=ix[~raus].astype("i4"); me.pop("_s"); C.pack(f"{BB}/{f}",me,se); print("Gebaeude-Bruecke raus",x["id"],f,int(raus.sum()))
main()
