# sicht.py name id[:k[:ml:mr:mt]] ...   breite Ansichten gleiches Raster wie blatt2
import sys; sys.path.insert(0,"/PROJEKT/werkstatt/ring_b")
from ids import *
import numpy as np
from PIL import Image,ImageDraw
def weit(i,k,ml,mr,mt,px,ss=1):
    m=G.M[i]; q=k if isinstance(k,list) else G.Z[i][k]; sc,pid,cx,cz,az,fov,di_=q[:7]; im=np.asarray(Image.open(f"sd/{pid}.jpg").convert("RGB")); h,w=im.shape[:2]
    da,dn,pi=[0,0,0] if isinstance(k,list) else G.KAL.get(f"{i}_{k}",[0,0,0,0])[:3]; az=az+da; cx+=m["nn"][0]*dn; cz+=m["nn"][2]*dn
    LF,Ho=m["LF"],m["H"]; x0,x1,y0,y1=-ml,LF+mr,-1.5,Ho+mt; W_,H_=int((x1-x0)*px),int((y1-y0)*px); X,Y=np.meshgrid(np.linspace(x0,x1,W_),np.linspace(y1,y0,H_))
    ex=np.zeros(X.shape); ez=np.zeros(X.shape); s0=0
    for n,g in enumerate(m["seg"]):
        L=math.hypot(g[2]-g[0],g[3]-g[1]); t=X-s0; k_=((t>=0)|(n==0))&((t<L)|(n==len(m["seg"])-1)); ex[k_]=(g[0]+(g[2]-g[0])/L*t)[k_]; ez[k_]=(g[1]+(g[3]-g[1])/L*t)[k_]; s0+=L
    vx,vz=ex-cx,ez-cz; hd=np.hypot(vx,vz); br=np.degrees(np.arctan2(vx,-vz)); yaw=(br-az+180)%360-180; vy=Y-G.KH
    if fov>300: px_=(yaw/fov+.5)*w; py=(.5-np.degrees(np.arctan2(vy,hd))/180)*h
    else: f=(w if w>=h else h)/2/math.tan(math.radians(fov/2)); r=np.radians(yaw); c=np.cos(r); px_=w/2+f*np.tan(np.clip(r,-1.4,1.4)); c=np.maximum(.05,c); t_=math.tan(math.radians(pi)); a_=vy/hd; py=h/2-f*(a_-c*t_)/(c+a_*t_)
    ok=(px_>=0)&(px_<w-1)&(py>=0)&(py<h-1)&(abs(yaw)<80 if fov<300 else True); o=np.full(X.shape+(3,),25,np.uint8); o[ok]=im[py[ok].astype(int),px_[ok].astype(int)]
    return Image.fromarray(o),(x0,y1,px)
WA=json.load(open(G.SP+'ring_b/wahl.json'))
def zelle(sp,W,HH):
    p=sp.split(":"); i=int(p[0]); ks=sorted(range(len(G.Z[i])),key=lambda k:-G.KAL.get(f"{i}_{k}",[0]*4)[3]); r=p[1] if len(p)>1 else "0"
    if r[0]=="z": k=ks[int(r[1:])] if int(r[1:])<len(ks) else None
    elif r[0]=="p": k=next(list(q) for qs in G.Z.values() for q in qs if q[1].startswith(r[1:]))
    else: k=WA[str(i)][int(r)] if int(r)<len(WA[str(i)]) else None
    if k is None: return None
    dd=math.hypot((k if isinstance(k,list) else G.Z[i][k])[2]-(G.M[i]["seg"][0][0]+G.M[i]["seg"][-1][2])/2,(k if isinstance(k,list) else G.Z[i][k])[3]-(G.M[i]["seg"][0][1]+G.M[i]["seg"][-1][3])/2); pid=(k if isinstance(k,list) else G.Z[i][k])[1][:6]; mt=3.5; e_=max(2.5,min(6,(W/((HH-20)/(G.M[i]['H']+1.5+mt))-G.M[i]['LF'])/2)); ml,mr,mt=[float(v) for v in p[2:5]] if len(p)>4 else (e_,e_,mt)
    px=min(W/(G.M[i]["LF"]+ml+mr),(HH-20)/(G.M[i]["H"]+1.5+mt)); im,g=weit(i,k,ml,mr,mt,px); im=G.raster(im,g); D=ImageDraw.Draw(im,"RGBA")
    for x in (0,G.M[i]["LF"]): D.line([((x+ml)*px,0),((x+ml)*px,im.size[1])],fill=(255,40,40,255),width=2)
    Y=(G.M[i]["H"]+mt-G.M[i]["H"])*px; D.line([(ml*px,Y),((ml+G.M[i]["LF"])*px,Y)],fill=(255,40,40,255),width=2)
    c=Image.new("RGB",(W,HH),(20,20,20)); c.paste(im,(0,20)); ImageDraw.Draw(c).text((3,1),f"{i} {H[i]['a']} [{r}] LF {G.M[i]['LF']} H {G.M[i]['H']} {pid} d{dd:.0f} {','.join(H[i].get('s') or [])}"[:int(W/8.2)],fill=(255,220,90),font=G.F); return c
if __name__=="__main__":
    a=sys.argv[2:]; n=len(a); C={1:1,2:2,3:3,4:2,5:3,6:3,8:4}.get(n,3); R=-(-n//C); W=1900//C; HH=1100//R
    o=Image.new("RGB",(1900,R*HH))
    for j,s in enumerate(a):
        try: c=zelle(s,W-4,HH)
        except Exception as e: print(s,repr(e)); continue
        if c: o.paste(c,(j%C*W,j//C*HH))
    fn=f"{G.SP}ring_b/{sys.argv[1]}.jpg"; o.save(fn,quality=88); print(fn)
