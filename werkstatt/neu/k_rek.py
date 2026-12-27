# k_rek.py NAME "foto:mitte:half:pit|ax,az,bx,bz|u,v,X,Y;u,v,X,Y;..|x0,x1,y0,y1[,vor]" ... : Wand a->b aus dem Rundbild entzerren; Lage und Kamerahoehe aus >=2 Punkten (u oder v = - : unbekannt)
from k_schau import *
from scipy.optimize import least_squares
def rek(a):
    K,Wd,Pk,R=a.split("|"); q=K.split(":"); f=[i for i in F if i.startswith(q[0])][0]; mi,ha,pi=map(float,q[1:4]); p,az=F[f]; ax,az_,bx,bz=map(float,Wd.split(",")); L=math.hypot(bx-ax,bz-az_); e=((bx-ax)/L,(bz-az_)/L)
    t=math.tan(math.radians(ha)); r=math.radians(pi); w,h=900,730; w_=lambda v:(v+180)%360-180; C=[]
    R=[float(v) for v in R.split(",")]; x0,x1,y0,y1=R[:4]; vo=R[4] if len(R)>4 else 0; nx,nz=-e[1]*vo,e[0]*vo; ax+=nx; az_+=nz   # vor = Ebene vor der Wand
    for s in Pk.split(";"):
        u,v,X,Y=s.split(","); v0=float(v) if v!="-" else 365.; uu=((float(u) if u!="-" else 450.)/w*2-1)*t; vv=(1-2*v0/h)*t*h/w; Y3=vv*math.cos(r)+math.sin(r); V=math.cos(r)-vv*math.sin(r)
        C.append((None if u=="-" else mi+math.degrees(math.atan2(uu,V)),None if v=="-" else math.degrees(math.atan2(Y3,math.hypot(uu,V))),float(X),float(Y)))
    def res(z):
        o=[z[0]/2.5,z[1]/2.5,z[2]/8,(z[3]-2.2)/1.2]
        for b,el,X,Y in C:
            dx,dz=ax+e[0]*X-p[0]-z[0],az_+e[1]*X-p[1]-z[1]
            if b is not None: o.append(w_(math.degrees(math.atan2(dx,-dz))-b-z[2])/.4)
            if el is not None: o.append((math.degrees(math.atan2(Y-z[3],math.hypot(dx,dz)))-el)/.4)
        return o
    s=least_squares(res,[0,0,0,2.2]).x; print(f[:5],"dx %.1f dz %.1f daz %.1f h %.2f"%tuple(s),"Rest Grad",[round(float(v)*.4,1) for v in res(s)[4:]])
    im=np.asarray(Image.open(Q+f"sd/{f}.jpg").convert("RGB")); ih,iw=im.shape[:2]; up=kipp(f); fw=np.array([0,0,1.]); fw=fw-up*(fw@up); fw/=np.linalg.norm(fw); ri=np.cross(up,fw)
    px=min(75,890/(x1-x0),760/(y1-y0)); W,H_=int((x1-x0)*px),int((y1-y0)*px); X,Y=np.meshgrid(np.linspace(x0,x1,W),np.linspace(y1,y0,H_)); dx=ax+e[0]*X-p[0]-s[0]; dz=az_+e[1]*X-p[1]-s[1]; g=np.arctan2(dx,-dz)-np.radians(az+s[2]); hd=np.hypot(dx,dz)
    D=(hd*np.sin(g))[...,None]*ri+(Y-s[3])[...,None]*up+(hd*np.cos(g))[...,None]*fw; D/=np.linalg.norm(D,axis=-1)[...,None]; pu=(np.arctan2(D[...,0],D[...,2])/2/np.pi+.5)*iw-.5; pv=(.5-np.arcsin(np.clip(D[...,1],-1,1))/np.pi)*ih-.5
    i,j=np.floor(pu).astype(int),np.clip(np.floor(pv).astype(int),0,ih-2); a_,b_=(pu-i)[...,None],(pv-j)[...,None]; g4=lambda jj,ii: im[jj,ii%iw].astype(float); o=(g4(j,i)*(1-a_)+g4(j,i+1)*a_)*(1-b_)+(g4(j+1,i)*(1-a_)+g4(j+1,i+1)*a_)*b_
    B=Image.fromarray(o.astype(np.uint8)); D=ImageDraw.Draw(B,"RGBA")
    for k in range(math.ceil(x0),int(x1)+1): D.line([((k-x0)*px,0),((k-x0)*px,H_)],fill=(255,255,0,80)); D.text(((k-x0)*px+2,H_-17),str(k),fill=(255,255,0),font=FT,stroke_width=2,stroke_fill=(0,0,0))
    for k in range(math.ceil(y0),int(y1)+1): D.line([(0,(y1-k)*px),(W,(y1-k)*px)],fill=(0,255,255,80)); D.text((2,(y1-k)*px-17),str(k),fill=(0,255,255),font=FT,stroke_width=2,stroke_fill=(0,0,0))
    for X in(0,L): D.line([((X-x0)*px,0),((X-x0)*px,H_)],fill=(255,0,0,150))
    return B
if __name__=="__main__":
    B=[rek(a) for a in sys.argv[2:]]; w,h=max(b.size[0] for b in B)+8,max(b.size[1] for b in B)+8; o=Image.new("RGB",(2*w if len(B)>1 else w,((len(B)+1)//2)*h)); [o.paste(b,(k%2*w,k//2*h)) for k,b in enumerate(B)]; o.save(Q+f"pruef/g_schau/{sys.argv[1]}.jpg",quality=88)
