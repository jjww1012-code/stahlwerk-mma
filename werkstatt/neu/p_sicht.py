# wie f_sicht, fuer Sinzheim, mit Kippausgleich je Panorama (h_kipp.json)
import os,sys,re,json,math
SPN=os.path.dirname(os.path.abspath(__file__))+"/"
_LL=set(json.load(open(SPN+"../strasse/liste_p.json")))|set(json.load(open(SPN+"../strasse/liste_s.json"))); _LC=[h["c"] for h in json.load(open(SPN+"../orte/haeuser_weit.json")) if h["id"] in _LL]
def nah_l(c): return any(abs(c[0]-q[0])<90 and abs(c[1]-q[1])<90 for q in _LC)
exec(open(SPN+"f_sicht.py").read().split('if __name__=="__main__":')[0].replace('abs(h["c"][0]-150)<450 and abs(h["c"][1]+200)<500','nah_l(h["c"])').replace("f_pose.json","h_pose.json"))
_hole=hole; KF=SPN+"h_kipp.json"; KIPP=json.load(open(KF)) if os.path.exists(KF) else {}; CUR=[0,0]
def dreh(yaw,el,tx,ty):   # Weltrichtung -> Bildrichtung; tx Nicken, ty Rollen (Grad)
    a,e=np.radians(yaw),np.radians(el); x,y,z=np.cos(e)*np.sin(a),np.sin(e),np.cos(e)*np.cos(a); p,r=math.radians(tx),math.radians(ty)
    y,z=y*math.cos(p)-z*math.sin(p),y*math.sin(p)+z*math.cos(p); x,y=x*math.cos(r)-y*math.sin(r),x*math.sin(r)+y*math.cos(r)
    return np.degrees(np.arctan2(x,z)),np.degrees(np.arcsin(np.clip(y,-1,1)))
def hole(im,yaw,el,f0):
    if f0>300 and (CUR[0] or CUR[1]): yaw,el=dreh(yaw,el,*CUR)
    return _hole(im,yaw,el,f0)
def lot(im,t,z=4):
    global CUR; CUR[:]=t; X,Y=np.meshgrid(np.arange(-180,180,1/z),np.arange(38,-6,-1/z)); g=hole(im,X,Y,360).astype(float).mean(2); gx=g[1:-1,2:]-g[1:-1,:-2]; gy=g[2:,1:-1]-g[:-2,1:-1]; m=np.hypot(gx,gy); return float((m*np.exp(-(gy/(abs(gx)+1e-3)/.05)**2))[m>25].sum())
def kipp(pid):
    pid=voll(pid)
    if pid not in KIPP:
        im=np.asarray(Image.open(f"{Q}sd/{pid}.jpg").convert("RGB")); b=(0,(0,0))
        for s in (3,1,.4):
            c=b[1]; r=4 if s==3 else 2
            for i in range(-r,r+1):
                for j in range(-r,r+1): t=(c[0]+i*s,c[1]+j*s); v=lot(im,t); b=max(b,(v,t))
        KIPP[pid]=[round(v,2) for v in b[1]]; json.dump(KIPP,open(KF,"w"))
    CUR[:]=KIPP[pid]; return KIPP[pid]
