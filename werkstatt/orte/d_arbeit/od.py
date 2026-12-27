# od.py id praefix x0 x1 y0 y1 [da pi dn dh] -> o_id_praefix.jpg ; Entzerrung mit korrigiertem Azimut
import sys,math,json
sys.path.insert(0,"/PROJEKT/werkstatt/orte/d_arbeit"); A=sys.argv[1:]; sys.argv=["x"]
import numpy as np, ueber as u
from PIL import Image,ImageDraw,ImageFont
FN=lambda s:ImageFont.truetype("/System/Library/Fonts/Helvetica.ttc",s)
def ortho(i,p,x0,x1,y0,y1,da=0,pi=0,dn=0,dh=0,px=None,B=1800):
    m=u.M[str(i)]; c=u.cam(p); im=np.asarray(Image.open(u.Q+"sd/"+c[0]+".jpg").convert("RGB")); h,w=im.shape[:2]
    px=px or min(B/(x1-x0),1500/(y1-y0)); X,Y=np.meshgrid(np.linspace(x0,x1,int((x1-x0)*px)),np.linspace(y1,y0,int((y1-y0)*px)))
    ex=np.zeros(X.shape); ez=ex.copy(); s0=0; S=m["seg"]
    for n,g in enumerate(S):
        L=math.hypot(g[2]-g[0],g[3]-g[1]); t=X-s0; k=((t>=0)|(n==0))&((t<L)|(n==len(S)-1)); ex[k]=(g[0]+(g[2]-g[0])/L*t)[k]; ez[k]=(g[1]+(g[3]-g[1])/L*t)[k]; s0+=L
    cx,cz=c[1]+m["nn"][0]*dn,c[2]+m["nn"][2]*dn; vx,vz=ex-cx,ez-cz; hd=np.hypot(vx,vz); yaw=(np.degrees(np.arctan2(vx,-vz))-c[3]-da+180)%360-180; vy=m["Y0"]+Y-(c[5]+dh)
    if c[4]>300: qx=(yaw/c[4]+.5)*w; qy=(.5-np.degrees(np.arctan2(vy,hd))/180)*h
    else:
        f=(w if w>=h else h)/2/math.tan(math.radians(c[4]/2)); r=np.radians(yaw); t=math.tan(math.radians(pi)); a=vy/hd; co=np.maximum(.05,np.cos(r)); qx=w/2+f*np.tan(np.clip(r,-1.4,1.4)); qy=h/2-f*(a-co*t)/(co+a*t)
    ok=(qx>=0)&(qx<w-2)&(qy>=0)&(qy<h-2)&((abs(yaw)<80)|(c[4]>300)); o=np.full(X.shape+(3,),25,np.uint8)
    x_,y_=np.floor(qx[ok]).astype(int),np.floor(qy[ok]).astype(int); fx,fy=(qx[ok]-x_)[:,None],(qy[ok]-y_)[:,None]; I=im.astype(np.float32)
    o[ok]=np.clip((I[y_,x_]*(1-fx)+I[y_,x_+1]*fx)*(1-fy)+(I[y_+1,x_]*(1-fx)+I[y_+1,x_+1]*fx)*fy,0,255); return Image.fromarray(o),px
def raster(im,x0,y1,px,st=1):
    D=ImageDraw.Draw(im,"RGBA"); W,H=im.size; f=FN(17)
    for v in range(math.ceil(x0/st),int((x0+W/px)/st)+1): X=(v*st-x0)*px; D.line([(X,0),(X,H)],fill=(255,255,0,75 if v%5 else 200)); D.text((X+2,H-19),f"{v*st:g}",fill=(255,255,0),font=f,stroke_width=2,stroke_fill=(0,0,0)); D.text((X+2,2),f"{v*st:g}",fill=(255,255,0),font=f,stroke_width=2,stroke_fill=(0,0,0))
    for v in range(math.ceil((y1-H/px)/st),int(y1/st)+1): Y=(y1-v*st)*px; D.line([(0,Y),(W,Y)],fill=(0,255,255,75 if v%5 else 200)); D.text((2,Y-18),f"{v*st:g}",fill=(0,255,255),font=f,stroke_width=2,stroke_fill=(0,0,0)); D.text((W-30,Y-18),f"{v*st:g}",fill=(0,255,255),font=f,stroke_width=2,stroke_fill=(0,0,0))
    return im
if __name__=="__main__":
    i=int(A[0]); p=A[1]; m=u.M[str(i)]; v=[float(a) for a in A[2:]]; x0,x1,y0,y1=v[:4] if len(v)>=4 else (-1,m["LF"]+1,-1,m["H"]+4)
    im,px=ortho(i,p,x0,x1,y0,y1,*v[4:8]); raster(im,x0,y1,px); im.save(f"{u.SP}orte/d_arbeit/o_{i}_{p}.jpg",quality=88); print(im.size,"LF",m["LF"],"H",m["H"],"seg",[round(math.hypot(g[2]-g[0],g[3]-g[1]),1) for g in m["seg"]])
