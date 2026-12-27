import sys; import gd; from gd import *
e=env()
class Furn: DK=Color(.09,.09,.10)
def shell(b,x0,x1,d,h,ops,wc,wm,fc,fm,cc=None):
    b.quad(V3(x0,0,-d),V3(x1,0,-d),V3(x1,h,-d),V3(x0,h,-d),wc,wm); b.quad(V3(x0,0,-.2),V3(x0,0,-d),V3(x0,h,-d),V3(x0,h,-.2),wc); b.quad(V3(x1,0,-d),V3(x1,0,-.2),V3(x1,h,-.2),V3(x1,h,-d),wc)
    b.quad(V3(x0,0,-.2),V3(x1,0,-.2),V3(x1,0,-d),V3(x0,0,-d),fc); b.quad(V3(x0,h,-d),V3(x1,h,-d),V3(x1,h,-.2),V3(x0,h,-.2),cc); b.quad(V3(x1,0,-.22),V3(x0,0,-.22),V3(x0,.4,-.22),V3(x1,.4,-.22),wc)
Furn.shell=shell; e["Furn"]=Furn
class Npc:
    @staticmethod
    def make(n,nm,l,p,y,clip="idle",f=None,txt=""): NPCS.append((nm,p,y,txt)); return Any_()
class Lk:
    cast=staticmethod(lambda *a:0); rnd=staticmethod(lambda *a:0)
class Story:
    log=[]
    shelf=staticmethod(lambda c:Story.log.append(c)); pay_basket=staticmethod(lambda:Story.log.append("PAY")); talk=staticmethod(lambda c:0)
e.update(Npc=Npc,Looks=Lk,Story=Story,Shader=N3,ShaderMaterial=N3,str=str)
gd.Basis_mul=None
class Stock:
    @staticmethod
    def new(): return Stock()
    def __init__(s): s.d={}; s.r=RNG()
    def put(s,k,t,c): assert isinstance(t,T3) and isinstance(c,Color); s.d.setdefault((k,max(0,min(2,int((t.origin.x+19.6)/13.1)))),[]).append((t,Color(c,c.a)))
    def emit(s,n):
        for (k,z),L_ in s.d.items():
            m=MMesh.new(); m.instance_count=len(L_); m.mesh=e["form"](k); m.use_custom_data=k not in("cart","crate"); 
            for i,(t,c) in enumerate(L_):
                m.set_instance_transform(i,t)
                if m.d["use_custom_data"]: m.set_instance_custom_data(i,c)
            mi=MMI(); mi.multimesh=m; mi.visibility_range_end=(k,len(L_)); n.add_child(mi)
e["Stock"]=Stock
load("netto_in.gd",e)
n=N3(); d=type("D",(Any_,),{})(); d.h=3.6; d.op=[[13.0,2.6,0,2.6],[4.0,12.0,.4,2.9],[-9,10,.4,2.9]]
e["build"](Any_(),n,d)
tr,st=collect(n); print("Dreiecke",len(tr)); [print("  ",s) for s in st]
print("Warnungen",list(gd.WARN)); print("Schilder",len(gd.SIGNS),"Lampen",len(gd.LAMPS))
for p,sz,t,f in gd.ACTS: f(); print("  act",t,"->",Story.log[-1])
for x in NPCS: print("  npc",x[0],(x[1].x,x[1].z),round(x[2],2))
# Laufwege: Raster 0.1 m, Radius fuer 1,5-m-Kreis und Spieler 0,35 m
W=np.zeros((152,392),bool)
for p,s in Sites.WALLS:
    W[max(0,int(round((-p.z-s.z/2)*10))):int(round((-p.z+s.z/2)*10)),max(0,int(round((p.x-s.x/2+19.6)*10))):int(round((p.x+s.x/2+19.6)*10))]=True
from PIL import Image
Image.fromarray((~W*255).astype(np.uint8)).resize((1176,456),0).save("netto_plan.png")
from collections import deque
def frei(r):
    B=np.pad(W,1,constant_values=True); D=np.full(B.shape,1e9); ys,xs=np.nonzero(B)
    Y,X=np.mgrid[0:B.shape[0],0:B.shape[1]]; ok=np.ones(B.shape,bool)
    for dy in range(-r,r+1):
        for dx in range(-r,r+1):
            if dx*dx+dy*dy<r*r:
                S=np.ones_like(B); a=B[max(0,dy):B.shape[0]+min(0,dy),max(0,dx):B.shape[1]+min(0,dx)]; S[max(0,-dy):B.shape[0]+min(0,-dy),max(0,-dx):B.shape[1]+min(0,-dx)]=a; ok&=~S
    return ok
for r in (3,7):
    ok=frei(r); s=(14,int((13+19.6)*10)); 
    if not ok[s]: s=min(zip(*np.nonzero(ok)),key=lambda q:(q[0]-14)**2+(q[1]-326)**2)
    seen=np.zeros_like(ok); q=deque([s]); seen[s]=1
    while q:
        y,x=q.popleft()
        for a,b in((1,0),(-1,0),(0,1),(0,-1)):
            if ok[y+a,x+b] and not seen[y+a,x+b]: seen[y+a,x+b]=1; q.append((y+a,x+b))
    print("Radius",r/10,"erreichbar",seen.sum(),"von",ok.sum())
    pts={"Gang%d"%i:(x,-9.3) for i,x in enumerate((-17.5,-14.05,-10.75,-7.45,-4.15,-.9,3.0,6.6,10.3,13.4,16.9))}; pts.update(Kassengasse1=(.4,-3.1),Kassengasse2=(3.95,-3.1),Kassengasse3=(7.55,-3.1),Vorn=(5,-1),Obst=(-14.4,-2.1),Pfand=(17.6,-3.1),Lager=(12.4,-14.2),Kuehl=(-10,-13.4))
    print("  nicht erreichbar:",[k for k,(x,z) in pts.items() if not seen[max(0,int(-z*10)-3):int(-z*10)+4,int((x+19.6)*10)-3:int((x+19.6)*10)+5].any()])
V=[((13,1.7,-1.5),(2,1.3,-9)),((-14.05,1.6,-5.6),(-13,1.0,-10)),((3.7,1.65,-5.6),(6.2,.9,-2.6)),((-10,1.8,-5.6),(-16,.9,-2.2)),((-17.0,1.6,-12.8),(-10,1.1,-14.9)),((-17.0,1.6,-6.0),(-19.6,1.2,-10)),((3.0,1.7,-6.0),(4.6,.8,-9.5)),((14,1.7,-5),(19.4,1.1,-2.4)),((-13.9,1.5,-7.6),(-15.3,1.15,-7.9))]
for i in (range(len(V)) if len(sys.argv)<2 else map(int,sys.argv[1].split(","))): c,l=V[i]; render(tr,V3(*c),V3(*l),f"r_netto_{i}.png",1100,640,68,near=.05)
