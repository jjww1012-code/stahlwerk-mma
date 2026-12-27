from bau import *
def werk(e):
    A=e.append; X=lambda *q:A(["X",*q]); return A,X
def rail(A,x,y,b,h,vor,col,n):
    A(["X",x,y+h-.05,b,.05,.06,col,"metall",vor]); A(["X",x,y+.08,b,.04,.05,col,"metall",vor]); A(["X",x-b/2+.03,y,.03,h,.03,col,"metall",vor,{"n":n,"dx":round((b-.06)/(n-1),4)}])
# ---------- 313476353 Markgrafenstr. 8: weisse Villa, Buntsandstein, Schiefermansarde ----------
e=[]; A,X=werk(e); WA="#efe9e4"; SA="#94594a"; SD="#7d4a3d"; FR="#f4f4f0"; GL="#5d7fa8"; SL="#454e5c"; ME="#c9cdcd"; RO="#c9cac4"; L=11.0; H=7.8
def licht(x,y,b,h,roll=0,ab=0):
    if roll: X(x,y,b,h,.03,RO,"holz",ab); [X(x,y+.12*k,b,.018,.045,"#b3b5b0","holz",ab) for k in range(1,int(h/.12),2)]; return
    X(x,y,b,h,.02,GL,"glas",ab); ko=y+h*.68
    for s in(-1,1): X(x+s*(b/2-.035),y,.07,h,.06,FR,"holz",ab)
    X(x,y,b,.08,.06,FR,"holz",ab); X(x,y+h-.07,b,.07,.06,FR,"holz",ab); X(x,ko,b,.09,.08,FR,"holz",ab)
def drilling(x,y,h,roll):
    for i in range(3): licht(x+(i-1)*.94,y,.74,h,roll==i)
    for i in range(4): X(x+(i-1.5)*.94,y-.12,.2,h+.3,.12,SA,"stein"); X(x+(i-1.5)*.94,y-.32,.22,.2,.14,SA,"stein")
    X(x,y+h,3.02,.22,.15,SA,"stein"); X(x,y+h+.2,3.12,.06,.2,SD,"stein"); X(x,y-.16,3.1,.14,.2,SA,"stein")
