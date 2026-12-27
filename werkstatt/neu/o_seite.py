# e_seite.py ziel id[,id]: zeichnet Front und alle el2-Waende flach nebeneinander (nur Kontrolle)
import sys,os,json; from PIL import Image,ImageDraw
S=os.environ["SP"]; D={h["id"]:h for h in json.load(open(S+"/orte/fass_st_o.json"))}; Z=30; B=[]
hx=lambda c:tuple(int(c[i:i+2],16) for i in(1,3,5))
def mal(L,H,el,s,t):
    im=Image.new("RGB",(int((L+3)*Z),int((H+7)*Z)),(150,175,205)); d=ImageDraw.Draw(im); X=lambda x:(x+1.5)*Z; Y=lambda y:(H+6-y)*Z; d.rectangle([X(0),Y(H),X(L),Y(0)],fill=hx(s["col"])); E=[]
    for e in el:
        e=list(e); z=e.pop() if isinstance(e[-1],dict) else {}
        for j in range(int(z.get("n",1))): E.append([e[0],e[1]+j*z.get("dx",0)]+e[2:])
    fr=hx(s["f"].get("fr") or "#ffffff"); st=hx(s["f"].get("st") or "#b5a48c")
    tief=lambda e:{"C":-2,"N":-1,"E":0,"X":(e[5]+(e[8] if len(e)>8 and e[8] else 0)) if e[0]=="X" else 0,"Y":e[4] if e[0]=="Y" else 0,"B":.9,"K":e[5] if e[0]=="K" else 0,"T":2,"F":0.01,"S":0.01,"D":.01,"P":.005,"M":1}.get(e[0],0)
    for e in sorted(E,key=tief):
        k=e[0]; x=e[1]
        if k in "DGP": e=[k,x,0,e[2],e[3]]
        if k=="B": b=[x-e[3]/2,e[2]+1,x+e[3]/2,e[2]]
        elif k=="M": b=[x-e[3]/2,e[2],x+e[3]/2,e[2]-.5]
        elif k in "CNE": b=[x,e[2]+e[4],x+e[3],e[2]]
        elif k=="K": b=[x-e[3]/2,e[2],x+e[3]/2,e[2]-e[4]]
        elif k=="T": b=[x-e[3]/2,e[2]+e[4]/2,x+e[3]/2,e[2]-e[4]/2]
        elif k=="Y": d.polygon([(X(x+p),Y(e[2]+q)) for p,q in e[3]],fill=hx(e[5]),outline=(70,62,55)); continue
        elif k in "FSDGPXU": b=[x-e[3]/2,e[2]+e[4],x+e[3]/2,e[2]]
        else: continue
        r=[X(b[0]),Y(b[1]),X(b[2]),Y(b[3])]
        if k=="B": d.rectangle(r,outline=(15,15,15),width=2); [d.line([(q,r[1]),(q,r[3])],fill=(15,15,15)) for q in range(int(r[0]),int(r[2]),6)]
        elif k=="T":
            if e[6]: d.rectangle(r,fill=hx(e[6]))
            d.text(((r[0]+r[2])/2,(r[1]+r[3])/2),e[5],fill=hx(e[7]),anchor="mm",font_size=max(6,int(min(e[4]*Z,1.7*e[3]*Z/max(1,len(e[5]))))))
        elif k in "FSU": d.rectangle(r,fill=(40,50,62) if k!="S" else (70,90,105),outline=fr,width=2); (e[0]=="F" and len(e)>5 and e[5]!="eins") and d.line([((r[0]+r[2])/2,r[1]),((r[0]+r[2])/2,r[3])],fill=fr,width=2)
        elif k in "DGP": d.rectangle(r,fill={"D":(80,50,30),"G":(150,150,145),"P":(20,20,20)}[k])
        else: d.rectangle(r,fill=hx(e[4] if k=="M" else e[5] if k in "CN" else s["col"] if k=="E" else e[6]),outline=(70,62,55) if k in "XKE" else None)
    d.text((5,5),t,fill=(0,0,0),font_size=16); B.append(im)
for i in sys.argv[2].split(","):
    s=D[int(i)]; f=s["f"]; mal(f["eck"][3],f["eck"][2],f["el"],s,f"{i} Front")
    for q in f.get("el2") or []: mal(q["L"],f["eck"][2],q["el"],s,f"b{q['b']} L{q['L']}")
w=sum(b.width+6 for b in B); o=Image.new("RGB",(w,max(b.height for b in B))); x=0
for b in B: o.paste(b,(x,0)); x+=b.width+6
if w>2000: o=o.resize((2000,int(o.height*2000/w)))
o.save(S+"/neu/o_bild/"+sys.argv[1]+".jpg",quality=88)
