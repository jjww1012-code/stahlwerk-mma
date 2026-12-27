# Michaelstunnel neu: runde Roehre mit Fliesen, Lichtband, Gehwegen, Notausgaengen, SOS-Kaesten, Lueftern.  Nach bruecken_neu.py laufen lassen, wiederholbar.
import sys,os,shutil,math,numpy as np; sys.path.insert(0,"tools")
from bruecken import pack as rd; from common import pack as wr
from geh import H
src=open("bruecken_neu.py").read(); i=src.index("class M:"); j=src.index("AS,BE,GW"); exec(src[i:j]); i=src.index("def norm(q)"); j=src.index("# ---",i); exec(src[i:j])
D="../stahlwerk/data/bb/"; A="alt2/tunnel_alt/"; os.makedirs(A,exist_ok=True)
IDS=[23728286,799030845,23729682,199800841,199800843]; W={}
for f in("n_-2_-2","n_-1_1","n_0_1","n_1_1","n_-1_0","n_-1_-1"):
    m,g=rd(D+f+".bin")
    for w in m["g"]:
        if w["i"] in IDS: W[w["i"]]=np.array(w["p"],float).reshape(-1,3)
q=np.concatenate([W[k][(0 if n==0 else 1):] for n,k in enumerate(IDS)]); q=dicht(q,3.)
ys=np.convolve(np.pad(q[:,1],7,mode="edge"),np.ones(15)/15,"valid"); ys[0]=q[0,1]; ys[-1]=q[-1,1]
for t in range(1,8): k=t/8; ys[t]=ys[t]*k+q[t,1]*(1-k); ys[-1-t]=ys[-1-t]*k+q[-1-t,1]*(1-k)
q[:,1]=ys; d,n=norm(q); s=np.r_[0,np.cumsum(np.hypot(*np.diff(q[:,[0,2]],axis=0).T))]; print("Laenge",round(s[-1]),"Punkte",len(q))
a,sp,b=5.08,3.15,2.28
P=lambda i,x,y: np.array([q[i,0]+n[i,0]*x,q[i,1]+y,q[i,2]+n[i,1]*x])
FL,BE,OR,GR,DK=(.86,.85,.78),(.50,.49,.47),(.95,.42,.05),(.05,.62,.25),(.22,.23,.24)
tile=lambda p:(math.floor(p[0]/512),math.floor(p[2]/512))
N={}
bog=[(a*math.cos(t),sp+b*math.sin(t)) for t in np.linspace(math.pi,0,15)]
for i in range(len(q)-1):
    m=N.setdefault(tile((q[i]+q[i+1])/2),M()); S=(s[i],s[i+1]); L=lambda x,y:(P(i,x,y),P(i+1,x,y))
    def st(x0,y0,x1,y1,col,k,u0,u1,w2=(0,0)):
        p,r=L(x0,y0); o,e=L(x1,y1); m.quad(p,o,e,r,col,k,[(u0,S[0]),(u1,S[0]),(u1,S[1]),(u0,S[1])],w2)
    st(-3.95,.03,3.95,.03,(.3,.3,.31),1,0,7.9,(7.9,1))
    for z in(-1,1):
        st(z*3.95,.03,z*3.95,.19,BE,2,0,.16); st(z*3.95,.19,z*a,.19,BE,5,0,1.1); st(z*a,.0,z*a,sp,FL,9,0,sp)
        st(z*(a-.12),2.62,z*(a-.12),2.74,DK,2,0,.12); st(z*(a-.12),2.62,z*a,2.62,DK,2,0,.12)
    for k in range(14): st(*bog[k],*bog[k+1],BE,10,bog[k][0],bog[k+1][0])
for e_,r_ in((0,-1),(len(q)-1,1)): # Fahrbahn bis vor das Portal, dort ist der Gelaendeboden ausgeschnitten
    m=N.setdefault(tile(q[e_]+np.array([d[e_,0],0,d[e_,1]])*r_*1.),M()); v_=np.array([d[e_,0],0,d[e_,1]])*r_
    for t0,t1 in((0.,1.4),(1.4,2.9)):
        pt=lambda x,t:np.array([*(q[e_]+v_*t+np.array([n[e_,0],0,n[e_,1]])*x)])+np.array([0,.03 if t==0 else max(.03,H(*(q[e_]+v_*t)[[0,2]])-q[e_,1]+.015)*(t/2.9 if t<2.9 else 1.)+(.03*(1-t/2.9)),0])
        m.quad(pt(-5.7,t0),pt(5.7,t0),pt(5.7,t1),pt(-5.7,t1),(.3,.3,.31),1,[(0,t0),(11.4,t0),(11.4,t1),(0,t1)],(11.4,0))
