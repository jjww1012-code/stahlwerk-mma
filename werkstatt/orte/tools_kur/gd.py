"""Mini-Uebersetzer GDScript->Python plus Attrappen, um die Geometrie ohne Godot zu pruefen und zu zeichnen."""
import re,math,sys,os
import numpy as np
W="/PROJEKT/werkstatt/sandkasten"
PI=math.pi; TAU=2*PI
class V3:
    __slots__=("x","y","z")
    def __init__(s,x=0.,y=0.,z=0.): s.x=float(x);s.y=float(y);s.z=float(z)
    def __add__(a,b): return V3(a.x+b.x,a.y+b.y,a.z+b.z)
    def __sub__(a,b): return V3(a.x-b.x,a.y-b.y,a.z-b.z)
    def __mul__(a,b): return V3(a.x*b.x,a.y*b.y,a.z*b.z) if isinstance(b,V3) else V3(a.x*b,a.y*b,a.z*b)
    __rmul__=__mul__
    def __truediv__(a,b): return V3(a.x/b,a.y/b,a.z/b)
    def __neg__(a): return V3(-a.x,-a.y,-a.z)
    def __getitem__(s,i): return (s.x,s.y,s.z)[i]
    def __setitem__(s,i,v): setattr(s,"xyz"[i],float(v))
    def dot(a,b): return a.x*b.x+a.y*b.y+a.z*b.z
    def cross(a,b): return V3(a.y*b.z-a.z*b.y,a.z*b.x-a.x*b.z,a.x*b.y-a.y*b.x)
    def length(a): return math.sqrt(a.dot(a))
    def length_squared(a): return a.dot(a)
    def normalized(a): l=a.length(); return a/l if l else V3()
    def lerp(a,b,t): return a+(b-a)*t
    def distance_to(a,b): return (a-b).length()
class V2:
    def __init__(s,x=0.,y=0.): s.x=float(x);s.y=float(y)
    def __add__(a,b): return V2(a.x+b.x,a.y+b.y)
    def __sub__(a,b): return V2(a.x-b.x,a.y-b.y)
    def __mul__(a,b): return V2(a.x*b,a.y*b)
    __rmul__=__mul__
    def __truediv__(a,b): return V2(a.x/b,a.y/b)
    def __neg__(a): return V2(-a.x,-a.y)
    def length(a): return math.hypot(a.x,a.y)
    def normalized(a): l=a.length(); return a/l if l else V2()
V3.UP=V3(0,1,0);V3.RIGHT=V3(1,0,0);V3.ZERO=V3();V3.ONE=V3(1,1,1);V3.BACK=V3(0,0,1);V3.FORWARD=V3(0,0,-1);V3.DOWN=V3(0,-1,0);V3.LEFT=V3(-1,0,0);V2.ZERO=V2();V2.ONE=V2(1,1)
class Basis:
    def __init__(s,*a):
        if len(a)==0: s.x,s.y,s.z=V3(1,0,0),V3(0,1,0),V3(0,0,1)
        elif len(a)==3: s.x,s.y,s.z=[V3(v.x,v.y,v.z) for v in a]
        elif len(a)==2:
            k,t=a; assert abs(k.length()-1)<1e-4,"Achse nicht normiert"; c,n=math.cos(t),math.sin(t); f=lambda v:v*c+k.cross(v)*n+k*(k.dot(v)*(1-c)); s.x,s.y,s.z=f(V3(1,0,0)),f(V3(0,1,0)),f(V3(0,0,1))
        else: raise TypeError
    @staticmethod
    def from_scale(v): return Basis(V3(v.x,0,0),V3(0,v.y,0),V3(0,0,v.z))
    def scaled(s,v): return Basis.from_scale(v)*s
    def __mul__(s,o):
        if isinstance(o,V3): return s.x*o.x+s.y*o.y+s.z*o.z
        return Basis(s*o.x,s*o.y,s*o.z)