_wand,_blick,_streif=wand,blick,streif
def wand(pid,*a,**k): kipp(pid); return _wand(pid,*a,**k)
def blick(pid,*a,**k): kipp(pid); return _blick(pid,*a,**k)
def streif(pid,*a,**k): kipp(pid); return _streif(pid,*a,**k)
def haus_ansicht(pid,W,Y0,b=80,w=950,h=640,m=None,kh=2.2,da=0):
    """zylindrische Ansicht mit eingezeichneten Wandkanten; W=[(ax,az,bx,bz,y0,y1,nr)]"""
    pid=voll(pid); x,z,az,f0,_=C[pid]; az+=da; kipp(pid); w_=lambda v:(v+180)%360-180; br=lambda p:math.degrees(math.atan2(p[0]-x,-(p[1]-z)))
    if m is None: v=[br(q) for t in W for q in(t[:2],t[2:4])]; c=v[0]; r=[w_(q-c) for q in v]; m=c+(min(r)+max(r))/2; b=min(110,max(35,max(r)-min(r)+14))
    zz=w/b; h=min(760,int(zz*50)); im=np.asarray(Image.open(f"{Q}sd/{pid}.jpg").convert("RGB")); X,Y=np.meshgrid(m+np.arange(-w/2,w/2)/zz,38-np.arange(h)/zz if b<75 else 42-np.arange(h)/zz); e1=float(Y[0,0]); o=Image.fromarray(hole(im,w_(X-az),Y,f0)); D=ImageDraw.Draw(o)
    for ax,az_,bx,bz,y0,y1,nr in W:
        L=math.hypot(bx-ax,bz-az_); nx,nz=-(bz-az_)/L,(bx-ax)/L
        if (x-ax)*nx+(z-az_)*nz<0: continue
        for yy in (y0,y1):
            q=[]
            for k in range(13): px,pz=ax+(bx-ax)*k/12,az_+(bz-az_)*k/12; q.append((w/2+w_(br((px,pz))-m)*zz,(e1-math.degrees(math.atan2(yy-kh,math.hypot(px-x,pz-z))))*zz))
            D.line(q,fill=(255,0,200),width=1)
            if yy==y1:
                for j in range(0,int(L)+1): px,pz=ax+(bx-ax)*j/L,az_+(bz-az_)*j/L; t=(w/2+w_(br((px,pz))-m)*zz,(e1-math.degrees(math.atan2(yy-kh,math.hypot(px-x,pz-z))))*zz); D.line([t,(t[0],t[1]+(10 if j%5 else 20))],fill=(0,255,0))
        for p in((ax,az_),(bx,bz)): t=w/2+w_(br(p)-m)*zz; D.line([(t,(e1-math.degrees(math.atan2(y0-kh,math.hypot(p[0]-x,p[1]-z))))*zz),(t,(e1-math.degrees(math.atan2(y1-kh,math.hypot(p[0]-x,p[1]-z))))*zz)],fill=(255,0,200))
        t=w/2+w_(br(((ax+bx)/2,(az_+bz)/2))-m)*zz; D.text((t-8,(e1-math.degrees(math.atan2(y1-kh,math.hypot((ax+bx)/2-x,(az_+bz)/2-z))))*zz-18),str(nr),fill=(255,0,0),font=F,stroke_width=2,stroke_fill=(255,255,255))
    D.text((4,4),pid[:4]+" kipp %s m%.0f"%(KIPP[pid],m),fill=(255,255,0),font=F,stroke_width=2,stroke_fill=(0,0,0)); return o

# Startwerte aus yaw.json fuer Fotos ohne eigene Lage
_cams=cams; ROH={}; EIG=set()
def cams():
    if ROH: return C
    _cams(); hp=json.load(open(SPN+"h_pose.json")); Y=json.load(open(SPN+"../strasse/yaw.json"))
    for i,(x,z,a,f0,t) in list(C.items()):
        v=hp.get(i); ROH[i]=(x-v[0],z-v[1],a-v[2],f0,t) if v else C[i]
        if v: EIG.add(i)
        elif i in Y: y=Y[i]; C[i]=(x+y[0],z+y[1],a+y[2],f0,t)
    return C
def J(pid,pts,sp=3.0,sa=25,start=None):
    """pts [(Bildrichtung,(x,z))] -> Lage; Start = yaw.json"""
    from scipy.optimize import least_squares
    pid=voll(pid); x,z,az,f0,t=C[pid]; w=lambda a:(a+180)%360-180; az=az if start is None else start
    R=lambda v:[w(math.degrees(math.atan2(p[0]-x-v[0],-(p[1]-z-v[1])))-az-v[2]-q)/.7 for q,p in pts]+[v[0]/sp,v[1]/sp,v[2]/sa]
    b=min((least_squares(R,[0,0,a]) for a in(-20,0,20)),key=lambda r:r.cost); v=b.x; print(pid[:4],"dx %.1f dz %.1f daz %.1f"%tuple(v),"Rest",[round(float(r)*.7,1) for r in R(v)[:len(pts)]])
    C[pid]=(x+v[0],z+v[1],az+v[2],f0,t); r=ROH[pid]; f=SPN+"h_pose.json"; d=json.load(open(f)); d[pid]=[float(C[pid][k]-r[k]) for k in range(3)]; json.dump(d,open(f,"w"))
def JJ(pid,id_,pts,hw=None):
    """pts [(px im haus_ansicht-Bild 950 breit,(x,z))] fuer Haus id_ -> Lage neu"""
    pid=voll(pid); import p_hv; W=p_hv.waende(id_); x,z,az,f0,_=C[pid]; w_=lambda v:(v+180)%360-180; br=lambda p:math.degrees(math.atan2(p[0]-x,-(p[1]-z)))
    v=[br(q) for t in W for q in(t[:2],t[2:4])]; c=v[0]; r=[w_(q-c) for q in v]; m=c+(min(r)+max(r))/2; b=min(110,max(35,max(r)-min(r)+14)); zz=950/b
    J(pid,[(w_(m+(p-475)/zz-az),q) for p,q in pts])
def bildw(pid,id_,pts):   # wie JJ, gibt nur die Liste zurueck (vor dem Aendern der Lage aufrufen)
    global J; alt=J; r=[]
    try: J=lambda p,l,**k:r.extend(l); JJ(pid,id_,pts)
    finally: J=alt
    return r
