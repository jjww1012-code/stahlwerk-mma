import numpy as np,sys,math
from PIL import Image
d=np.load('foto_leo/_geo.npz');A,C,N=d['A'],d['C'],d['N']
def shot(cam,to,fov,out,W=960,H=640,bg=True):
    cam=np.array(cam,float);to=np.array(to,float);f=to-cam;f/=np.linalg.norm(f);r=np.cross(f,[0,1,0]);r/=np.linalg.norm(r);u=np.cross(r,f)
    n=np.cross(A[:,1]-A[:,0],A[:,2]-A[:,0]);ln=np.linalg.norm(n,axis=1)+1e-12;n=n/ln[:,None]
    fac=((cam-A[:,0])*n).sum(1)>0; keep=fac|N
    P=A[keep]-cam;c=C[keep];nn=n[keep]; nn=np.where(fac[keep][:,None],nn,-nn)
    s=np.array([.35,.75,.55]);s/=np.linalg.norm(s);sh=.45+.65*np.clip((nn*s).sum(1),0,1)
    X=P@r;Y=P@u;Z=P@f;ok=(Z>.3).all(1);X,Y,Z,c,sh,nn=X[ok],Y[ok],Z[ok],c[ok],sh[ok],nn[ok];k=W/2/math.tan(math.radians(fov/2))
    sx=W/2+X/Z*k;sy=H/2-Y/Z*k
    img=np.zeros((H,W,3));img[:]=[.55,.7,.9];zb=np.full((H,W),1e9)
    # Boden (Gelaende) als grobe Ebene
    order=np.argsort(c[:,3]<1)
    for i in order:
        x0=max(int(sx[i].min()),0);x1=min(int(sx[i].max())+1,W-1);y0=max(int(sy[i].min()),0);y1=min(int(sy[i].max())+1,H-1)
        if x1<x0 or y1<y0: continue
        ax,bx,cx=sx[i];ay,by,cy=sy[i];D=(by-cy)*(ax-cx)+(cx-bx)*(ay-cy)
        if abs(D)<1e-9: continue
        gx,gy=np.meshgrid(np.arange(x0,x1+1)+.5,np.arange(y0,y1+1)+.5)
        a=((by-cy)*(gx-cx)+(cx-bx)*(gy-cy))/D;b=((cy-ay)*(gx-cx)+(ax-cx)*(gy-cy))/D;g=1-a-b;m=(a>=0)&(b>=0)&(g>=0)
        if not m.any(): continue
        iz=a/Z[i,0]+b/Z[i,1]+g/Z[i,2];z=1/np.where(iz>0,iz,1e-9);t=zb[y0:y1+1,x0:x1+1];m&=z<t
        if not m.any(): continue
        col=c[i,:3]*sh[i]; al=c[i,3]; im=img[y0:y1+1,x0:x1+1]
        if np.allclose(c[i,:3],.45): # Belag
            px=cam[0]+r[0]*((gx-W/2)/k*z)+u[0]*((H/2-gy)/k*z)+f[0]*z;pz=cam[2]+r[2]*((gx-W/2)/k*z)+u[2]*((H/2-gy)/k*z)+f[2]*z
            q0=(px*.9017-pz*.4321)/4.6;q1=(px*.4321+pz*.9017)/3.3;ro=np.floor(q1);q0=q0+.35*(ro%3);i0=np.floor(q0);h=np.abs(np.sin((i0*127.1+ro*311.7)%6.283)*43758.5)%1;ch=(i0+ro)%2
            v=np.where(ch<.5,np.where(h>.28,.62,.49),np.where(h>.25,.39,.49));im[m]=(v*sh[i])[m][:,None]*np.array([1,.99,.96]);t[m]=z[m];continue
        if al<1: im[m]=im[m]*(1-al)+col*al
        else:
            if 2.5<=al<2.8: col=np.array([.45,.38,.3])
            elif al>=2.8: col=np.array([1,.95,.8])
            im[m]=np.clip(col,0,1);t[m]=z[m]
    Image.fromarray((np.clip(img,0,1)*255).astype('uint8')).save(out)
V={'a':((131,163.8,-163),(149,171,-196),60),'b':((163,169.5,-155),(154,168,-194),72),'c':((163,170,-155),(128,165,-186),72),'d':((118.5,163,-155),(134,162.2,-172),65),'e':((147,163,-168),(127,162,-167),50),'f':((139,163,-214),(156,170,-215),80)}
for k in sys.argv[1]: shot(*V[k],'foto_leo/_r_%s.png'%k)
