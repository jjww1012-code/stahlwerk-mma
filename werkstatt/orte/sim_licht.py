# Trockenlauf: uebersetzt ort_leo.gd nach Python, baut die Geometrie und zeichnet Vorschaubilder (ohne Godot)
import re,ast,math,sys,random,json
import numpy as np
sys.path.insert(0,'../tools')
W="/PROJEKT/werkstatt/sandkasten/scripts/"
KW=('for','if','elif','else','while')
def colon(s):
    d=0;q=None;i=0
    while i<len(s):
        c=s[i]
        if q:
            if c==q:q=None
        elif c in '"\'':q=c
        elif c in '([{':d+=1
        elif c in ')]}':d-=1
        elif c==':' and d==0 and s[i+1:i+2]!='=': return i
        i+=1
    raise SyntaxError(s)
def semis(s):
    d=0;q=None;o=[];a=0
    for i,c in enumerate(s):
        if q:
            if c==q:q=None
        elif c in '"\'':q=c
        elif c in '([{':d+=1
        elif c in ')]}':
            d-=1
            if d<0: raise SyntaxError("Klammer "+s)
        elif c==';' and d==0:o.append(s[a:i]);a=i+1
    if d or q: raise SyntaxError("offen "+s)
    o.append(s[a:]); return [x.strip() for x in o if x.strip()]
def strip_c(l):
    q=None
    for i,c in enumerate(l):
        if q:
            if c==q:q=None
        elif c in '"\'':q=c
        elif c=='#':return l[:i].rstrip()
    return l.rstrip()
UNT=[]  # := mit unsicherem Typ
def stm(L,ind,out,src):
    k=0
    while k<len(L):
        s=L[k]; w=re.match(r'\w+',s); w=w[0] if w else ''
        if w in KW:
            m=re.match(r'for (\w+)\s*:\s*([\w\[\]]+) in ',s)
            if m: s='for %s in '%m[1]+s[m.end():]
            i=colon(s); h=s[:i]; b=s[i+1:].strip()
            out.append('\t'*ind+h+':')
            rest=([b] if b else [])+L[k+1:]
            if rest: stm(rest,ind+1,out,src)
            return
        m=re.match(r'(?:static )?(?:var|const) (\w+)\s*(:=|=|:\s*[\w\[\]\.]+\s*=)\s*(.*)$',s)
        if m:
            if m[2]==':=' : UNT.append((src,m[1],m[3]))
            t=m[2].strip(':= ').strip(); e=m[3]
            if t=='float': e='_f(%s)'%e
            if t=='int': e='_i(%s)'%e
            out.append('\t'*ind+m[1]+' = _cp('+e+')')
        else:
            m=re.match(r'(\w+): (\w+)$',s)
            m=re.match(r'([\w\.\[\]]+) (=|\+=|-=|\*=) (.*)$',s)
            if m and m[2]=='=': out.append('\t'*ind+m[1]+' = _cp('+m[3]+')')
            else: out.append('\t'*ind+s)
        k+=1
def conv(path,only=None):
    out=[];T=open(path).read(); T=T.replace('await ',''); T=re.sub(r'const STY := \{.*?\}\}',lambda m:m[0].replace('\n',' ').replace('\t',''),T,flags=re.S); T=re.sub(r'"""(.*?)"""',lambda m:'"SH"',T,flags=re.S); fn=None;skip=False
    for no,l in enumerate(T.split('\n'),1):
        l=strip_c(l)
        if not l.strip():continue
        ind=len(l)-len(l.lstrip('\t')); s=l.strip()
        if ' ' in l[:ind+1].replace('\t','') and ind==0 and l[0]==' ':raise SyntaxError('Leerzeichen %d'%no)
        if ind==0:
            m=re.match(r'(?:static )?func (\w+)\((.*?)\)(?: -> ([\w\.\[\], ]+))?:\s*(.*)$',s)
            if m:
                skip=only is not None and m[1] not in only
                if skip:continue
                a=[]
                for p in semis(re.sub(r',(?![^(]*\))',';',m[2])) if m[2] else []:
                    q=re.match(r'(\w+)\s*(?::\s*[\w\.\[\]]+)?\s*(?::?=\s*(.*))?$',p); a.append(q[1]+('='+q[2] if q[2] else ''))
                out.append('def %s(%s):'%(m[1],', '.join(a))); out.append('\tglobal _hc')
                if m[4]: stm(semis(m[4]),1,out,no)
                continue
            if s.startswith(('class_name','extends')):continue
            skip=only is not None and not s.startswith('const')
            if skip:continue
            stm(semis(s),0,out,no);continue
        if skip:continue
        stm(semis(s),ind,out,no)
    return '\n'.join(out)