class T3:
    def __init__(s,b=None,o=None): s.basis=b or Basis(); s.origin=V3(o.x,o.y,o.z) if o else V3()
    def __mul__(s,o):
        if isinstance(o,V3): return s.basis*o+s.origin
        return T3(s.basis*o.basis,s*o.origin)
class Color:
    def __init__(s,*a):
        if isinstance(a[0],Color): s.r,s.g,s.b=a[0].r,a[0].g,a[0].b; s.a=a[1]
        else: s.r,s.g,s.b=a[:3]; s.a=a[3] if len(a)>3 else 1.
    def darkened(s,k): return Color(s.r*(1-k),s.g*(1-k),s.b*(1-k),s.a)
    def lightened(s,k): return Color(s.r+(1-s.r)*k,s.g+(1-s.g)*k,s.b+(1-s.b)*k,s.a)
    def lerp(s,o,t): return Color(s.r+(o.r-s.r)*t,s.g+(o.g-s.g)*t,s.b+(o.b-s.b)*t,s.a+(o.a-s.a)*t)
    @staticmethod
    def from_hsv(h,s,v,a=1.): import colorsys; return Color(*colorsys.hsv_to_rgb(h%1,s,v),a)
Color.WHITE=Color(1,1,1);Color.BLACK=Color(0,0,0)
class Rect2:
    def __init__(s,x,y,w,h): s.position=V2(x,y);s.size=V2(w,h);s.end=V2(x+w,y+h)
def rng_iter(x): return range(x) if isinstance(x,int) else (range(int(x)) if isinstance(x,float) else (list(x.keys()) if isinstance(x,dict) else x))
class L(list):
    def size(s): return len(s)
    def append_array(s,o): s.extend(o)
    def is_empty(s): return not s
def wrap(x): return L(x)
class Mesh_:
    def __init__(s,tr): s.tr=tr
    def __bool__(s): return True
class Any_:
    """nimmt alles an"""
    def __init__(s,*a,**k): object.__setattr__(s,"d",{})
    def __getattr__(s,k):
        if k.startswith("__"): raise AttributeError(k)
        return s.d.get(k) if k in s.d else (lambda *a,**kw: Any_())
    def __setattr__(s,k,v): s.d[k]=v
class N3(Any_):
    def __init__(s): super().__init__(); s.d["kids"]=[]; s.d["transform"]=T3()
    def add_child(s,c): s.d["kids"].append(c)
    @classmethod
    def new(c): return c()
class MMesh(Any_):
    @classmethod
    def new(c): m=c(); m.d["X"]={}; m.d["C"]={}; m.d["U"]={}; return m
    def set_instance_transform(s,i,t): assert isinstance(t,T3); assert i<s.d["instance_count"]; s.d["X"][i]=t
    def set_instance_color(s,i,c): assert s.d.get("use_colors"); s.d["C"][i]=c
    def set_instance_custom_data(s,i,c): assert s.d.get("use_custom_data"); s.d["U"][i]=c
MMesh.TRANSFORM_3D=1
class MMI(N3): pass
class GI: SHADOW_CASTING_SETTING_OFF=0;SHADOW_CASTING_SETTING_ON=1
class RNG:
    @classmethod
    def new(c): return c()
    def __init__(s): import random; s.__dict__["r"]=random.Random(1)
    def __setattr__(s,k,v): s.r.seed(v)
    def randf(s): return s.r.random()
    def randf_range(s,a,b): return s.r.uniform(a,b)
    def randi_range(s,a,b): return s.r.randint(a,b)
    def randi(s): return s.r.randrange(1<<30)
def expr(e):
    return e
