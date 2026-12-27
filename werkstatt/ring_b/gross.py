# gross.py name pid:x0,y0,x1,y1 ... Ausschnitte des Originalfotos (Anteile 0..1) nebeneinander
import sys,glob; from PIL import Image
SP="/PROJEKT/werkstatt/"
a=sys.argv[2:]; n=len(a); C=1 if n==1 else 2; W=1900//C; J=[]
for s in a:
    p,b=s.split(":"); b=[float(v) for v in b.split(",")]; im=Image.open(glob.glob(SP+"strasse/sd/"+p+"*")[0]).convert("RGB"); w,h=im.size; im=im.crop((int(b[0]*w),int(b[1]*h),int(b[2]*w),int(b[3]*h))); J.append(im.resize((W,int(W*im.size[1]/im.size[0]))))
R=[max(j.size[1] for j in J[k:k+C]) for k in range(0,n,C)]; o=Image.new("RGB",(1900,sum(R))); y=0
for k,r in enumerate(R):
    for q,j in enumerate(J[k*C:k*C+C]): o.paste(j,(q*W,y))
    y+=r
o.save(SP+"ring_b/"+sys.argv[1]+".jpg",quality=90); print(o.size)
