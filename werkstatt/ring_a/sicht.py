# Ring a: perspektivische Ansichten je Haus aus allen vorhandenen Fotos + Entzerrung ueber 4 Punkte
import json,math,os,sys
import numpy as np
from PIL import Image,ImageDraw,ImageFont
from pyproj import Transformer
from shapely.geometry import Polygon,LineString,Point
from shapely.strtree import STRtree
SP="/PROJEKT/werkstatt/"; Q=SP+"strasse/"; R=SP+"ring_a/"
F=ImageFont.truetype("/System/Library/Fonts/Helvetica.ttc",14); F2=ImageFont.truetype("/System/Library/Fonts/Helvetica.ttc",18)
HL=json.load(open(SP+"orte/haeuser_weit.json")); H={h["id"]:h for h in HL}; M={int(k):v for k,v in json.load(open(Q+"mass2.json")).items()}
if os.path.exists(R+"masse.json"): M.update({int(k):v for k,v in json.load(open(R+"masse.json")).items()})
FL={}   # Flaechen: (haus,nr) -> dict(seg,LF,H,nn,x0)
for i_,m_ in M.items():
    if i_ not in H: continue
    x_=0; L_=[]
    for g in m_["seg"]:
        l=math.hypot(g[2]-g[0],g[3]-g[1]); w=math.degrees(math.atan2(g[3]-g[1],g[2]-g[0]))
        if L_ and abs((w-L_[-1]["w"]+180)%360-180)<15: L_[-1]["seg"].append(g); L_[-1]["LF"]+=l
        else: L_.append(dict(seg=[g],LF=l,H=m_["H"],x0=x_,w=w,nn=[-(g[3]-g[1])/l,0,(g[2]-g[0])/l]))
        x_+=l
    for n_,f_ in enumerate(L_): FL[(i_,n_)]=f_
A=json.load(open(Q+"alle.json")); T=Transformer.from_crs(4326,25832,always_xy=True)
CF=R+"cams.json"
if os.path.exists(CF): CAM=json.load(open(CF))
else:
    CAM={}
    for f in os.listdir(Q+"sd"):
        i=f[:-4]
        if i not in A or A[i]["az"] is None: continue
        e,n=T.transform(*A[i]["c"]); CAM[i]=[e-444000,-(n-5401000),float(A[i]["az"]),float(A[i]["fov"] or 70)]
    json.dump(CAM,open(CF,"w"))
NH=[h for h in HL if abs(h["c"][0]-131)<400 and abs(h["c"][1]+122)<400]; PO=[Polygon(h["p"]).buffer(0) for h in NH]; TR=STRtree(PO); IX={h["id"]:n for n,h in enumerate(NH)}
def frei(i,cx,cz,px,pz):
    l=LineString([(cx,cz),(px,pz)]); return sum(PO[q].intersection(l).length for q in TR.query(l))<.8
MM=lambda i:FL[i] if isinstance(i,tuple) else M[i]
def kand(i,rmax=48):
    m=MM(i); nn=m["nn"]; o=[]
    for pid,(cx,cz,az,fov) in CAM.items():
        g=max(m["seg"],key=lambda g:math.hypot(g[2]-g[0],g[3]-g[1])); mx,mz=(g[0]+g[2])/2,(g[1]+g[3])/2; dx,dz=g[2]-g[0],g[3]-g[1]; L=math.hypot(dx,dz); nx,nz=-dz/L,dx/L
        if nx*nn[0]+nz*nn[2]<0: nx,nz=-nx,-nz
        vx,vz=cx-mx,cz-mz; d=math.hypot(vx,vz)
        if d>rmax or d<2.5: continue
        fr=(vx*nx+vz*nz)/d
        if fr<.12: continue
        n=sum(frei(i,cx,cz,g[0]+dx*t+nx*.7,g[1]+dz*t+nz*.7) for t in(.1,.3,.5,.7,.9))
        if n<1: continue
        if fov<300:
            br=math.degrees(math.atan2(mx-cx,-(mz-cz))); rel=(br-az+180)%360-180
            if abs(rel)>fov/2: continue
        el=math.degrees(math.atan2(m["H"],d*fr+1e-3)); s=fr**.7*n/5*(1-max(0,el-50)/60)*(1-max(0,d-14)/70)*(1.15 if fov<300 and el<30 else 1 if fov>300 else .85)
        o.append((s,pid,d,fr,n))
    o.sort(reverse=True); u=[]
    for q in o:   # verschiedene Standorte
        c=CAM[q[1]]
        if all(math.hypot(c[0]-CAM[r[1]][0],c[1]-CAM[r[1]][1])>2.5 or (c[3]<300)!=(CAM[r[1]][3]<300) for r in u): u.append(q)
    return u
