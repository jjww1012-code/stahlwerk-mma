import sys
from PIL import Image
o,c,w=sys.argv[1],int(sys.argv[2]),int(sys.argv[3]); L=sys.argv[4:]
I=[Image.open(f"orte/foto_west/{k}.jpg").convert('RGB') for k in L]; T=[]
for i in I: h=int(i.height*w/i.width); T.append(i.resize((w,min(h,int(w*1.2)))) if h<=w*1.2 else i.resize((int(w*1.0*i.width/i.height*1.2),int(w*1.2))))
rows=[T[i:i+c] for i in range(0,len(T),c)]; H=[max(t.height for t in r) for r in rows]
im=Image.new('RGB',(w*c,sum(H)),'white'); y=0
for r,h in zip(rows,H):
    for j,t in enumerate(r): im.paste(t,(j*w,y))
    y+=h
im.save(o,quality=85); print(im.size)