def tr_line(l):
    ind=re.match(r"\t*",l)[0]; s=l[len(ind):]
    if s.startswith("#"): return ind+"pass_="+"0"
    # Zeichenketten schuetzen
    st=[]; 
    def keep(m): st.append(m[0]); return f"\x00{len(st)-1}\x00"
    s=re.sub(r'"""(?:.|\n)*?"""|"(?:\\.|[^"\\])*"',keep,s); s=re.sub(r"\s*#.*$","",s)
    if s.startswith(("class_name","@")): return ind+"pass"
    s=re.sub(r"^static func","func",s)
    if s.startswith("await ") or "is_instance_valid" in s: return ind+"pass"
    if re.match(r"^class \w+:",s): return ind+s
    if s.startswith("match "): return ind+"with_match="+s[6:].rstrip(":")
    m=re.match(r'^(\x00\d+\x00):(.*)$',s)
    if m: return ind[:-1]+re.sub("\x00(\\d+)\x00",lambda q:st[int(q[1])],f"if with_match=={m[1]}:")+(tr_line(m[2].strip()) if m[2].strip() else "")
    m=re.match(r"^func (\w+)\((.*)\)(?:\s*->\s*[\w\.\[\], ]+)?:(.*)$",s)
    if m:
        a=re.sub(r":\s*[\w\.]+(?:\[[\w\.]+\])?(?=\s*(?:=|,|$))","",m[2]).replace(":=","="); s=f"def {m[1]}({a}):{m[3]}"
    s=re.sub(r"func\(([^()]*)\):\s*",lambda m:"lambda "+re.sub(r":\s*\w+","",m[1])+": ",s)
    s=re.sub(r"\bfor (\w+)\s*(?::\s*[\w\.]+)? in (.*?):(?=\s|$)(?!=)",lambda m:f"for {m[1]} in rng_iter({m[2]}):",s) if s.startswith("for ") else s
    s=re.sub(r"\bstatic var |\bvar |\bconst ","",s) if re.match(r"^(static var|var|const)\b",s) or "var " in s else s
    s=re.sub(r"^(\w+)\s*:=\s*",r"\1 = ",s); s=re.sub(r"((?:;|:)\s*)(\w+)\s*:=\s*",r"\1\2 = ",s)
    s=re.sub(r"^(\w+)\s*:\s*([\w\.\[\]]+)\s*=\s*(?!=)",r"\1 = ",s) if not s.startswith(("if","for","while","else","elif","def","return")) else s
    s=re.sub(r"^(_?\w+): (ArrayMesh|Shader\w*|Mesh)$",r"\1 = None",s)
    s=re.sub(r"\bas \w+",'',s)
    s=s.replace("Vector3","V3").replace("Vector2","V2").replace("Transform3D","T3").replace("null","None").replace("true","True").replace("false","False")
    s=s.replace("&&"," and ").replace("||"," or ")
    s=re.sub(r"(?<![\w\)\]])\[",r"wrap([",s) if False else s
    s=re.sub("\x00(\\d+)\x00",lambda m:st[int(m[1])],s)
    return ind+s
class Flist(ast_t:=__import__("ast").NodeTransformer):
    def visit_List(s,n):
        import ast
        s.generic_visit(n)
        return ast.Call(func=ast.Name("wrap",ast.Load()),args=[n],keywords=[]) if isinstance(n.ctx,ast.Load) else n
    def visit_BinOp(s,n):
        import ast
        s.generic_visit(n)
        if isinstance(n.op,ast.Div): return ast.Call(func=ast.Name("gdiv",ast.Load()),args=[n.left,n.right],keywords=[])
        return n
WARN=set()
def gdiv(a,b):
    if isinstance(a,int) and isinstance(b,int):
        if a%b: WARN.add(f"Ganzzahldivision {a}/{b} Zeile {sys._getframe(1).f_lineno}")
        return int(a/b)
    return a/b