def kasten(i,x,y,hx,hy,hz,col,k):
    p=P(i,x,y); N.setdefault(tile(p),M()).box(p,(n[i,0],0,n[i,1]),(d[i,0],0,d[i,1]),hx,hy,hz,col,k)
for i in range(3,len(q)-3):
    if i%4==0:
        for z in(-1,1): kasten(i,z*4.02,.215,.04,.02,.09,(1.,.85,.35) if z>0 else (1.,1.,1.),11)
    if i%20==10:
        z=1 if (i//20)%2 else -1; kasten(i,z*(a-.10),1.15,.10,.75,.45,OR,2); kasten(i,z*(a-.22),1.55,.02,.16,.36,(1.,1.,1.),11); kasten(i,z*(a-.22),.95,.02,.22,.30,(.75,.05,.04),2)
    if i%33==16: # Notausgang: Tuer, Rahmen, gruenes Leuchtschild
        for z in(-1,1): kasten(i,z*(a-.03),1.25,.05,1.06,.56,(.10,.42,.22),2); kasten(i,z*(a-.02),1.30,.05,1.18,.68,(.9,.9,.88),2); kasten(i,z*(a-.10),1.20,.03,.05,.40,(.8,.8,.8),2); kasten(i,z*(a-.35),2.95,.30,.17,.04,GR,11)
    if i%50==25: # Strahlluefter paarweise unter dem Scheitel
        for z in(-1.15,1.15):
            m=N.setdefault(tile(q[i]),M()); T=np.linspace(0,2*math.pi,15); K=[(.36*math.cos(t),.36*math.sin(t)) for t in T]; X=np.array([n[i,0],0,n[i,1]]); Z=np.array([d[i,0],0,d[i,1]]); c=P(i,z,4.72); Yv=np.array([0,1.,0])
            for k in range(14):
                e,f=K[k],K[k+1]; pt=lambda u,h,r=1.:c+X*u[0]*r+Yv*u[1]*r+Z*h
                m.quad(pt(e,-1.5),pt(f,-1.5),pt(f,1.5),pt(e,1.5),(.62,.64,.66),2,[(0,0),(.1,0),(.1,3),(0,3)])
                for h in(-1.5,1.5): m.quad(pt(e,h),pt(f,h),pt(f,h*.8,.82),pt(e,h*.8,.82),(.3,.31,.33),2,[(0,0)]*4); m.quad(pt(e,h*.8,.82),pt(f,h*.8,.82),c+Z*h*.8,c+Z*h*.8,(.06,.06,.07),2,[(0,0)]*4)
            kasten(i,z,5.16,.04,.12,1.1,DK,2)
# Suedeinfahrt: Boden der Einfahrt ebnen, Stuetzmauern aus Sandstein
f="m_1_1"; 
if not os.path.exists(A+f+".bin"): shutil.copy2(D+f+".bin",A+f+".bin")
m0,g0=rd(A+f+".bin"); h=np.frombuffer(g0("h"),"f4").reshape(129,129).copy(); e=q[-1]; aus=np.array([.7374,.6755]); qu=np.array([-aus[1],aus[0]]); hm=lambda t:min(H(e[0]+aus[0]*t+qu[0]*o,e[2]+aus[1]*t+qu[1]*o) for o in(-1,0,1))
import geh; geh.C[(1,1)]=np.frombuffer(g0("h"),"f4").reshape(129,129); mitte={t:hm(max(t,.5)) for t in np.arange(-6,64,1.)}
rand={(t,z):H(e[0]+aus[0]*t+qu[0]*z*10.5,e[2]+aus[1]*t+qu[1]*z*10.5) for t in range(0,58,2) for z in(-1,1)}
for jj in range(129):
    for ii in range(129):
        v=np.array([512+ii*4-e[0],512+jj*4-e[2]]); t=v@aus; o=v@qu
        if -4<t<56 and abs(o)<8.9: 
            zi=mitte[float(round(t))]; k=min(1,max(0,(56-t)/10)); h[jj,ii]=h[jj,ii]*(1-k)+min(h[jj,ii],zi)*k
wr(D+f+".bin",{k:x for k,x in m0.items() if k!="_s"},{k:(h if k=="h" else np.frombuffer(g0(k),"u1")) for k in m0["_s"]})
for z in(-1,1):
    for t in range(0,54,2):
        u0,u1=mitte[float(t)],rand[(t,z)]
        if u1-u0>.45:
            c=np.array([e[0]+aus[0]*(t+1)+qu[0]*z*5.75,0,e[2]+aus[1]*(t+1)+qu[1]*z*5.75]); mm=N.setdefault(tile(c),M()); y0,y1=u0-.6,u1+.25; c[1]=(y0+y1)/2; mm.box(c,(qu[0],0,qu[1]),(aus[0],0,aus[1]),.2,(y1-y0)/2,1.0,(.66,.52,.44),7); A_=lambda tt,o,y:np.array([e[0]+aus[0]*tt+qu[0]*z*o,y,e[2]+aus[1]*tt+qu[1]*z*o]); mm.quad(A_(t,5.8,y1-.12),A_(t,12.2,y1-.30),A_(t+2,12.2,y1-.30),A_(t+2,5.8,y1-.12),(.5,.49,.47),5,[(0,t),(6.4,t),(6.4,t+2),(0,t+2)]); c[1]=y1+.06; mm.box(c,(qu[0],0,qu[1]),(aus[0],0,aus[1]),.27,.07,1.0,(.72,.60,.52),7)
# einsetzen: altes Tunnelnetz raus, neues je Kachel dort, wo es liegt
from scipy.spatial import cKDTree
KT=cKDTree(q[:,[0,2]]); alle=set(N)|{(-2,-2),(1,1),(0,1)}; ges=0
for k in sorted(alle):
    f=f"n_{k[0]}_{k[1]}.bin"
    if not os.path.exists(D+f): print("fehlt",f); continue
    if not os.path.exists(A+f): shutil.copy2(D+f,A+f)
    me,g=rd(A+f); se={x:np.frombuffer(g(x),"u1") for x in me["_s"] if x not in("rv","rn","ru","rw","rc","ri")}
    v,nn,u,w=[np.frombuffer(g(x),"f4").reshape(-1,c) for x,c in(("rv",3),("rn",3),("ru",2),("rw",2))]; c=np.frombuffer(g("rc"),"u1").reshape(-1,4); ix=np.frombuffer(g("ri"),"i4").reshape(-1,3)
    if len(ix):
        ce=v[ix].mean(1); di,wo=KT.query(ce[:,[0,2]]); raus=(di<9.5)&(np.abs(ce[:,1]-q[wo,1]-2.5)<5.5)&np.isin(c[ix[:,0],3],(0,1,3,4)); raus&=~((wo==0)|(wo==len(q)-1))|np.isin(c[ix[:,0],3],(3,4)); ix=ix[~raus]; print(k,"alt raus",raus.sum())
    us=np.unique(ix); mp=np.full(len(v)+1,-1); mp[us]=np.arange(len(us)); m=N.get(k,M()); r=lambda x,t,z:np.array(x,t).reshape(-1,z)
    se.update(rv=np.vstack([v[us],r(m.v,"f4",3)]).astype("f4"),rn=np.vstack([nn[us],r(m.n,"f4",3)]).astype("f4"),ru=np.vstack([u[us],r(m.u,"f4",2)]).astype("f4"),rw=np.vstack([w[us],r(m.w,"f4",2)]).astype("f4"),rc=np.vstack([c[us],np.array(m.c,"u1").reshape(-1,4)]).astype("u1"),ri=np.r_[mp[ix].ravel(),np.array(m.i,int)+len(us)].astype("i4"))
    if len(se["rv"])==0: 
        for x in("rv","rn","ru","rw","rc","ri"): se.pop(x)
    wr(D+f,{x:y for x,y in me.items() if x!="_s"},se); ges+=len(m.i)//3
print("neue Dreiecke",ges,"Kacheln",len(alle))
