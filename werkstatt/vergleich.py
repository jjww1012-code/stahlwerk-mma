# vergleich.py ziel  id=bild.jpg:x0,y0,x1,y1 ...   Foto links, Spiel rechts
import sys,os; SP="/PROJEKT/werkstatt/"; sys.path.insert(0,SP+"strasse"); os.chdir(SP+"strasse")
import gerade; from PIL import Image,ImageDraw,ImageFont
F=ImageFont.truetype("/System/Library/Fonts/Helvetica.ttc",26); R=[]
for a in sys.argv[2:]:
    i,r=a.split("="); b,c=r.rsplit(":",1); g=Image.open(b).convert("RGB"); w,h=g.size; c=[float(x) for x in c.split(",")]; g=g.crop((int(c[0]*w),int(c[1]*h),int(c[2]*w),int(c[3]*h))); f,_=gerade.ortho(int(i),0,60)
    H=760; f=f.resize((int(f.size[0]*H/f.size[1]),H)); g=g.resize((int(g.size[0]*H/g.size[1]),H),Image.LANCZOS); o=Image.new("RGB",(f.size[0]+g.size[0]+12,H+40),(18,18,18)); o.paste(f,(0,40)); o.paste(g,(f.size[0]+12,40)); d=ImageDraw.Draw(o); d.text((8,6),"Echtes Foto",fill=(255,220,90),font=F); d.text((f.size[0]+20,6),"Im Spiel",fill=(255,220,90),font=F); R.append(o)
o=Image.new("RGB",(max(r.size[0] for r in R),sum(r.size[1] for r in R)),(18,18,18)); y=0
for r in R: o.paste(r,(0,y)); y+=r.size[1]
o.save(sys.argv[1],quality=88); print(o.size)
