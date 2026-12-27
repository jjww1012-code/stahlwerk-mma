# Fassade metrisch entzerren.
#  fa.py zoom <foto> x0 y0 x1 y1               -> z.jpg  Ausschnitt mit Pixel-Linealen des Rohfotos
#  fa.py ort <id> "<foto>;l=x,y,x,y;l=x,y,x,y;a=px,X;b=px,X;g=px,py[,Y]" [x0 x1 y0 y1] -> o_<id>.jpg   (l = 2 waagrechte Fassadenlinien, a/b = Pixel-x mit bekannter Fassadenstelle X auf Hoehe g, g = Punkt der Hoehe Y)
import sys,math,json,glob,os
import numpy as np
from PIL import Image,ImageDraw,ImageFont
SP="/PROJEKT/werkstatt/"; Q=SP+"strasse/sd/"; D_=SP+"orte/d_arbeit/"
M=json.load(open(SP+"strasse/mass2.json")); FN=lambda s:ImageFont.truetype("/System/Library/Fonts/Helvetica.ttc",s)
def foto(p): return Image.open(glob.glob(Q+p+"*")[0]).convert("RGB")
def ln(a): return np.cross([a[0],a[1],1],[a[2],a[3],1])
def entz(spec,x0,x1,y0,y1,B=1800,Hm=1500,fov=70):
    t=spec.split(";"); im=np.asarray(foto(t[0])); h,w=im.shape[:2]; l=[]; K={}
    for q in t[1:]:
        k,v=q.split("="); v=[float(a) for a in v.split(",")]
        if k=="l": l.append(v)
        else: K[k]=v
    if "fov" in K: fov=K["fov"][0]
    f=max(w,h)/2/math.tan(math.radians(fov/2)); v=np.cross(ln(l[0]),ln(l[1])); 
    ray=lambda x,y:np.array([(x-w/2)/f,(h/2-y)/f,1.0])
    if abs(v[2])<1e-9: u=np.array([1,0,0.]); th=0
    else: V=v[:2]/v[2]; u=ray(*V); th=math.atan((V[1]-h/2)/f/ (math.hypot((V[0]-w/2)/f,1) if 0 else 1)); u/=np.linalg.norm(u)
    if "pi" in K: th=math.radians(K["pi"][0])
    up=np.array([0,math.cos(th),math.sin(th)]); u=u-up*(u@up); u/=np.linalg.norm(u)
    r_=ray(K['g'][0],K['g'][1])
    if u[0]*r_[2]-u[2]*r_[0]<0: u=-u
    n=np.cross(u,up)
    g=K["g"]; r=ray(g[0],g[1]); G=r/(r@n)              # Punkt auf Ebene mit Abstand 1
    def pt(px):   # Schnitt der Bildspalte mit der Fassadenlinie auf Hoehe G
        a=np.array([f,0,-(px-w/2)]); s=-(a@G)/(a@u); return s
    sa,sb=pt(K["a"][0]),pt(K["b"][0]); m=(K["b"][1]-K["a"][1])/(sb-sa); O=G*m+u*(K["a"][1]-sa*m)*0  # Massstab
    O=G*m; X0=K["a"][1]-sa*m; Y0=g[2] if len(g)>2 else 0      # O liegt bei X=X0
    px=min(B/(x1-x0),Hm/(y1-y0)); X,Y=np.meshgrid(np.linspace(x0,x1,int((x1-x0)*px)),np.linspace(y1,y0,int((y1-y0)*px)))
    pp=O[None,None]+(X-X0)[...,None]*u+(Y-Y0)[...,None]*up; z=pp[...,2]; ok=z>.2; z=np.maximum(z,.2); qx=w/2+f*pp[...,0]/z; qy=h/2-f*pp[...,1]/z
    ok&=(qx>=0)&(qx<w-2)&(qy>=0)&(qy<h-2); o=np.full(X.shape+(3,),25,np.uint8); xi,yi=np.floor(qx[ok]).astype(int),np.floor(qy[ok]).astype(int); fx,fy=(qx[ok]-xi)[:,None],(qy[ok]-yi)[:,None]; I=im.astype(np.float32)
    o[ok]=np.clip((I[yi,xi]*(1-fx)+I[yi,xi+1]*fx)*(1-fy)+(I[yi+1,xi]*(1-fx)+I[yi+1,xi+1]*fx)*fy,0,255); print("Neigung %.1f  Winkel Fassade/Blick %.1f  Abstand %.1f  Kamera Y %.2f"%(math.degrees(th),math.degrees(math.asin(abs(u[0]))),abs(m),-(O@up)+Y0)); return Image.fromarray(o),px
def raster(im,x0,y1,px):
    D=ImageDraw.Draw(im,"RGBA"); W,H=im.size; f=FN(17)
    for v in range(math.ceil(x0),int(x0+W/px)+1): X=(v-x0)*px; D.line([(X,0),(X,H)],fill=(255,255,0,70 if v%5 else 190)); [D.text((X+2,y),str(v),fill=(255,255,0),font=f,stroke_width=2,stroke_fill=(0,0,0)) for y in(2,H-19)]
    for v in range(math.ceil(y1-H/px),int(y1)+1): Y=(y1-v)*px; D.line([(0,Y),(W,Y)],fill=(0,255,255,70 if v%5 else 190)); [D.text((x,Y-18),str(v),fill=(0,255,255),font=f,stroke_width=2,stroke_fill=(0,0,0)) for x in(2,W-28)]
    return im
def zoom(p,x0,y0,x1,y1,fn="z.jpg",B=1500):
    im=foto(p).crop((x0,y0,x1,y1)); z=min(B/(x1-x0),1500/(y1-y0)); im=im.resize((int((x1-x0)*z),int((y1-y0)*z)),3); D=ImageDraw.Draw(im,"RGBA"); f=FN(15); st=50 if x1-x0>500 else 20
    for v in range(-(-x0//st)*st,x1,st): X=(v-x0)*z; D.line([(X,0),(X,im.size[1])],fill=(255,255,0,45)); [D.text((X+2,y),str(v),fill=(255,255,0),font=f,stroke_width=2,stroke_fill=(0,0,0)) for y in(1,im.size[1]-17)]
    for v in range(-(-y0//st)*st,y1,st): Y=(v-y0)*z; D.line([(0,Y),(im.size[0],Y)],fill=(0,255,255,45)); D.text((1,Y-16),str(v),fill=(0,255,255),font=f,stroke_width=2,stroke_fill=(0,0,0))
    im.save(D_+fn,quality=88); print(im.size)
if __name__=="__main__":
    a=sys.argv
    if a[1]=="zoom": zoom(a[2],*[int(v) for v in a[3:7]],*(a[7:8]))
    else:
        i=a[2]; m=M[i]; SPF=D_+"spec.json"; S=json.load(open(SPF)) if os.path.exists(SPF) else {}
        if len(a)>3 and ";" in a[3]: S[i]=a[3]; json.dump(S,open(SPF,"w"),indent=0); a=a[:3]+a[4:]
        r=[float(v) for v in a[3:7]] if len(a)>6 else [-1,m["LF"]+1,-1,m["H"]+3]
        im,px=entz(S[i],*r); raster(im,r[0],r[3],px); fn=f"{D_}o_{i}.jpg"; im.save(fn,quality=90); print(fn,im.size,"LF",m["LF"],"H",m["H"],[round(math.hypot(g[2]-g[0],g[3]-g[1]),1) for g in m["seg"]])
