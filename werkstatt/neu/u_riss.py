# i_riss.py id,id.. : Aufriss der reichen Waende aller Haeuser auf ein Blatt -> strasse/pruef/g_schau/uriss_<erste id>.jpg (nutzt g_riss.wand)
import sys,json,re,os; S=os.path.dirname(os.path.abspath(__file__))+"/../"
src=open(S+"neu/g_riss.py").read().replace("fass_st_g","fass_st_u").replace("(e[5] if e[0]==\"X\"","(e[5]+(e[8] if len(e)>8 else 0) if e[0]==\"X\"").split("def mach")[0]; __file__=S+"neu/g_riss.py"; exec(src)
B=[]
for i in map(int,sys.argv[1].split(",")):
    s=A[i]; W=[w for w in s["f"].get("el2") or [] if len(w["el"])>int(os.environ.get("MIN","9"))]; H=s["f"]["eck"][2]
    for w in W: B.append(wand(s,w["el"],w["L"],H+2.5,f"{i} {w['b']}",min(46,850/(w["L"]+2))))
x=y=z=0; P=[]
for b in B:
    if x+b.width>1750 and x: x=0; y+=z; z=0
    P.append((b,x,y)); x+=b.width+6; z=max(z,b.height+6)
o=Image.new("RGB",(1750,y+z),(90,90,90)); [o.paste(b,(x,y)) for b,x,y in P]; fn=S+f"strasse/pruef/g_schau/uriss.jpg"; o.save(fn,quality=88); print(o.size)
