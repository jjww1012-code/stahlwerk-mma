# orig.py id:k:x0:x1[:y0:y1] (Anteile 0..1) -> o.jpg, Ausschnitte aus dem Originalbild
from sicht import *
A=sys.argv[1:]; T=[]
for a in A:
    q=a.split(":"); i,k=int(q[0]),int(q[1]); x0,x1,y0,y1=[float(v) for v in (q[2:]+["0","1","0","1"][len(q)-2:])]
    pid=g.Z[i][k][1]; im=Image.open(f"sd/{pid}.jpg").convert("RGB"); w,h=im.size; im=im.crop((int(x0*w),int(y0*h),int(x1*w),int(y1*h))); s=min(900/im.width,620/im.height); im=im.resize((int(im.width*s),int(im.height*s)),Image.LANCZOS); ImageDraw.Draw(im).text((4,4),f"{i} k{k} {w}x{h}",fill=(255,0,0),font=g.F); T.append(im)
o=Image.new("RGB",(1810,(len(T)+1)//2*625))
for j,t in enumerate(T): o.paste(t,(j%2*905,j//2*625))
o.save(S+"ring_c/o.jpg",quality=88); print(o.size)