def projekt(pid,yaw0,pit,ft,U,V):   # Strahl (u,v) -> Bildpunkt
    cx,cz,az,fov=CAM[pid]; w,h=GR(pid); p=math.radians(pit); X,Y,W=U,V*math.cos(p)+math.sin(p),math.cos(p)-V*math.sin(p); yaw=(np.degrees(np.arctan2(X,W))+yaw0-az+180)%360-180; hy=np.hypot(X,W)
    if fov>300: return (yaw/fov+.5)*w,(.5-np.degrees(np.arctan2(Y,hy))/180)*h
    f=(w if w>=h else h)/2/math.tan(math.radians(fov/2)); r=np.radians(yaw); c=np.cos(r); return np.where(c>.17,w/2+f*np.tan(r),-9),h/2-f*Y/hy/np.maximum(.05,c)
_I={}
def IM(pid):
    if pid not in _I: _I[pid]=np.asarray(Image.open(f"{Q}sd/{pid}.jpg").convert("RGB"))
    return _I[pid]
def GR(pid): h,w=IM(pid).shape[:2]; return w,h
def hole(im,px,py):
    h,w=im.shape[:2]; px,py=np.asarray(px,float),np.asarray(py,float); ok=(px>=0)&(px<w-1)&(py>=0)&(py<h-1); x=np.clip(px,0,w-1.001); y=np.clip(py,0,h-1.001); a=x.astype(int); b=y.astype(int); fx=(x-a)[...,None]; fy=(y-b)[...,None]; I=im.astype(np.float32)
    o=(I[b,a]*(1-fx)+I[b,np.minimum(a+1,w-1)]*fx)*(1-fy)+(I[np.minimum(b+1,h-1),a]*(1-fx)+I[np.minimum(b+1,h-1),np.minimum(a+1,w-1)]*fx)*fy; o[~ok]=25; return o.astype(np.uint8)
def sichtdaten(i,pid,dreh=0,zoom=1,hoch=None):
    cx,cz,az,fov=CAM[pid]; m=MM(i); P=[(m["seg"][0][0],m["seg"][0][1])]+[(g[2],g[3]) for g in m["seg"]]; b=[math.degrees(math.atan2(p[0]-cx,-(p[1]-cz))) for p in P]; d=[math.hypot(p[0]-cx,p[1]-cz) for p in P]
    mid=max(m["seg"],key=lambda g:math.hypot(g[2]-g[0],g[3]-g[1])); bm=math.degrees(math.atan2((mid[0]+mid[2])/2-cx,-((mid[1]+mid[3])/2-cz))); r=[(q-bm+180)%360-180 for q in b]; r=[max(-70,min(70,q)) for q in r]; y0=bm+(min(r)+max(r))/2+dreh; ha=(max(r)-min(r))/2
    dm=min(math.hypot((mid[0]+mid[2])/2-cx,(mid[1]+mid[3])/2-cz),*[q for q in d]); top=math.degrees(math.atan2(m["H"]+2,dm)); top=min(top,72); pit=(top-12)/2 if hoch is None else hoch; half=min(54,max(ha*1.3+6,(top+12)/2*1.12,17))/zoom; return y0,pit,half,P