drilling(3.42,5.95,1.62,0); drilling(3.42,2.75,1.75,9)
X(L/2,-1.0,L,1.9,.06,"#a06c59","stein"); [X(L/2,-.8+.42*k,L,.03,.075,SD,"stein") for k in range(5)]; X(L/2,.88,L,.1,.12,SA,"stein")
X(.3,-.8,.11,8.5,.13,"#77828a","metall"); X(2.85,7.62,5.7,.2,.4,SD,"holz"); X(2.85,7.8,5.9,.1,.5,"#6a737b","metall")
# Loggia rechts: Bruestung, Pfosten, dunkler Raum mit Fenster
X(8.45,6.15,5.0,1.7,.02,"#b9a190","putz"); X(8.45,7.5,5.0,.35,.03,"#8e7b70","putz"); X(8.45,5.05,5.1,1.1,.28,"#f2ede8","putz"); X(8.45,6.12,5.1,.07,.34,"#e2dcd6","stein")
for x in(5.98,7.65,9.55,10.93): X(x,6.15,.13,1.65,.2,"#eeeae5","holz",.1)
X(8.45,7.75,5.1,.16,.36,"#eeeae5","holz"); X(8.45,7.9,5.3,.12,.62,"#6a737b","metall")
X(7.15,6.2,1.25,1.2,.05,SA,"stein"); X(7.15,6.3,1.0,.95,.07,"#33383d","glas"); X(7.15,6.72,1.0,.05,.09,FR,"holz"); X(6.2,6.2,.45,1.2,.05,SA,"stein"); X(6.2,6.3,.3,.95,.07,"#33383d","glas")
A(["Y",10.85,7.0,[[0,0],[.08,0],[.75,.8],[.67,.8]],.08,"#5d666e","metall",.1])
# Mansarde: Schieferflaeche mit Gauben, Dachterrasse mit Gelaender, Markise
X(8.35,8.0,5.3,2.1,1.6,SL,"schiefer",-1.75); X(3.3,8.0,6.0,2.35,1.2,SL,"schiefer",-1.9)
[X(8.35,8.25+.28*k,5.3,.03,.03,"#373f4b","schiefer",-.15) for k in range(7)]
X(3.6,8.1,5.0,1.75,.2,"#e9e7e0","putz",-.72)
licht(2.55,8.15,.75,1.5,0,-.52); X(2.55,8.15,.75,.85,.04,FR,"holz",-.5)
for x in(3.5,4.35): licht(x,8.15,.8,1.6,0,-.52)
X(6.35,8.35,1.7,1.35,.6,"#e9e7e0","putz",-.72); licht(5.98,8.45,.66,1.05,0,-.12); licht(6.72,8.45,.66,1.05,0,-.12)
A(["Y",3.75,9.85,[[-2.0,.25],[2.0,.25],[2.0,.05],[-2.0,-.02]],.9,"#dfe2dd","holz",-.6]); X(3.75,10.1,4.1,.08,1.0,"#8d9498","metall",-.65)
X(9.1,8.45,1.15,1.05,.12,"#e8e8e2","holz",-.12); [X(9.1,8.52+.12*k,1.05,.018,.02,"#c2c4be","holz",0) for k in range(8)]
X(3.3,8.0,4.7,.28,.9,"#6b7680","metall",-.72); rail(A,3.3,8.25,4.7,1.0,.12,ME,26)
for x in(1.0,5.6): X(x,9.2,.05,.05,.8,ME,"metall",-.65)
for x,c in((3.05,"#4d6b35"),(3.45,"#a3553a"),(4.5,"#5a7a3c"),(4.85,"#a3553a"),(5.15,"#5a7a3c")): A(["Y",x,8.32,[[-.14,0],[.14,0],[.18,.2],[0,.36],[-.18,.22]],.14,c,"holz",-.05])
for x in(2.6,4.1): X(x,10.3,1.1,.75,.1,"#5c6c80","glas",-1.0)
# ---- Nordwestseite: Giebelwand mit rundem Sandsteinerker, Balkone
s=[]; B,Y=werk(s)
def fen(x,y,b,h):
    B(["X",x,y-.12,b+.42,h+.32,.08,SA,"stein"]); B(["X",x,y,b,h,.1,"#39424c","glas"]); B(["X",x,y,.07,h,.13,FR,"holz"]); B(["X",x,y+h*.68,b,.08,.13,FR,"holz"]); B(["X",x,y-.18,b+.6,.12,.2,SA,"stein"])
    for q in(-1,1): B(["X",x+q*(b/2-.03),y,.06,h,.13,FR,"holz"])
fen(10.9,2.75,1.15,1.75); fen(10.9,5.95,1.15,1.7); fen(8.3,2.75,.6,1.5); fen(7.6,5.95,.95,1.7); fen(3.3,5.9,.95,2.0); fen(5.2,5.9,.95,2.0); fen(8.6,8.6,.95,2.0); fen(6.2,8.6,.95,1.6)
for w,v in((3.6,.45),(3.3,.75),(2.7,1.02),(1.9,1.2)):
    B(["X",4.4,-1.0,w,2.9,v,"#8a6555","stein"]); B(["X",4.4,1.9,w,2.75,v,SA,"stein"]); B(["X",4.4,1.85,w+.1,.16,v+.08,"#b3aaa2","stein"]); B(["X",4.4,4.4,w+.16,.14,v+.1,SD,"stein"]); B(["X",4.4,4.65,w+.24,.16,v+.16,SA,"stein"])