def load(fn,env):
    import ast
    src=open(os.path.join(W,"scripts",fn)).read()
    src=re.sub(r'"""(?:.|\n)*?"""','"CODE"',src)
    m=re.search(r"^class Stock:\n(?:\t.*\n|\n)*",src,flags=re.M)
    if m: src=src.replace(m[0],"\n"*m[0].count("\n"))
    out="\n".join(tr_line(l) for l in src.split("\n"))
    out=re.sub(r"^(\t*)pass_=0$",r"\1",out,flags=re.M)
    try: t=ast.parse(out)
    except SyntaxError as e: print(fn,"SYNTAX",e); print(out.split("\n")[e.lineno-1]); sys.exit(1)
    sv=set(re.findall(r"^static var (\w+)",src,flags=re.M))
    for f in ast.walk(t):
        if isinstance(f,ast.FunctionDef): f.body.insert(0,ast.Global(names=sorted(sv))) if sv else None
    t=ast.fix_missing_locations(Flist().visit(t)); exec(compile(t,fn,"exec"),env)
class MB:
    @classmethod
    def new(c): return c()
    def __init__(s): s.t=[]; s.xf=T3()
    def quad(s,a,b,c,d,col,m="std",uv=None):
        a,b,c,d=[s.xf*p for p in (a,b,c,d)]; assert isinstance(col,Color),col; s.t.append((a,b,c,col,m)); s.t.append((a,c,d,col,m))
    def tri(s,a,b,c,col,m="std"): assert isinstance(col,Color); s.t.append((s.xf*a,s.xf*b,s.xf*c,col,m))
    def box(s,c,z,col,m="std",skip=""):
        assert isinstance(skip,str) and isinstance(m,str); h=z*.5; assert min(h.x,h.y,h.z)>=-1e-6,("negativer Kasten",z.x,z.y,z.z,sys._getframe(2).f_lineno)
        x0,x1,y0,y1,z0,z1=c.x-h.x,c.x+h.x,c.y-h.y,c.y+h.y,c.z-h.z,c.z+h.z
        q=lambda *p:s.quad(*[V3(*i) for i in p],col,m)
        if "f" not in skip: q((x0,y0,z1),(x1,y0,z1),(x1,y1,z1),(x0,y1,z1))
        if "b" not in skip: q((x1,y0,z0),(x0,y0,z0),(x0,y1,z0),(x1,y1,z0))
        if "r" not in skip: q((x1,y0,z1),(x1,y0,z0),(x1,y1,z0),(x1,y1,z1))
        if "l" not in skip: q((x0,y0,z0),(x0,y0,z1),(x0,y1,z1),(x0,y1,z0))
        if "t" not in skip: q((x0,y1,z1),(x1,y1,z1),(x1,y1,z0),(x0,y1,z0))
        if "d" not in skip: q((x0,y0,z0),(x1,y0,z0),(x1,y0,z1),(x0,y0,z1))
    def lathe(s,c,prof,col,seg=12,m="std",ax=None):
        ax=ax or Basis()
        for a,b in zip(prof,prof[1:]):
            if math.hypot(b.x-a.x,b.y-a.y)<1e-6: continue
            for k in range(seg):
                t0,t1=TAU*k/seg,TAU*(k+1)/seg; e0=V3(math.cos(t0),0,math.sin(t0)); e1=V3(math.cos(t1),0,math.sin(t1))
                p=[c+ax*(e0*a.x+V3(0,a.y,0)),c+ax*(e1*a.x+V3(0,a.y,0)),c+ax*(e1*b.x+V3(0,b.y,0)),c+ax*(e0*b.x+V3(0,b.y,0))]
                p=[s.xf*i for i in p]; s.t.append((p[0],p[2],p[1],col,m)); s.t.append((p[0],p[3],p[2],col,m))
    def cyl(s,c,r,h,col,seg=12,m="std",r2=-1.): 
        r2=r if r2<0 else r2; s.lathe(c,[V2(0,0),V2(r,0),V2(r,.0001),V2(r2,h),V2(r2,h+.0001),V2(0,h)],col,seg,m)
    def rod(s,a,b,r,col,seg=8,m="std",r2=-1.):
        d=b-a;l=d.length()
        if l<1e-5: return
        y=d/l; x=(V3.RIGHT if abs(y.x)<.9 else V3.UP).cross(y).normalized(); r2=r if r2<0 else r2; s.lathe(a,[V2(0,0),V2(r,0),V2(r2,l),V2(0,l)],col,seg,m,Basis(x,y,x.cross(y)))
    def ball(s,c,r,col,seg=12,m="std",sc=None):
        n=seg//2; s.lathe(c,[V2(math.cos(-PI/2+PI*i/n)*r,math.sin(-PI/2+PI*i/n)*r) for i in range(n+1)],col,seg,m,Basis.from_scale(sc or V3.ONE))
    def torus(s,c,R,r,col,seg=24,m="std",ax=None,arc=TAU):
        ax=ax or Basis(); k=8
        for i in range(seg):
            for j in range(k):
                P=[]
                for o in ((0,0),(0,1),(1,1),(0,0),(1,1),(1,0)):
                    u=arc*(i+o[0])/seg;v=TAU*(j+o[1])/k;e=V3(math.cos(u),0,math.sin(u));P.append(s.xf*(c+ax*(e*R+(e*math.cos(v)+V3(0,math.sin(v),0))*r)))
                s.t.append((P[0],P[2],P[1],col,m)); s.t.append((P[3],P[5],P[4],col,m))
    def arch_wall(s,x0,x1,y0,y1,z,r,spring,dep,col,m="stone",seg=10):
        cx=(x0+x1)*.5; Q=lambda *a:s.quad(*[V3(*i) for i in a],col,m)
        Q((x0,y0,z),(cx-r,y0,z),(cx-r,spring,z),(x0,spring,z));Q((cx+r,y0,z),(x1,y0,z),(x1,spring,z),(cx+r,spring,z));Q((cx-r,y0,z),(cx-r,y0,z-dep),(cx-r,spring,z-dep),(cx-r,spring,z));Q((cx+r,y0,z-dep),(cx+r,y0,z),(cx+r,spring,z),(cx+r,spring,z-dep))
        for i in range(seg):
            a=PI-PI*i/seg;b=PI-PI*(i+1)/seg;p=V3(cx+math.cos(a)*r,spring+math.sin(a)*r,z);q=V3(cx+math.cos(b)*r,spring+math.sin(b)*r,z);tp=V3(x0+(x1-x0)*i/seg,y1,z);tq=V3(x0+(x1-x0)*(i+1)/seg,y1,z)
            if i==0: s.tri(V3(x0,spring,z),p,tp,col,m)
            if i==seg-1: s.tri(q,V3(x1,spring,z),tq,col,m)
            d=V3(0,0,dep); s.quad(p,q,tq,tp,col,m); s.quad(q,p,p-d,q-d,col.darkened(.2),m)
    def mesh(s): return Mesh_(s.t)
    def node(s,collide=False): m=N3(); m.d["mesh"]=s.mesh(); return m
    @staticmethod
    def mat(n): return Any_()
