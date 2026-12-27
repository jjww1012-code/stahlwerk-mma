# e_sicht.py orte x,z [r]                       Panoramen in der Naehe
# e_sicht.py p ziel.jpg pid az fov hoch [b h]   Perspektive (Blick az Grad ab Nord im Uhrzeigersinn, hoch Grad)
# e_sicht.py w ziel.jpg pid x0,z0,x1,z1 H [da dn hoch]   Wand links->rechts entzerrt mit Meterraster
import sys,os,json,math,numpy as np
from PIL import Image,ImageDraw,ImageFont
SP=os.environ["SP"]+"/"; Q=SP+"strasse/"; F=ImageFont.truetype("/System/Library/Fonts/Helvetica.ttc",14)
def panos():
    P={}
    for f in("zuord.json","zuord_weit.json"):
        if os.path.exists(Q+f):
            for k,v in json.load(open(Q+f)).items():
                for q in v: P[q[1]]=q[2:6]
    return P
PA=panos()
def probe(im,az0,fov,b,el):   # b Peilung Grad, el Hoehenwinkel Grad
    h,w=im.shape[:2]; y=(b-az0+180)%360-180; px=(y/360+.5)*w; py=(.5-el/180)*h
    x0=np.floor(px).astype(int); y0=np.clip(np.floor(py).astype(int),0,h-2); fx=(px-x0)[...,None]; fy=(py-y0)[...,None]; g=lambda yy,xx:im[yy,xx%w].astype(float)
    return ((g(y0,x0)*(1-fx)+g(y0,x0+1)*fx)*(1-fy)+(g(y0+1,x0)*(1-fx)+g(y0+1,x0+1)*fx)*fy).clip(0,255).astype(np.uint8)
def lad(pid): return np.asarray(Image.open(f"{Q}sd/{pid}.jpg").convert("RGB"))
def persp(pid,az,fov,hoch,W=900,H=900):
    im=lad(pid); a0=PA[pid][2]; f=W/2/math.tan(math.radians(fov/2)); X,Y=np.meshgrid(np.arange(W)-W/2,H/2-np.arange(H)); t=math.radians(hoch); fy=Y*math.sin(-t)+f*math.cos(t); uy=Y*math.cos(t)+f*math.sin(t); b=az+np.degrees(np.arctan2(X,fy)); el=np.degrees(np.arctan2(uy,np.hypot(X,fy))); return Image.fromarray(probe(im,a0,360,b,el))
def wand(pid,e,H,da=0,dn=0,hoch=0,W=950,Hm=900,rand=1.0,ds=0,kh=2.1):
    cx,cz,a0,_=PA[pid]; x0,z0,x1,z1=e; L=math.hypot(x1-x0,z1-z0); dx,dz=(x1-x0)/L,(z1-z0)/L; nx,nz=-dz,dx; cx+=nx*dn+dx*ds; cz+=nz*dn+dz*ds; s=min(W/(L+2*rand),Hm/(H+2.5)); w,h=int((L+2*rand)*s),int((H+2.5)*s); X,Y=np.meshgrid(np.arange(w)/s-rand,H+2-np.arange(h)/s)
    vx=x0+dx*X-cx; vz=z0+dz*X-cz; hd=np.hypot(vx,vz); b=np.degrees(np.arctan2(vx,-vz)); el=np.degrees(np.arctan2(Y-kh,hd))+hoch; o=Image.fromarray(probe(lad(pid),a0+da,360,b,el)); D=ImageDraw.Draw(o,"RGBA")
    for v in range(-1,int(L)+2): p=(v+rand)*s; D.line([(p,0),(p,h)],fill=(255,255,0,60 if v%5 else 140)); D.text((p+2,h-15),str(v),fill=(255,255,0),font=F,stroke_width=2,stroke_fill=(0,0,0))
    for v in range(0,int(H)+3): p=(H+2-v)*s; D.line([(0,p),(w,p)],fill=(0,255,255,60 if v%5 else 140)); D.text((1,p-14),str(v),fill=(0,255,255),font=F,stroke_width=2,stroke_fill=(0,0,0))
    D.line([(rand*s,0),(rand*s,h)],fill=(255,0,200,200)); D.line([((L+rand)*s,0),((L+rand)*s,h)],fill=(255,0,200,200)); return o
def neben(B,ziel):
    h=max(b.size[1] for b in B); o=Image.new("RGB",(sum(b.size[0] for b in B)+6*len(B),h),(20,20,20)); x=0
    for b in B: o.paste(b,(x,0)); x+=b.size[0]+6
    if o.size[0]>2000: o=o.resize((2000,int(o.size[1]*2000/o.size[0])),Image.LANCZOS)
    o.save(ziel,quality=88)
if __name__=="__main__":
    a=sys.argv
    if a[1]=="orte":
        x,z=[float(v) for v in a[2].split(",")]; r=float(a[3]) if len(a)>3 else 25
        for d,p in sorted((math.hypot(v[0]-x,v[1]-z),p) for p,v in PA.items()):
            if d<r: print(p[:8],[round(q,1) for q in PA[p]],round(d,1),"Peilung",round(math.degrees(math.atan2(x-PA[p][0],-(z-PA[p][1])))%360),os.path.exists(f"{Q}sd/{p}.jpg"))
    voll=lambda s:next(p for p in PA if p.startswith(s))
    if a[1]=="p": persp(voll(a[3]),float(a[4]),float(a[5]),float(a[6]),*(int(v) for v in a[7:9])).save(a[2],quality=90)
    if a[1]=="w": wand(voll(a[3]),[float(v) for v in a[4].split(",")],float(a[5]),*[float(v) for v in a[6:9]]).save(a[2],quality=90)