for x,v in((4.4,1.2),(3.2,.76),(5.6,.76)): B(["X",x,2.3,.55,1.8,.03,"#3c4a5a","glas",v]); B(["X",x,3.45,.55,.08,.05,FR,"holz",v]); [B(["X",x+q*.27,2.3,.06,1.8,.05,FR,"holz",v]) for q in(-1,1)]
rail(s.append,4.4,4.8,3.1,.95,.95,ME,18); B(["X",2.85,4.8,.05,.95,.95,ME,"metall"]); B(["X",5.95,4.8,.05,.95,.95,ME,"metall"])
B(["X",8.6,8.3,1.9,.22,.95,"#5d6771","metall"]); rail(s.append,8.6,8.5,1.9,.95,.85,ME,12); [B(["X",x,8.5,.05,.95,.85,ME,"metall"]) for x in(7.68,9.52)]
B(["X",12.35,-.8,.11,8.5,.13,"#77828a","metall"]); B(["X",6.25,-1.0,12.5,1.9,.05,"#a06c59","stein"])
speichern({"id":313476353,"a":"Markgrafenstraße 8","col":WA,"roof":SL,"rt":"schiefer","st":1,"sv":3,"shop":None,"why":"ea29f2a2","f":{"kante":[[702.2,12.5],[706.0,16.2],[710.1,20.3]],"glatt":False,"eck":[0,0,H,L,0,H],"st":WA,"fr":FR,"so":SA,"la":None,"tu":SD,"h0":4.7,"h":3.1,"n":1,"ax":4,"w":"kreuz","ws":[.75,1.6],"li":[],"el":e,"el2":[{"b":[-.70,-.714],"L":12.5,"el":s}]}})
# ---------- 313476241 Markgrafenstr. 10: gelbes Haus ----------
YE="#ead6a4"; DF="#5a5e60"; ZA="#f0e6c8"
def f10(A,x,y,b,h):
    A(["X",x,y,b,h,.02,"#4f6f98","glas"])
    for q in(-1,0,1): A(["X",x+q*(b/2-.04),y,.08,h,.06,DF,"holz"])
    A(["X",x,y,b,.08,.06,DF,"holz"]); A(["X",x,y+h-.08,b,.1,.06,DF,"holz"]); A(["X",x,y+h*.7,b,.05,.05,DF,"holz"]); A(["X",x,y-.12,b+.3,.1,.16,"#d8c79c","stein"]); A(["X",x,y+h,b+.1,.12,.03,"#c9b98f","putz"])
e=[]; A,X=werk(e); L=13.0; H=8.9
for x in(2.0,7.4,10.9): f10(A,x,6.25,1.0,1.85)
for x in(2.0,7.4,10.9): f10(A,x,2.9,1.0,1.85)
X(5.3,-.8,.12,9.6,.14,"#9aa2a4","metall"); X(L/2,8.62,L+.2,.1,.12,ZA,"stein"); A(["X",.1,8.45,.09,.16,.14,ZA,"stein",0,{"n":65,"dx":.2}]); X(L/2,8.72,L+.5,.12,.6,ZA,"holz"); X(L/2,8.82,L+.8,.14,.75,"#6d7478","metall"); X(L/2,-.8,L,1.5,.05,"#cbb88b","putz"); X(L/2,5.35,L,.12,.05,ZA,"putz")
s=[]; B,Y=werk(s)
for x in(2.7,5.4,8.1):
    for y in(6.25,2.9): f10(B,x,y,.8,1.6)
B(["X",4.55,-.8,9.1,1.5,.05,"#cbb88b","putz"]); B(["X",.15,-.8,.12,9.5,.14,"#9aa2a4","metall"])
speichern({"id":313476241,"a":"Markgrafenstraße 10","col":YE,"roof":"#6b4a42","rt":"ziegel","st":1,"sv":2,"shop":None,"why":"2d737d1d","f":{"kante":[[721.7,-4.3],[724.9,-0.2],[729.0,4.8]],"glatt":False,"eck":[0,0,H,L,0,H],"st":YE,"fr":DF,"so":None,"la":None,"tu":DF,"h0":5.4,"h":3.35,"n":1,"ax":3,"w":"zwei","ws":[1.0,1.85],"li":[],"el":e,"el2":[{"b":[-.61,-.79],"L":9.1,"el":s}]}})
# ---------- 835265045 Garage mit rundem Logo ----------
e=[]; A,X=werk(e); GR="#74747a"; FG="#4e4e54"; DO="#4c4a4d"; L=12.0; H=2.3; ST="#9d7a63"
for a,b in((0,.85),(4.75,6.0)):
    X((a+b)/2,-.7,b-a,2.35,.3,GR,"holz"); [X((a+b)/2,-.35+.52*k,b-a,.025,.315,FG,"holz") for k in range(4)]
