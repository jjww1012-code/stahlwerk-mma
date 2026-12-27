from common import *
from human import *
z=np.load(SP+"/raw/mhbase.npz"); V=z["V"]; rv,I=z["rv"][:,0],z["I"]; F,G,VT=pickle.load(open(SP+"/raw/mhf.pkl","rb")); jp=z["jp"]; J={n:jp[i] for i,n in enumerate(NAMES)}
_,_,_,_,rig,w=base(); ss=lambda a,b,x:(lambda t:t*t*(3-2*t))(np.clip((x-a)/(b-a),0,1)); W=lambda *n:sum(w[:,NAMES.index(k)] for k in n)
T=rv[I].reshape(-1,3); N=np.zeros_like(V); n=np.cross(V[T[:,2]]-V[T[:,0]],V[T[:,1]]-V[T[:,0]])
for k in range(3): np.add.at(N,T[:,k],n)
N/=np.maximum(np.linalg.norm(N,axis=1,keepdims=True),1e-9); x,y,q=V.T; ax=np.abs(x)
if __name__=="__main__":
    for k in("hips","spine","chest","neck","head","uarmL","larmL","handL","f21L","f51L","f11L","ulegL","llegL","footL","toeL"): print(k,J[k].round(3))
    th=np.degrees(np.arctan2(ax,q-.025)); hd=ss(.3,.6,W("head")+W("neck")*.8)
    hl=np.interp(th,[0,18,36,55,72,84,96,112,130,150,180],[.797,.800,.806,.788,.752,.742,.772,.752,.705,.672,.664])
    ear=ss(.0765,.0795,ax)*ss(.676,.684,y)*ss(.806,.80,y)*ss(-.005,.006,q)*ss(.075,.065,q)
    scalp=ss(-.007,.007,y-hl)*hd*(1-ear)
    lip=ss(.034,.030,ax)*ss(.6525,.6545,y)*ss(.6735,.6715,y-.0*ax)*ss(.10,.12,q)
    top=np.interp(th,[0,12,20,30,45,60,74,86,95],[.6505,.6515,.659,.668,.681,.700,.745,.745,.60]); lowb=np.interp(th,[0,30,60,80,95],[.590,.592,.612,.640,.66])
    bd=ss(.006,-.006,y-top)*ss(-.010,.006,y-lowb)*ss(86,76,th)*hd*(1-lip)*(1-ear)*ss(.0,.03,q)
    chin=bd*ss(30,20,th); jaw=bd*ss(18,30,th)
    mus=ss(.670,.6725,y-.22*np.maximum(ax-.018,0)*-1)*ss(.6885,.683,y+.35*np.maximum(ax-.012,0))*ss(.040,.033,ax)*ss(.11,.13,q)*hd*(1-lip*.8)
    side=ss(-.006,.006,y-.690)*ss(.760,.745,y)*ss(48,55,th)*ss(74,68,th)*hd*(1-ear)
    # Shorts
    a,b=J["ulegL"],J["llegL"]; d=(b-a)/np.linalg.norm(b-a); m=V.copy(); m[:,0]=ax; t=((m-a)@d)/np.linalg.norm(b-a)
    lw=W("ulegL","ulegR","llegL","llegR"); tor=W("hips","spine","chest"); ywa=J["hips"][1]+.125
    body=(W(*[k for k in NAMES if k[0]=="f" and not k.startswith("foot")],"handL","handR","larmL","larmR","uarmL","uarmR")<.05); sh=np.where(body&(y<ywa)&(t<1.0),1.,0.); prof=np.interp(t,[-.6,-.15,.2,.6,1.],[.0045,.007,.015,.026,.032])
    shorts=np.where(sh>0,prof,0)*1.0; short_v=sh>0
    # Handschuhe
    gl=np.zeros(len(V)); gv=np.zeros(len(V),bool)
    for s in "LR":
        h,f2,f5,f1=J["hand"+s],J["f21"+s],J["f51"+s],J["f11"+s]; mid=(f2+f5)/2; ld=(mid-h)/np.linalg.norm(mid-h); sp=f2-f5; nr=np.cross(ld,sp); nr/=np.linalg.norm(nr)
        if nr@( (f1+J["f12"+s])/2-(h+f2)/2)>0: nr=-nr    # Daumen liegt auf der Handflaechenseite
        u=(V-h)@ld/np.linalg.norm(mid-h); own=W(*[k for k in NAMES if k.endswith(s) and (k[0]=="f" and not k.startswith("foot") or k.startswith("hand") or k.startswith("larm"))])>.5
        th_=W(*[f"f1{j}{s}" for j in(1,2,3)]); fg=(own&(u>-.95)&(u<1.75)&(th_<.45)); back=np.clip(N@nr,0,1); pad=ss(.55,.85,u)*ss(1.42,1.2,u)*back
        gl=np.where(fg,.0035+.012*pad+.004*ss(-.1,.3,u)*back,gl); gv|=fg
        print(s,"glove verts",fg.sum(),"nr",nr.round(2))
    def faces(v,mode=all): 
        k=v[T].all(1); return I.reshape(-1,3)[k].reshape(-1).astype(np.int32)
    any_=lambda v:I.reshape(-1,3)[v[T].any(1)].reshape(-1).astype(np.int32)
    beard=np.maximum(np.maximum(chin,jaw),np.maximum(mus,side))
    headv=(W("head")+W("neck")*1.0>.55)&(y>J["neck"][1]-.0)
    M=np.stack([scalp,chin,jaw,mus,side,ear,lip,np.zeros(len(V))],1).astype(np.float32)
    secs=dict(m=(M*255).astype(np.uint8),so=shorts.astype(np.float32),go=gl.astype(np.float32),n=N.astype(np.float32),fs=faces(short_v),fg=faces(gv),fh=any_(scalp>.03),fb=any_(beard>.03),nohead=I.reshape(-1,3)[~headv[T].any(1)].reshape(-1).astype(np.int32))
    for k,v in secs.items(): print(k,v.shape)
    pack(OUT+"/data/human/masks.bin",{},secs)
    # Kontrollbild: Kopf von vorn/seite
    from PIL import Image,ImageDraw
    im=Image.new("RGB",(1500,1000),(30,30,30)); dr=ImageDraw.Draw(im)
    def draw(vx,ox,oy,sc,yc,sel):
        C=V[T].mean(1); dep=C@np.cross(vx,(0,1,0)) if True else 0
        for k in np.argsort(dep):
            f=T[k]
            if not sel[f].all(): continue
            nn=N[f].mean(0); 
            if nn@np.cross(vx,(0,1,0))<0: continue
            c=np.array([200,160,130.])*(.4+.6*max(0,nn@np.array([.3,.5,.8]))); mm=M[f].mean(0); c=c*(1-mm[0]*.8)+np.array([20,20,60])*mm[0]*.8
            for j,cc in((1,(255,0,0)),(2,(0,200,0)),(3,(0,80,255)),(4,(255,200,0)),(5,(255,0,255)),(6,(120,0,0))): c=c*(1-mm[j]*.8)+np.array(cc)*mm[j]*.8
            if gv[f].all(): c=np.array([200,30,30.])*(.4+.6*max(0,nn[1]*.5+.5))*(1+gl[f].mean()*30)
            if short_v[f].all(): c=np.array([40,60,200.])*(.5+.5*max(0,nn[2]))
            p=V[f]; dr.polygon([(ox+(q_@vx)*sc,oy-(q_[1]-yc)*sc) for q_ in p],fill=tuple(int(min(255,a)) for a in c))
    h=y>.55; draw(np.array([1.,0,0]),260,250,1700,.71,h); draw(np.array([0,0,-1.]),760,250,1700,.71,h); draw(np.array([-1.,0,0]),1240,250,1700,.71,h)
    full=np.ones(len(V),bool); draw(np.array([1.,0,0]),300,760,280,0,full); draw(np.array([0,0,-1.]),700,760,280,0,full); draw(np.array([-1.,0,0]),1150,760,280,0,full); im.save(SP+"/mask.png")
