# wie e_sicht.py, aber Lage aus yaw.json und Neigung aus kipp.json; o_sicht.py p ziel pid:az:fov:hoch[:S] ... zeichnet Hausecken ein
import sys,os; sys.path.insert(0,os.environ["SP"]+"/neu"); sys.path.insert(0,os.environ["SP"]+"/strasse"); import e_sicht as E
from e_sicht import *; from kipp import dreh
os.chdir(os.environ["SP"])
YA=json.load(open(Q+"yaw.json")); KI=json.load(open(Q+"kipp.json")); ZU=json.load(open(SP+"neu/o_pose.json")) if os.path.exists(SP+"neu/o_pose.json") else {}
for p,v in PA.items():
    y=YA.get(p)
    if y and y[3]>.42: v=[v[0]+y[0],v[1]+y[1],v[2]+y[2],v[3]]
    if p[:4] in ZU: d=ZU[p[:4]]; v=[v[0]+d[0],v[1]+d[1],v[2]+d[2],v[3]]
    PA[p]=v
for p in [p for p in PA if not os.path.exists(f"{Q}sd/{p}.jpg")]: PA.pop(p)
E.PA=PA; T=[None]; _l=lad; _pr=probe
OK_=SP+"neu/o_kipp.json"
if os.path.exists(OK_): KI.update({k:v for k,v in json.load(open(OK_)).items() if not KI.get(k)})
def lad(pid):
    if not KI.get(pid) and PA[pid][3]>300:   # fehlende Neigung selbst bestimmen und merken
        import kipp; os.chdir(Q); v=kipp.eins(pid)[1]; os.chdir(SP); KI[pid]=v; d=json.load(open(OK_)) if os.path.exists(OK_) else {}; d[pid]=v; json.dump(d,open(OK_,"w"))
    T[0]=KI.get(pid) if PA[pid][3]>300 else None; return _l(pid)
def probe(im,az0,fov,b,el):
    if not T[0]: return _pr(im,az0,fov,b,el)
    y,e=dreh((b-az0+180)%360-180,el,*T[0][:2]); return _pr(im,0,fov,y,e)
E.lad=lad; E.probe=probe; persp=E.persp; wand=E.wand
HA=None
def ecken(im,pid,az,fov,hoch,S,D):   # Grundrissecken naher Haeuser als senkrechte Striche
    global HA
    HA=HA or json.load(open(SP+"orte/haeuser_weit.json")); cx,cz=PA[pid][:2]; f=S/2/math.tan(math.radians(fov/2)); t=math.radians(hoch)
    for h in HA:
        if math.hypot(h["c"][0]-cx,h["c"][1]-cz)>60: continue
        for k,(x,z) in enumerate(h["p"]):
            dx,dz=x-cx,z-cz; r=math.hypot(dx,dz); b=math.radians((math.degrees(math.atan2(dx,-dz))-az+180)%360-180)
            if abs(b)>math.radians(fov/2+3) or r>45 : continue
            def pt(y): X=r*math.sin(b); Fz=r*math.cos(b); U=y; zz=Fz*math.cos(t)+U*math.sin(t); yy=U*math.cos(t)-Fz*math.sin(t); return S/2+f*X/zz,S/2-f*yy/zz
            u,o=pt(-2.1),pt(4); D.line([u,o],fill=(255,0,200,130)); D.text(u,f"{str(h['id'])[-4:]}.{k}",fill=(255,160,240),font=F,stroke_width=2,stroke_fill=(0,0,0))
if __name__=="__main__":
    a=sys.argv; voll=lambda s:next(p for p in PA if p.startswith(s))
    if a[1]=="orte":
        x,z=[float(v) for v in a[2].split(",")]; r=float(a[3]) if len(a)>3 else 25
        for d,p in sorted((math.hypot(v[0]-x,v[1]-z),p) for p,v in PA.items()):
            if d<r and os.path.exists(f"{Q}sd/{p}.jpg"): y=YA.get(p); print(p[:8],[round(q,1) for q in PA[p]],round(d,1),"Peilung",round(math.degrees(math.atan2(x-PA[p][0],-(z-PA[p][1])))%360),"Guete",y and y[3],"kipp",bool(KI.get(p)))
    if a[1]=="p":
        B=[]
        for q in a[3:]:
            q=q.split(":"); S=int(q[4]) if len(q)>4 else 800; pid=voll(q[0]); im=persp(pid,*[float(v) for v in q[1:4]],S,S); D=ImageDraw.Draw(im,"RGBA"); len(q)>5 or ecken(im,pid,float(q[1]),float(q[2]),float(q[3]),S,D); D.text((4,4),":".join(q),fill=(255,255,0),font=F,stroke_width=2,stroke_fill=(0,0,0)); B.append(im)
        neben(B,a[2])