class Tr(ast.NodeTransformer):
    def visit_BinOp(s,n):
        s.generic_visit(n)
        if isinstance(n.op,ast.Mod) and isinstance(n.left,ast.Constant) and isinstance(n.left.value,str): return ast.BinOp(n.left,ast.Mod(),ast.Call(ast.Name('tuple',ast.Load()),[n.right],[]))
        if isinstance(n.op,ast.Div): return ast.Call(ast.Name('_div',ast.Load()),[n.left,n.right],[])
        return n
    def visit_Call(s,n):
        s.generic_visit(n)
        if isinstance(n.func,ast.Attribute): return ast.Call(ast.Name('_call',ast.Load()),[n.func.value,ast.Constant(n.func.attr)]+n.args,[])
        return n
def _div(a,b):
    if type(a) is int and type(b) is int: return int(a/b)
    return a/b
class V:
    __slots__=('v',)
    def __init__(s,*a): s.v=[float(x) for x in a]
    def _n(s,v): return type(s)(*v)
    def __add__(s,o): assert type(o) is type(s),(s,o); return s._n([a+b for a,b in zip(s.v,o.v)])
    def __sub__(s,o): assert type(o) is type(s),(s,o); return s._n([a-b for a,b in zip(s.v,o.v)])
    def __neg__(s): return s._n([-a for a in s.v])
    def __mul__(s,o): return s._n([a*b for a,b in zip(s.v,o.v)]) if isinstance(o,V) else s._n([a*o for a in s.v])
    __rmul__=__mul__
    def __truediv__(s,o): return s._n([a/o for a in s.v])
    def __eq__(s,o): return isinstance(o,V) and s.v==o.v
    def __hash__(s): return hash(tuple(s.v))
    def __repr__(s): return type(s).__name__+str(s.v)
    def length(s): return math.sqrt(sum(a*a for a in s.v))
    def length_squared(s): return sum(a*a for a in s.v)
    def normalized(s): l=s.length(); return s/l if l else s
    def distance_to(s,o): return (s-o).length()
    def dot(s,o): return sum(a*b for a,b in zip(s.v,o.v))
    def lerp(s,o,t): return s+(o-s)*t
def prop(i):
    return property(lambda s:s.v[i],lambda s,x:s.v.__setitem__(i,float(x)))
class Vector2(V):
    __slots__=(); x=prop(0);y=prop(1)
    def angle(s): return math.atan2(s.y,s.x)
    def cross(s,o): return s.x*o.y-s.y*o.x
    def rotated(s,a): return Vector2(s.x*math.cos(a)-s.y*math.sin(a),s.x*math.sin(a)+s.y*math.cos(a))
    def min(s,o): return Vector2(min(s.x,o.x),min(s.y,o.y))
    def max(s,o): return Vector2(max(s.x,o.x),max(s.y,o.y))
    def cubic_interpolate(s,b,p,q,t):
        f=lambda P,A,B,Q:.5*((A*2)+(-P+B)*t+(2*P-5*A+4*B-Q)*t*t+(-P+3*A-3*B+Q)*t**3)
        return Vector2(f(p.x,s.x,b.x,q.x),f(p.y,s.y,b.y,q.y))
class Vector3(V):
    __slots__=(); x=prop(0);y=prop(1);z=prop(2)
    def cross(s,o): return Vector3(s.y*o.z-s.z*o.y,s.z*o.x-s.x*o.z,s.x*o.y-s.y*o.x)
Vector2.ZERO=Vector2(0,0);Vector2.ONE=Vector2(1,1)
for n,v in dict(ZERO=(0,0,0),ONE=(1,1,1),UP=(0,1,0),RIGHT=(1,0,0),LEFT=(-1,0,0),BACK=(0,0,1),FORWARD=(0,0,-1)).items(): setattr(Vector3,n,Vector3(*v))
class Vector2i:
    def __init__(s,a,b): s.t=(int(a),int(b))
    def __hash__(s): return hash(s.t)
    def __eq__(s,o): return s.t==o.t