SIGNS=[]; LAMPS=[]; ACTS=[]; NPCS=[]
class Sites:
    @staticmethod
    def fin(n,b,collide=True): m=b.node(collide); n.add_child(m); return m
    @staticmethod
    def lamp(n,p,e=1.6,r=9.,c=None,sh=False): assert isinstance(p,V3); LAMPS.append(p)
    @staticmethod
    def sign_(n,p,s,h,c,ry=0.,glow=True,w=700): SIGNS.append((n,p,s,h,ry)); return Any_()
    @staticmethod
    def act(n,p,sz,txt,f): ACTS.append((p,sz,txt,f)); return Any_()
    @staticmethod
    def probe(*a): pass
    @staticmethod
    def door(*a): pass
    WALLS=[]
    @staticmethod
    def _wall(n,p,s): assert isinstance(p,V3) and isinstance(s,V3); Sites.WALLS.append((p,s))
import hh
class World_:
    def height(s,x,z): return hh.h(x,z)
class G_: pass
G=G_(); G.world=World_(); G.world.flora=G_(); G.world.flora.kinds=L()
def fposmod(a,b): return a-b*math.floor(a/b)
def env():
    e=dict(V3=V3,V2=V2,Basis=Basis,T3=T3,Color=Color,Rect2=Rect2,rng_iter=rng_iter,wrap=wrap,gdiv=gdiv,MB=MB,Sites=Sites,G=G,PI=PI,TAU=TAU,minf=min,maxf=max,mini=min,maxi=max,absf=abs,absi=abs,cos=math.cos,sin=math.sin,tan=math.tan,acos=math.acos,atan2=math.atan2,sqrt=math.sqrt,floorf=math.floor,floori=lambda x:int(math.floor(x)),ceili=lambda x:int(math.ceil(x)),roundi=lambda x:int(round(x)),pow=pow,fposmod=fposmod,lerpf=lambda a,b,t:a+(b-a)*t,clampf=lambda x,a,b:max(a,min(b,x)),clampi=lambda x,a,b:max(a,min(b,x)),signf=lambda x:(x>0)-(x<0),
      MultiMesh=MMesh,MultiMeshInstance3D=MMI,MeshInstance3D=N3,Node3D=N3,StaticBody3D=N3,CollisionShape3D=N3,CylinderShape3D=N3,BoxShape3D=N3,GeometryInstance3D=GI,RandomNumberGenerator=RNG,ArrayMesh=Mesh_,Label3D=N3)
    import types
    g=dict(e); load("gear.gd",g) if False else None
    class Gear:
        @staticmethod
        def prism(b,c,prof,col,seg,m="std",ax=None,rot=0.):
            ax=ax or Basis()
            for p,q in zip(prof,prof[1:]):
                for k in range(seg):
                    t0,t1=TAU*k/seg+rot,TAU*(k+1)/seg+rot;e0=V3(math.cos(t0),0,math.sin(t0));e1=V3(math.cos(t1),0,math.sin(t1));u=V3.UP
                    A=c+ax*(e1*p.x+u*p.y);B=c+ax*(e0*p.x+u*p.y);C=c+ax*(e0*q.x+u*q.y);D=c+ax*(e1*q.x+u*q.y)
                    if p.x<1e-5: b.tri(B,C,D,col,m)
                    elif q.x<1e-5: b.tri(A,B,C,col,m)
                    else: b.quad(A,B,C,D,col,m)
        @staticmethod
        def bev(b,c,s,r,col,m="std"): b.box(c,s,col,m); b.t+= [b.t[-1]]*32
    e["Gear"]=Gear; return e