X(3.0,1.6,6.0,.72,.3,GR,"holz"); X(3.0,1.95,6.0,.025,.315,FG,"holz")
X(2.8,-.7,3.9,2.3,.05,DO,"holz"); [X(2.8,-.7+.46*k,3.9,.025,.065,"#38373a","holz") for k in range(1,5)]; X(1.0,-.7,.26,2.3,.12,"#5f6a70","metall"); X(2.8,-.7,3.9,.05,.09,"#a8a9a6","metall")
X(3.05,1.2,.12,.3,.07,"#d9d8d0","metall",.05); X(3.05,1.27,.05,.16,.02,"#55555a","metall",.12); X(4.85,.5,.09,.14,.04,"#d9d8d0","metall",.3); X(.1,1.35,.16,.3,.16,"#e6e4dc","metall",.3)
X(3.0,2.28,6.3,.09,.42,"#5d6066","metall",-.05)
# Seitenwand, gleiche Tafeln, Ringlogo
X(9.0,-.7,6.0,3.0,.04,"#6c6b71","holz"); [X(9.0,-.35+.5*k,6.0,.025,.055,FG,"holz") for k in range(6)]; X(9.0,2.28,6.1,.09,.14,"#5d6066","metall",-.04)
A(bogenband(6.9,1.6,.37,.45,.06,"#d9d9d4",.05,"metall",24,0,360))
for q in(-1,1): A(bogenband(6.9+q*.12,1.52,.055,.1,.05,"#d9d9d4",.05,"metall",12,0,360)); X(6.9+q*.02+(0 if q>0 else -.015),1.42,.04,.2,.05,"#d9d9d4","metall",.05); A(["Y",6.9,1.66,[[q*.02,0],[q*.24,.0],[q*.2,.07],[q*.02,.05]],.05,"#d9d9d4","metall",.05]); A(["Y",6.9,1.74,[[q*.01,0],[q*.17,.0],[q*.12,.07],[q*.01,.05]],.05,"#d9d9d4","metall",.05])
A(["Y",6.9,1.8,[[-.05,0],[.05,0],[0,.13]],.05,"#d9d9d4","metall",.05])
# Bewuchs: Efeuranken, Hang rechts, Gruendach; Bruchsteinpfeiler
import random; random.seed(5)
for x0,y0,n,dx in((6.2,2.1,9,.03),(7.9,2.15,8,.06),(7.45,1.1,6,.03)):
    for k in range(n): r=random.uniform(.1,.17); A(["Y",round(x0+dx*k+random.uniform(-.06,.06),2),round(y0-.24*k,2),[[-r,0],[0,-r*1.2],[r,-.02],[r*.6,r],[-r*.5,r*.9]],.05,("#4d6433","#5e763a","#40552c")[k%3],"holz",.05])
for k in range(22): x=6.1+(k*.83)%5.8; y=-.75+(x-6.0)*.38*random.uniform(.2,1.0); r=random.uniform(.45,.7); A(["Y",round(x,2),round(y,2),[[-r,-.1],[-.3*r,-.35],[.7*r,-.3],[r,.1],[.4*r,.4],[-.5*r,.38]],round(random.uniform(.3,.8),2),("#3f5530","#4c6436","#37492a","#58713c")[k%4],"holz",0])
for k in range(11): A(["Y",.3+.57*k,2.36,[[-.42,0],[.42,0],[.36,.16],[.05,.26],[-.3,.18]],.7,("#5f7338","#74863f")[k%2],"holz",-.6])
for xx in(-.25,5.35):
    for r in range(5): X(round(xx+.04*(r%2),2),round(-.7+.27*r,2),.72,.25,.55,(ST,"#8c6a56","#ae8a70")[r%3],"stein",.31)
speichern({"id":835265045,"a":"Markgrafenstraße 12 (Garage)","col":GR,"roof":"#5f7338","rt":None,"st":0,"sv":0,"shop":None,"why":"0888b903","f":{"kante":[[747.8,-26.6],[742.8,-23.3],[746.2,-18.2]],"nurfront":True,"glatt":False,"eck":[0,0,H,L,0,H],"st":GR,"fr":DO,"so":None,"la":None,"tu":DO,"h0":2.3,"h":2.3,"n":0,"ax":1,"w":"eins","ws":[1,1],"li":[],"el":e}})
