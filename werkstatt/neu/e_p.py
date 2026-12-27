# mehrere Perspektiven nebeneinander: ziel pid:az:fov:hoch[:S] ...
import sys,os; sys.path.insert(0,os.environ["SP"]+"/neu"); from e_sicht import *
B=[]
for a in sys.argv[2:]:
    q=a.split(":"); S=int(q[4]) if len(q)>4 else 800; im=persp(next(p for p in PA if p.startswith(q[0])),*[float(v) for v in q[1:4]],S,S); ImageDraw.Draw(im).text((4,4),a,fill=(255,255,0),font=F,stroke_width=2,stroke_fill=(0,0,0)); B.append(im)
neben(B,sys.argv[1])
