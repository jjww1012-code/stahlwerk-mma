# Trockenlauf ort_bahn.gd: Syntax, Geometrie, Dreiecke, Vorschau (ohne Godot)
import re,sys,os,math
import numpy as np
os.chdir(os.path.dirname(os.path.abspath(__file__)))
src=open('sim_leo.py').read(); core=src[:src.index("f=conv(W+'fsh.gd'")]
core=core.replace("'leo_gl','leo_pv'","'bahn_dach'").replace("from common import *","").replace("H=np.load(SP+'/raw/H4b.npy',mmap_mode='r'); O=-HALF*CS","")
core=core.replace("        if n=='size'","        if n=='push_front': o.insert(0,a[0]); return\n        if n=='size'")
i=core.index('class Wo:'); j=core.index('class Sites:'); core=core[:i]+"class Wo:\n    chunks={}\n    def height(s,x,z): return HOEHE(x,z)\nclass G: world=Wo()\n"+core[j:]
core=core.replace("    if callable(o) and n=='bind'","    if callable(o) and n=='call': return o(*a)\n    if callable(o) and n=='bind'")
core=core.replace("Vector2.ZERO=Vector2(0,0)","Vector3.cubic_interpolate=lambda A,B,P,Q,t: (A*2+(B-P)*t+(P*2-A*5+B*4-Q)*(t*t)+(A*3-P-B*3+Q)*(t*t*t))*.5\nVector2.ZERO=Vector2(0,0)")
exec(core)
class PackedVector3Array(list): pass
def _aw(s,x0,x1,y0,y1,z,r,spring,dep,col,m='stone',seg=10):
    assert (x1-x0)/2>=r-1e-6 and y0<spring and spring+r<=y1+1e-6,('Bogen',x0,x1,y0,y1,r,spring)
    V3=Vector3; cx=(x0+x1)*.5; q=s.quad; t=s.tri
    q(V3(x0,y0,z),V3(cx-r,y0,z),V3(cx-r,spring,z),V3(x0,spring,z),col,m); q(V3(cx+r,y0,z),V3(x1,y0,z),V3(x1,spring,z),V3(cx+r,spring,z),col,m)
    q(V3(cx-r,y0,z),V3(cx-r,y0,z-dep),V3(cx-r,spring,z-dep),V3(cx-r,spring,z),col.darkened(.12),m); q(V3(cx+r,y0,z-dep),V3(cx+r,y0,z),V3(cx+r,spring,z),V3(cx+r,spring,z-dep),col.darkened(.12),m)
    for i in range(seg):
        a=math.pi-math.pi*i/seg;b=math.pi-math.pi*(i+1)/seg;p=V3(cx+math.cos(a)*r,spring+math.sin(a)*r,z);k=V3(cx+math.cos(b)*r,spring+math.sin(b)*r,z);tp=V3(x0+(x1-x0)*i/seg,y1,z);tq=V3(x0+(x1-x0)*(i+1)/seg,y1,z)
        if i==0:t(V3(x0,spring,z),p,tp,col,m)
        if i==seg-1:t(k,V3(x1,spring,z),tq,col,m)
        q(p,k,tq,tp,col,m); q(k,p,p-V3(0,0,dep),k-V3(0,0,dep),col.darkened(.2),m)
MB.arch_wall=_aw
_w0=Furn.wall
def _w1(b,x0,x1,y0,y1,z,n,h,c,m):
    if n>0: return _w0(b,x0,x1,y0,y1,z,n,h,c,m)
    q0=b.quad; b.quad=lambda a,e,g,d,col,mm='std',uv=None:q0(e,a,d,g,col,mm); _w0(b,x0,x1,y0,y1,z,n,h,c,m); del b.quad
Furn.wall=staticmethod(_w1)
os.chdir(W+'..'); sys.path.insert(0,SP0:='/PROJEKT/werkstatt/orte'); import prof_bahn as pb
T=open(W+'ort_bahn.gd').read(); T=T[:T.index('\nclass Zug')]
T=re.sub(r'(?m)^\t*(await .*|if not is_instance_valid\(n\): return)\n','',T); T=re.sub(r'(?m)^static var','var',T)
T=re.sub(r'func\(([^()]*)\)(?: -> \w+)?: return (.*)',lambda m:'(lambda '+re.sub(r': \w+','',m[1])+': '+m[2].split('; var ')[0].split('; for ')[0]+')'+m[2][len(m[2].split('; var ')[0].split('; for ')[0]):],T)
T=T.replace('func(): ','lambda: ')
skip={'_gelaende','_baeume','_ohne','_tunnelloch','_altbruecken','_mats','_bahn','build_k','_auskunft'}
names=[m for m in re.findall(r'(?m)^static func (\w+)',T) if m not in skip]
T=re.sub(r'(?m)^var (_t|zug|tafeln)\b.*\n','',T)
open(SP0+'/_t.gd','w').write(T); py=conv(SP0+'/_t.gd',only=names).replace('global _hc','global _hc,_t').replace(': Node3D','')
open(SP0+'/_simbahn.py','w').write(py)
env=dict(globals()); env.update(PackedVector3Array=PackedVector3Array,_t=[],tafeln=[],Story=Any0(),atan=math.atan,atan2=math.atan2)
class St(Sites):
    @staticmethod
    def sign_(*a): SG.append(a); return Any0()
    @staticmethod
    def act(n,p,s,t,f): assert isinstance(p,Vector3) and isinstance(s,Vector3); ACT.append((p,s,t))
