# rund.py id:k ...  -> 360-Grad-Streifen mit Hausnummern in Blickrichtung (Beginn/Ende jedes sichtbaren Hauses)
from sicht import *
from shapely.geometry import Polygon,LineString
from shapely.strtree import STRtree
H=json.load(open(S+"orte/haeuser_weit.json")); PO=[Polygon(h["p"]).buffer(0) for h in H]; TR=STRtree(PO)
def rund(i,k,W=1860,e0=-22,e1=42):
    q=g.Z[i][k]; sc,pid,cx,cz,az,fov,di=q[:7]; im=np.asarray(Image.open(f"sd/{pid}.jpg").convert("RGB")); h,w=im.shape[:2]
    m=g.M[i]; c=m["seg"][0]; n=len(m["seg"]); mx=sum(s[0]+s[2] for s in m["seg"])/2/n; mz=sum(s[1]+s[3] for s in m["seg"])/2/n; mid=math.degrees(math.atan2(mx-cx,-(mz-cz)))
    HH=int(W*(e1-e0)/360); X,Y=np.meshgrid(np.arange(W),np.arange(HH)); br=mid-180+X/W*360; el=e1-Y/HH*(e1-e0); ya=(br-az+180)%360-180
    o=Image.fromarray(im[np.clip((.5-el/180)*h,0,h-1).astype(int),np.clip((ya/fov+.5)*w,0,w-1).astype(int)]); D=ImageDraw.Draw(o); alt=None; st=0; R=[]
    for a in range(0,361,2):
        b=math.radians(mid-180+a); L=LineString([(cx,cz),(cx+math.sin(b)*70,cz-math.cos(b)*70)]); best=(99,None)
        for j in TR.query(L):
            t=PO[j].intersection(L)
            if not t.is_empty:
                d=t.distance(Polygon([(cx-.1,cz-.1),(cx+.1,cz-.1),(cx,cz+.1)]))
                if d<best[0]: best=(d,j)
        R.append(best)
    a=0
    while a<len(R):
        b=a
        while b+1<len(R) and R[b+1][1]==R[a][1]: b+=1
        if R[a][1] is not None:
            x0,x1=a*2/360*W,(b*2+1)/360*W; hh=H[R[a][1]]; dm=min(r[0] for r in R[a:b+1]); y=HH-34 if a%4 else HH-18; D.line([(x0+2,y),(x1-2,y)],fill=(255,0,0) if hh["id"]==i else (255,230,0),width=2)
            D.text(((x0+x1)/2,y+8),f"{(hh['a'] or '?')[:5]}{(hh['a'] or '?').split(' ')[-1]}/{str(hh['id'])[-4:]} {dm:.0f}m",fill=(255,120,120) if hh["id"]==i else (255,255,120),font=g.F,anchor="mm",stroke_width=2,stroke_fill=(0,0,0))
        a=b+1
    D.text((4,4),f"{i} k{k}",fill=(255,0,0),font=g.F); return o
if __name__=="__main__":
    T=[rund(int(a.split(":")[0]),int(a.split(":")[1])) for a in sys.argv[1:]]; o=Image.new("RGB",(1860,sum(t.size[1]+4 for t in T))); y=0
    for t in T: o.paste(t,(0,y)); y+=t.size[1]+4
    o.save(S+"ring_c/r.jpg",quality=88); print(o.size)
