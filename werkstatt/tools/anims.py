from mocap import *
f_={}
def clip(c,a,b,yaw=None,peak=None,part=None,side=None,keepxz=0.0,upsample=1):
    k=(c,)
    if c not in f_: f_[c]=retarget(f"{C}{int(c.split('_')[0]):03d}/{c}.bvh")
    D=f_[c]; L=D["loc"][a:b].astype(float).copy(); h=D["hips"][a:b].astype(float).copy(); P={n:D["pos"][n][a:b] for n in D["pos"]}
    if peak is not None: v=P[part+side][peak-a]-P["hips"][peak-a]; th=math.atan2(v[0],v[2])
    else: v=D["g"]["hips"][(a+b)//2 if yaw=="mid" else a].apply([0,0,1]); th=math.atan2(v[0],v[2])
    if isinstance(yaw,(int,float)): th+=yaw
    q=R.from_euler("y",-th); L[:,0]=(q*R.from_quat(L[:,0])).as_quat()
    h0=h[0].copy(); xz=q.apply(h-np.array([h0[0],0,h0[2]])); lin=np.linspace(0,1,len(h))[:,None]*(xz[-1]-xz[0])
    o=xz-lin*(1-keepxz); o[:,1]=h[:,1]; o[:,[0,2]]-=o[:1,[0,2]] ; return L,o
def loopify(L,h,n):
    # crossfade last n frames into first
    T=len(L)-n; w=np.linspace(0,1,n)[:,None]
    o,g=L[:T].copy(),h[:T].copy()
    for b in range(L.shape[1]):
        for i in range(n): o[i,b]=slerp(L[T+i,b],L[i,b],w[i,0])
    g[:n]=h[T:T+n]*(1-w)+h[:n]*w; return o,g
def slerp(a,b,t):
    d=np.dot(a,b); b=b if d>=0 else -b; d=abs(d); 
    if d>.9995: r=a+(b-a)*t
    else: th=math.acos(d); r=(math.sin((1-t)*th)*a+math.sin(t*th)*b)/math.sin(th)
    return r/np.linalg.norm(r)
def cycle(c,a0,lo,hi):
    D=retarget(f"{C}{int(c.split('_')[0]):03d}/{c}.bvh"); f_[c]=D; best=None; L=D["loc"][:,1:]
    for a in range(a0,a0+12):
        for l in range(lo,hi):
            if a+l+2>=len(L): continue
            d=(1-np.abs((L[a:a+3]*L[a+l:a+l+3]).sum(-1))).mean()
            if best is None or d<best[0]: best=(d,a,l)
    return best
M_IX=[B22.index(n[:-1]+{"L":"R","R":"L"}[n[-1]]) if n[-1] in "LR" else i for i,n in enumerate(B22)]
def mirror(L,h): 
    q=L[:,M_IX].copy(); q[...,1]*=-1; q[...,2]*=-1; g=h.copy(); g[:,0]*=-1; return q,g
# ---- FK / IK helpers for authored poses
PAR=[B22.index(BM[n][1]) if BM[n][1] else -1 for n in B22]; RJ=np.array([JP[n] for n in B22])
def fk(l,h):
    G=[None]*22;P=[None]*22
    for i in range(22):
        q=R.from_quat(l[i])
        if PAR[i]<0: G[i]=q;P[i]=RJ[0]+h
        else: G[i]=G[PAR[i]]*q; P[i]=P[PAR[i]]+G[PAR[i]].apply(RJ[i]-RJ[PAR[i]])
    return G,P
def ik(l,h,chain,tgt,pole,end=None):
    """chain names (up,low,end); tgt model-space; pole direction model-space; end: global rot matrix align (dir) optional"""
    a,b,c=[B22.index(n) for n in chain]; G,P=fk(l,h); A=P[a]; l1=np.linalg.norm(RJ[b]-RJ[a]); l2=np.linalg.norm(RJ[c]-RJ[b])
    d=np.array(tgt,float)-A; D_=min(np.linalg.norm(d),(l1+l2)*.999); d/=np.linalg.norm(d); x=(l1*l1-l2*l2+D_*D_)/(2*D_); y=math.sqrt(max(0,l1*l1-x*x))
    p=np.array(pole,float); p-=d*(p@d); p/=np.linalg.norm(p); B=A+d*x+p*y; E=A+d*D_
    nrm=np.cross(B-A,E-B); r1,r2=RJ[b]-RJ[a],RJ[c]-RJ[b]; nr=np.cross(r1,r2)
    def fr(u,n):
        u=u/np.linalg.norm(u); n=n-u*(n@u); n/=np.linalg.norm(n); return np.stack([u,n,np.cross(u,n)],1)
    if np.linalg.norm(nr)<1e-4: nr=np.array([1.,0,0])
    Ga=R.from_matrix(fr(B-A,nrm)@fr(r1,nr).T); Gb=R.from_matrix(fr(E-B,nrm)@fr(r2,nr).T)
    l=l.copy(); l[a]=(G[PAR[a]].inv()*Ga).as_quat(); l[b]=(Ga.inv()*Gb).as_quat()
    if end is not None: l[c]=(Gb.inv()*end).as_quat()
    return l
I0=np.tile([0,0,0,1.],(22,1))
def setg(l,h,n,rot):
    i=B22.index(n); G,_=fk(l,h); l=l.copy(); l[i]=((G[PAR[i]].inv() if PAR[i]>=0 else R.identity())*rot).as_quat(); return l
E=lambda x=0,y=0,z=0:R.from_euler("yxz",[y,x,z],degrees=True)
def pose(hips=(0,0,0),hr=(0,0,0),sp=(0,0,0),ch=(0,0,0),hd=(0,0,0),hl=None,hrr=None,pl=(1,-1,-.3),pr=None,fl=None,fr=None,kl=(0.1,0,1),kr=(-.1,0,1),hrot=None,frot=None):
    h=np.array(hips,float); l=I0.copy(); l[0]=E(*hr).as_quat(); l[1]=E(*sp).as_quat(); l[2]=E(*ch).as_quat(); l[4]=E(*hd).as_quat()
    pr=pr or (-pl[0],pl[1],pl[2])
    if hl is not None: l=ik(l,h,("uarmL","larmL","handL"),hl,pl)
    if hrr is not None: l=ik(l,h,("uarmR","larmR","handR"),hrr,pr)
    if fl is not None: l=ik(l,h,("ulegL","llegL","footL"),fl,kl,E(*(frot or (0,0,0))))
    if fr is not None: l=ik(l,h,("ulegR","llegR","footR"),fr,kr,E(*(frot or (0,0,0))))
    return l,h
def seq(keys,fps=30):
    """[(t,(l,h))] -> frames smooth"""
    T_=int(keys[-1][0]*fps)+1; L=np.zeros((T_,22,4));H=np.zeros((T_,3))
    for f in range(T_):
        t=f/fps; k=max(0,min(len(keys)-2,sum(1 for q in keys if q[0]<=t)-1)); a,b=keys[k],keys[k+1]; u=min(1,max(0,(t-a[0])/(b[0]-a[0]))); u=u*u*(3-2*u)
        L[f]=[slerp(a[1][0][i],b[1][0][i],u) for i in range(22)]; H[f]=a[1][1]*(1-u)+b[1][1]*u
    return L,H
def main():
    X={}
    d,a,l=cycle("02_01",2,26,44); X["walk"]=(*loopify(*clip("02_01",a,a+l+4,"mid"),4),1); print("walk",d,a,l)
    d,a,l=cycle("09_01",0,16,28); X["run"]=(*loopify(*clip("09_01",a,min(a+l+3,37),"mid"),3),1); print("run",d,a,l)
    X["idle"]=(*loopify(*clip("111_28",0,95,"mid"),20),1)
    st=clip("13_17",0,52,None); X["stance"]=(*loopify(*st,14),1)
    X["cross"]=(*clip("13_17",47,76,peak=59,part="hand",side="R",keepxz=1),0,(59-47)/30)
    X["jab"]=(*clip("14_01",453,467,peak=460,part="hand",side="L",keepxz=1),0,7/30)
    X["hookR"]=(*clip("14_01",1110,1136,peak=1123,part="hand",side="R",keepxz=1),0,12/30)
    X["upperR"]=(*clip("17_10",526,560,peak=542,part="hand",side="R",keepxz=1),0,15/30)
    X["frontR"]=(*clip("135_04",82,110,peak=95,part="foot",side="R",keepxz=.6),0,13/30)
    X["roundR"]=(*clip("135_07",14,48,peak=31,part="foot",side="R",keepxz=.6),0,17/30)
    X["sideR"]=(*clip("135_11",71,106,peak=86,part="foot",side="R",keepxz=.6),0,15/30)
    X["roundL"]=(*clip("135_07",97,126,peak=111,part="foot",side="L",keepxz=.6),0,14/30)
    for a,b in(("hookR","hookL"),("upperR","upperL"),("frontR","frontL")): X[b]=(*mirror(X[a][0],X[a][1]),*X[a][2:])
    # low kick : roundhouse with leg slerped down
    s0=X["stance"][0][0]
    for a in "RL":
        L,h=X["round"+a][0].copy(),X["round"+a][1].copy(); i=B22.index("uleg"+a); n=len(L)
        for t in range(n):
            for b in(0,1): L[t,b]=slerp(L[t,b],s0[b],.45)
            L[t,i]=slerp(L[t,i],s0[i],.42)
        X["low"+a]=(L,h*np.array([1,1,1]),0,X["round"+a][3])
    X["getup"]=(*clip("139_18",0,None and 0 or 150,"mid"),0,0)
    # guard: stance + hands to face
    L,h=X["stance"][0].copy(),X["stance"][1].copy()
    for t in range(len(L)):
        G,P=fk(L[t],h[t]); H_=P[4]; f=G[2].apply([0,0,1]); s=G[2].apply([1,0,0]); s[1]=0;f[1]=0
        for sd,sg in(("L",1),("R",-1)): L[t]=ik(L[t],h[t],("uarm"+sd,"larm"+sd,"hand"+sd),H_+f*.17+s*sg*.085+np.array([0,.03,0]),np.array([0,-1,0])+s*sg*.25)
    X["guard"]=(L,h,1)
    gy=-.745
    F=dict(fl=(.12,gy,.0),fr=(-.12,gy,0))
    tk=lambda a,b,y,n:pose((0,-.005,0),(0,y*.4,0),ch=(0,y,0),hd=(n,-y*.6,0),hl=(.20,.10+a*.22,.20+a*.10),hrr=(-.22,-.02+b*.30,.12+b*.18),fl=F["fl"],fr=F["fr"],pl=(.5,-1,-.5))
    X["talk"]=(*seq([(0,tk(0,0,0,0)),(.5,tk(.7,.2,6,4)),(1.0,tk(.3,.6,-4,-3)),(1.6,tk(.6,.9,-8,3)),(2.2,tk(.1,.3,2,0)),(2.8,tk(0,0,0,0))]),1)
    lo=lambda y:pose((0,-.005,0),(0,y*.15,0),ch=(0,y*.3,0),hd=(0,y,0),hl=(.25,-.12,.06),hrr=(-.25,-.12,.06),fl=F["fl"],fr=F["fr"],pl=(.3,-.2,-1))
    X["look"]=(*seq([(0,lo(0)),(.8,lo(40)),(2,lo(38)),(3.2,lo(-42)),(4.4,lo(-38)),(5.4,lo(0))]),1)
    # sit / drive / ride
    X["sit"]=(*seq([(0,pose((0,-.36,-.05),(-4,0,0),hl=(.15,-.22,.35),hrr=(-.15,-.22,.35),fl=(.14,gy,.40),fr=(-.14,gy,.40))),(2,pose((0,-.36,-.05),(-3,0,0),ch=(2,0,0),hl=(.15,-.21,.35),hrr=(-.15,-.21,.35),fl=(.14,gy,.40),fr=(-.14,gy,.40))),(4,pose((0,-.36,-.05),(-4,0,0),hl=(.15,-.22,.35),hrr=(-.15,-.22,.35),fl=(.14,gy,.40),fr=(-.14,gy,.40)))]),1)
    p=pose((0,-.50,-.1),(-16,0,0),(6,0,0),(6,0,0),(6,0,0),hl=(.17,-.06,.42),hrr=(-.17,-.06,.42),fl=(.12,-.62,.62),fr=(-.12,-.62,.62),pl=(1,-1,0)); X["drive"]=(*seq([(0,p),(1,p)]),1)
    p=pose((0,-.18,-.12),(26,0,0),(12,0,0),(10,0,0),(-34,0,0),hl=(.33,.12,.52),hrr=(-.33,.12,.52),fl=(.20,-.56,-.10),fr=(-.20,-.56,-.10),pl=(1,-.4,-.4),frot=(15,0,0),kl=(.35,0,1),kr=(-.35,0,1)); X["ride"]=(*seq([(0,p),(1,p)]),1)
    p=pose((0,-.24,-.08),(-2,0,0),hl=(.24,.12,.42),hrr=(-.24,.12,.42),fl=(.13,-.62,.28),fr=(-.13,-.62,.28)); X["scooter"]=(*seq([(0,p),(1,p)]),1)
    p=pose((0,0,0),(8,0,0),hl=(.32,.95,.05),hrr=(-.32,.95,.05),fl=(.08,-.62,.35),fr=(-.08,-.62,.35),pl=(1,-.2,-.3)); X["para"]=(*seq([(0,p),(1,p)]),1)
    # cheer
    c=lambda y,z:pose((0,-.02+y,0),(-3,0,0),hl=(.30,.95+y*3,.10+z),hrr=(-.30,.95+y*3,.10-z),fl=F["fl"],fr=F["fr"],pl=(1,0,-.2)); X["cheer"]=(*seq([(0,c(0,.05)),(.3,c(.02,-.05)),(.6,c(0,.05)),(.9,c(.02,-.05)),(1.2,c(0,.05))]),1)
    # gym : pushup, squat, bench, jumprope, curl
    def pu(y): return pose((0,-.56+y*.55,-.55),(82,0,0),hd=(-30,0,0),hl=(.27,-.78,.02),hrr=(-.27,-.78,.02),fl=(.09,-.70,-1.28),fr=(-.09,-.70,-1.28),pl=(1,.3,-.6),frot=(70,0,0),kl=(0,-1,0),kr=(0,-1,0))
    X["pushup"]=(*seq([(0,pu(.42)),(.7,pu(0)),(1.4,pu(.42))]),1)
    def sq(d): return pose((0,-.42*d-.01,-.16*d),(38*d,0,0),hd=(-22*d,0,0),hl=(.26,.62-.55*d,-.06+.18*d),hrr=(-.26,.62-.55*d,-.06+.18*d),fl=(.17,gy,.03),fr=(-.17,gy,.03),pl=(.6,-1,-.6),kl=(.35,0,1),kr=(-.35,0,1))
    X["squat"]=(*seq([(0,sq(0)),(1,sq(1)),(2,sq(0))]),1)
    def be(u): return pose((0,-.30,0),(-90,0,0),hl=(.34,-.05+.42*u,-.42),hrr=(-.34,-.05+.42*u,-.42),fl=(.22,gy,.42),fr=(-.22,gy,.42),pl=(1,-.8,.1),kl=(.2,1,.4),kr=(-.2,1,.4))
    X["bench"]=(*seq([(0,be(1)),(.8,be(0)),(1.6,be(1))]),1)
    def jr(y,a): return pose((0,y,0),(3,0,0),hl=(.36,.06+.03*math.sin(a),.12+.04*math.cos(a)),hrr=(-.36,.06+.03*math.sin(a),.12+.04*math.cos(a)),fl=(.07,gy+y*1.0,0),fr=(-.07,gy+y*1.0,0),frot=(12,0,0),pl=(.5,-1,-.6))
    X["rope"]=(*seq([(0,jr(-.02,0)),(.13,jr(.08,1.57)),(.26,jr(.08,3.14)),(.40,jr(-.02,4.7)),(.46,jr(-.02,6.28))]),1)
    def cu(u): return pose((0,-.01,0),(0,0,0),hl=(.24,-.10+.42*u,.12+.18*math.sin(u*3.1)),hrr=(-.24,-.10+.42*(u),.12+.18*math.sin(u*3.1)),fl=F["fl"],fr=F["fr"],pl=(.3,-1,-.6))
    X["curl"]=(*seq([(0,cu(0)),(.8,cu(1)),(1.8,cu(0))]),1)
    # ground: lying on back (defence) , mount, takedown shot
    def ly(a): return pose((0,-.72,.0),(-88,0,0),hd=(16,0,0),hl=(.10,-.36+a,-.55),hrr=(-.10,-.36-a,-.55),fl=(.22,-.76,.62),fr=(-.22,-.76,.62),pl=(1,.4,.6),kl=(.3,1,0),kr=(-.3,1,0))
    X["down"]=(*seq([(0,ly(0)),(.8,ly(.03)),(1.6,ly(0))]),1)
    def mo(a): return pose((0,-.40,-.05),(22,0,0),hd=(8,0,0),hl=(.16,.18+a,.36),hrr=(-.16,.18-a,.36),fl=(.30,-.76,-.42),fr=(-.30,-.76,-.42),kl=(.3,-.4,1),kr=(-.3,-.4,1),frot=(80,0,0))
    X["mount"]=(*seq([(0,mo(0)),(.6,mo(.02)),(1.2,mo(0))]),1)
    def mp(sd,u):
        z=dict(hl=(.16,.20,.34),hrr=(-.16,.20,.34)); t=(0,-.42,.50); w=(.25 if sd=="L" else -.25,.42,.05); k="hl" if sd=="L" else "hrr"
        z[k]=t if u==2 else w if u==1 else z[k]; return pose((0,-.40,-.05),(22+(16 if u==2 else -6 if u==1 else 0),0,0),(0,(-14 if sd=="L" else 14)*(u==2)-(-14 if sd=="L" else 14)*(u==1),0),fl=(.30,-.76,-.42),fr=(-.30,-.76,-.42),kl=(.3,-.4,1),kr=(-.3,-.4,1),frot=(80,0,0),**z)
    for s in "LR": X["gnp"+s]=(*seq([(0,mp(s,0)),(.18,mp(s,1)),(.32,mp(s,2)),(.55,mp(s,0))]),0,.32)
    td=lambda u:pose((0,-.05-.42*u,.55*u),(10+45*u,0,0),hd=(-30*u,0,0),hl=(.28,-.1*u+.1,.35+.75*u),hrr=(-.28,-.1*u+.1,.35+.75*u),fl=(.14,gy,.15+.4*u),fr=(-.14,gy,-.25+.2*u),pl=(1,-.3,0))
    X["shoot"]=(*seq([(0,td(0)),(.28,td(1)),(.55,td(1)),(.9,td(.2))]),0,.30)
    v=lambda a:pose((0,0,0),(-4,0,0),hl=(.42,.92+a,.02),hrr=(-.42,.92-a,.02),fl=F["fl"],fr=F["fr"],pl=(1,-.2,-.2)); X["victory"]=(*seq([(0,v(0)),(.5,v(.04)),(1,v(0))]),1)
    eat=lambda u:pose((0,0,0),hd=(6*u,0,0),hl=(.24,-.10,.10),hrr=(-.05-.19*(1-u),.62*u-.1*(1-u),.18),fl=F["fl"],fr=F["fr"],pl=(.4,-1,-.4)); X["eat"]=(*seq([(0,eat(0)),(.5,eat(1)),(1.2,eat(1)),(1.7,eat(0))]),0,0)
    idx={};q=[];p=[];o=0
    for n,x in X.items(): 
        T_=len(x[0]); idx[n]=[o,T_,int(x[2]),round(float(x[3]) if len(x)>3 else 0,3)]; o+=T_; q.append(x[0]);p.append(x[1])
    Q=np.concatenate(q).astype(np.float32); pack(OUT+"/data/human/anims.bin",dict(clips=idx,bones=B22,fps=30),dict(q=Q,p=np.concatenate(p).astype(np.float32))); print(idx,o)
    it=[]
    for n,x in X.items():
        P=[fk(x[0][t],x[1][t])[1] for t in range(len(x[0]))]; G=[R.from_quat(x[0][t][0]) for t in range(len(x[0]))]
        class g_: pass
        it.append((n,dict(pos={b:np.array([v[i] for v in P])+0 for i,b in enumerate(B22)},g={"hips":[R.identity()]*len(P)}),0,len(P)))
    h=len(it)//2; sheet(it[:h],SP+"/raw/a1.png",8,110,150); sheet(it[h:],SP+"/raw/a2.png",8,110,150)
if __name__=="__main__": main()
