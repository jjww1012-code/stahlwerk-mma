# g_riss.py id,id..  : Aufriss aller eigenen Waende (Front + el2) gross zeichnen -> strasse/pruef/g_schau/riss_<id>.jpg
import sys,os,json; from PIL import Image,ImageDraw,ImageFont
S=os.path.dirname(os.path.abspath(__file__))+"/../"; M=json.load(open(S+"strasse/mass2.json")); A={x["id"]:x for x in json.load(open(S+"orte/fass_st_g.json"))}
FN="/System/Library/Fonts/Helvetica.ttc"; hx=lambda h:tuple(int(h[1+2*q:3+2*q],16) for q in range(3)); dk=lambda c,k:tuple(int(v*k) for v in c)
def wand(s,el,L,H,titel,z):
    o=6*z; W=int(L*z+2*z); HH=int((H+4)*z); im=Image.new("RGB",(W,HH+20),(165,190,215)); d=ImageDraw.Draw(im); X=lambda x:z+x*z; Y=lambda y:HH-z*.7-y*z; f=s["f"]; st=hx(f.get("st") or "#b5a48c"); fr=hx(f.get("fr") or "#f2f0ea"); col=hx(s["col"])
    d.rectangle([X(0),Y(H),X(L),Y(0)],fill=col); d.polygon([(X(-.4),Y(H)),(X(1.5),Y(H+2.4)),(X(L-1.5),Y(H+2.4)),(X(L+.4),Y(H))],fill=hx(s.get("roof") or "#555555"))
    E=[]
    for e in el:
        q=list(e); r=q.pop() if isinstance(q[-1],dict) else {}
        for j in range(int(r.get("n",1))): E.append([q[0],q[1]+j*r.get("dx",0)]+q[2:])
    tie=lambda e:{"C":-1,"N":.0,"F":.02,"S":.02,"D":.02,"G":.02,"P":.02,"T":.3,"L":.2,"Q":.1,"E":.5,"B":.9,"M":1.0,"U":.4,"Z":.2}.get(e[0]) if e[0] not in "XYK" else (e[5] if e[0]=="X" else e[4] if e[0]=="Y" else e[5])
    for e in sorted(E,key=tie):
        t=e[0]; rc=lambda xm,y,b,h:[min(X(xm-b/2),X(xm+b/2)),min(Y(y+h),Y(y)),max(X(xm-b/2),X(xm+b/2)),max(Y(y+h),Y(y))]; ol=(60,55,50)
        if t=="C": d.rectangle(rc(e[1]+e[3]/2,e[2],e[3],e[4]),fill=hx(e[5]))
        elif t=="N": d.rectangle(rc(e[1]+e[3]/2,e[2],e[3],e[4]),fill=hx(e[5]),outline=ol)
        elif t=="L": d.rectangle(rc(e[1]+e[3]/2,e[2],e[3],e[4]),fill=st,outline=ol)
        elif t=="E": d.rectangle(rc(e[1]+e[3]/2,e[2],e[3],e[4]),fill=dk(col,.96),outline=ol)
        elif t=="Q": d.rectangle(rc(*e[1:5]),fill=st,outline=ol)
        elif t in "XK": c=hx(e[6]) if len(e)>6 else st; y=e[2]-(e[4] if t=="K" else 0); d.rectangle(rc(e[1],y,e[3],e[4]),fill=c,outline=dk(c,.72))
        elif t=="Y": c=hx(e[5]) if len(e)>5 else st; d.polygon([(X(e[1]+a),Y(e[2]+b)) for a,b in e[3]],fill=c,outline=dk(c,.7))
        elif t in "FSU":
            r=rc(*e[1:5]); u=e[6] if len(e)>6 else ""; k=.13*z
            if t=="F" and u!="kein" and u: d.rectangle([r[0]-k,r[1]-k,r[2]+k,r[3]],fill=st)
            if t=="U": d.rectangle([r[0]-k*2,r[1]-k*2,r[2]+k*2,r[3]],fill=dk(hx(s.get("roof") or "#555555"),.8))
            d.rectangle(r,fill=(45,56,70) if t!="S" else (75,95,110),outline=fr,width=max(1,int(z*.06))); a=e[5] if len(e)>5 else "zwei"
            if a!="eins" and t!="S": d.line([((r[0]+r[2])/2,r[1]),((r[0]+r[2])/2,r[3])],fill=fr,width=max(1,int(z*.06)))
            if a in("kreuz","sprossen") : d.line([(r[0],r[1]*.7+r[3]*.3),(r[2],r[1]*.7+r[3]*.3)],fill=fr,width=max(1,int(z*.05)))
            if a=="bogen" : d.pieslice([r[0],r[1]-(r[2]-r[0])*.2,r[2],r[1]+(r[2]-r[0])*.2],180,360,fill=(45,56,70),outline=fr)
            if f.get("la") and t=="F" and len(e)<8 and u: [d.rectangle([q,r[1],q+(r[2]-r[0])/2,r[3]],fill=hx(f["la"]),outline=ol) for q in (r[0]-k-(r[2]-r[0])/2,r[2]+k)]
        elif t in "DGP": c=hx(e[5]) if len(e)>5 else hx(f.get("tu") or "#5a3a24"); r=rc(e[1],0,e[2],e[3]); c=(20,20,20) if t=="P" else (175,175,170) if t=="G" else c; d.rectangle(r,fill=c,outline=ol); (len(e)>4 and e[4]=="glas") and d.rectangle([r[0]+4,r[1]+4,r[2]-4,r[3]-4],fill=(75,95,110),outline=c)
        elif t=="B":
            r=rc(e[1],e[2],e[3],1.0); a=e[4]
            if a in("stein","glas"): d.rectangle(r,fill=st if a=="stein" else (190,205,210),outline=ol)
            else: d.rectangle(r,outline=(15,15,15),width=2); [d.line([(q,r[1]),(q,r[3])],fill=(15,15,15)) for q in range(int(r[0]),int(r[2]),5)]
        elif t=="M": d.rectangle(rc(e[1],e[2]-.6,e[3],.6),fill=hx(e[4]) if len(e)>4 else (170,50,50))
        elif t=="Z": d.ellipse(rc(e[1],e[2],.3,.4),fill=(30,30,30))
        elif t=="T":
            r=rc(e[1],e[2]-e[4]/2,e[3],e[4]); e[6] and d.rectangle(r,fill=hx(e[6])); g=max(9,int(e[4]*z*.8)); fo=ImageFont.truetype(FN,g); w=d.textlength(e[5],font=fo); fo=ImageFont.truetype(FN,max(9,int(g*min(1,(r[2]-r[0])/max(1,w))))); d.text(((r[0]+r[2])/2,(r[1]+r[3])/2),e[5],fill=hx(e[7]),font=fo,anchor="mm")
    n=sum(1 for _ in E); d.text((4,HH+2),f"{titel}  L{L} H{H}  {n} Teile",fill=(0,0,0),font=ImageFont.truetype(FN,15)); return im
