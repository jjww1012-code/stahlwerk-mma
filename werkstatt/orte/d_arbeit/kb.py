import json,os,sys,math
from PIL import Image,ImageDraw,ImageFont
sd="/PROJEKT/werkstatt/strasse/sd/"; R=json.load(open("sicht.json")); F=ImageFont.truetype("/System/Library/Fonts/Helvetica.ttc",17); fs=os.listdir(sd)
J=[]
for i,L in R.items():
    L=[a for a in L if a[0]>4]; n=0; seen=set()
    for w,p,d,y,fv in L:
        if (w,d,y) in seen: continue
        seen.add((w,d,y)); n+=1
        if n>2: break
        J.append((i,p,w,d,y,fv))
print(len(J)); k=0
for s in range(0,len(J),16):
    o=Image.new("RGB",(2000,1450)); g=ImageDraw.Draw(o)
    for n,(i,p,w,d,y,fv) in enumerate(J[s:s+16]):
        im=Image.open(sd+[f for f in fs if f.startswith(p)][0]).convert("RGB"); W,H=im.size
        if fv>300: c=W/2+y/360*W; hw=.09*W
        else: c=W/2+W/2/math.tan(math.radians(fv/2))*math.tan(math.radians(y)); hw=.3*W
        hh=hw*.72; cy=H*.36 if fv<300 else H*.45; x0=int(c-hw); y0=int(max(0,cy-hh)); q=im.crop((x0,y0,int(x0+2*hw),int(y0+2*hh))).resize((498,360))
        X,Y=n%4*500,n//4*362; o.paste(q,(X,Y)); g.rectangle([X,Y,X+260,Y+20],fill="black"); g.text((X+3,Y+1),f"{i} {p} {w}° {d}m",fill="yellow",font=F)
    o.save(f"kb{k}.jpg",quality=85); k+=1
print(k)