def sicht(i,pid,S=470,dreh=0,zoom=1,hoch=None,linien=True):
    y0,pit,half,P=sichtdaten(i,pid,dreh,zoom,hoch); t=math.tan(math.radians(half)); u,v=np.meshgrid(np.linspace(-t,t,S),np.linspace(t,-t,S)); im=Image.fromarray(hole(IM(pid),*projekt(pid,y0,pit,t,u,v))); D=ImageDraw.Draw(im,"RGBA")
    if linien:
        cx,cz=CAM[pid][:2]; p=math.radians(pit)
        for n,q in enumerate(P):
            dx,dz=q[0]-cx,q[1]-cz; b=math.radians(math.degrees(math.atan2(dx,-dz))-y0); d=math.hypot(dx,dz); pt=[]
            for y in (-2.1,MM(i)["H"]-2.1):
                X,Y,W=math.sin(b)*d,y,math.cos(b)*d; Z=W*math.cos(p)+Y*math.sin(p); V=Y*math.cos(p)-W*math.sin(p)
                if Z>.1: pt.append(((X/Z/t+1)*S/2,(1-V/Z/t)*S/2))
            if len(pt)==2: D.line(pt,fill=(255,0,0,150) if n in(0,len(P)-1) else (255,160,0,130),width=2)
    for k in range(50,S,50): D.line([(k,0),(k,S)],fill=(255,255,0,55)); D.line([(0,k),(S,k)],fill=(0,255,255,55))
    for k in range(100,S,100): D.text((k+1,S-15),str(k),fill=(255,255,0),font=F,stroke_width=2,stroke_fill=(0,0,0)); D.text((1,k-8),str(k),fill=(0,255,255),font=F,stroke_width=2,stroke_fill=(0,0,0))
    return im
def homo(A_,B_):
    G=[];b=[]
    for (x,y),(X,Y) in zip(A_,B_): G+=[[x,y,1,0,0,0,-X*x,-X*y],[0,0,0,x,y,1,-Y*x,-Y*y]]; b+=[X,Y]
    return np.append(np.linalg.solve(np.array(G,float),np.array(b,float)),1).reshape(3,3)
KH=2.1
def vek(i,t,p):   # Bildpunkt der grossen Ansicht -> Richtung (Ost, oben, Nord) im Bild-Rahmen
    pid=next(q for q in CAM if q.startswith(t["pid"])); y0,pit,half,_=sichtdaten(t.get("i",i),pid,t.get("dreh",0),t.get("zoom",1),t.get("hoch")); S=t.get("S",940); tt=math.tan(math.radians(half)); U=(p[0]/(S-1)*2-1)*tt; V=(1-p[1]/(S-1)*2)*tt
    q=math.radians(pit); X,Y,W=U,V*math.cos(q)+math.sin(q),math.cos(q)-V*math.sin(q); y=math.radians(y0); v=np.array([X*math.cos(y)+W*math.sin(y),Y,W*math.cos(y)-X*math.sin(y)]); return v/np.linalg.norm(v)
def lot(i,t):   # Drehung Bild-Rahmen -> lotrecht, aus zwei senkrechten Kanten v=[[p,q],[p,q]]
    if "v" not in t: return np.eye(3)
    n=[np.cross(vek(i,t,a),vek(i,t,b)) for a,b in t["v"]]; u=np.cross(n[0],n[1]); u/=np.linalg.norm(u); u=u if u[1]>0 else -u; y=np.array([0,1.,0]); k=np.cross(u,y); c=u@y; K_=np.array([[0,-k[2],k[1]],[k[2],0,-k[0]],[-k[1],k[0],0]]); return np.eye(3)+K_+K_@K_/(1+c)
def pose(i,t):   # p=[linker,rechter Punkt gleicher Hoehe], m=[xa,xb]: Wandebene aus der bekannten Breite
    Q_=lot(i,t); s_=[Q_@vek(i,t,p) for p in t["p"]]; (aL,eL),(aR,eR)=[(math.atan2(v[0],v[2]),v[1]/math.hypot(v[0],v[2])) for v in s_]; r=eL/eR; w=t["m"][1]-t["m"][0]; dL=w/math.sqrt(1+r*r-2*r*math.cos(aR-aL)); dR=dL*r
    A=(dL*math.sin(aL),dL*math.cos(aL)); B=(dR*math.sin(aR),dR*math.cos(aR)); return A,B,KH+eL*dL
