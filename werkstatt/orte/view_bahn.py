import sys; exec(open('/PROJEKT/werkstatt/orte/sim_bahn.py').read().split("if __name__=='__main__'")[0])
from PIL import Image
Z=np.load(SP0+'/_bahn.npz'); A=Z['A'].astype(np.float32);C=Z['C'];N=Z['N'];GL=Z['G']
gl=env['gl'];rt=env['rt'];nah=env['nah']
def terr(cx,cz,R):
    ex=[];ec=[]
    for x in range(int((cx-R)//4*4),int(cx+R),4):
        for z in range(int((cz-R)//4*4),int(cz+R),4):
            p=[(x,HOEHE(x,z+4),z+4),(x+4,HOEHE(x+4,z+4),z+4),(x+4,HOEHE(x+4,z),z),(x,HOEHE(x,z),z)]
            s=nah(x+2,z+2); g=gl(s); o=abs((x+2-g.x)*rt(s).x+(z+2-g.z)*rt(s).z)
            c=(.30,.40,.22) if (x//4+z//4)%2 else (.33,.43,.25); ex+=[[p[0],p[1],p[2]],[p[0],p[2],p[3]]]; ec+=[c,c]
            if 598<s<648 and o<7:
                for _ in range(2): ex.pop();ec.pop()
                for i in range(10):
                    for j in range(10):
                        X,Z=x+i*.4,z+j*.4; q=[(X,HOEHE(X,Z+.4),Z+.4),(X+.4,HOEHE(X+.4,Z+.4),Z+.4),(X+.4,HOEHE(X+.4,Z),Z),(X,HOEHE(X,Z),Z)]; mx=np.mean(q,0); weg=False
                        for s0,sg,py,w in ((606.5,1,None,.3),(640.0,-1,452.0,3.5)):
                            a0=gl(s0); uu=gl(640.0)-gl(606.5); L=math.hypot(uu.x,uu.z); ux,uz=uu.x/L*sg,uu.z/L*sg; dx,dz=mx[0]-a0.x,mx[2]-a0.z; al=dx*ux+dz*uz; bl=-dx*uz+dz*ux; y0=a0.y if py is None else py
                            if -2<al<24 and abs(bl)<2.5 and y0-w<mx[1]<y0+7.5: weg=True
                        if not weg: ex+=[[q[0],q[1],q[2]],[q[0],q[2],q[3]]]; ec+=[c,c]
    return np.array(ex,np.float32),np.array(ec)
def shot(cam,tgt,fov=60,W=900,Hh=600,R=110):
    e,c=terr(cam[0],cam[2],R); m=np.abs(A[:,0,[0,2]]-np.array([cam[0],cam[2]])).max(1)<R*1.5
    V=np.concatenate([A[m],e]);K0=np.concatenate([C[m],c]);nc=np.concatenate([N[m],np.zeros(len(e),bool)]);g=np.concatenate([GL[m],np.zeros(len(e),bool)])
    cam=np.array(cam,float);f=np.array(tgt,float)-cam;f/=np.linalg.norm(f);r=np.cross(f,[0,1,0]);r/=np.linalg.norm(r);u=np.cross(r,f)
    n=np.cross(V[:,1]-V[:,0],V[:,2]-V[:,0]); l=np.linalg.norm(n,axis=1)+1e-12; n=n/l[:,None]; fr=((cam-V[:,0])*n).sum(1)>0
    # nah abschneiden: Dreiecke, die die Bildebene schneiden, werden unterteilt
    ok=fr|nc; V=V[ok];K0=K0[ok];g=g[ok];fr=fr[ok];n=n[ok]
    for _ in range(3):
        z=(V-cam)@f; cr=(z.min(1)<.2)&(z.max(1)>.2); big=cr
        if not big.any(): break
        T=V[big]; a,b,cc=T[:,0],T[:,1],T[:,2]; ab,bc,ca=(a+b)/2,(b+cc)/2,(cc+a)/2
        S=np.concatenate([np.stack(q,1) for q in ((a,ab,ca),(ab,b,bc),(ca,bc,cc),(ab,bc,ca))]); V=np.concatenate([V[~big],S]);K0=np.concatenate([K0[~big]]+[K0[big]]*4);g=np.concatenate([g[~big]]+[g[big]]*4);fr=np.concatenate([fr[~big]]+[fr[big]]*4);n=np.concatenate([n[~big]]+[n[big]]*4)
    P=V-cam;x=P@r;y=P@u;z=P@f;ok=z.min(1)>.15;K=W/2/math.tan(math.radians(fov/2));sx=W/2+K*x/np.maximum(z,.1);sy=Hh/2-K*y/np.maximum(z,.1)
    ok&=(sx.max(1)>0)&(sx.min(1)<W)&(sy.max(1)>0)&(sy.min(1)<Hh)
    sun=np.array([-.55,.7,.45]);sun/=np.linalg.norm(sun);nn=np.where(fr[:,None],n,-n);sh=.45+.55*np.maximum(0,nn@sun)+.12*nn[:,0]
    I=np.zeros((Hh,W,3))+[.55,.72,.92];D=np.full((Hh,W),1e9);idx=np.nonzero(ok)[0];idx=np.concatenate([idx[~g[idx]],idx[g[idx]]])
    for i in idx:
        X=sx[i];Y=sy[i];x0=max(0,int(X.min()));x1=min(W-1,int(X.max())+1);y0=max(0,int(Y.min()));y1=min(Hh-1,int(Y.max())+1)
        if x1<x0 or y1<y0: continue
        d=(X[1]-X[0])*(Y[2]-Y[0])-(X[2]-X[0])*(Y[1]-Y[0])
        if abs(d)<1e-9: continue
        gx=np.arange(x0,x1+1)+.5;gy=(np.arange(y0,y1+1)+.5)[:,None]
        w1=((gx-X[0])*(Y[2]-Y[0])-(X[2]-X[0])*(gy-Y[0]))/d;w2=((X[1]-X[0])*(gy-Y[0])-(gx-X[0])*(Y[1]-Y[0]))/d;w0=1-w1-w2
        zz=1/np.maximum(w0/z[i,0]+w1/z[i,1]+w2/z[i,2],1e-9);D0=D[y0:y1+1,x0:x1+1];m=(w0>=0)&(w1>=0)&(w2>=0)&(zz<D0)
        if not m.any(): continue
        c=np.minimum(1,K0[i]*sh[i]);B=I[y0:y1+1,x0:x1+1]
        if g[i]: B[m]=B[m]*.65+c*.35
        else: B[m]=c;D0[m]=zz[m]
    return Image.fromarray((np.clip(I,0,1)*255).astype(np.uint8))
def sheet(fn,L,W=900,Hh=600):
    S=Image.new('RGB',(W*2,Hh*((len(L)+1)//2)))
    for i,a in enumerate(L): S.paste(shot(*a[:3],W=W,Hh=Hh,**(a[3] if len(a)>3 else {})),(i%2*W,i//2*Hh))
    S.save(SP0+'/'+fn)
tt=env['_tt']();bt=env['_bt']()
def L(t,x,y,z): return tuple((t*Vector3(x,y,z)).v)
def G_(s,o,y): p=env['at'](s,o,y); return tuple(p.v)
def go(k):
    if k=='a': sheet('v_bahn_a.jpg',[(L(tt,-40,2.2,12),L(tt,-14,4.5,1),60),(L(tt,-36,2,0),L(tt,-18,4.4,0),42),(L(tt,-17,1.7,.3),L(tt,-2,2.0,0),75),(L(tt,30,9,14),L(tt,-4,3,0),60)])
    if k=='b': sheet('v_bahn_b.jpg',[(L(bt,-22,-7,9),L(bt,8,0,0),62),(L(bt,14,4.5,34),L(bt,22,2,5),68),(L(bt,20.5,1.65,1.5) if 0 else L(bt,22.8,1.65,2.5),L(bt,6,-3.5,1),75),(L(bt,50,14,40),L(bt,26,3,0),60)])
    if k=='c': sheet('v_bahn_c.jpg',[(G_(500,1.5,3.4),G_(560,-2,1.5),62),(G_(585,-1.5,2.6),G_(612,0,2.2),60),(G_(935,1.5,2.6),G_(960,0,2.5),65),(G_(655,1.5,3.2),G_(634,0,2.4),60)])
    if k=='d': X=env['lager'](540.0,0); q=lambda *v:tuple((X*Vector3(*v)).v); sheet('v_bahn_d.jpg',[(q(-2.4,2.2,-11),q(0,1.6,-3),50),(q(-7,2.5,-5),q(0,1.6,0),62),(q(*(env['auge'](True).v)),q(0,2.0,40),78),(q(2.2,6,13),q(0,1.5,2),50)])
def go2(k):
    if k=='e': sheet('v_bahn_e.jpg',[(L(tt,-19,1.7,.0),L(tt,-6,2.4,1),80),(L(tt,-10,1.7,-2),L(tt,-20,2.5,2),80),(L(tt,-6,14,30),L(tt,-8,3,4),55),(L(tt,-20,12,-30),L(tt,-10,3,-3),55)])
    if k=='f': sheet('v_bahn_f.jpg',[(G_(588,-1.5,2.6),G_(612,0,2.6),60),(G_(655,1.5,3.2),G_(634,0,2.4),60),(G_(600,-9,16),G_(618,0,5),65),(G_(646,9,9),G_(630,0,4),65)])
    if k=='g': X=env['lager'](540.0,0); q=lambda *v:tuple((X*Vector3(*v)).v); X2=env['lager'](570.0,1); q2=lambda *v:tuple((X2*Vector3(*v)).v); sheet('v_bahn_g.jpg',[(q(-2.4,2.2,-11),q(0,1.6,-3),50),(q(*(env['auge'](True).v)),q(0,2.0,40),78),(q2(*(env['auge'](False).v)),q2(0,.5,-40),78),(L(bt,14.5,1.65,9),L(bt,22,1.2,1),80)])
    if k=='h': sheet('v_bahn_h.jpg',[(L(bt,16,1.65,-5),L(bt,19,1.3,10),80),(L(bt,1,_y0+2.4,2.4),L(bt,12,-.5,2),75),(L(bt,20,2,22),L(bt,20,2,8),70),(L(bt,60,30,45),L(bt,22,0,3),50)])
_y0=env['_br'](1.0)
for k in sys.argv[1:]: go(k); go2(k)
