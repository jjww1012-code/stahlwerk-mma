# t_mess.py pid:az:fov:hoch nx,nz ox,oz L pxA pxB refx,refy,refH  px,py px,py ... : Bildpunkte -> Wandmeter (Drehung und Abstand aus den zwei Wandkanten nachgestellt)
import sys,os,math; sys.path.insert(0,os.environ["SP"]+"/neu"); import o_sicht as Q; import numpy as np
def mess(sicht,n,o,L,a,b,ref,P,S=950):
    q=sicht.split(":"); pid=next(p for p in Q.PA if p.startswith(q[0])); cx,cz=Q.PA[pid][:2]; az,fov,ho=map(float,q[1:4]); f=S/2/math.tan(math.radians(fov/2)); t=math.radians(ho)
    n=np.array(n)/np.hypot(*n); d=np.array([n[1],-n[0]]); o=np.array(o)
    def hit(px,py,dl,s):
        X=px-S/2; Y=S/2-py; Fz=f*math.cos(t)-Y*math.sin(t); U=f*math.sin(t)+Y*math.cos(t); B=math.radians(az+dl)+math.atan2(X,Fz); r=math.hypot(X,Fz); w=np.array([math.sin(B),-math.cos(B)]); c=np.array([cx,cz])+n*s
        k=((o-c)@n)/(w@n); return ((c+w*k-o)@d, k*U/r)
    best=min(((abs(hit(a,475,dl,s)[0])+abs(hit(b,475,dl,s)[0]-L)+.02*abs(dl)+.05*abs(s),dl,s) for dl in np.arange(-15,15.1,.25) for s in np.arange(-5,8,.1)))
    _,dl,s=best; h0=ref[2]-hit(ref[0],ref[1],dl,s)[1]
    return best,[(round(hit(x,y,dl,s)[0],2),round(hit(x,y,dl,s)[1]+h0,2)) for x,y in P]
if __name__=="__main__":
    z=lambda s:[float(v) for v in s.split(",")]; a=sys.argv; b,r=mess(a[1],z(a[2]),z(a[3]),float(a[4]),float(a[5]),float(a[6]),z(a[7]),[z(p) for p in a[8:]]); print("Rest,Drehung,Schub",[round(float(v),2) for v in b]); [print(p,"->",float(q[0]),float(q[1])) for p,q in zip(a[8:],r)]