class Color(V):
    __slots__=(); r=prop(0);g=prop(1);b=prop(2);a=prop(3)
    def __init__(s,r,g,b,a=1.0): s.v=[float(r),float(g),float(b),float(a)]
    def lightened(s,k): return Color(*[x+(1-x)*k for x in s.v[:3]],s.a)
    def darkened(s,k): return Color(*[x*(1-k) for x in s.v[:3]],s.a)
Color.WHITE=Color(1,1,1)
class Basis:
    def __init__(s,*a):
        if not a: s.m=np.eye(3)
        elif len(a)==2:
            u=np.array(a[0].normalized().v);t=a[1];K=np.array([[0,-u[2],u[1]],[u[2],0,-u[0]],[-u[1],u[0],0]]);s.m=np.eye(3)+math.sin(t)*K+(1-math.cos(t))*K@K
        else: s.m=np.array([x.v for x in a]).T
    def __mul__(s,o):
        if isinstance(o,Vector3): return Vector3(*(s.m@np.array(o.v)))
        r=Basis(); r.m=s.m@o.m; return r
    z=property(lambda s:Vector3(*s.m[:,2])); y=property(lambda s:Vector3(*s.m[:,1]))
    @staticmethod
    def from_scale(v): b=Basis(); b.m=np.diag(np.array(v.v,float)); return b
    def scaled(s,v): r=Basis(); r.m=np.diag(v.v)@s.m; return r
class Transform3D:
    def __init__(s,b=None,o=None): s.basis=b or Basis(); s.origin=o or Vector3(0,0,0)
    def __mul__(s,o):
        if isinstance(o,Vector3): return s.basis*o+s.origin
        return Transform3D(s.basis*o.basis,s*o.origin)
    def affine_inverse(s): b=Basis(); b.m=np.linalg.inv(s.basis.m); return Transform3D(b,-(b*s.origin))
class PackedVector2Array(list): pass
class PackedFloat32Array(list): pass
class PackedStringArray(list): pass
def _f(x): assert isinstance(x,(int,float)),x; return float(x)
def _i(x): assert isinstance(x,(int,float)),x; return int(x)
def _cp(x): 
    if isinstance(x,V): r=type(x).__new__(type(x)); r.v=list(x.v); return r
    return x
class Any0:
    def __init__(s,*a,**k): s.__dict__['c']=[]
    def __getattr__(s,k): return Any0() if not k.startswith('__') else (_ for _ in ()).throw(AttributeError(k))
    def __call__(s,*a): return Any0()
    def __mul__(s,o): return 1.0
def _call(o,n,*a):
    if isinstance(o,list):
        if n=='append':
            assert len(a)==1; o.append(_cp(a[0])); return
        if n=='size': return len(o)
        if n=='is_empty': return not o
        if n=='append_array': o.extend(a[0]); return
        if n=='duplicate': return list(o)
        if n=='slice': return list(o[a[0]:])
        if n=='sort': o.sort(key=lambda q:q.v if isinstance(q,V) else q); return
        if n in('reverse','pop_back'): return o.reverse() if n=='reverse' else o.pop()
    if isinstance(o,dict) and n=='has': return a[0] in o
    if isinstance(o,dict) and n=='is_empty': return not o
    if callable(o) and n=='bind': return lambda *b:o(*b,*a)
    if n=='new' : return o()
    return getattr(o,n)(*a)
