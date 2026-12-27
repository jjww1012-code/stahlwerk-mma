# o.py name "haus.fl" [px]  : entzerrte Fassaden aus teile.py nebeneinander
import sys; from sicht import *; from teile import TE
nm=sys.argv[1]; L=[]
for a in sys.argv[2:]:
    q=a.split(":"); i,f=q[0].split("."); k=(int(i),int(f)); fl=FL[k]; px=float(q[1]) if len(q)>1 else min(60,900/(fl["H"]+3.9),1250/(fl["LF"]+2)); L.append(ortho(k,TE[k],px))
W=sum(i.size[0]+6 for i in L); o=Image.new("RGB",(W,max(i.size[1] for i in L))); x=0
for i in L: o.paste(i,(x,0)); x+=i.size[0]+6
o.save(R+f"o_{nm}.jpg",quality=88); print(o.size)
