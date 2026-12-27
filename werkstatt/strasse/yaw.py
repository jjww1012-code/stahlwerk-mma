# Blickrichtung (und Standort) von 360-Grad-Fotos aus der Dachkante gegen den Himmel bestimmen
#  yaw.py test   |  yaw.py <pid> ...   -> yaw.json {pid:[dx,dz,daz,guete,abstand]}
import json,math,os,sys,numpy as np
from PIL import Image
os.chdir(os.path.dirname(os.path.abspath(__file__)))
W=[h for h in json.load(open("../orte/haeuser_weit.json")) if h["ar"]>12]; M=json.load(open("mass2.json")); YF=os.environ.get('YF','yaw.json'); A=json.load(open("weit.json"))
C=np.array([h["c"] for h in W]); N=720   # halbe Grad
HO=np.array([(M[str(h["id"])]["H"]+min(3.5,.22*math.sqrt(h["ar"]))) if str(h["id"]) in M else (3. if h["ar"]<45 else 7.5) for h in W])
from pyproj import Transformer
T=Transformer.from_crs(4326,25832,always_xy=True)
def ort(pid): e,n=T.transform(*A[pid]["c"]); return e-444000,-(n-5401000)
KIP=json.load(open("kipp.json")) if os.path.exists("kipp.json") else {}
_X,_Y=np.meshgrid(np.arange(N)/2-180,90-np.arange(360)/2)
def himmel(pid):
    im=Image.open(f"sd/{pid}.jpg").convert("RGB").resize((N,360)); a=np.asarray(im).astype(float)
    if KIP.get(pid):
        from kipp import dreh
        u,e=dreh(_X,_Y,*KIP[pid][:2]); a=a[((90-e)*2).round().astype(int).clip(0,359),((u+180)*2).round().astype(int)%N]
    r,g,b=a[...,0],a[...,1],a[...,2]
    L=a.mean(2); gy=np.abs(np.diff(L,axis=0,prepend=L[:1])); blau=(b>r+8)&(b>=g-2)&(L>85); hell=(L>205)&(np.abs(r-b)<30); s=(blau|hell)&(gy<26)
    out=np.zeros(N)
    for x in range(N):
        c=s[:,x]; y=20; fehl=0   # ab 80 Grad Hoehe nach unten
        while y<185 and fehl<3: fehl=0 if c[y] else fehl+1; y+=1
        out[x]=max(0,90-(y-fehl)*.5)
    return np.minimum(out,55)   # Spalte 0 = az-180
def profil(x,z,R=90):
    i=np.where(np.hypot(C[:,0]-x,C[:,1]-z)<R)[0]; o=np.zeros(N)
    for k in i:
        p=np.array(W[k]["p"]); q=[]
        for a,b in zip(p[:-1],p[1:]):
            n=max(2,int(np.hypot(*(b-a))/.7)); t=np.linspace(0,1,n)[:,None]; q.append(a+(b-a)*t)
        q=np.concatenate(q); dx,dz=q[:,0]-x,q[:,1]-z; d=np.maximum(np.hypot(dx,dz),1.5); az=(np.degrees(np.arctan2(dx,-dz))*2).round().astype(int)%N; el=np.degrees(np.arctan2(HO[k]-2.3,d)); np.maximum.at(o,az,el)
        # Luecken zwischen den Punkten fuellen
        for j in range(1,3): np.maximum.at(o,(az+j)%N,el)
    return np.minimum(np.maximum(o,0),55)
def best(h,x,z,gr=((0,0),),az=None,spann=75):
    B=[]
    hh=np.sqrt(h); hh=(hh-hh.mean())/(hh.std()+1e-6); F=np.conj(np.fft.rfft(hh))
    for dx,dz in gr:
        p=np.sqrt(profil(x+dx,z+dz)); 
        if p.std()<.2: continue
        p=(p-p.mean())/p.std(); c=np.fft.irfft(np.fft.rfft(p)*F,N)/N; v=((np.arange(N)/2+180-az+180)%360)-180; c=c-.0012*np.abs(v); c[np.abs(v)>spann]=-1; k=int(c.argmax()); d=c.copy(); d[[(k+j)%N for j in range(-24,25)]]=-1; B.append((c[k],k,c[k]-d.max(),dx,dz))
    return max(B) if B else None
def loese(pid):
    x,z=ort(pid); az=A[pid]["az"]; h=himmel(pid); g=[(i*2.,j*2.) for i in range(-2,3) for j in range(-2,3)]; b=best(h,x,z,g,az)
    if not b: return None
    # Spalte 0 des Bildes ist Welt-Azimut k/2 ; Bildmitte = k/2+180
    a1=(b[1]/2+180)%360; f=best(h,x+b[3],z+b[4],[(i,j) for i in(-1.,0.,1.) for j in(-1.,0.,1.)],a1,12); c=f if f and f[0]>=b[0]-.0012*75 else None
    if c: return [b[3]+c[3],b[4]+c[4],round((c[1]/2+180-az+180)%360-180,1),round(float(b[0]),3),round(float(b[2]),3)]
    return [b[3],b[4],round((b[1]/2+180-az+180)%360-180,1),round(float(b[0]),3),round(float(b[2]),3)]
def alle(pids):
    Y=json.load(open(YF)) if os.path.exists(YF) else {}; J=[q for q in dict.fromkeys(pids) if q not in Y and A[q]["fov"]>300 and os.path.exists(f"sd/{q}.jpg")]
    from multiprocessing import get_context
    if J:
        with get_context("fork").Pool(3) as P:
            for q,r in zip(J,P.imap(loese,J,4)): Y[q]=r
        json.dump(Y,open(YF+".neu","w")); os.replace(YF+".neu",YF)
    return Y
if __name__=="__main__":
    if sys.argv[1]=="test":
        G={}; E=[]
        for f in ("h_pose","k_pose","f_pose"):
            p=f"../neu/{f}.json"
            if os.path.exists(p): G.update({k:v for k,v in json.load(open(p)).items() if len(v)==3})
        for pid,v in G.items():
            pid=next((q for q in A if q.startswith(pid)),None)
            if not pid or A[pid]["fov"]<300 or not os.path.exists(f"sd/{pid}.jpg"): continue
            r=loese(pid)
            if r: E.append((abs((r[2]-v[2]+180)%360-180),abs(v[2]),r[3],r[4],pid[:8],round(v[2]),r[2]))
        for g in (0,.05,.1,.15):
            S=[e for e in E if e[3]>=g and e[2]>.4]; print("Abstand >=",g,"Fotos",len(S),"<8 Grad:",sum(e[0]<8 for e in S),"<15:",sum(e[0]<15 for e in S),"Median",round(float(np.median([e[0] for e in S])),1),"| Kompass allein <8:",sum(e[1]<8 for e in S),"Median",round(float(np.median([e[1] for e in S])),1))
        for e in sorted(E)[-1:]: print([round(q,2) if isinstance(q,float) else q for q in e])
    if sys.argv[1]=="alle":
        Y=alle([f[:-4] for f in os.listdir("sd") if f.endswith(".jpg") and f[:-4] in A]); V=[v for v in Y.values() if v]; print(len(Y),"gut",sum(v[3]>.42 for v in V),"davon Kompass >15 Grad falsch",sum(v[3]>.42 and abs(v[2])>15 for v in V))