CULLNO=('two','glass')
class MB:
    mats={}
    def __init__(s): s.s={}; s.xf=Transform3D()
    def _t(s,m,P,c):
        for p in P: assert isinstance(p,Vector3)
        assert isinstance(c,Color),c; assert m in ('std','metal','chrome','paint','glass','dglass','zinc','rubber','emit','emit3','two','leather','water','stone','wood','tile','floor','carpet','plaster','brick','mat','leo_gl','leo_pv','li_gl','li_zi','li_sw'),m
        s.s.setdefault(m,[]).append(([(s.xf*p).v for p in P],c.v))
    def tri(s,a,b,c,col,m='std'): s._t(m,(a,b,c),col)
    def quad(s,a,b,c,d,col,m='std',uv=None): s._t(m,(a,b,c),col); s._t(m,(a,c,d),col)
    def box(s,c,z,col,m='std',skip=''):
        h=z*.5;x0,x1,y0,y1,z0,z1=c.x-h.x,c.x+h.x,c.y-h.y,c.y+h.y,c.z-h.z,c.z+h.z;q=Vector3
        assert min(z.v)>0,z
        F=dict(f=((x0,y0,z1),(x1,y0,z1),(x1,y1,z1),(x0,y1,z1)),b=((x1,y0,z0),(x0,y0,z0),(x0,y1,z0),(x1,y1,z0)),r=((x1,y0,z1),(x1,y0,z0),(x1,y1,z0),(x1,y1,z1)),l=((x0,y0,z0),(x0,y0,z1),(x0,y1,z1),(x0,y1,z0)),t=((x0,y1,z1),(x1,y1,z1),(x1,y1,z0),(x0,y1,z0)),d=((x0,y0,z0),(x1,y0,z0),(x1,y0,z1),(x0,y0,z1)))
        for k,v in F.items():
            if k not in skip: s.quad(*[q(*p) for p in v],col,m)
    def lathe(s,c,prof,col,seg=12,m='std',ax=None):
        ax=ax or Basis()
        for a,b in zip(prof,prof[1:]):
            if (b-a).length()<1e-6: continue
            for k in range(seg):
                e=[Vector3(math.cos(math.tau*(k+j)/seg),0,math.sin(math.tau*(k+j)/seg)) for j in (0,1)]
                p=[c+ax*(e[0]*a.x+Vector3(0,a.y,0)),c+ax*(e[1]*a.x+Vector3(0,a.y,0)),c+ax*(e[1]*b.x+Vector3(0,b.y,0)),c+ax*(e[0]*b.x+Vector3(0,b.y,0))]
                s._t(m,(p[0],p[2],p[1]),col); s._t(m,(p[0],p[3],p[2]),col)
    def cyl(s,c,r,h,col,seg=12,m='std',r2=-1.0):
        if r2<0:r2=r
        s.lathe(c,[Vector2(0,0),Vector2(r,0),Vector2(r,.0001),Vector2(r2,h),Vector2(r2,h+.0001),Vector2(0,h)],col,seg,m)
    def rod(s,a,b,r,col,seg=8,m='std',r2=-1.0):
        d=b-a;l=d.length()
        if l<1e-5:return
        if r2<0:r2=r
        y=d/l;x=(Vector3.RIGHT if abs(y.x)<.9 else Vector3.UP).cross(y).normalized(); s.lathe(a,[Vector2(0,0),Vector2(r,0),Vector2(r2,l),Vector2(0,l)],col,seg,m,Basis(x,y,x.cross(y)))
    def ball(s,c,r,col,seg=12,m='std',sc=None):
        n=int(seg/2); b=Basis(); b.m=np.diag((sc or Vector3.ONE).v); s.lathe(c,[Vector2(math.cos(-math.pi/2+math.pi*i/n)*r,math.sin(-math.pi/2+math.pi*i/n)*r) for i in range(n+1)],col,seg,m,b)
    def torus(s,c,R,r,col,seg=24,m='std',ax=None,arc=math.tau):
        ax=ax or Basis()
        def P(i,j): u=arc*i/seg;v=math.tau*j/8; e=Vector3(math.cos(u),0,math.sin(u)); return c+ax*(e*(R+math.cos(v)*r)+Vector3(0,math.sin(v)*r,0))
        for i in range(seg):
            for j in range(8): s._t(m,(P(i,j),P(i+1,j+1),P(i,j+1)),col); s._t(m,(P(i,j),P(i+1,j),P(i+1,j+1)),col)
    def arch_wall(s,x0,x1,y0,y1,z,r,spring,dep,col,m='stone',seg=10):
        cx=(x0+x1)*.5;q=Vector3
        s.quad(q(x0,y0,z),q(cx-r,y0,z),q(cx-r,spring,z),q(x0,spring,z),col,m);s.quad(q(cx+r,y0,z),q(x1,y0,z),q(x1,spring,z),q(cx+r,spring,z),col,m)
        for i in range(seg):
            a=math.pi-math.pi*i/seg;b=math.pi-math.pi*(i+1)/seg;p=q(cx+math.cos(a)*r,spring+math.sin(a)*r,z);w=q(cx+math.cos(b)*r,spring+math.sin(b)*r,z);tp=q(x0+(x1-x0)*i/seg,y1,z);tq=q(x0+(x1-x0)*(i+1)/seg,y1,z)
            s.quad(p,w,tq,tp,col,m)
    def mesh(s): return s
    def node(s,col=False):
        n=Any0(); n.__dict__['mesh']=s; return n
    @staticmethod
    def body(m): COL.append(m); return Any0()
