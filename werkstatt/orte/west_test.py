import sys; sys.path[:0]=['/PROJEKT/werkstatt/orte/tools_kur','/PROJEKT/werkstatt/orte','/PROJEKT/werkstatt/tools']
import os; os.chdir('/PROJEKT/werkstatt/orte')
from gd import *
import gd
from spiel_west import hgt
class WW:
    def height(s,x,z): return float(hgt(x,z))
G.world=WW()
e=env()
class PV(L):
    def __init__(s,a=()): super().__init__(a)
class Furn:
    @staticmethod
    def wall(b,x0,x1,y0,y1,z,n,holes,c,m="plaster"):
        assert n==1
        xs=sorted({x0,x1,*[h[0] for h in holes],*[h[1] for h in holes]}); xs=[x for x in xs if x0<=x<=x1]
        for h in holes: assert h[0]>=x0-1e-6 and h[1]<=x1+1e-6 and h[2]>=y0-1e-6 and h[3]<=y1+1e-6,("Loch ausserhalb",h,(x0,x1,y0,y1))
        for i in range(len(xs)-1):
            a,c2=xs[i],xs[i+1]
            if c2-a<1e-5: continue
            mid=(a+c2)/2; cut=sorted([h for h in holes if h[0]<mid<h[1]],key=lambda h:h[2]); y=y0
            for h in cut:
                if h[2]>y+1e-5: b.quad(V3(a,y,z),V3(c2,y,z),V3(c2,h[2],z),V3(a,h[2],z),c,m)
                y=max(y,h[3])
            if y1>y+1e-5: b.quad(V3(a,y,z),V3(c2,y,z),V3(c2,y1,z),V3(a,y1,z),c,m)
class Kit:
    @staticmethod
    def font(*a): return None
class V2i(V2): pass
V2i.__eq__=lambda a,b:(a.x,a.y)==(b.x,b.y)
V2i.__hash__=lambda a:hash((a.x,a.y))
def f_(n):
    m=__import__('math'); return getattr(m,n)
class GDi(dict):
    def has(s,k): return k in s
    def size(s): return len(s)
MB.mats=GDi()
def _vd(s,n):
    import ast
    s.generic_visit(n); return ast.Call(func=ast.Name("GDi",ast.Load()),args=[n],keywords=[])
gd.Flist.visit_Dict=_vd
PV.append=list.append
MB.body=staticmethod(lambda m:(gd.__dict__.setdefault('KOL',[]).append(m),N3())[1])
class ShM(Any_):
    @classmethod
    def new(c): return c()
class V2_(V2): pass
import math
e.update(GDi=GDi,V2i=V2i,PackedV2Array=PV,PackedV3Array=PV,Furn=Furn,Kit=Kit,Shader=ShM,ShaderMaterial=ShM,StandardMaterial3D=ShM,asin=math.asin,atan2=math.atan2,pow=pow,fposmod=lambda a,b:a-b*math.floor(a/b),signf=lambda x:(x>0)-(x<0),clampf=lambda x,a,b:max(a,min(b,x)),clampi=lambda x,a,b:max(a,min(b,x)),roundi=lambda x:int(math.floor(x+.5)),ceili=lambda x:int(math.ceil(x)),lerpf=lambda a,b,t:a+(b-a)*t,sqrt=lambda x:math.sqrt(x),exp=math.exp,deg_to_rad=math.radians,fmod=math.fmod,TextServer=Any_(),HORIZONTAL_ALIGNMENT_LEFT=0,HORIZONTAL_ALIGNMENT_CENTER=1,smoothstep=lambda a,b,x:(lambda t:t*t*(3-2*t))(max(0,min(1,(x-a)/(b-a)))),
 G=G,World=Any_())
V2.__mul__=lambda a,b:V2(a.x*b.x,a.y*b.y) if isinstance(b,V2) else V2(a.x*b,a.y*b)
V2.__truediv__=lambda a,b:V2(a.x/b.x,a.y/b.y) if isinstance(b,V2) else V2(a.x/b,a.y/b)
V2.distance_to=lambda a,b:(a-b).length(); V2.lerp=lambda a,b,t:a+(b-a)*t; V2.dot=lambda a,b:a.x*b.x+a.y*b.y; V2.orthogonal=lambda a:V2(a.y,-a.x)
V2.__mul__=lambda a,b:V2(a.x*b.x,a.y*b.y) if isinstance(b,V2) else V2(a.x*b,a.y*b)
V2.__truediv__=lambda a,b:V2(a.x/b.x,a.y/b.y) if isinstance(b,V2) else V2(a.x/b,a.y/b)
V2.distance_to=lambda a,b:(a-b).length(); V2.lerp=lambda a,b,t:a+(b-a)*t; V2.dot=lambda a,b:a.x*b.x+a.y*b.y; V2.orthogonal=lambda a:V2(a.y,-a.x)
def _bm(s,o):
    if isinstance(o,V3): return s.x*o.x+s.y*o.y+s.z*o.z
    return Basis(s*o.x,s*o.y,s*o.z)
V3.__eq__=lambda a,b:isinstance(b,V3) and (a.x,a.y,a.z)==(b.x,b.y,b.z); V3.__hash__=lambda a:hash((a.x,a.y,a.z))
T3.__eq__=lambda a,b:isinstance(b,T3) and a.origin==b.origin and a.basis.x==b.basis.x
if __name__=='__main__':
    load("ort_west.gd",e)
    e["_mats"]()
    from west_views import V
    for k in sys.argv[1].split(','):
        fn,o,u,vs=V[k]; n=N3(); h=e["_haus"](n,V2(*o),V2(*u)); T=h.d["transform"]
        gd.KOL=[]
        for f in fn: e[f](h)
        tr,st=collect(n); print(k,"Dreiecke",len(tr),"Objekte",len(st),"Kollision",sum(len(m.tr) for m in gd.KOL)); [print("  ",s) for s in st if '-v' in sys.argv]
        sel=[a for a in sys.argv[2:] if a[0]!='-']; ix=range(len(vs)) if not sel else [int(i) for i in sel[0].split(',')]
        # Boden als grobe Flaeche
        import numpy as np
        pts=[(p.x,p.z) for t in tr[::7] for p in t[:1]]; X=[p[0] for p in pts]; Z=[p[1] for p in pts]
        x0,x1,z0,z1=min(X)-20,max(X)+20,min(Z)-20,max(Z)+20; s=4; g=[]
        nx,nz=int((x1-x0)/s)+1,int((z1-z0)/s)+1; Hh=[[hgt(x0+i*s,z0+j*s) for j in range(nz+1)] for i in range(nx+1)]
        for i in range(nx):
            for j in range(nz):
                P=lambda a,b:V3(x0+a*s,Hh[a][b],z0+b*s); c=Color(.46,.47,.45) if (i+j)%2 else Color(.44,.45,.43); a,b_,c_,d=P(i,j),P(i,j+1),P(i+1,j+1),P(i+1,j); g+= [(a,b_,c_,c,"std"),(a,c_,d,c,"std")]
        for i in ix:
            c,l=vs[i][:2]; fv=vs[i][2] if len(vs[i])>2 else 60; render(tr+g,T*V3(*c),T*V3(*l),f"r_west_{k}_{i}.png",1100,640,fv)
    print("Warnungen",sorted(gd.WARN)[:20])