def wand(i,t,X,Y):
    A,B,h=pose(i,t); u=(X-t["m"][0])/(t["m"][1]-t["m"][0]); pid=next(q for q in CAM if q.startswith(t["pid"])); cx,cz,az,fov=CAM[pid]; w,hh=GR(pid); q=lot(i,t).T
    k=t.get("h",h)-KH; Y=(Y-KH)*(h-KH)/k if "h" in t else Y-KH; a_,b_,c_=A[0]+(B[0]-A[0])*u,Y,A[1]+(B[1]-A[1])*u
    px_,Y,py_=[q[n,0]*a_+q[n,1]*b_+q[n,2]*c_ for n in range(3)]; d=np.hypot(px_,py_); yaw=(np.degrees(np.arctan2(px_,py_))-az+180)%360-180
    if fov>300: return hole(IM(pid),(yaw/fov+.5)*w,(.5-np.degrees(np.arctan2(Y,d))/180)*hh)
    f=(w if w>=hh else hh)/2/math.tan(math.radians(fov/2)); r=np.radians(yaw); c=np.cos(r); return hole(IM(pid),np.where(c>.17,w/2+f*np.tan(r),-9),hh/2-f*Y/d/np.maximum(.05,c))
def ortho(i,teile,px=40,oben=3.5):
    """teile: Liste {pid|datei, q:[4 Punkte ul,ur,or,ol], m:[x0,y0,x1,y1] Meter dieser Punkte, von,bis: Meterbereich, dreh,zoom,hoch,S}"""
    LF,HH=MM(i)["LF"],MM(i)["H"]; x0,x1,y0,y1=-1,LF+1,-.4,HH+oben; W_,H_=int((x1-x0)*px),int((y1-y0)*px); X,Y=np.meshgrid(np.linspace(x0,x1,W_),np.linspace(y1,y0,H_)); o=np.full((H_,W_,3),25,np.uint8)
    for t in teile:
        if "p" in t:
            g=wand(i,t,X,Y); z=np.percentile(g[g.max(2)>26],93) if (g.max(2)>26).any() else 255; g=(np.clip(g.astype(float)*max(1,min(2.2,232/z)),0,255)).astype(np.uint8); k=(X>=t.get("von",-9))&(X<=t.get("bis",999)); o[k]=g[k]; continue
        a,b,c,d=t.get("m",[0,0,LF,HH])
        if "li" in t:   # vier Geraden: links, rechts, Boden, Traufe
            V=[np.cross([*g[0],1],[*g[1],1]) for g in t["li"]]; S_=lambda p,q:(lambda r:(r[0]/r[2],r[1]/r[2]))(np.cross(p,q)); t["q"]=[S_(V[0],V[2]),S_(V[1],V[2]),S_(V[1],V[3]),S_(V[0],V[3])]
        hh=homo([(a,b),(c,b),(c,d),(a,d)],t["q"])
        for K in t.get("korr",[]):   # [unten links, unten rechts, oben rechts, oben links]: wo die wahren Ecken im bisherigen Raster liegen
            hh=homo([(a,b),(c,b),(c,d),(a,d)],[((hh[0,0]*u+hh[0,1]*v+hh[0,2])/(hh[2,0]*u+hh[2,1]*v+1),(hh[1,0]*u+hh[1,1]*v+hh[1,2])/(hh[2,0]*u+hh[2,1]*v+1)) for u,v in K])
        den=hh[2,0]*X+hh[2,1]*Y+1; U=(hh[0,0]*X+hh[0,1]*Y+hh[0,2])/den; V=(hh[1,0]*X+hh[1,1]*Y+hh[1,2])/den; S=t.get("S",940)
        if "pid" in t:
            pid=next(p for p in CAM if p.startswith(t["pid"])); yy,pit,half,_=sichtdaten(t.get("i",i),pid,t.get("dreh",0),t.get("zoom",1),t.get("hoch")); tt=math.tan(math.radians(half)); g=hole(IM(pid),*projekt(pid,yy,pit,tt,(U/(S-1)*2-1)*tt,(1-V/(S-1)*2)*tt))
        else: im=np.asarray(Image.open(t["datei"]).convert("RGB")); g=hole(im,U*t.get("f",1),V*t.get("f",1))
        z=np.percentile(g[g.max(2)>26],93) if (g.max(2)>26).any() else 255; g=(np.clip(g.astype(float)*max(1,min(2.2,232/z)),0,255)).astype(np.uint8)
        k=(X>=t.get("von",-9))&(X<=t.get("bis",999)); o[k]=g[k]
    return raster(Image.fromarray(o),(x0,y1,px))
