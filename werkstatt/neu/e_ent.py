# Entzerren ueber 2 Klicks auf die Hausecken unten.  Auftraege als Argumente: pid:az:fov:hoch:S:xl,yl,xr,yr:L:H[:dy_rechts]   S = Bildgroesse der Vorlage (quadratisch); mehrere Auftraege -> nebeneinander
import sys,os,json,math; sys.path.insert(0,os.environ["SP"]+"/neu"); from e_sicht import *
def strahl(x,y,az,fov,hoch,S):
    f=S/2/math.tan(math.radians(fov/2)); X=x-S/2; Y=S/2-y; t=math.radians(hoch); fy=f*math.cos(t)-Y*math.sin(t); uy=Y*math.cos(t)+f*math.sin(t); a=math.radians(az); return np.array([X*math.cos(a)+fy*math.sin(a),uy,X*math.sin(a)-fy*math.cos(a)])   # Ost,hoch,Sued
def ent(pid,az,fov,hoch,S,kl,L,H,dy=0,W=1000,Hm=1000,rand=.8):
    a,b=strahl(kl[0],kl[1],az,fov,hoch,S),strahl(kl[2],kl[3],az,fov,hoch,S); a/=-a[1]; b/=-b[1]; kh=L/np.linalg.norm(a-b)
    for _ in range(30): kh=L/ np.linalg.norm((a-b*(kh-dy)/kh)[[0,2]])
    p=a*kh; q=b*(kh-dy); s=min(W/(L+2*rand),Hm/(H+1.5)); w,h=int((L+2*rand)*s),int((H+1.5)*s); X,Y=np.meshgrid(np.arange(w)/s-rand,H+1-np.arange(h)/s); d=(q-p)[[0,2]]/L; vx=p[0]+d[0]*X; vz=p[2]+d[1]*X; vy=Y-kh
    o=Image.fromarray(probe(lad(pid),PA[pid][2],360,np.degrees(np.arctan2(vx,-vz)),np.degrees(np.arctan2(vy,np.hypot(vx,vz))))); D=ImageDraw.Draw(o,"RGBA")
    for v in range(0,int(L+rand)+1): x=(v+rand)*s; D.line([(x,0),(x,h)],fill=(255,255,0,70 if v%5 else 170)); D.text((x+2,h-15),str(v),fill=(255,255,0),font=F,stroke_width=2,stroke_fill=(0,0,0))
    for v in range(0,int(H+1)+1): y=(H+1-v)*s; D.line([(0,y),(w,y)],fill=(0,255,255,70 if v%5 else 170)); D.text((1,y-14),str(v),fill=(0,255,255),font=F,stroke_width=2,stroke_fill=(0,0,0))
    x=(L+rand)*s; D.line([(x,0),(x,h)],fill=(255,0,200,220)); print(pid[:4],"Kamerahoehe",round(kh,2),"Abstand",round(float(np.linalg.norm(((p+q)/2)[[0,2]])),1)); return o
voll=lambda s:next(p for p in PA if p.startswith(s))
B=[]
for a in sys.argv[2:]:
    q=a.split(":"); L,H=float(q[6]),float(q[7]); B.append(ent(voll(q[0]),float(q[1]),float(q[2]),float(q[3]),float(q[4]),[float(v) for v in q[5].split(",")],L,H,float(q[8]) if len(q)>8 else 0))
neben(B,sys.argv[1])
