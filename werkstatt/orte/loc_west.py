import json,math,pickle,sys,numpy as np
from lod_west import tile
from shapely.geometry import Polygon
H={h['id']:h for h in json.load(open('orte/haeuser_weit.json'))}
def frame(name,o,u,ids,lod=None):
    u=np.array(u,float);u/=np.linalg.norm(u); v=np.array([-u[1],u[0]])   # rechts von u (x,z): aussen
    print('=====',name,'o',o,'u',u.round(4),'v',v.round(4),'KACHEL',math.floor(o[0]/512),math.floor(o[1]/512))
    L=lambda p:[ (round(float(np.dot(np.array(q)-o,u)),1),round(float(np.dot(np.array(q)-o,v)),1)) for q in p]
    for i in ids: print(i,H[i]['a'],L(H[i]['p'][:-1]))
    if lod:
        for b in pickle.load(open(tile(*o),'rb')):
            if not b['r']: continue
            P=np.concatenate([p[0] for p in b['r']]); c=(P[:,0].mean(),-P[:,1].mean())
            if math.hypot(c[0]-lod[0],c[1]-lod[1])>lod[2]: continue
            W=np.concatenate([p[0] for p in b['w']]) if b['w'] else P
            print('LOD base',W[:,2].min().round(1))
            for p in b['r'][:8]: q=p[0]; print('   ',[(a,b_,round(float(z),1)) for (a,b_),z in zip(L(np.c_[q[:,0],-q[:,1]]),q[:,2])][:14])
if __name__=='__main__':
    p=H[63209118]['p']; 
    frame('bhf',np.array([-3419.5,-3410.0]),(33.7,-62.3),[63209118,233518177,233518178,233518180,233518179,346284869,346284871,1417401104,1417037175,321539157,346552307],(-3405,-3445,45))
    frame('bern',np.array([-948.3,-1617.3]),(33,-25),[203289630],None)
    frame('dion',np.array([-3125.0,-3361.0]),(38,-9.3),[100623226,1228016887])
    frame('drei',np.array([-1497.5,-2101.5]),(13,-21),[203289629])
    frame('frie',np.array([-3019,-2625]),(1,0),[173320386],(-3019,-2625,12))
    frame('auto',np.array([-4245,-5662]),(1,0),[25092439],(-4245,-5662,12))
    frame('term',np.array([-11006.1,-2180.6]),(.5394,-.8420),[6615979,1080829711,1492423732,44646505,44646503],(-11010,-2190,90))
    frame('feuer',np.array([-10871,-2539]),(1,0),[47426072],(-10871,-2539,25))
