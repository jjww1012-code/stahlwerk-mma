# pruef.py id id ... : Foto entzerrt (links) neben gebautem Haus (rechts) -> p_<name>.jpg ; aus stahlwerk starten
import sys; ids=[int(a) for a in sys.argv[2:]]; nm=sys.argv[1]; sys.argv=["x","--nix"]
sys.path.insert(0,"/PROJEKT/werkstatt/ring_a")
exec(open("/PROJEKT/werkstatt/ring_a/haus_a.py").read().split('if __name__')[0])
src=src.replace('if sys.argv[1]=="--mass":','if False:').split('    if sys.argv[1]=="--bild":')[0]
src=src.replace('glob.glob(SP+"/orte/fass_*.json")','[SP+"/orte/fass_st_a.json"]')
if '"voll"' not in src: assert src.count("    x0=0; fr_=[id(w)")==1; src=src.replace("    x0=0; fr_=[id(w)","    if f.get(\"kante\") and f.get(\"voll\",True):   # Loecher der Karte (Arkaden, alte Ladenoeffnungen) in der Strassenfront schliessen\n        for w in front: w[6]=Polygon(w[6].exterior)\n    x0=0; fr_=[id(w)")
exec(compile(src,"h","exec"))
from PIL import Image,ImageDraw,ImageFont
import sicht; from teile import TE; from lib import flaechen
fo=ImageFont.truetype("/System/Library/Fonts/Helvetica.ttc",15); B=[]; hx=lambda h:tuple(int(h[1+2*q:3+2*q],16) for q in range(3))
S.update({h['id']:h for h in json.load(open(SP+'/orte/fass_st_a.json'))})
for i in ids:
    s=S[i]; best=None
    for o in orte(s):
        k=kachel(*o)
        if k and k.ok:
            r=bau(s,k)
            if best is None or len(r[4])>len(best[4]): best=r
    m=s["_m"]; f=s["f"]; top=5.5; z=min(620/(m["H"]+top),(1870/2-10)/(m["LF"]+1.2),60); W=int((m["LF"]+1.2)*z); HH=int((m["H"]+top)*z); im=Image.new("RGB",(W*2+10,HH+20),(150,175,205)); dr=ImageDraw.Draw(im)
    X=lambda x:W+10+(x+.6)*z; Y=lambda y:HH-y*z+4; r_=[X(0),Y(m["H"]),X(m["LF"]),Y(0)]; dr.polygon([(X(-.3),Y(m["H"])),(X(1),Y(m["H"]+3.4)),(X(m["LF"]-1),Y(m["H"]+3.4)),(X(m["LF"]+.3),Y(m["H"]))],fill=hx(s.get("roof") or "#6a5a52")); dr.rectangle(r_,fill=hx(s["col"]))
    for x,y,w,h,a,t in best[4]:
        r=[X(x-w/2),Y(y+h/2),X(x+w/2),Y(y-h/2)]; st=hx(f.get("st") or "#b5a48c"); rf=hx(f.get("fr") or "#ffffff")
        if t=="B": dr.rectangle(r,outline=(15,15,15),width=2); [dr.line([(q,r[1]),(q,r[3])],fill=(15,15,15)) for q in np.arange(r[0],r[2],4)]
        elif t=="L": dr.rectangle(r,fill=st,outline=tuple(int(q*.75) for q in st))
        elif t in "CE": dr.rectangle(r,fill=hx(a) if a else hx(s["col"]),outline=(90,80,70) if t=="E" else None)
        elif t=="X": dr.rectangle(r,fill=hx(a),outline=tuple(int(q*.72) for q in hx(a)))
        elif t=="Y": dr.polygon([(X(q[0]),Y(q[1])) for q in a[0]],fill=hx(a[1]),outline=tuple(int(q*.72) for q in hx(a[1])))
        elif t=="M": dr.rectangle(r,fill=hx(a))
        elif t=="T":
            if a[0]: dr.rectangle(r,fill=hx(a[0]))
            q=ImageFont.truetype("/System/Library/Fonts/Helvetica.ttc",max(8,int(h*z*.75))); dr.text(((r[0]+r[2])/2,(r[1]+r[3])/2),a[1],fill=hx(a[2]),font=q,anchor="mm")
        elif t in "FS":
            if t=="F" and f.get("st"): dr.rectangle([r[0]-3,r[1]-3,r[2]+3,r[3]+3],fill=st)
            dr.rectangle(r,fill=(40,50,62) if t=="F" else (70,90,105),outline=rf if t=="F" else (40,40,44),width=2)
            if t=="F" and a!="eins": dr.line([((r[0]+r[2])/2,r[1]),((r[0]+r[2])/2,r[3])],fill=rf,width=2)
            if a in("kreuz","sprossen"): dr.line([(r[0],r[1]*.68+r[3]*.32),(r[2],r[1]*.68+r[3]*.32)],fill=rf,width=2)
        else: dr.rectangle(r,fill={"D":(80,50,30),"G":(150,150,145),"P":(20,20,20)}.get(t,(200,0,200)))
    for v in range(0,int(m["H"])+5): dr.text((W+1,Y(v)-7),str(v),fill=(0,0,0),font=ImageFont.truetype("/System/Library/Fonts/Helvetica.ttc",9))
    for n,(x0,l,_) in enumerate(flaechen(i)):
        if (i,n) in TE:
            o=sicht.ortho((i,n),TE[(i,n)],z,top); a=int(.4*z); o=o.crop((a,0,min(o.size[0],int((l+1.6)*z)),o.size[1])) if n==0 else o.crop((int(z),0,min(o.size[0],int((l+1.6)*z)),o.size[1])); im.paste(o,(int((x0+(.6 if n else 0))*z),4-int(.0*z)))
    dr.rectangle([0,HH+4,W*2+10,HH+20],fill=(20,20,20)); dr.text((4,HH+4),f"{i} {s['a']} LF{m['LF']} H{m['H']}  Elemente {len(f['el'])}, Dreiecke {len(best[0].i)//3}, Bauteile {len(best[1])}",fill=(255,220,90),font=fo); B.append(im)
zl=[]; x=y=h=0; Wm=max(1880,max(b.size[0] for b in B)); pos=[]
for b in B:
    if x+b.size[0]>Wm: x=0; y+=h+4; h=0
    pos.append((x,y)); x+=b.size[0]+8; h=max(h,b.size[1])
o=Image.new("RGB",(Wm if len(B)>1 else B[0].size[0],y+h),(20,20,20)); [o.paste(b,p) for b,p in zip(B,pos)]; o.save(SP+f"/ring_a/p_{nm}.jpg",quality=88); print(o.size)
