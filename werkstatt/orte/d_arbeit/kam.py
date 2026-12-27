# kam.py: normale Kamera (fov waagrecht 70) an Karten-Ecken anpassen, Waende entzerren
import math,os,numpy as np
from PIL import Image,ImageDraw
from scipy.optimize import least_squares
sd="/PROJEKT/werkstatt/strasse/sd/"; D="/PROJEKT/werkstatt/orte/d_arbeit/"
def bild(p): f=[x for x in os.listdir(sd) if x.startswith(p)][0]; return Image.open(sd+f).convert("RGB")
def proj(q,x,y,z,W,H,F):   # q: x,z,yaw,pitch(grad),h
    a=math.radians(q[2]); t=math.radians(q[3]); dx,dz,dy=x-q[0],z-q[1],y-q[4]
    r=dx*math.cos(a)+dz*math.sin(a); v=dx*math.sin(a)-dz*math.cos(a); d=v*math.cos(t)+dy*math.sin(t); u=-v*math.sin(t)+dy*math.cos(t)
    return W/2+F*r/d,H/2-F*u/d,d
def fit(p,p0,obs,pit=5,h=1.5,fov=70,sx=4,sp=2):   # obs: (x,z,px) oder (x,y,z,px,py)
    im=bild(p); W,H=im.size; F=max(W,H)/2/math.tan(math.radians(fov/2))
    def r(q):
        o=[(q[0]-p0[0])/sx*6,(q[1]-p0[1])/sx*6,(q[3]-pit)/sp*4,(q[4]-h)/.4*4]
        for e in obs:
            if len(e)==3: o.append(proj(q,e[0],q[4]+1,e[1],W,H,F)[0]-e[2])
            else: a=proj(q,e[0],e[1],e[2],W,H,F); o+=[a[0]-e[3],a[1]-e[4]]
        return o
    s=least_squares(r,[*p0,pit,h],loss="soft_l1",f_scale=8,x_scale=[1,1,1,1,.3]); print(p,"Kamera",s.x.round(2),"Rest px",np.round(r(s.x),1)); return s.x
def ortho(p,q,P0,P1,x0,x1,y0,y1,out,sc=60,fov=70):
    im=bild(p); W,H=im.size; F=max(W,H)/2/math.tan(math.radians(fov/2)); I=np.asarray(im); P0=np.array(P0,float); d=np.array(P1,float)-P0; L=np.hypot(*d); d/=L
    X,Y=np.meshgrid(np.arange(x0,x1,1/sc),np.arange(y1,y0,-1/sc)); a=math.radians(q[2]); t=math.radians(q[3]); dx=P0[0]+d[0]*X-q[0]; dz=P0[1]+d[1]*X-q[1]; dy=Y-q[4]
    r=dx*math.cos(a)+dz*math.sin(a); v=dx*math.sin(a)-dz*math.cos(a); D_=v*math.cos(t)+dy*math.sin(t); u=-v*math.sin(t)+dy*math.cos(t); D_=np.where(D_>.3,D_,1e9)
    px=(W/2+F*r/D_).astype(int); py=(H/2-F*u/D_).astype(int); ok=(px>=0)&(px<W)&(py>=0)&(py<H)&(D_<1e8); o=np.full(X.shape+(3,),25,np.uint8); o[ok]=I[py[ok],px[ok]]; o=Image.fromarray(o); g=ImageDraw.Draw(o)
    for k in range(math.ceil(x0),math.floor(x1)+1): g.line([((k-x0)*sc,0),((k-x0)*sc,o.height)],fill=(200,200,0) if k%5==0 else (130,130,40)); g.text(((k-x0)*sc+2,2),str(k),fill=(255,0,0))
    for k in range(math.ceil(y0),math.floor(y1)+1): g.line([(0,(y1-k)*sc),(o.width,(y1-k)*sc)],fill=(0,200,200) if k%5==0 else (40,130,130)); g.text((2,(y1-k)*sc+2),str(k),fill=(255,0,0))
    o.save(D+out,quality=88); print(out,o.size,"L",round(float(L),2))
