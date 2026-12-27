import json,math,os,sys
sys.path.insert(0,"/PROJEKT/werkstatt"); W="/PROJEKT/werkstatt/sandkasten"; os.chdir(W)
import haus
from PIL import Image,ImageDraw,ImageFont
from pyproj import Transformer
SP="/PROJEKT/werkstatt/"; Q=SP+"strasse/"
T=Transformer.from_crs(4326,25832,always_xy=True)
H=json.load(open(SP+"orte/haeuser_weit.json")); M=json.load(open(Q+"mass2.json")); BW=json.load(open(Q+"weit.json"))
try: BW={**json.load(open(Q+"alle.json")),**BW}
except Exception: pass
AZ=json.load(open(SP+"orte/d_arbeit/az_neu.json"))
ids=set(int(x) for x in open(SP+"orte/d_arbeit/ids.txt").read().split()); F=ImageFont.truetype("/System/Library/Fonts/Helvetica.ttc",26)
sd=[f[:-4] for f in os.listdir(Q+"sd")]
def cam(p):
    i=[x for x in sd if x.startswith(p)][0]; b=BW[i]; e,n=T.transform(*b["c"]); x,z=e-444000,-(n-5401000); return i,x,z,float(AZ[i][0] if i in AZ else b["az"]),float(b["fov"]),haus.boden(x,z)+2.1
def proj(c,w,h,X,Y,Z,da=0,pi=0):
    vx,vz=X-c[1],Z-c[2]; hd=math.hypot(vx,vz); yaw=(math.degrees(math.atan2(vx,-vz))-c[3]-da+180)%360-180
    if c[4]>300: return (yaw/c[4]+.5)*w,(.5-math.degrees(math.atan2(Y-c[5],hd))/180)*h
    if abs(yaw)>75: return None
    f=(w if w>=h else h)/2/math.tan(math.radians(c[4]/2)); r=math.radians(yaw); t=math.tan(math.radians(pi)); a=(Y-c[5])/hd; co=math.cos(r)
    return w/2+f*math.tan(r),h/2-f*(a-co*t)/(co+a*t)
def ueb(p,fn,da=0,pi=0,rad=70):
    c=cam(p); im=Image.open(Q+"sd/"+c[0]+".jpg").convert("RGB"); w,h=im.size; D=ImageDraw.Draw(im); L=[]
    for g in H:
        d=math.hypot(g["c"][0]-c[1],g["c"][1]-c[2])
        if d>rad: continue
        m=M.get(str(g["id"])); ho=(m["H"] if m else g.get("h",8)) or 8; me=g["id"] in ids; pts=g["p"]; best=None
        for a,b in zip(pts,pts[1:]):
            y0=m["Y0"] if m else haus.boden(*a)
            q=[proj(c,w,h,a[0],y0,a[1],da,pi),proj(c,w,h,b[0],y0,b[1],da,pi),proj(c,w,h,b[0],y0+ho,b[1],da,pi),proj(c,w,h,a[0],y0+ho,a[1],da,pi)]
            if None in q or max(x[0] for x in q)<0 or min(x[0] for x in q)>w: continue
            if c[4]>300 and max(x[0] for x in q)-min(x[0] for x in q)>w/2: continue
            D.line(q+[q[0]],fill=(255,60,60) if me else (90,220,255),width=3 if me else 1)
            v=[max(x for x,_ in q),sum(x for x,_ in q)/4,min(y for _,y in q)]
            if best is None or v[0]>best[0]: best=v
        if best: L.append((d,g["id"],g["a"],best,me))
    for d,i,a,b,me in sorted(L,reverse=True): D.text((min(max(b[1],5),w-330),max(5,min(h-30,b[2]+d*2))),f"{i} {a} {d:.0f}m",fill=(255,220,0) if me else (170,240,255),font=F,stroke_width=3,stroke_fill=(0,0,0))
    im.save(SP+"orte/d_arbeit/"+fn,quality=85)
if __name__=="__main__":
    for p in sys.argv[1:]: ueb(p,"u_"+p+".jpg")
