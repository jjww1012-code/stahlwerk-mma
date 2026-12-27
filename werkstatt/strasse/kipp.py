# Neigung der 360-Grad-Fotos (Nicken, Rollen) aus senkrechten Hauskanten:  kipp.py liste_x.json ... -> kipp.json {pid:[tx,ty]}
import json,math,os,sys,numpy as np
from PIL import Image
def dreh(yaw,el,tx,ty):   # Weltrichtung relativ zur Bildmitte -> Bildrichtung (Grad)
    a,e=np.radians(yaw),np.radians(el); x,y,z=np.cos(e)*np.sin(a),np.sin(e),np.cos(e)*np.cos(a); p,r=math.radians(tx),math.radians(ty)
    y,z=y*math.cos(p)-z*math.sin(p),y*math.sin(p)+z*math.cos(p); x,y=x*math.cos(r)-y*math.sin(r),x*math.sin(r)+y*math.cos(r)
    return np.degrees(np.arctan2(x,z)),np.degrees(np.arcsin(np.clip(y,-1,1)))
_D=os.path.dirname(os.path.abspath(__file__))+"/"
X,Y=np.meshgrid(np.arange(-180,180,.3),np.arange(40,-8,-.3))
def lot(g,t):
    a,e=dreh(X,Y,*t); h,w=g.shape; u=g[((.5-e/180)*h).astype(int).clip(0,h-1),((a/360+.5)*w).astype(int)%w]
    gx=u[1:-1,2:]-u[1:-1,:-2]; gy=u[2:,1:-1]-u[:-2,1:-1]; m=np.hypot(gx,gy); k=(m>30)&(np.abs(gy)<np.abs(gx)*.14); return float(np.minimum(m,120)[k].sum())+2.*float((np.abs(np.minimum(np.abs(gx),80).mean(0))**1.5).sum())
def eins(pid):
    try: g=np.asarray(Image.open(f"sd/{pid}.jpg").convert("L").resize((1400,700))).astype(float)
    except Exception: return pid,None
    b0=b=(lot(g,(0,0)),(0,0))
    for s,r in((4,3),(1.5,2),(.5,2)):
        c=b[1]
        for i in range(-r,r+1):
            for j in range(-r,r+1): t=(c[0]+i*s,c[1]+j*s); b=max(b,(lot(g,t),t))
    return pid,[round(b[1][0],2),round(b[1][1],2),round(b[0]/max(b0[0],1),3)]
def alle(pids):
    K=json.load(open("kipp.json")) if os.path.exists("kipp.json") else {}; J=[p for p in dict.fromkeys(pids) if p not in K]
    from multiprocessing import get_context
    if J:
        with get_context("fork").Pool(3) as P:
            for p,v in P.imap(eins,J,2): K[p]=v
        json.dump(K,open("kipp.json.neu","w")); os.replace("kipp.json.neu","kipp.json")
    return K
if __name__=="__main__":
    os.chdir(_D)
    os.environ["YAW"]="1"; import gerade; I=[i for f in sys.argv[1:] for i in json.load(open(f))]; P=[q[1] for i in I for q in gerade.Z.get(i,[])]; K=alle(P); print(len(P),"Fotos; Beispiele",[K[p] for p in P[:8]])
