# bl.py id[,id..] [n]  -> o.jpg: je Haus die n besten Ansichten aus ALLEN geladenen Bildern, auf das Haus zugeschnitten
from sicht import *
Z=g.Z; B={}
for f in("zuord.json","zuord_weit.json"):
    for i,v in json.load(open(S+"strasse/"+f)).items():
        for q in v: B[q[1]]=tuple(q[2:6])
def ansicht(i,pid,cx,cz,az,fov,xs,W=600,H=520,rand=1.25):
    im=np.asarray(Image.open(f"sd/{pid}.jpg").convert("RGB")); h,w=im.shape[:2]; a0,a1=min(xs),max(xs); hf=min(48,max(10,(a1-a0)/2*rand+3)); c=(a0+a1)/2
    if fov<200:
        fl=w/2/math.tan(math.radians(fov/2)); f=lambda a:fl*math.tan(math.radians(max(-fov/2,min(fov/2,a))))+w/2; x0,x1=f(a0-3),f(a1+3); im=Image.fromarray(im).crop((int(x0),0,int(x1),int(h*.8))); s=min(W/im.width,H/im.height); return im.resize((max(1,int(im.width*s)),max(1,int(im.height*s))),Image.LANCZOS)
    f=W/2/math.tan(math.radians(hf)); X,Y=np.meshgrid(np.arange(W)-W/2,H/2-np.arange(H)); e=math.radians(10); y=Y*math.cos(e)+f*math.sin(e); z=f*math.cos(e)-Y*math.sin(e); ya=(np.degrees(np.arctan2(X,z))+c+180)%360-180; E=np.degrees(np.arctan2(y,np.hypot(X,z)))
    return Image.fromarray(im[np.clip((.5-E/180)*h,0,h-1).astype(int),np.clip((ya/fov+.5)*w,0,w-1).astype(int)])
def beste(i,n):
    m=g.M[i]; sg=sorted(m["seg"],key=lambda s:-math.hypot(s[2]-s[0],s[3]-s[1]))[:1]; s=sg[0]; r=[]
    L=math.hypot(s[2]-s[0],s[3]-s[1]); nx,nz=m["nn"][0],m["nn"][2]; mx,mz=(s[0]+s[2])/2,(s[1]+s[3])/2
    for pid,(cx,cz,az,fov) in B.items():
        d=math.hypot(mx-cx,mz-cz)
        if d>45 or d<4 or not os.path.exists(f"sd/{pid}.jpg"): continue
        fr=((cx-mx)*nx+(cz-mz)*nz)/d
        if fr<.12: continue
        xs=[(math.degrees(math.atan2(p[0]-cx,-(p[1]-cz)))-az+180)%360-180 for p in((s[0],s[1]),((s[0]+s[2])/2,(s[1]+s[3])/2),(s[2],s[3]))]
        if max(xs)-min(xs)>150: continue
        vis=sum(abs(x)<fov/2 for x in xs)
        if fov<200 and vis<1: continue
        r.append((fr*L/max(d,6)*(vis/3)*(1 if fov>200 else 1.3),pid,cx,cz,az,fov,xs,d,fr))
    r.sort(key=lambda q:-q[0]); o=[]
    for q in r:
        if all(math.hypot(q[2]-p[2],q[3]-p[3])>5 for p in o): o.append(q)
        if len(o)==n: break
    return o
if __name__=="__main__":
    I=[int(x) for x in sys.argv[1].split(",")]; n=int(sys.argv[2]) if len(sys.argv)>2 else 3; o=Image.new("RGB",(n*605,len(I)*525))
    for j,i in enumerate(I):
        for k,q in enumerate(beste(i,n)):
            v=ansicht(i,*q[1:7]); d=ImageDraw.Draw(v); d.text((3,3),f"{i} {g.M[i].get('a','')} d{q[7]:.0f} fr{q[8]:.2f} fov{q[5]:.0f}",fill=(255,0,0),font=g.F); o.paste(v,(k*605,j*525))
    o.save(S+"ring_c/o.jpg",quality=86); print(o.size)
