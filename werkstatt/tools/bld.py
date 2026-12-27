# building polygons -> render arrays
import numpy as np, math
import mapbox_earcut as ec
FN={"1010":"haus","1123":"laden","2463":"garage","2723":"schuppen","1610":"dach"}
WALL=[(0.93,0.90,0.82),(0.95,0.87,0.70),(0.88,0.80,0.66),(0.96,0.94,0.90),(0.86,0.74,0.60),(0.93,0.80,0.68),(0.80,0.78,0.72),(0.90,0.84,0.76),(0.78,0.66,0.54),(0.92,0.90,0.86),(0.84,0.86,0.82),(0.95,0.91,0.78)]
TILE=[(0.50,0.24,0.16),(0.44,0.21,0.15),(0.56,0.30,0.20),(0.38,0.22,0.17),(0.47,0.27,0.19)]
SLATE=[(0.20,0.21,0.24),(0.25,0.25,0.27),(0.22,0.24,0.26)]
def style(f,h,x,z,seed):
    c=int((f or "31001_1010").split("_")[-1]); r=math.hypot(x-150,z+100)
    old=r<1100 or (r<2300 and seed%3==0)
    if c in(2463,): return 4
    if c in(2723,1610,2721,2724,2729,2721): return 4
    if 3040<=c<3050 or c in(3031,): return 5
    if c==1400: return 7
    if 2100<=c<2200 or c in(2142,2143,2720): return 3
    if old and h>9.5:
        return 6 if (c in(1123,2050,2051,2081,2071,2020,2030,2010) or (r<420 and seed%4)) else 1
    if c in(2020,2050,2052,2054,3010,3012,3013,3014,3015,3020,3021,3022,3023,3036,3051,3060,3065,3240,2060,2461): return 2
    if c==1123: return 6 if h>9 else 0
    if h<13 and seed%13==0 and r>1500: return 8
    return 0
def tri(P,rings):
    """P: list of 3D rings (game coords) -> verts, tri idx, normal"""
    v=np.concatenate(P); 
    o=P[0]; n=np.zeros(3); q=np.roll(o,-1,0); d=o-o[0]; e=q-o[0]; n=np.cross(d,e).sum(0); l=np.linalg.norm(n)
    if l<1e-3: return None
    n/=l
    if len(v)==3: return v,np.array([0,1,2]),n
    a=np.argmax(np.abs(n)); 
    p=v[:,[(1,2),(2,0),(0,1)][a]]*(1 if n[a]>0 else -1) if False else v[:,[(1,2),(2,0),(0,1)][a]]
    t=ec.triangulate_float64(p.astype(np.float64),np.cumsum([len(r) for r in P]).astype(np.uint32)).astype(np.int64)
    if len(t)==0: return None
    # orientation: make tri normals agree with n
    A=v[t[0::3]];B=v[t[1::3]];C=v[t[2::3]]; s=np.einsum("ij,j->i",np.cross(B-A,C-A),n)
    t=t.reshape(-1,3); t[s<0]=t[s<0][:,[0,2,1]]
    return v,t.reshape(-1),n
class Mesh:
    def __init__(s): s.v=[];s.n=[];s.u=[];s.u2=[];s.c=[];s.i=[];s.k=0
    def add(s,v,t,n,u,u2,c):
        m=len(v); s.v.append(v); s.n.append(np.broadcast_to(n,(m,3))); s.u.append(u); s.u2.append(np.broadcast_to(u2,(m,2))); s.c.append(np.broadcast_to(np.array(c,np.uint8),(m,4))); s.i.append(t.reshape(-1,3)[:,[0,2,1]].reshape(-1)+s.k); s.k+=m
    def secs(s,p):
        if not s.k: return {}
        f=lambda a,t:np.concatenate(a).astype(t)
        return {p+"v":f(s.v,np.float32).round(3),p+"n":f(s.n,np.float32).round(3),p+"u":f(s.u,np.float32).round(3),p+"w":f(s.u2,np.float32).round(3),p+"c":f(s.c,np.uint8),p+"i":f(s.i,np.int32)}
def rgba(c,st,j=0.0): return [int(max(0,min(1,k+j))*255) for k in c]+[st]
def carve(M,v,n,boxes,s0,L_,e,base,col):
    from shapely.geometry import Polygon,box as Bx
    d=np.array([n[2],0,-n[0]]); d/=np.linalg.norm(d); sv=v@d; o=v[0]-d*sv[0]; P=None
    for cx,cz,ux,uz,hw,hd,y0,y1 in boxes:
        a,b=-1e9,1e9; px,pz=o[0]-cx,o[2]-cz; ok=True
        for ax,az,h in((ux,uz,hw),(-uz,ux,hd)):
            q=px*ax+pz*az; g=d[0]*ax+d[2]*az
            if abs(g)<1e-6: ok&=abs(q)<=h; continue
            t0,t1=sorted(((-h-q)/g,(h-q)/g)); a=max(a,t0); b=min(b,t1)
        if not ok or b-a<.02 or b<sv.min() or a>sv.max() or v[:,1].min()>y1 or v[:,1].max()<y0: continue
        if P is None: P=Polygon(np.stack([sv,v[:,1]],1)).buffer(0)
        P=P.difference(Bx(a,y0,b,y1))
    if P is None: return False
    for g in getattr(P,"geoms",[P]):
        if g.geom_type!="Polygon" or g.area<.01: continue
        rs=[np.array(g.exterior.coords)[:-1]]+[np.array(i.coords)[:-1] for i in g.interiors]
        R=[np.stack([o[0]+d[0]*r[:,0],r[:,1],o[2]+d[2]*r[:,0]],1) for r in rs]; t=ec.triangulate_float64(np.concatenate(rs).astype(np.float64),np.cumsum([len(r) for r in rs]).astype(np.uint32)).astype(np.int64)
        w=np.concatenate(R); A,B,C=w[t[0::3]],w[t[1::3]],w[t[2::3]]; k=np.einsum("ij,j->i",np.cross(B-A,C-A),n); t=t.reshape(-1,3); t[k<0]=t[k<0][:,[0,2,1]]
        M.add(w,t.reshape(-1),n,np.stack([w@d-s0,w[:,1]-base],1),(L_,e),col)
    return True