SG=[];ACT=[]; env['Sites']=St; env['AnimatableBody3D']=Node0=type('N0',(Any0,),{'add_child':lambda s,x:ADD.append(x)}); env['BoxShape3D']=Any0
env['str']=str
def H0(x,z): return pb.h(x,z)
def HOEHE(x,z):
    kx,kz=math.floor(x/4)*4,math.floor(z/4)*4; fx,fz=(x-kx)/4,(z-kz)/4
    g=lambda a,b: min(H0(a,b),env['_soll'](a,b)) if 1930<a<3070 and -640<b<-330 else H0(a,b)
    return (g(kx,kz)*(1-fx)+g(kx+4,kz)*fx)*(1-fz)+(g(kx,kz+4)*(1-fx)+g(kx+4,kz+4)*fx)*fz
exec(compile(comp(py),'bahn','exec'),env); env['_tab']()
import collections
BAU={}
def run(name,fn,*a):
    k=len(ADD); c0=len(COL); env[fn](Node(),*a) if fn not in('_wagen','_seil_mb','_fern') else None; nt=ni=ob=0; parts=[]
    if fn=='_wagen': r=env[fn](*a)
    if fn in('_seil_mb','_fern'): r=env[fn](*a); n=Any0(); n.__dict__['mesh']=r; ADD.append(n)
    for x in ADD[k:]:
        m=x.__dict__.get('mesh') if isinstance(x,Any0) else None
        if isinstance(m,MB): nt+=sum(map(len,m.s.values())); ob+=1; parts.append((m,None))
        elif isinstance(x,MMI): q=x.multimesh; assert len(q.x)==q.instance_count; ni+=sum(map(len,q.mesh.s.values()))*len(q.x); ob+=1; parts.append((q.mesh,q.x))
    BAU[name]=(nt,ni,ob); return parts
def flat(parts):
    A=[];C=[];N=[];Gx=[]
    for m,xs in parts:
        for mat,L in m.s.items():
            P=np.array([q[0] for q in L]); c=np.array([q[1] for q in L])[:,:3]
            for X in (xs if xs is not None else [None]):
                A.append(P if X is None else P@X.basis.m.T+np.array(X.origin.v)); C.append(c); N.append(np.full(len(L),mat in CULLNO)); Gx.append(np.full(len(L),mat=='glass'))
    return tuple(np.concatenate(q) for q in (A,C,N,Gx))
if __name__=='__main__':
    P=[]
    for nm,fn,a in [('tal','_tal',()),('talplatz','_talplatz',()),('berg','_berg',()),('gast','_gast',()),('terr','_terrasse',()),('tunnel','_tunnel',()),('b557','_bruecke',(557.0,3.4,-7.6,3.5)),('b955','_bruecke',(955.0,4.0,-3.2,3.5)),('b1012','_bruecke',(1012.0,4.4,-3.2,3.5))]:
        P+=run(nm,fn,*a); print(nm,BAU[nm])
    tk=collections.Counter()
    for i in range(36):
        P+=run('s%d'%i,'_strecke',i); p=env['gl'](min(11.0+i*32,1116.0)); k=(math.floor(p.x/512),math.floor(p.z/512)); tk[k]+=np.array(BAU['s%d'%i])
    print({k:v.tolist() for k,v in tk.items()})
    for i in (0,1):
        w=run('wagen','_wagen',i+1); print('wagen',BAU['wagen'])
        for s,j in ((1.0 if i==0 else 1109.0,i),):
            X=env['lager'](s,j); P+=[(m,[X]) for m,_ in w]
        for s in (540.0,) if i==0 else (570.0,): X=env['lager'](s,i); P+=[(m,[X]) for m,_ in w]
        run('seil','_seil_mb',i); print('seil',BAU['seil'])
    for k in ((3,-1),(4,-1),(4,-2),(5,-2)):
        run('fern','_fern',Vector2i_:=type('VV',(),{'__eq__':lambda s,o:(s.x,s.y)==(o.x,o.y),'x':k[0],'y':k[1]})()) if False else None
    A,C,N,Gx=flat(P); assert not np.isnan(A).any(); np.savez(SP0+'/_bahn.npz',A=A,C=C,N=N,G=Gx); print('gesamt',len(A)); print([a[2] for a in ACT])
    for n,a,e in UNT:
        if re.match(r'^[A-Za-z_]\w*\[|^\w+\.get\(',e): print('pruefen :=',n,a,e)
