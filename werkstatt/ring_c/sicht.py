# perspektivische Ansicht der Originale mit Hausumriss: sicht.py id[,id] 
import sys,os,math,json
S="/PROJEKT/werkstatt/"; os.chdir(S+"strasse"); sys.path.insert(0,S+"strasse")
import gerade as g, numpy as np
from PIL import Image,ImageDraw
def sicht(i,k,W=620,H=470,umriss=True):
    m=g.M[i]; q=g.Z[i][k]; sc,pid,cx,cz,az,fov,di=q[:7]; im=np.asarray(Image.open(f"sd/{pid}.jpg").convert("RGB")); h,w=im.shape[:2]
    P=[]
    for s in m["seg"]:
        for (x,z) in ((s[0],s[1]),(s[2],s[3])): P.append((x,z))
    wi=lambda x,z:(math.degrees(math.atan2(x-cx,-(z-cz)))-az+180)%360-180
    ang=[wi(*p) for p in P]; mx=sum(p[0] for p in P)/len(P); mz=sum(p[1] for p in P)/len(P)
    if fov<300: o=Image.fromarray(im); z=min(W/w,H/h); o=o.resize((int(w*z),int(h*z))); f=(max(w,h))/2/math.tan(math.radians(fov/2))*z; W,H=o.size; c0=0; hor=H/2
    else:
        c0=wi(mx,mz); f=W/2/math.tan(math.radians(48)); hor=H*.72; X,Y=np.meshgrid(np.arange(W)-W/2,hor-np.arange(H)); ya=(np.degrees(np.arctan2(X,f))+c0+180)%360-180; el=np.degrees(np.arctan2(Y,np.hypot(X,f)))
        o=Image.fromarray(im[np.clip((.5-el/180)*h,0,h-1).astype(int),np.clip((ya/fov+.5)*w,0,w-1).astype(int)])
    D=ImageDraw.Draw(o)
    if umriss:
        for s in m["seg"]:
            R=[]
            for (x,z,y) in ((s[0],s[1],0),(s[2],s[3],0),(s[2],s[3],m["H"]),(s[0],s[1],m["H"])):
                a=math.radians((wi(x,z)-c0+180)%360-180); hd=math.hypot(x-cx,z-cz)
                if abs(a)>1.4: R=[]; break
                R.append((W/2+f*math.tan(a),hor-f*(y-2.1)/(hd*math.cos(a))))
            if R: D.line(R+[R[0]],fill=(255,0,0),width=2)
    D.text((4,4),f"{i} k{k} d{di:.0f} fov{fov:.0f}",fill=(255,0,0),font=g.F); return o
if __name__=="__main__":
    ids=[int(x) for x in sys.argv[1].split(",")]; T=[]
    for i in ids:
        for k in range(min(3,len(g.Z[i]))):
            if os.path.exists(f"sd/{g.Z[i][k][1]}.jpg"): T.append(sicht(i,k))
    n=3; o=Image.new("RGB",(n*625,((len(T)+n-1)//n)*475)); [o.paste(t,((j%n)*625,j//n*475)) for j,t in enumerate(T)]; o.save(S+"ring_c/s.jpg",quality=85); print(len(T),o.size)