COL=[]
class MMesh:
    def __init__(s): s.x=[]; s.mesh=None; s.transform_format=0; s.instance_count=0
    def set_instance_transform(s,i,t): assert isinstance(t,Transform3D); s.x.append(t)
class MMI:
    def __init__(s): s.multimesh=None; s.visibility_range_end=0; s.cast_shadow=0
class Furn:
    @staticmethod
    def at(b,p,r,f): o=b.xf; b.xf=o*Transform3D(Basis(Vector3.UP,r),p); f(b) if False else f(); b.xf=o
    @staticmethod
    def wall(b,x0,x1,y0,y1,z,n,holes,c,m):
        xs=sorted([x0,x1]+[min(max(v,x0),x1) for h in holes for v in h[:2]])
        for a,e in zip(xs,xs[1:]):
            if e-a<.002: continue
            mid=(a+e)/2; ys=[[y0,y1]]
            for h in holes:
                if h[0]<mid<h[1]:
                    o=[]
                    for y in ys:
                        if h[2]>y[0]:o.append([y[0],min(h[2],y[1])])
                        if h[3]<y[1]:o.append([max(h[3],y[0]),y[1]])
                    ys=o
            for y in ys:
                if y[1]-y[0]>=.002: b.quad(Vector3(a,y[0],z),Vector3(e,y[0],z),Vector3(e,y[1],z),Vector3(a,y[1],z),c,m)
from shapely.geometry import Polygon
from shapely.ops import triangulate
class Geometry2D:
    @staticmethod
    def triangulate_polygon(P):
        pts=[(p.x,p.y) for p in P]; idx=list(range(len(pts)))
        A=sum(pts[i-1][0]*pts[i][1]-pts[i][0]*pts[i-1][1] for i in idx); 
        if A<0: idx.reverse()
        o=[];cr=lambda a,b,c:(b[0]-a[0])*(c[1]-a[1])-(b[1]-a[1])*(c[0]-a[0]); g=0
        while len(idx)>2 and g<5000:
            g+=1;ok=False
            for i in range(len(idx)):
                a,b,c=idx[i-1],idx[i],idx[(i+1)%len(idx)]
                if cr(pts[a],pts[b],pts[c])<=1e-9: continue
                if any(cr(pts[a],pts[b],pts[k])>=-1e-12 and cr(pts[b],pts[c],pts[k])>=-1e-12 and cr(pts[c],pts[a],pts[k])>=-1e-12 for k in idx if k not in(a,b,c)): continue
                o+=[a,b,c]; idx.pop(i); ok=True; break
            if not ok: 
                if len(pts)>6: print('TRIANGULIERUNG unvollstaendig',len(idx),len(pts))
                break
        return o
    @staticmethod
    def intersect_polygons(a,b):
        r=Polygon([(p.x,p.y) for p in a]).intersection(Polygon([(p.x,p.y) for p in b])); g=getattr(r,'geoms',[r])
        return [PackedVector2Array(Vector2(*c) for c in list(q.exterior.coords)[:-1]) for q in g if q.geom_type=='Polygon' and q.area>1e-6]
    @staticmethod
    def line_intersects_line(a,u,b,v):
        d=u.cross(v)
        if abs(d)<1e-6:return None
        return a+u*((b-a).cross(v)/d)
class RNG:
    def __init__(s): s.r=random.Random(1); s.seed=0
    def randf(s): return s.r.random()
    def randf_range(s,a,b): return s.r.uniform(a,b)
