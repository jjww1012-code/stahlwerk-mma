# pan.py: Kamera eines 360-Grad-Bildes an Ecken anpassen, Waende entzerren
import sys,math,json,os,numpy as np
from PIL import Image,ImageDraw
from scipy.optimize import least_squares
sd="/PROJEKT/werkstatt/strasse/sd/"; D="/PROJEKT/werkstatt/orte/d_arbeit/"
def bild(p): f=[x for x in os.listdir(sd) if x.startswith(p)][0]; return Image.open(sd+f).convert("RGB")
def fit(p0,obs,yaw=None):
    def r(q): return [ (((math.degrees(math.atan2(x-q[0],-(z-q[1])))-q[2]+180-px/2048*360)+180)%360-180) for x,z,px in obs]
    s=least_squares(r,[p0[0],p0[1],p0[2]],loss="soft_l1"); print("Kamera",s.x.round(2),"Rest Grad",np.round(s.fun if s.fun.ndim else [],2)); print([round(v,2) for v in r(s.x)]); return s.x
def ortho(p,q,P0,P1,x0,x1,y0,y1,out,ch=0,sc=60,hor=512):
    im=np.asarray(bild(p)); H,W=im.shape[:2]; P0=np.array(P0,float); d=np.array(P1,float)-P0; L=np.hypot(*d); d/=L
    X,Y=np.meshgrid(np.arange(x0,x1,1/sc),np.arange(y1,y0,-1/sc)); wx=P0[0]+d[0]*X-q[0]; wz=P0[1]+d[1]*X-q[1]; r=np.hypot(wx,wz)
    u=((np.degrees(np.arctan2(wx,-wz))-q[2]+180)%360)/360*W; v=hor-np.degrees(np.arctan2(Y-ch,r))/180*H
    o=Image.fromarray(im[np.clip(v.astype(int),0,H-1),np.clip(u.astype(int),0,W-1)]); g=ImageDraw.Draw(o)
    for k in range(math.ceil(x0),math.floor(x1)+1): g.line([((k-x0)*sc,0),((k-x0)*sc,o.height)],fill=(200,200,0) if k%5==0 else (110,110,30)); g.text(((k-x0)*sc+2,2),str(k),fill=(255,0,0))
    for k in range(math.ceil(y0),math.floor(y1)+1): g.line([(0,(y1-k)*sc),(o.width,(y1-k)*sc)],fill=(0,200,200) if k%5==0 else (30,110,110)); g.text((2,(y1-k)*sc+2),str(k),fill=(255,0,0))
    o.save(D+out); print(out,o.size,"L",round(float(L),2))