def raster(im,g):
    x0,y1,px=g; D=ImageDraw.Draw(im,"RGBA"); W,HH=im.size; st=1
    for v in range(int(math.ceil(x0)),int(x0+W/px)+1): X=(v-x0)*px; D.line([(X,0),(X,HH)],fill=(255,255,0,75 if v%5 else 210)); D.text((X+2,HH-16),str(v),fill=(255,255,0),font=F,stroke_width=2,stroke_fill=(0,0,0))
    for v in range(0,int(y1)+1): Y=(y1-v)*px; D.line([(0,Y),(W,Y)],fill=(0,255,255,75 if v%5 else 210)); D.text((2,Y-15),str(v),fill=(0,255,255),font=F,stroke_width=2,stroke_fill=(0,0,0))
    return im
if __name__=="__main__":
    ids=json.load(open(R+"ids.json"))
    if sys.argv[1]=="f":   # f <name> id id ...: eine Zeile je Flaeche
        J=[(int(a.split(".")[0]),int(a.split(".")[1])) if "." in a else int(a) for a in sys.argv[3:]]; Z_=[]
        for a in J: Z_+= [a] if isinstance(a,tuple) else [k for k in FL if k[0]==a and FL[k]["LF"]>2.4]
        for n in range(0,len(Z_),2):
            o=Image.new("RGB",(1892,494*len(Z_[n:n+2])),(20,20,20)); D=ImageDraw.Draw(o)
            for r,i in enumerate(Z_[n:n+2]):
                K=kand(i); f=FL[i]; D.text((4,r*494+2),f"{i[0]}.{i[1]} {H[i[0]]['a']} x{f['x0']:.1f}-{f['x0']+f['LF']:.1f} {[round(math.hypot(q[2]-q[0],q[3]-q[1]),1) for q in f['seg']]} H {f['H']} | {'; '.join(H[i[0]].get('s') or [])[:60]} | {len(K)} Fotos",fill=(255,220,90),font=F2)
                for k,q in enumerate(K[:4]): im=sicht(i,q[1]); ImageDraw.Draw(im).text((4,2),f"{q[1][:8]} {q[2]:.0f}m fov{CAM[q[1]][3]:.0f}",fill=(255,255,255),font=F,stroke_width=2,stroke_fill=(0,0,0)); o.paste(im,(k*474,r*494+23))
            o.save(f"{R}f_{sys.argv[2]}_{n//2}.jpg",quality=86); print(f"f_{sys.argv[2]}_{n//2}.jpg",[(a[0],a[1]) for a in Z_[n:n+2]])
    if sys.argv[1]=="s":   # Uebersicht: 2 Haeuser je Blatt, je 4 Ansichten
        a,b=int(sys.argv[2]),int(sys.argv[3])
        for n in range(a,b,2):
            o=Image.new("RGB",(1892,988),(20,20,20)); D=ImageDraw.Draw(o)
            for r,i in enumerate(ids[n:n+2]):
                K=kand(i); u=K[:4]
                D.text((4,r*494+2),f"{i} {H[i]['a']} {H[i]['n']} Front {M[i]['LF']} {[round(math.hypot(q[2]-q[0],q[3]-q[1]),1) for q in M[i]['seg']]} Traufe {M[i]['H']} | {'; '.join(H[i].get('s') or [])[:60]} | {len(K)} Fotos",fill=(255,220,90),font=F2)
                for k,q in enumerate(u): im=sicht(i,q[1]); ImageDraw.Draw(im).text((4,2),f"{q[1][:8]} {q[2]:.0f}m fov{CAM[q[1]][3]:.0f}",fill=(255,255,255),font=F,stroke_width=2,stroke_fill=(0,0,0)); o.paste(im,(k*474,r*494+23))
            o.save(f"{R}s_{n:02d}.jpg",quality=85)
        print("ok")
    if sys.argv[1]=="z":   # z <name> haus.fl:pid:dreh:zoom:hoch ... : grosse Ansichten (Raster 0..939)
        L=sys.argv[3:]; S=940; o=Image.new("RGB",(len(L)*(S+4),S))
        for k,s in enumerate(L):
            q=s.split(":"); i=q[0]; i=(int(i.split('.')[0]),int(i.split('.')[1])) if '.' in i else int(i); pid=next(p for p in CAM if p.startswith(q[1])); fl=lambda n,v:float(q[n]) if len(q)>n and q[n] else v
            o.paste(sicht(i,pid,S,fl(2,0),fl(3,1),fl(4,None)),(k*(S+4),0))
        o.save(R+f"z_{sys.argv[2]}.jpg",quality=88)