from common import *
H=np.load(SP+'/raw/H4b.npy',mmap_mode='r'); O=-HALF*CS
class Wo:
    def height(s,x,z): return float(H[int((z-O)//4),int((x-O)//4)])
class G: world=Wo()
class Sites:
    @staticmethod
    def jet(n,p,h,big=False): assert isinstance(p,Vector3); JET.append((p,h))
    @staticmethod
    def lamp(*a): pass
    @staticmethod
    def sign_(n,p,s,h,c,ry=0.0,glow=True,w=700): assert isinstance(p,Vector3) and isinstance(c,Color); SIGN.append((p,s,ry))
SIGN=[];JET=[];ADD=[]
class Node:
    def add_child(s,x): ADD.append(x)
def rng(*a): return range(*a)
env=dict(globals()); env.update(PI=math.pi,TAU=math.tau,sin=math.sin,cos=math.cos,sqrt=math.sqrt,pow=pow,absf=abs,floorf=math.floor,floori=math.floor,ceili=math.ceil,roundi=lambda x:int(math.floor(x+.5)),maxi=max,mini=min,maxf=max,minf=min,clampf=lambda x,a,b:min(max(x,a),b),fposmod=lambda a,b:a%b,signf=lambda x:(x>0)-(x<0),lerpf=lambda a,b,t:a+(b-a)*t,smoothstep=lambda a,b,x:(lambda t:t*t*(3-2*t))(min(max((x-a)/(b-a),0),1)),true=True,false=False,null=None,
 MultiMesh=MMesh,MultiMeshInstance3D=MMI,RandomNumberGenerator=RNG,Kit=Any0(),Label3D=Any0,SystemFont=Any0,StaticBody3D=Any0,CollisionShape3D=Any0,CylinderShape3D=Any0,ShaderMaterial=Any0,Shader=Any0,GeometryInstance3D=Any0(),World=Any0(),int=lambda x:int(x),float=float)
MMesh.TRANSFORM_3D=1
class It(int): pass
def comp(src):
    t=ast.parse(src)
    class R(ast.NodeTransformer):
        def visit_For(s,n): s.generic_visit(n); n.iter=ast.Call(ast.Name('_it',ast.Load()),[n.iter],[]); return n
    t=ast.fix_missing_locations(Tr().visit(R().visit(t))); return t
env['_it']=lambda x: range(x) if isinstance(x,int) else x

env.update(atan2=math.atan2,smoothstep=lambda a,b,x:(lambda t:t*t*(3-2*t))(min(max((x-a)/(b-a),0),1)),snappedf=lambda x,a:math.floor(x/a+.5)*a,is_instance_valid=lambda x:True,range=range,len=len,tuple=tuple,property=property)
class _N(Node):
    pass
py=conv(W+'ort_licht.gd'); open('foto_licht/_sim.py','w').write(py); exec(compile(comp(py),'ort_licht','exec'),env)
import collections,traceback
TEIL={}
def tris(m,x,A,C,N):
    for mat,l in m.s.items():
        P=np.array([q[0] for q in l]); c=np.array([q[1] for q in l])
        if x is not None:
            for t in x: A.append(P@t.basis.m.T+np.array(t.origin.v)); C.append(c); N.append(np.full(len(P),mat in('two','glass')))
        else: A.append(P); C.append(c); N.append(np.full(len(P),mat in('two','glass')))
A=[];C=[];N=[];K=[]
for k in env['KACHELN']:
    for i in range(9):
        a0=len(ADD); c0=len(COL); s0=len(A); 
        try: env['_teil'](Node(),k,i)
        except Exception: traceback.print_exc(limit=-6); print('FEHLER',k.t,i); continue
        obj=0
        for x in ADD[a0:]:
            m=x.__dict__.get('mesh') if isinstance(x,Any0) else None
            if m is not None and isinstance(m,MB): tris(m,None,A,C,N); obj+=len(m.s)
            elif isinstance(x,MMI): tris(x.multimesh.mesh,x.multimesh.x,A,C,N); obj+=len(x.multimesh.mesh.s)
        n=sum(len(q) for q in A[s0:]); kn=sum(len(v) for m in COL[c0:] for v in m.s.values())
        if n: print(k.t,i,'Dreiecke',n,'Flaechen',obj,'Kollision',kn)
A=np.concatenate(A);C=np.concatenate(C);N=np.concatenate(N); print('gesamt',len(A)); np.savez('foto_licht/_geo.npz',A=A.astype(np.float32),C=C,N=N)
print(SIGN)
bad=np.isnan(A).any((1,2)); print('NaN',bad.sum())
