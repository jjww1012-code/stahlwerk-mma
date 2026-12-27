# wd.py "name:x0,z0,x1,z1:H[:n]" ...  beliebige Wand (links->rechts von der Strasse) aus den besten Fotos entzerrt, mit Meterraster -> wd.jpg
from bl import *
import gerade as G
def ent(s,H,q,px):
    pid,cx,cz,az,fov=q; im=np.asarray(Image.open(f"sd/{pid}.jpg").convert("RGB")); h,w=im.shape[:2]; L=math.hypot(s[2]-s[0],s[3]-s[1]); x0,x1,y0,y1=-1.5,L+1.5,-1.5,H
    X,Y=np.meshgrid(np.linspace(x0,x1,int((x1-x0)*px)),np.linspace(y1,y0,int((y1-y0)*px))); ex=s[0]+(s[2]-s[0])/L*X; ez=s[1]+(s[3]-s[1])/L*X
    vx,vz=ex-cx,ez-cz; hd=np.hypot(vx,vz); yaw=(np.degrees(np.arctan2(vx,-vz))-az+180)%360-180; vy=Y-2.1
    if fov>300: px_=(yaw/fov+.5)*w; py=(.5-np.degrees(np.arctan2(vy,hd))/180)*h
    else: f=w/2/math.tan(math.radians(fov/2)); r=np.radians(np.clip(yaw,-80,80)); px_=w/2+f*np.tan(r); py=h/2-f*vy/(hd*np.cos(r))
    ok=(px_>=0)&(px_<w-1)&(py>=0)&(py<h-1); o=np.full(X.shape+(3,),25,np.uint8); o[ok]=im[py[ok].astype(int),px_[ok].astype(int)]; return G.raster(Image.fromarray(o),(x0,y1,px))
Rr=[]
for a in sys.argv[1:]:
    t=a.split(":"); s=[float(v) for v in t[1].split(",")]; H=float(t[2]); n=int(t[3]) if len(t)>3 else 3; L=math.hypot(s[2]-s[0],s[3]-s[1]); nx,nz=-(s[3]-s[1])/L,(s[2]-s[0])/L; mx,mz=(s[0]+s[2])/2,(s[1]+s[3])/2; r=[]
    for pid,(cx,cz,az,fov) in B.items():
        d=math.hypot(mx-cx,mz-cz)
        if d>50 or d<3 or not os.path.exists(f"sd/{pid}.jpg"): continue
        fr=((cx-mx)*nx+(cz-mz)*nz)/d
        if fr<.12: continue
        xs=[(math.degrees(math.atan2(p[0]-cx,-(p[1]-cz)))-az+180)%360-180 for p in((s[0],s[1]),(mx,mz),(s[2],s[3]))]; vis=sum(abs(x)<fov/2 for x in xs)
        if not vis or max(xs)-min(xs)>170: continue
        r.append((fr*L/max(d,6)*(vis/3)*(1 if fov>200 else 1.3),d,fr,(pid,cx,cz,az,fov),xs))
    r.sort(key=lambda q:-q[0]); o=[]
    for q in r:
        if all(math.hypot(q[3][1]-p[3][1],q[3][2]-p[3][2])>4 for p in o): o.append(q)
        if len(o)==n: break
    for q in o:
        px=min(60,600/(L+3),520/(H+1.5)); v=ent(s,H,q[3],px); Z_=Image.new("RGB",(610,1050)); Z_.paste(v,(0,18)); ImageDraw.Draw(Z_).text((2,0),f"{t[0]} d{q[1]:.0f} fr{q[2]:.2f} fov{q[3][4]:.0f}",fill=(255,90,90),font=G.F)
        A_=ansicht(0,*q[3],q[4],600,500); Z_.paste(A_,(0,545)); Rr.append(Z_)
c=3; o=Image.new("RGB",(c*615,(len(Rr)+c-1)//c*1055)); [o.paste(v,(k%c*615,k//c*1055)) for k,v in enumerate(Rr)]; o.save(S+"ring_c/wd.jpg",quality=86); print(o.size)
