# zeichnet die el2-Waende eines Hauses (nur Pruefbild): f_seite.py ziel.jpg id id ...
import sys,json; from PIL import Image,ImageDraw
SP=__file__.rsplit("/neu/",1)[0]; D={h["id"]:h for h in json.load(open(SP+"/orte/fass_st_p.json"))}; B=[]
for i in sys.argv[2:]:
    h=D[int(i)]; f=h["f"]
    for w in ([{"b":["FRONT",0],"L":f["eck"][3],"el":f["el"]}] if __import__("os").environ.get("FRONT") else f.get("el2",[])):
        z=26; hx=lambda c:tuple(int(c[1+2*q:3+2*q],16) for q in range(3)); top=max([4]+[e[2]+(e[4] if len(e)>4 and isinstance(e[4],(int,float)) else 1) for e in w["el"] if e[0] in "FXCN"])+1; im=Image.new("RGB",(int(w["L"]*z)+30,int((top+3.5)*z)),(150,175,205)); d=ImageDraw.Draw(im); X=lambda x:15+x*z; Y=lambda y:(top-y)*z; d.rectangle([X(0),Y(top-1),X(w["L"]),Y(0)],fill=hx(h["col"])); st=f.get("st") or "#cccccc"
        E=[]
        for e in w["el"]:
            e=list(e); r=e.pop() if isinstance(e[-1],dict) else {}
            E+=[[e[0],e[1]+k*r.get("dx",0)]+e[2:] for k in range(int(r.get("n",1)))]
        E.sort(key=lambda e:{"C":0,"N":0}.get(e[0],1 if e[0] in "FSDP" else 2+(e[8] if e[0]=="X" and len(e)>8 else 0)))
        for e in E:
            t,x=e[0],e[1]
            if t in "CN": d.rectangle([X(x),Y(e[2]+e[4]),X(x+e[3]),Y(e[2])],fill=hx(e[5]))
            elif t in "FSU": d.rectangle([X(x-e[3]/2),Y(e[2]+e[4]),X(x+e[3]/2),Y(e[2])],fill=(40,50,62) if t!="S" else (70,90,105),outline=hx(f.get("fr") or "#ffffff"),width=2)
            elif t in "DP": d.rectangle([X(x-e[2]/2),Y(e[3]),X(x+e[2]/2),Y(0)],fill=(80,50,30))
            elif t=="X": d.rectangle([X(x-e[3]/2),Y(e[2]+e[4]),X(x+e[3]/2),Y(e[2])],fill=hx(e[6] if len(e)>6 else st),outline=(70,62,55))
            elif t=="Y": d.polygon([(X(x+a),Y(e[2]+b)) for a,b in e[3]],fill=hx(e[5]),outline=(70,62,55))
            elif t=="K": d.rectangle([X(x-e[3]/2),Y(e[2]),X(x+e[3]/2),Y(e[2]-e[4])],fill=hx(e[6]),outline=(70,62,55))
            elif t=="B": d.rectangle([X(x-e[3]/2),Y(e[2]+1),X(x+e[3]/2),Y(e[2])],outline=(10,10,10),width=2); [d.line([X(x-e[3]/2+k*.15),Y(e[2]+1),X(x-e[3]/2+k*.15),Y(e[2])],fill=(10,10,10)) for k in range(int(e[3]/.15))]
            elif t=="T": d.text((X(x-e[3]/2),Y(e[2]+.2)),str(e[5]),fill=(255,255,255))
            elif t=="Z": d.rectangle([X(x)-4,Y(e[2]+.3),X(x)+4,Y(e[2]-.3)],fill=(20,20,20))
        d.text((4,2),f"{i} b{w['b']} L{w['L']} {len(E)} Teile",fill=(0,0,0)); B.append(im)
W=sum(b.size[0]+8 for b in B); r=Image.new("RGB",(W,max(b.size[1] for b in B))); x=0
for b in B: r.paste(b,(x,0)); x+=b.size[0]+8
r.save(sys.argv[1],quality=88); print(r.size)
