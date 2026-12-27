# zieht Fassaden gerade: Ansicht in Metern (x ab linker Hausecke, y ueber Gehweg) mit Raster.  gerade.py <praefix> <min> <max>
import json,math,os,sys
import numpy as np
from PIL import Image,ImageDraw,ImageFont
SP="/PROJEKT/werkstatt/"; Q=SP+"strasse/"; F=ImageFont.truetype("/System/Library/Fonts/Helvetica.ttc",15); F2=ImageFont.truetype("/System/Library/Fonts/Helvetica.ttc",20)
M={int(k):v for k,v in json.load(open(Q+"mass2.json")).items()} if os.path.exists(Q+"mass2.json") else {}; Z={}
for f in ("zuord.json","zuord_weit.json"):
    if os.path.exists(Q+f): Z.update({int(k):v for k,v in json.load(open(Q+f)).items()})
if os.environ.get("YAW"):   # nur Fotos mit nachgerechneter Blickrichtung (yaw.py)
    Y=json.load(open(Q+"yaw.json"))
    for i in list(Z):
        Z[i]=[q[:2]+[q[2]+v[0],q[3]+v[1],q[4]+v[2]]+q[5:] for q in Z[i] for v in [Y.get(q[1])] if v and v[3]>.42 and q[5]>300]
        if not Z[i]: del Z[i]
KH=2.1
KN="kal3.json" if os.environ.get("YAW") else "kal2.json"
KIP=json.load(open(Q+"kipp.json")) if os.environ.get("YAW") and os.path.exists(Q+"kipp.json") else {}
KAL=json.load(open(Q+KN)) if os.path.exists(Q+KN) else {}
def ortho(i,k=0,px=30,kal=None,im=None):
    m=M[i]; q=Z[i][k]; sc,pid,cx,cz,az,fov,di=q[:7]; im=np.asarray(Image.open(f"{Q}sd/{pid}.jpg").convert("RGB")) if im is None else im; h,w=im.shape[:2]
    da,dn,pi=kal if kal else KAL.get(f"{i}_{k}",[0,0,0,0])[:3]; az=az+da; cx+=m["nn"][0]*dn; cz+=m["nn"][2]*dn
    LF,H=m["LF"],m["H"]; x0,x1,y0,y1=-1.5,LF+1.5,-.5,H+3.5; W_,H_=int((x1-x0)*px),int((y1-y0)*px); X,Y=np.meshgrid(np.linspace(x0,x1,W_),np.linspace(y1,y0,H_))
    ex=np.zeros(X.shape); ez=np.zeros(X.shape); s0=0; d=m["d"]
    for n,g in enumerate(m["seg"]):   # Frontabschnitte hintereinander
        L=math.hypot(g[2]-g[0],g[3]-g[1]); t=(X-s0); k_=((t>=0)|(n==0))&((t<L)|(n==len(m["seg"])-1)); ex[k_]=(g[0]+(g[2]-g[0])/L*t)[k_]; ez[k_]=(g[1]+(g[3]-g[1])/L*t)[k_]; s0+=L
    vx,vz=ex-cx,ez-cz; hd=np.hypot(vx,vz); br=np.degrees(np.arctan2(vx,-vz)); yaw=(br-az+180)%360-180; vy=Y-KH
    if fov>300:
        el=np.degrees(np.arctan2(vy,hd)); t=KIP.get(pid)
        if t: from kipp import dreh; yaw,el=dreh(yaw,el,t[0],t[1])
        px_=(yaw/fov+.5)*w; py=(.5-el/180)*h
    else: f=(w if w>=h else h)/2/math.tan(math.radians(fov/2)); r=np.radians(yaw); c=np.cos(r); px_=w/2+f*np.tan(np.clip(r,-1.4,1.4)); c=np.maximum(.05,c); t_=math.tan(math.radians(pi)); a_=vy/hd; py=h/2-f*(a_-c*t_)/(c+a_*t_)
    ok=(px_>=0)&(px_<w-1)&(py>=0)&(py<h-1)&(abs(yaw)<80 if fov<300 else True); o=np.full(X.shape+(3,),25,np.uint8); o[ok]=im[py[ok].astype(int),px_[ok].astype(int)]; return Image.fromarray(o),(x0,y1,px)
def guete(o):   # stehen die Kanten waagrecht/senkrecht?
    a=np.asarray(o.convert("L"),float); ok=a>26; r=slice(int(a.shape[0]*.12),int(a.shape[0]*.8)); a=a[r]; ok=ok[r]; gy=np.abs(np.diff(a,axis=0)).clip(0,60); gx=np.abs(np.diff(a,axis=1)).clip(0,60)
    if ok.mean()<.35: return -1
    A=gy.mean(1); B=gx.mean(0); return (A.std()/A.mean()+.6*B.std()/B.mean())*ok.mean()**.5