def mach(i):
    s=A[i]; m=M[str(i)]; f=s["f"]; H=f["eck"][2]; L=f["eck"][3]; W=[("Front",f["el"],L,H)]+[(f"b={e['b']}",e["el"],e["L"],H) for e in f.get("el2") or []]; z=min(46,1700/max(1,sum(w[2]+2.4 for w in W))) if len(W)<3 else min(46,1700/max(w[2]+2 for w in W)); I=[wand(s,w[1],w[2],w[3],f"{i} {w[0]}",z) for w in W]
    if sum(q.width for q in I)<=1800: o=Image.new("RGB",(sum(q.width for q in I),max(q.height for q in I)),(120,120,120)); x=0; [(o.paste(q,(x0,o.height-q.height))) for q,x0 in zip(I,[sum(p.width for p in I[:k]) for k in range(len(I))])]
    else: o=Image.new("RGB",(max(q.width for q in I),sum(q.height for q in I)),(120,120,120)); [o.paste(q,(0,sum(p.height for p in I[:k]))) for k,q in enumerate(I)]
    fn=S+f"strasse/pruef/g_schau/riss_{i}.jpg"; o.save(fn,quality=88); print(fn,o.size)
if __name__=="__main__": [mach(int(i)) for i in sys.argv[1].split(",")]
