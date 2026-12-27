# schneidet je Haus die Fassade entzerrt aus und legt Blaetter an
import json,math,os,sys
import numpy as np
from PIL import Image,ImageDraw,ImageFont
SP="/PROJEKT/werkstatt/"; Z=json.load(open("zuord.json")); H={h["id"]:h for h in json.load(open(SP+"orte/haeuser_weit.json"))}
S=460; F=ImageFont.truetype("/System/Library/Fonts/Helvetica.ttc",19)
def crop(q):
    sc,i,x,z,az,fov,d,(a,b)=q; im=np.asarray(Image.open(f"sd/{i}.jpg").convert("RGB")); h,w=im.shape[:2]
    br=[math.degrees(math.atan2(p[0]-x,-(p[1]-z))) for p in(a,b)]; m=math.degrees(math.atan2((a[0]+b[0])/2-x,-((a[1]+b[1])/2-z)))
    half=max(abs((r-m+180)%360-180) for r in br); half=min(48,max(16,half*1.2)); top=math.degrees(math.atan2(17,d)); pit=max(4,min(26,(top-9)/2)); half=max(half,min(48,(top+9)/2+2))
    t=math.tan(math.radians(half)); u,v=np.meshgrid(np.linspace(-t,t,S),np.linspace(t,-t,S)); p=math.radians(pit)
    X,Y,W=u,v*math.cos(p)+math.sin(p),math.cos(p)-v*math.sin(p); yaw=np.degrees(np.arctan2(X,W))+m-az; yaw=(yaw+180)%360-180; hy=np.hypot(X,W)
    if fov>300: px=(yaw/fov+.5)*w; py=(.5-np.degrees(np.arctan2(Y,hy))/180)*h
    else:
        f=w/2/math.tan(math.radians(fov/2)) if w>=h else h/2/math.tan(math.radians(fov/2)); r=np.radians(yaw); px=w/2+f*np.tan(np.clip(r,-1.4,1.4)); py=h/2-f*Y/hy/np.maximum(.05,np.cos(r))
    ok=(px>=0)&(px<w)&(py>=0)&(py<h); o=np.zeros((S,S,3),np.uint8); o[ok]=im[py[ok].astype(int),px[ok].astype(int)]; return Image.fromarray(o)
ids=[int(k) for k in Z]; L=(131,-122)
ids.sort(key=lambda i:math.hypot(H[i]["c"][0]-L[0],H[i]["c"][1]-L[1]))
MA=json.load(open("mass.json")) if os.path.exists("mass.json") else {}
def blatt(name,g):
    c=4; r=(len(g)+1)//2; o=Image.new("RGB",(c*S,r*(S+26)),(20,20,20)); D=ImageDraw.Draw(o)
    for n,i in enumerate(g):
        D.text(((n%2)*2*S+S+4,(n//2)*(S+26)+3),f"Front {MA.get(str(i),[0,0])[0]} m  Traufe {MA.get(str(i),[0,0])[1]} m",fill=(255,220,90),font=F)
        for k,q in enumerate(Z[str(i)][:2]):
            X=((n%2)*2+k)*S; Y=(n//2)*(S+26)
            try: o.paste(crop(q),(X,Y+26))
            except Exception as e: print(i,e)
            D.text((X+4,Y+3),(f"{i}  {H[i]['a'] or 'ohne Adresse'}  {H[i]['n']}"[:42] if k==0 else f"Bild 2 {q[6]:.0f} m   Front {MA.get(str(i),[0,0])[0]} m  Traufe {MA.get(str(i),[0,0])[1]} m"),fill=(255,220,90),font=F)
    o.save(f"blatt/{name}.jpg",quality=84)
if __name__=="__main__":
    # schnitt.py <praefix> <min> <max> [zuord]: Blaetter mit 6 Haeusern fuer Ring min..max m um den Leopoldsplatz
    pr,r0,r1=sys.argv[1],float(sys.argv[2]),float(sys.argv[3]); fert=set(json.load(open("fertig.json"))) if os.path.exists("fertig.json") else set()
    g=[i for i in ids if r0<=math.hypot(H[i]["c"][0]-131,H[i]["c"][1]+122)<r1 and i not in fert and any(os.path.exists(f"sd/{q[1]}.jpg") for q in Z[str(i)][:2]) and str(i) in MA]
    # raeumlich sortieren: gleiche Strasse zusammen
    g.sort(key=lambda i:((H[i]["a"] or "~").rsplit(" ",1)[0],math.hypot(H[i]["c"][0]-131,H[i]["c"][1]+122)))
    B=[g[k:k+6] for k in range(0,len(g),6)]
    from multiprocessing import Pool
    with Pool(2) as p: p.starmap(blatt,[(f"{pr}_{n:02d}",b) for n,b in enumerate(B)])
    json.dump(sorted(fert|set(g)),open("fertig.json","w")); print(pr,len(g),"Haeuser",len(B),"Blaetter")
