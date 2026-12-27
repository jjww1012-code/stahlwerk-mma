# zoom.py  id:k:px_x:halbfov:hoehe  (px_x = Pixel 0..620 in der sicht-Ansicht) -> z.jpg nebeneinander
from sicht import *
def zoom(i,k,px,hf,el,W=620,H=560):
    m=g.M[i]; q=g.Z[i][k]; sc,pid,cx,cz,az,fov,di=q[:7]; im=np.asarray(Image.open(f"sd/{pid}.jpg").convert("RGB")); h,w=im.shape[:2]
    P=[p for s in m["seg"] for p in ((s[0],s[1]),(s[2],s[3]))]; mx=sum(p[0] for p in P)/len(P); mz=sum(p[1] for p in P)/len(P)
    c0=math.degrees(math.atan2(mx-cx,-(mz-cz)))-az; f0=310/math.tan(math.radians(48)); c0+=(px-10000)/1860*360-180 if px>=10000 else math.degrees(math.atan((px-310)/f0))
    f=W/2/math.tan(math.radians(hf)); X,Y=np.meshgrid(np.arange(W)-W/2,H/2-np.arange(H)); e=math.radians(el); y=Y*math.cos(e)+f*math.sin(e); z=f*math.cos(e)-Y*math.sin(e)
    ya=(np.degrees(np.arctan2(X,z))+c0+180)%360-180; E=np.degrees(np.arctan2(y,np.hypot(X,z)))
    o=Image.fromarray(im[np.clip((.5-E/180)*h,0,h-1).astype(int),np.clip((ya/fov+.5)*w,0,w-1).astype(int)]); ImageDraw.Draw(o).text((4,4),f"{i} k{k}",fill=(255,0,0),font=g.F); return o
if __name__=="__main__":
    A=sys.argv[1:]; n=min(3,len(A)); o=Image.new("RGB",(n*625,(len(A)+n-1)//n*565))
    for j,a in enumerate(A): i,k,px,hf,el=a.split(":"); o.paste(zoom(int(i),int(k),(10000+float(px[1:]) if px[0]=='r' else float(px)),float(hf),float(el)),(j%n*625,j//n*565))
    o.save(S+"ring_c/z.jpg",quality=85); print(o.size)
