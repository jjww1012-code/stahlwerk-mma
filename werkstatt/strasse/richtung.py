# Blickrichtung gegen Fahrtrichtung je Serie
import json,math,collections,os,statistics as st
os.chdir(os.path.dirname(os.path.abspath(__file__))); A=json.load(open("weit_serien.json")); S=collections.defaultdict(list)
for i,v in A.items(): S[v["s"]].append((v["T" if "T" in v else "t"],i))
kx=math.cos(math.radians(48.76))*111320; ky=111320; w=lambda a:(a+180)%360-180; zz=[]
for s,l in S.items():
    l.sort(); D=[]
    for (t0,a),(t1,b) in zip(l,l[1:]):
        p,q=A[a]["c"],A[b]["c"]; dx,dy=(q[0]-p[0])*kx,(q[1]-p[1])*ky; d=math.hypot(dx,dy)
        if 1.5<d<40 and A[a]["az"] is not None: D.append(w(A[a]["az"]-math.degrees(math.atan2(dx,dy))))
    if len(D)>8:
        # Kreismittel und Streuung
        x=sum(math.cos(math.radians(a)) for a in D)/len(D); y=sum(math.sin(math.radians(a)) for a in D)/len(D); r=math.hypot(x,y); zz.append((len(l),A[l[0][1]]["fov"],(A[l[0][1]]["pr"] or ["?"])[0],l[0][0][:10],round(math.degrees(math.atan2(y,x))),round(r,2)))
zz.sort(key=lambda z:-z[0]); print(len(zz),"Serien"); 
for z in zz[:28]: print(z)
print("gut (r>.8):",sum(z[0] for z in zz if z[5]>.8),"schlecht:",sum(z[0] for z in zz if z[5]<=.8))
