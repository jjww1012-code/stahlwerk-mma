import sys,json,math; sys.path.insert(0,"/PROJEKT/werkstatt/orte/d_arbeit"); A=sys.argv[1:]; sys.argv=["x"]
import ueber as u
from PIL import Image,ImageDraw
K=json.load(open(u.SP+"orte/d_arbeit/kand.json")); HH={h["id"]:h for h in u.H}
CO=[(255,60,60),(60,255,60),(255,120,255),(255,170,40),(90,160,255),(255,255,90)]
def crop(i,p,B=940,HO=620,full=False):
    c=u.cam(p); im=Image.open(u.Q+"sd/"+c[0]+".jpg").convert("RGB"); w,h=im.size; m=u.M[str(i)]; pts=[]
    for g in m["seg"]:
        for x,z in((g[0],g[1]),(g[2],g[3])):
            for y in(0,m["H"]): 
                q=u.proj(c,w,h,x,m["Y0"]+y,z)
                if q: pts.append(q)
    if len(pts)<2: return None
    x0,x1=min(q[0] for q in pts),max(q[0] for q in pts); y0,y1=min(q[1] for q in pts),max(q[1] for q in pts); x0=max(0,x0); x1=min(w,x1)
    if x1-x0<20: return None
    bw=max(x1-x0,250)*1.7; bw=max(bw,(min(h,y1)-max(0,y0))*1.5*1.3); bw=min(bw,w); bh=bw*HO/B; cx=(x0+x1)/2; cy=(max(0,y0)+min(h,y1))/2; X0=int(min(max(0,cx-bw/2),w-bw)); Y0=int(min(max(0,cy-bh/2),max(0,h-bh))); D=ImageDraw.Draw(im); lab=[]
    for n,g in enumerate(sorted((g for g in u.H if math.hypot(g["c"][0]-c[1],g["c"][1]-c[2])<65 and str(g["id"]) in u.M),key=lambda g:g["id"]!=i)):
        mm=u.M[str(g["id"])]; co=CO[n%6]; xs=[]
        for s in mm["seg"]:
            q=[u.proj(c,w,h,s[a],mm["Y0"]+y,s[a+1]) for a,y in((0,0),(2,0),(2,mm["H"]),(0,mm["H"]))]
            if None in q: continue
            D.line(q+[q[0]],fill=co,width=3 if g["id"]==i else 1); xs+=q
        if xs and X0<sum(q[0] for q in xs)/len(xs)<X0+bw: lab.append((sum(q[0] for q in xs)/len(xs),(g["a"] or str(g["id"])).replace("straße","").replace("Straße",""),co))
    im=im.crop((X0,Y0,X0+int(bw),Y0+int(bh))); z=B/im.size[0]; im=im.resize((B,int(im.size[1]*z)),3); D=ImageDraw.Draw(im); fo=u.F.font_variant(size=16)
    for n,(x,t,co) in enumerate(lab): D.text(((x-X0)*z-30,im.size[1]-22-18*(n%3)),t,fill=co,font=fo,stroke_width=2,stroke_fill=(0,0,0))
    t=max(20,int(bw/8/20)*20)
    for v in range((X0//t+1)*t,X0+int(bw),t): D.text(((v-X0)*z,0),str(v),fill=(255,255,255),font=fo.font_variant(size=13),stroke_width=2,stroke_fill=(0,0,0),anchor="ma"); D.line([((v-X0)*z,14),((v-X0)*z,22)],fill=(255,255,255))
    for v in range((Y0//t+1)*t,Y0+int(bh),t): D.text((0,(v-Y0)*z-7),str(v),fill=(255,255,255),font=fo.font_variant(size=13),stroke_width=2,stroke_fill=(0,0,0))
    D.text((60,20),f"{i} {HH[i]['a']} LF{m['LF']} H{m['H']} {p}",fill=(255,220,80),font=fo,stroke_width=2,stroke_fill=(0,0,0)); return im
def sheet(L,fn):
    o=Image.new("RGB",(1890,((len(L)+1)//2)*625))
    for n,(i,p) in enumerate(L):
        try: im=crop(i,p)
        except Exception as e: print(i,p,repr(e)[:80]); continue
        if im: o.paste(im,(n%2*945,n//2*625))
        else: print("leer",i,p)
    o.save(u.SP+"orte/d_arbeit/"+fn,quality=84)
if __name__=="__main__":
    ids=[int(x) for x in open(u.SP+"orte/d_arbeit/ids.txt").read().split()]
    if A[0]=="liste": sheet([(int(a.split(":")[0]),a.split(":")[1]) for a in A[2:]],A[1])
    else:
        L=[]
        for i in ids:
            n=0
            for q in K.get(str(i),{}).get("neu",[]):
                if q[0]<.12 or n>=2 or any(l[0]==i and u.cam(l[1])[1:3]==u.cam(q[1])[1:3] for l in L): continue
                L.append((i,q[1][:8])); n+=1
        print(len(L)); 
        for n in range(0,len(L),6): sheet(L[n:n+6],f"c{n//6:02d}.jpg"); print(f"c{n//6:02d}",L[n:n+6])
