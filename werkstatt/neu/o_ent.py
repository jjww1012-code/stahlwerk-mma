# o_ent.py ziel pid:az:fov:hoch:S:xl,yl,xr,yr:L:H[:boden[:dy]] ...  zwei Punkte der Wand auf gleicher Hoehe (auch oberhalb der Kamera), L = ihr Abstand; boden = Hoehe des Bodens am Haus ueber der Strasse (Kamera 2.1 m), dy = rechter Punkt hoeher um dy
import sys,os,json,math; sys.path.insert(0,os.environ["SP"]+"/neu"); from o_sicht import *
def strahl(x,y,az,fov,hoch,S):
    f=S/2/math.tan(math.radians(fov/2)); X=x-S/2; Y=S/2-y; t=math.radians(hoch); fy=f*math.cos(t)-Y*math.sin(t); uy=Y*math.cos(t)+f*math.sin(t); a=math.radians(az); return np.array([X*math.cos(a)+fy*math.sin(a),uy,X*math.sin(a)-fy*math.cos(a)])
def ent(pid,az,fov,hoch,S,kl,L,H,boden=0,dy=0,li=.8,re=.8,W=1000,Hm=1000):
    a,b=strahl(kl[0],kl[1],az,fov,hoch,S),strahl(kl[2],kl[3],az,fov,hoch,S); s_=1 if a[1]>0 else -1; a/=abs(a[1]); b/=abs(b[1]); k=L/np.linalg.norm((a-b)[[0,2]])
    for _ in range(40): k=L/np.linalg.norm((a-b*(k+s_*dy)/k)[[0,2]])
    p=a*k; q=b*(k+s_*dy); g=-2.1+boden; hk=p[1]-g
    s=min(W/(L+li+re),Hm/(H+1.5)); w,h=int((L+li+re)*s),int((H+1.5)*s); X,Y=np.meshgrid(np.arange(w)/s-li,H+1-np.arange(h)/s); d=(q-p)[[0,2]]/L; vx=p[0]+d[0]*X; vz=p[2]+d[1]*X; vy=Y+g
    o=Image.fromarray(probe(lad(pid),PA[pid][2],360,np.degrees(np.arctan2(vx,-vz)),np.degrees(np.arctan2(vy,np.hypot(vx,vz))))); D=ImageDraw.Draw(o,"RGBA")
    for v in range(-int(li),int(L+re)+1): x=(v+li)*s; D.line([(x,0),(x,h)],fill=(255,255,0,70 if v%5 else 170)); D.text((x+2,h-15),str(v),fill=(255,255,0),font=F,stroke_width=2,stroke_fill=(0,0,0))
    for v in range(0,int(H+1)+1): y=(H+1-v)*s; D.line([(0,y),(w,y)],fill=(0,255,255,70 if v%5 else 170)); D.text((1,y-14),str(v),fill=(0,255,255),font=F,stroke_width=2,stroke_fill=(0,0,0))
    x=(L+li)*s; D.line([(x,0),(x,h)],fill=(255,0,200,220)); print(pid[:4],"Punkte liegen",round(float(hk),2),"m ueber Boden, Abstand",round(float(np.linalg.norm(((p+q)/2)[[0,2]])),1),"Peilung Wand",round(math.degrees(math.atan2(d[0],-d[1]))%360,1)); return o
if __name__=="__main__":
    voll=lambda s:next(p for p in PA if p.startswith(s)); B=[]
    for a in sys.argv[2:]:
        q=a.split(":"); r=q[10].split(",") if len(q)>10 else (.8,.8); B.append(ent(voll(q[0]),float(q[1]),float(q[2]),float(q[3]),float(q[4]),[float(v) for v in q[5].split(",")],float(q[6]),float(q[7]),float(q[8] or 0) if len(q)>8 else 0,float(q[9] or 0) if len(q)>9 else 0,float(r[0]),float(r[1])))
    neben(B,sys.argv[1])