def collect(n,T=None,out=None,stat=None,name=""):
    T=T or T3(); out=out if out is not None else []; stat=stat if stat is not None else []
    if not isinstance(n,N3): return out,stat
    M=T*n.d.get("transform",T3())
    me=n.d.get("mesh")
    if me: 
        stat.append(("MB",len(me.tr),n.d.get("visibility_range_end"))); out+= [(M*a,M*b,M*c,col,m) for a,b,c,col,m in me.tr]
    mm=n.d.get("multimesh")
    if mm:
        me=mm.d["mesh"]; assert len(mm.d["X"])==mm.d["instance_count"]; stat.append(("MM %dx"%len(mm.d["X"]),len(me.tr)*len(mm.d["X"]),n.d.get("visibility_range_end")))
        for i,x in mm.d["X"].items():
            X=M*x; c=mm.d["C"].get(i); u=mm.d["U"].get(i)
            for a,b,d,col,m in me.tr:
                k=Color(col.r*c.r,col.g*c.g,col.b*c.b) if c else (u if u is not None and col.a>.55 and col.a!=.8 else col); out.append((X*a,X*b,X*d,k,m))
    for k in n.d["kids"]: collect(k,M,out,stat)
    return out,stat
def render(tr,cam,look,fn,w=1200,h=700,fov=55,cull=True,near=.15,bg=(150,185,220)):
    from PIL import Image,ImageDraw
    P=np.array([[[p.x,p.y,p.z] for p in t[:3]] for t in tr]); C=np.array([[t[3].r,t[3].g,t[3].b] for t in tr]); M=[t[4] for t in tr]
    c=np.array([cam.x,cam.y,cam.z]); f=np.array([look.x,look.y,look.z])-c; f/=np.linalg.norm(f); r=np.cross(f,[0,1,0]); r/=np.linalg.norm(r); u=np.cross(r,f)
    N=np.cross(P[:,1]-P[:,0],P[:,2]-P[:,0]); ln=np.linalg.norm(N,axis=1)+1e-12; N/=ln[:,None]
    R=P-c; vis=(N*(-R[:,0])).sum(1)>0; two=np.array([m in("two","leaf") for m in M]); glass=np.array([m=="glass" for m in M]); keep=(vis|two)&~glass if cull else ~glass
    X=R@r; Y=R@u; Z=R@f; keep&=(Z>near).any(1); idx=np.flatnonzero(keep)
    L=np.array([.45,.75,.35]); L/=np.linalg.norm(L); n2=np.where((vis|~two)[:,None],N,-N); sh=.45+.55*np.clip((n2@L),0,1)+.08*n2[:,0]; sh=np.where([m.startswith("emit") for m in M],1.15,sh)
    fl=w/2/math.tan(math.radians(fov/2)); zb=np.full((h,w),1e9,np.float32); im=np.zeros((h,w,3),np.float32)+np.array(bg)
    for i in idx:
        z=Z[i].copy(); x=X[i]; y=Y[i]; poly=[]
        if (z<=near).any():
            pts=np.stack([x,y,z],1); o=[]
            for a in range(3):
                p,q=pts[a],pts[(a+1)%3]
                if p[2]>near: o.append(p)
                if (p[2]>near)!=(q[2]>near): t=(near-p[2])/(q[2]-p[2]); o.append(p+(q-p)*t)
            T=[(o[0],o[k],o[k+1]) for k in range(1,len(o)-1)]
        else: T=[tuple(np.stack([x,y,z],1))]
        for t in T:
            t=np.array(t); sx=w/2+t[:,0]/t[:,2]*fl; sy=h/2-t[:,1]/t[:,2]*fl; iz=1/t[:,2]
            x0,x1=max(0,int(sx.min())),min(w-1,int(sx.max())+1); y0,y1=max(0,int(sy.min())),min(h-1,int(sy.max())+1)
            if x1<x0 or y1<y0: continue
            d=(sx[1]-sx[0])*(sy[2]-sy[0])-(sx[2]-sx[0])*(sy[1]-sy[0])
            if abs(d)<1e-6: continue
            gx,gy_=np.meshgrid(np.arange(x0,x1+1)+.5,np.arange(y0,y1+1)+.5); a=((sx[1]-gx)*(sy[2]-gy_)-(sx[2]-gx)*(sy[1]-gy_))/d; b=((sx[2]-gx)*(sy[0]-gy_)-(sx[0]-gx)*(sy[2]-gy_))/d; g=1-a-b
            k=(a>=-1e-4)&(b>=-1e-4)&(g>=-1e-4)
            if not k.any(): continue
            zz=1/np.maximum(1e-9,a*iz[0]+b*iz[1]+g*iz[2]); s=zb[y0:y1+1,x0:x1+1]; k&=zz<s
            s[k]=zz[k]; im[y0:y1+1,x0:x1+1][k]=np.clip(C[i]*sh[i],0,1)*255
    Image.fromarray(im.astype(np.uint8)).save(fn)