def kalibriere(a):
    i,k=a; q=Z[i][k]; f=f"{Q}sd/{q[1]}.jpg"
    if not os.path.exists(f): return None
    im=Image.open(f).convert("RGB"); z=1100/max(im.size); im=np.asarray(im.resize((int(im.size[0]*z),int(im.size[1]*z)))); px=max(5,min(10,170/(M[i]["LF"]+3))); G=lambda kk:guete(ortho(i,k,px,kk,im)[0])-abs(kk[0])*.012-abs(kk[1])*.03-abs(kk[2])*.012
    b=[0,0,0]; bs=G(b); g0=bs
    for st in ((1.4,.6,1),(.6,.3,.5)):
        for _ in range(3):
            alt=bs
            for ax in (0,1,2):
                for v in ((-2,-1,1,2)):
                    c=list(b); c[ax]+=v*st[ax]
                    if abs(c[0])>4.5 or abs(c[1])>1.6 or abs(c[2])>3: continue
                    g=G(c)
                    if g>bs+1e-4: bs=g; nb=c; b=nb
            if bs<=alt+1e-4: break
    if bs<g0+.03: b=[0,0,0]
    fr=q[0]; bs=fr   # Rangfolge: Blickwinkel und Abstand
    return f"{i}_{k}",b+[round(float(bs),3),round(float(g0),3)]
def raster(im,g):
    x0,y1,px=g; D=ImageDraw.Draw(im,"RGBA"); W,H=im.size
    for v in range(int(math.ceil(x0)),int(x0+W/px)+1): X=(v-x0)*px; D.line([(X,0),(X,H)],fill=(255,255,0,120 if v%5 else 230)); D.text((X+2,H-17),str(v),fill=(255,255,0),font=F,stroke_width=2,stroke_fill=(0,0,0))
    for v in range(0,int(y1)+1): Y=(y1-v)*px; D.line([(0,Y),(W,Y)],fill=(0,255,255,120 if v%5 else 230)); D.text((2,Y-16),str(v),fill=(0,255,255),font=F,stroke_width=2,stroke_fill=(0,0,0))
    return im
def zwei(o,i,ks,x,y):
    if len(ks)>1 and y<700 and os.path.exists(f"{Q}sd/{Z[i][ks[1]][1]}.jpg"): im,g=ortho(i,ks[1],max(12,min(60,int(min(620/(M[i]["LF"]+3),(955-y)/(M[i]["H"]+4)))))); o.paste(raster(im,g),(x,y))
def bild(i,S):
    k=max(range(len(Z[i])),key=lambda k:KAL.get(f"{i}_{k}",[0]*4)[3]); im,g=ortho(i,k); im.thumbnail((S,S)); return im
if __name__=="__main__":
    H={h["id"]:h for h in json.load(open(SP+"orte/haeuser_weit.json"))}; a=sys.argv; os.makedirs(Q+"blatt2",exist_ok=True)
    if a[1]=="kal":
        from multiprocessing import Pool
        J=[(i,k) for i in Z if i in M for k in range(len(Z[i])) if f"{i}_{k}" not in KAL]
        with Pool(2) as p:
            for r in p.imap_unordered(kalibriere,J,4):
                if r: KAL[r[0]]=r[1]
        json.dump(KAL,open(Q+KN,"w")); print("kalibriert",len(KAL)); sys.exit()
    if a[1]=="liste": pr=a[2]; ids=json.load(open(a[3]))
    elif a[1]=="id": ids=[int(x) for x in a[2].split(",")]; pr="probe"
    else:
        pr,r0,r1=a[1],float(a[2]),float(a[3]); fe=set(json.load(open(Q+"fertig2.json"))) if os.path.exists(Q+"fertig2.json") else set(); di=lambda i:math.hypot(H[i]["c"][0]-131,H[i]["c"][1]+122)
        ids=[i for i in Z if i in M and i in H and i not in fe and r0<=di(i)<r1 and os.path.exists(f"{Q}sd/{Z[i][0][1]}.jpg") and (len(a)<5 or (lambda b,c:b[0]<=c[0]<b[1] and b[2]<=c[1]<b[3])([float(v) for v in a[4].split(",")],H[i]["c"])) and M[i]["LF"]<70 and Z[i][0][6]<32]; ids.sort(key=lambda i:((H[i]["a"] or "~").rsplit(" ",1)[0],di(i))); json.dump(sorted(fe|set(ids)),open(Q+"fertig2.json","w"))
    B=[ids[k:k+3] for k in range(0,len(ids),3)]; txt=[]
    for n,b in enumerate(B):
        o=Image.new("RGB",(1900,960),(20,20,20)); D=ImageDraw.Draw(o); w=630
        for j,i in enumerate(b):
            ks=sorted(range(len(Z[i])),key=lambda k:-KAL.get(f"{i}_{k}",[0]*4)[3])
            try: im,g=ortho(i,ks[0],max(16,min(60,int(min(620/(M[i]["LF"]+3),900/(M[i]["H"]+4)))))); o.paste(raster(im,g),(j*(w+4),44)); zwei(o,i,ks,j*(w+4),48+im.size[1])
            except Exception as e: print(i,repr(e)[:90]); continue
            D.text((j*(w+4)+4,2),f"{i} {H[i]['a'] or 'ohne Adresse'} {H[i]['n']}"[:52],fill=(255,220,90),font=F2); D.text((j*(w+4)+4,24),f"Front {M[i]['LF']} m, Traufe {M[i]['H']} m, Foto {Z[i][0][6]:.0f} m weg, Laeden: {', '.join(H[i].get('s',[]))}"[:80],fill=(220,220,220),font=F)
        txt.append((n,b)); o.save(f"{Q}blatt2/{pr}_{n:03d}.jpg",quality=86)
    print(pr,len(ids),"Haeuser",len(B),"Blaetter")
