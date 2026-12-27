# k_pano.py name foto[:versatz] ... : ganzer Rundblick (Kippung heraus) mit Gradskala und wahren Richtungen der Hausecken/Hausnummern bei angenommenem Versatz
from k_schau import *
def pano(a,z=5):
    q=a.split(":"); f=[i for i in F if i.startswith(q[0])][0]; p,az=F[f]; q0=POSE.get(f,[0,0,0]); roh=len(q)>1 and q[1]=='r'; p=p-np.array(q0[:2]) if roh else p; az=az-q0[2] if roh else az; q=q[:1] if roh else q; dv=float(q[1]) if len(q)>1 else 0; az+=dv; p=p+np.array([float(q[2]) if len(q)>2 else 0,float(q[3]) if len(q)>3 else 0])
    im=np.asarray(Image.open(Q+f"sd/{f}.jpg").convert("RGB")); ih,iw=im.shape[:2]; up=kipp(f); fw=np.array([0,0,1.]); fw=fw-up*(fw@up); fw/=np.linalg.norm(fw); ri=np.cross(up,fw)
    e1,e0=34,-10; W=360*z; HH=(e1-e0)*z; A,E=np.meshgrid(np.radians(np.arange(W)/z-az),np.radians(e1-np.arange(HH)/z))
    D=(np.cos(E)*np.sin(A))[...,None]*ri+np.sin(E)[...,None]*up+(np.cos(E)*np.cos(A))[...,None]*fw
    px=(np.arctan2(D[...,0],D[...,2])/2/np.pi+.5)*iw; py=(.5-np.arcsin(np.clip(D[...,1],-1,1))/np.pi)*ih
    o=Image.fromarray(im[np.clip(py,0,ih-1).astype(int),px.astype(int)%iw]); t=Image.new("RGB",(W,HH+34)); t.paste(o,(0,0)); d=ImageDraw.Draw(t)
    P0=Point(p); L=[(poly(h["id"]).distance(P0),h) for h in HL if math.dist(h["c"],p)<70]; L.sort(key=lambda v:v[0]); fr=[]
    for D_,h in L:
        P_=poly(h["id"]); ys=[yaw(p,c) for c in P_.exterior.coords]; m=yaw(p,h["c"]); re=[(y-m+180)%360-180 for y in ys]; sicht=[(m+r) for r,c in zip(re,P_.exterior.coords) if not any(poly(o["id"]).buffer(-.1).intersects(LineString([p,c])) for u,o in L if u<D_+30)]
        if not sicht: continue
        HHh=M.get(str(h["id"]),{}).get("H",5)
        for s,c in zip([yaw(p,c) for c in P_.exterior.coords],P_.exterior.coords):
            if any(poly(o["id"]).buffer(-.1).intersects(LineString([p,c])) for u,o in L if u<D_+30): continue
            x=(s%360)*z; dd=math.dist(p,c); yo=(e1-math.degrees(math.atan2(HHh-KH,dd)))*z; yu=(e1-math.degrees(math.atan2(-KH,dd)))*z; d.line([(x,yo),(x,yu)],fill=(255,0,220))
        n=(h["a"] or "-").replace("straße","").replace("Straße","").replace("Steinbacher","Stb").replace("Yburg ","Y"); d.text(((m%360)*z-14,HH+(2 if len(fr)%2 else 17)),n+f" {D_:.0f}",fill=(0,255,0) if D_<25 else (150,150,150),font=FT); fr.append(n)
    for k in range(0,360,10): d.line([(k*z,0),(k*z,6 if k%30 else 14)],fill=(255,255,0)); d.text((k*z+2,0),str(k),fill=(255,255,0),font=FT)
    d.text((4,18),f"{f[:5]} az{az:.0f} v{dv:.0f}",fill=(255,120,0),font=FT,stroke_width=2,stroke_fill=(0,0,0)); return t
B=[pano(a) for a in sys.argv[2:]]; o=Image.new("RGB",(B[0].size[0],sum(b.size[1]+4 for b in B))); y=0
for b in B: o.paste(b,(0,y)); y+=b.size[1]+4
o.save(Q+f"pruef/g_schau/{sys.argv[1]}.jpg",quality=88)
