import numpy as np,sys,math,ctypes,re
from PIL import Image
SP='/PROJEKT/werkstatt'
L=ctypes.CDLL('./ras_licht.dylib');F=ctypes.POINTER(ctypes.c_float)
d=np.load('foto_licht/_geo.npz');A,C,N=d['A'].astype(np.float64),d['C'],d['N']
H=np.load(SP+'/raw/H4b.npy',mmap_mode='r')
def grund(cx,cz,r):
    i0=int((cx+15360)/4-r/4);j0=int((cz+15360)/4-r/4);m=int(r/2);h=np.array(H[j0:j0+m+1,i0:i0+m+1],float);x=(np.arange(m+1)+i0)*4-15360;z=(np.arange(m+1)+j0)*4-15360;XX,ZZ=np.meshgrid(x,z);P=np.stack([XX,h,ZZ],-1);a,b,c,e=P[:-1,:-1],P[:-1,1:],P[1:,1:],P[1:,:-1]
    return np.concatenate([np.stack([a,b,c],2).reshape(-1,3,3),np.stack([a,c,e],2).reshape(-1,3,3)])
def shot(cam,to,fov,out,W=1100,H_=760):
    cam=np.array(cam,float);to=np.array(to,float);f=to-cam;f/=np.linalg.norm(f);r=np.cross(f,[0,1,0]);r/=np.linalg.norm(r);u=np.cross(r,f)
    G=grund(to[0],to[2],240);AA=np.concatenate([A,G]);CC=np.concatenate([C[:,:3],np.tile([[.36,.44,.26]],(len(G),1))]);tw=np.concatenate([N,np.ones(len(G),bool)])
    n=np.cross(AA[:,1]-AA[:,0],AA[:,2]-AA[:,0]);n/=np.linalg.norm(n,axis=1)[:,None]+1e-12;fac=((cam-AA[:,0])*n).sum(1)>0;keep=fac|tw
    P=AA[keep]-cam;nn=np.where(fac[keep][:,None],n[keep],-n[keep]);s=np.array([.35,.75,.55])*np.array([np.sign(cam[0]-to[0]) or 1,1,np.sign(cam[2]-to[2]) or 1]);s/=np.linalg.norm(s);sh=.42+.62*np.clip((nn*s).sum(1),0,1)
    q=np.zeros((len(P),4),np.float32);q[:,:3]=np.clip(CC[keep]*sh[:,None],0,1);t=np.stack([P@r,P@u,P@f],-1).astype(np.float32).reshape(-1,9)
    S=2;img=np.empty((H_*S,W*S,3),np.float32);img[:]=[.60,.74,.92];z=np.zeros((H_*S,W*S),np.float32);t=np.ascontiguousarray(t);L.ras(t.ctypes.data_as(F),q.ctypes.data_as(F),len(t),ctypes.c_float(W*S/2/math.tan(math.radians(fov/2))),W*S,H_*S,img.ctypes.data_as(F),z.ctypes.data_as(F))
    img=img.reshape(H_,S,W,S,3).mean((1,3));Image.fromarray((np.clip(img,0,1)**.9*255).astype('uint8')).save(out)
if __name__=='__main__':
    V={'uebersicht':((1230,260,1470),(1310,186,1590),60),'uebersued':((1330,255,1720),(1310,186,1600),60),
    'abtei':((1281,185,1562),(1272,191,1593),70),'schule':((1284,184,1561),(1312,191,1560),70),'hof':((1284,184,1561),(1248,189,1548),85),'muehle':((1250,184,1588),(1230,189,1590),60),'brunnen':((1283,184.5,1555),(1289.5,184.5,1561),60),
    'kirche':((1290,190,1560),(1330,196,1600),75),'mauer':((1400,186.5,1560),(1405,188,1600),80),'tor':((1290,183,1490),(1290,190,1545),75),
    'figur':((1296,186,1571),(1309,189,1562),45),'boni':((1602,205,1815),(1632,222,1875),65),'bonis':((1690,215,1935),(1640,222,1885),65),'brahms':((1644.5,195.8,1699),(1672,205,1682),60),
    'platz':((1562,190,1722),(1577,194,1708),95),'loewe':((1557,188.7,1706),(1568,194,1695),70),'eck':((1575,189,1706),(1582,196,1726),75),'rat':((1520,189,1680),(1542,196,1655),70),'arkade':((1575,189,1702),(1558,191,1702),65),'back':((1561,189,1688),(1552,195,1698),85),'ueberplatz':((1530,235,1760),(1570,190,1690),60)}
    for k in sys.argv[1:]: shot(*V[k],'foto_licht/_r_%s.png'%k)