def add_building(M,b,wallc=None,roofc=None,st=None,boxes=()):
    allp=[r[0] for r in b["w"]] or [r[0] for r in b["r"]]
    al=np.concatenate(allp); base=al[:,1].min(); top=max(al[:,1].max(),max((r[0][:,1].max() for r in b["r"]),default=0)); cx,cz=(al[:,0].min()+al[:,0].max())/2,(al[:,2].min()+al[:,2].max())/2
    h=top-base; seed=(int(abs(cx)*7.3)*73856093^int(abs(cz)*5.1)*19349663)&0xffff
    if st is None: st=style(b["f"],h,cx,cz,seed)
    r=math.hypot(cx-150,cz+100); w=wallc or WALL[seed%len(WALL)]
    if st==4: w=(0.62,0.58,0.52) if seed%3 else (0.80,0.78,0.74)
    if st==3: w=[(0.70,0.72,0.74),(0.82,0.82,0.80),(0.60,0.66,0.70)][seed%3]
    if st in(5,7): w=(0.66,0.50,0.40) if seed%2 else (0.80,0.72,0.60)
    sh=((seed>>4)%16)/255
    ang=0
    for R in b["w"]:
        t=tri(R,None)
        if t is None: continue
        v,ix,n=t
        d=np.array([n[2],0,-n[0]]); l=np.linalg.norm(d)
        if l<1e-3: continue
        d/=l; s=v@d; s0=s.min(); L_=s.max()-s0
        hi=v[:,1]; e=1e9
        for m in(s<s0+.15,s>s.max()-.15): e=min(e,hi[m].max())
        if boxes and len(R)==1 and carve(M,v,n,boxes,s0,L_,e-base,base,rgba(w,st*8+(seed%8),sh)): continue
        M.add(v,ix,n,np.stack([s-s0,hi-base],1),(L_,e-base),rgba(w,st*8+(seed%8),sh))
    for R in b["r"]:
        t=tri(R,None)
        if t is None: continue
        v,ix,n=t
        if n[1]<0: n=-n; ix=ix.reshape(-1,3)[:,[0,2,1]].reshape(-1)
        flat=n[1]>0.985
        if flat: c=(0.42,0.42,0.41); u=v[:,[0,2]]; rt=0
        else:
            d=np.array([n[2],0,-n[0]]); d/=np.linalg.norm(d); up=np.cross(d,n); u=np.stack([v@d,v@up],1)
            sl=(st in(1,6) and seed%5<3 and r<1300) or st==5 and seed%2 or st==2; c=SLATE[seed%3] if sl else TILE[seed%5]; rt=2 if sl else 1
            if st==3: c=(0.45,0.46,0.48); rt=3
        M.add(v,ix,n,u,(0,0),rgba(roofc or c,200+rt*8+(seed%8),sh*.5))
    return dict(c=(cx,cz),base=base,h=h,st=st)
def extrude(rs,y0,h,roof="flat"):
    """OSM footprint rings (x,z) -> building dict in game coords"""
    from shapely.geometry import Polygon
    w=[];o=[]
    R=[]
    for k,r in enumerate(rs):
        r=np.asarray(r,float); 
        if np.allclose(r[0],r[-1]): r=r[:-1]
        if len(r)<3: return None
        a=0.5*np.sum(r[:,0]*np.roll(-r[:,1],-1)-np.roll(r[:,0],-1)*(-r[:,1]))   # in E,N
        if (a<0)==(k==0): r=r[::-1]
        R.append(r)
        for i in range(len(r)):
            p,q=r[i],r[(i+1)%len(r)]
            if np.hypot(*(p-q))<.05: continue
            w.append([np.array([[p[0],y0,p[1]],[q[0],y0,q[1]],[q[0],y0+h,q[1]],[p[0],y0+h,p[1]]],np.float32)])
    r0=R[0]
    if roof!="flat" and len(R)==1:
        P=Polygon(r0); m=P.minimum_rotated_rectangle
        if P.is_valid and m.area>0 and P.area/m.area>.8 and len(r0)<=8:
            # hip roof on oriented bbox projected per footprint edge towards ridge
            q=np.array(m.exterior.coords)[:4]; a,bb=np.linalg.norm(q[1]-q[0]),np.linalg.norm(q[2]-q[1])
            if a<bb: q=np.roll(q,-1,0); a,bb=bb,a
            mid0=(q[0]+q[3])/2; mid1=(q[1]+q[2])/2; d=(mid1-mid0)/a; ins=min(bb*.5,a*.45) if roof in("hip","mansard") else 0
            A=mid0+d*ins; B=mid1-d*ins; rh=min(bb*.42,5.5)
            top=lambda p:np.array([p[0],y0+h+rh,p[1]]); lo=lambda p:np.array([p[0],y0+h,p[1]])
            for f in([lo(q[0]),lo(q[1]),top(B),top(A)],[lo(q[2]),lo(q[3]),top(A),top(B)],[lo(q[1]),lo(q[2]),top(B)],[lo(q[3]),lo(q[0]),top(A)]):
                o.append([np.array(f,np.float32)])
            return dict(w=w,r=o)
    o.append([np.array([[p[0],y0+h,p[1]] for p in r],np.float32) for r in R])
    return dict(w=w,r=o)
