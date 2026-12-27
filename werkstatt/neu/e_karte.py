# e_karte.py ziel.png x0,x1,z0,z1 : Grundrisse (blau=meine), amtliche Waende (rot), Panoramen (gruen)
import sys,os,json,re; sys.path.insert(0,os.environ["SP"]+"/neu")
from e_sicht import *
os.chdir(SP+"sandkasten")
src=open(SP+"haus.py").read().split("def haus(s,poly")[0]; exec(src); SP+="/"
x0,x1,z0,z1=[float(v) for v in sys.argv[2].split(",")]; s=min(1900/(x1-x0),1500/(z1-z0)); im=Image.new("RGB",(int((x1-x0)*s),int((z1-z0)*s)),"white"); DR=ImageDraw.Draw(im); T=lambda x,z:((x-x0)*s,(z-z0)*s)
L=json.load(open(SP+"strasse/liste_e.json")); H=json.load(open(SP+"orte/haeuser_weit.json"))
for h in H:
    if x0<h["c"][0]<x1 and z0<h["c"][1]<z1:
        DR.polygon([T(*p) for p in h["p"]],fill=(205,222,250) if h["id"] in L else (232,232,232),outline=(90,90,120)); DR.text(T(*h["c"]),str(h["id"])[-6:]+"\n"+(h["a"] or "").replace("Straße","S")[-14:],fill=(0,0,160),font=F,anchor="mm")
seen=set()
for a in range(int(x0//CS),int(x1//CS)+1):
    for b in range(int(z0//CS),int(z1//CS)+1):
        k=Kachel(a,b)
        if not k.ok: continue
        P=k.v[k.i]; N=k.n[k.i[:,0]]; C=k.c[k.i[:,0],3]
        for p,n,c in zip(P,N,C):
            if c>=200 or abs(n[1])>.2 or not(x0<p[0][0]<x1 and z0<p[0][2]<z1): continue
            q=sorted([(round(float(v[0]),1),round(float(v[2]),1)) for v in p]); q=(q[0],q[-1])
            if q in seen: continue
            seen.add(q); DR.line([T(*q[0]),T(*q[1])],fill=(220,30,30),width=2); m=((q[0][0]+q[1][0])/2,(q[0][1]+q[1][1])/2); DR.line([T(*m),T(m[0]+n[0]*.8,m[1]+n[2]*.8)],fill=(220,30,30),width=1)
for p,v in PA.items():
    if x0<v[0]<x1 and z0<v[1]<z1: X,Y=T(v[0],v[1]); DR.ellipse([X-5,Y-5,X+5,Y+5],fill=(0,150,40)); DR.text((X+6,Y-6),p[:4],fill=(0,110,30),font=F)
im.save(sys.argv[1])
