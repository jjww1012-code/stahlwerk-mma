from basis import *; import math
from t7 import lad
from t3 import bf
W_="#f0eee8"; GL="#2b3641"
def kw(x,y,b,hh,fc=W_,gw=None,s=2): return ([["X",x,y-.12,b+.4,hh+.3,.05,gw,"stein"]] if gw else [])+[["X",x,y,b,hh,.05,fc,"holz",.05],[["X",x+(k-(s-1)/2)*(b-.06)/s,y+.07,(b-.06)/s-.08,hh-.14,.03,GL,"metall",.09] for k in range(s)],["X",x,y+hh*.68,b,.06,.04,fc,"holz",.11]]   # Fenster als Koerper (oberhalb der Wand)
def rund(x,y,r=1.35,c="#b49a98",g="#e6e3e0"):
    P=[[r*math.sin(math.radians(a)),r*.8*math.cos(math.radians(a))] for a in range(-80,81,20)]
    return [["X",x,y-.28,2*r,.28,r*.35,c,"putz"],["X",x,y-.28,1.75*r,.28,r*.25,c,"putz",r*.35],["X",x,y-.28,1.15*r,.28,r*.2,c,"putz",r*.6]]+[["X",x+p,y,.05,1.0,.05,g,"metall",max(q,.02)] for p,q in P]+[["X",x+(P[k][0]+P[k+1][0])/2,y+.97,abs(P[k+1][0]-P[k][0])+.06,.06,.06,g,"metall",(P[k][1]+P[k+1][1])/2] for k in range(8)]
# --- 126351575 grauviolett, weisse Rahmen, Ladenfenster NailFabrik
C="#8f8289"; S_="#eceae8"; A=[1.35,3.75,6.2,8.9]
def wr(x,y,b,hh,art="kreuz",t="F"): return [["F",x,y,b,hh,art,"kein"] if t=="F" else ["S",x,y,b,hh] if t=="S" else ["D",x,b,hh,"glas","#5a5a5e"],[["X",x+s*(b/2+.14),y if t!="D" else 0,.28,hh+(.0),.1,S_,"stein"] for s in(-1,1)],["X",x,y+hh,b+.56,.28,.12,S_,"stein"]]+([["X",x,y-.18,b+.6,.18,.16,S_,"stein"]] if t!="D" else [])
el=[["X",5.25,-.3,10.5,.65,.06,"#a5a0a2","stein"],wr(.95,.7,.8,2.8),wr(2.75,0,1.0,3.3,t="D"),wr(5.2,0,1.5,3.4,t="D"),["X",5.2,2.35,1.5,.1,.08,S_,"holz"],["X",2.75,2.35,1.0,.1,.08,S_,"holz"],wr(8.4,.55,2.5,3.0,t="S"),["X",8.4,.62,2.35,1.9,.04,"#dfe6ea","metall",.03],["T",8.4,1.75,1.9,.34,"NAILFABRIK",None,"#1d1e20"],["X",8.4,2.55,2.5,.09,.07,S_,"holz"],["X",8.4,2.55,.08,1.0,.07,S_,"holz"],["T",1.9,2.1,.45,.35,"39",None,"#eceae8"],gurt(0,10.5,4.1,S_,.22,.12),
 [wr(x,4.85,1.05,1.75) for x in(A[0],A[2],A[3])],wr(A[1],4.6,1.05,2.0),[["X",x,6.95,1.8,.12,.24,S_,"stein"] for x in A],["X",A[1],4.35,2.6,.22,1.05,S_,"stein"],["K",A[1]-.9,4.3,.3,.6,.85,S_],["K",A[1]+.9,4.3,.3,.6,.85,S_],["X",A[1],4.57,2.5,.95,.06,"#cfd08e","stoff" if 0 else "putz",.97],[["X",A[1]+s*1.22,4.57,.06,.95,.95,"#cfd08e","putz"] for s in(-1,1)],["X",A[1],5.45,2.5,.28,.3,"#5a7a3a","holz",.8],[["X",A[1]-1+.4*k,5.66,.16,.14,.2,"#c8405a","holz",.9] for k in range(6)],
 gurt(0,10.5,7.45,S_,.14,.08),[wr(x,8.2,1.0,1.55) for x in A],kranz(0,10.5,11.1,S_,1.0,.5),["X",.1,.2,.12,10.4,.12,"#7a7074","metall"]]+[["U",x,11.6,1.2,1.4] for x in(2.0,5.2,8.5)]
h(126351575,C,"#5d5050","ziegel",6,el,gw=S_,fr=W_,h0=4.1,oh=3.4,n=2,ax=4,w="kreuz",ws=[1.05,1.7],shop="NailFabrik")
# --- 126351573 hellblaugrau, Sandsteinbalkon ueber drei Achsen
C="#b9bfc8"; EG="#b2a896"; SO="#a7aebf"; RB="#a56e5a"; A=[1.35,4.5,6.65,8.8,11.85]
el=[["C",0,1.15,13.2,3.35,EG,"putz"],["X",6.6,-.3,13.2,1.45,.1,SO,"putz"],["X",6.6,1.12,13.2,.14,.16,S_,"stein"],[["X",x,.35,1.1,.4,.12,"#2f3033","metall"] for x in(4.5,8.8)],["P",1.4,1.4,3.3],["D",1.4,1.1,2.3,"glas","#6a5a48"],[["X",1.4+s*.86,0,.32,3.6,.14,S_,"stein"] for s in(-1,1)],["X",1.4,3.3,2.04,.32,.16,S_,"stein"],[["X",1.4,.2*k,1.5,.2,.7-.22*k,"#a8a6a2","stein"] for k in range(3)],["X",2.75,1.9,.12,1.35,.65,"#b5353c","metall"],
 [wr(x,1.75,1.15,2.0) for x in(4.5,8.8,11.85)],[["B",x,1.75,1.1,"eisen"] for x in(4.5,8.8,11.85)],gurt(0,13.2,4.5,S_,.2,.12),
 [wr(x,5.6,1.1,2.0) for x in(A[0],A[4])],[wr(x,5.15,1.15,2.45) for x in A[1:4]],[["X",x,7.95,1.8,.14,.24,S_,"stein"] for x in A],["X",6.65,4.72,7.0,.28,1.25,RB,"stein"],["X",6.65,4.6,6.6,.14,1.05,RB,"stein"],[["K",x,4.6,.4,.85,1.05,RB] for x in(3.5,6.65,9.8)],["B",6.65,5.0,6.9,"eisen"],
 gurt(0,13.2,8.45,S_,.18,.1),[wr(x,9.2,1.1,1.85) for x in A],[["B",A[k],9.2,1.05,"eisen"] for k in(0,4)],[["X",x,4.7,.5,8.0,.09,"#d5d9df","putz"] for x in(2.75,10.45)],[["X",x,12.0,.6,.4,.3,RB,"stein"] for x in(2.75,10.45)],kranz(0,13.2,12.9,S_,1.1,.55)]+[["U",1.2+1.8*k,13.4,.95,1.5] for k in range(7)]
h(126351573,C,"#565a60","schiefer",6,el,gw=S_,fr=W_,so=SO,h0=4.5,oh=3.9,n=2,ax=5,w="kreuz",ws=[1.1,1.95],shop="Mathias Foot Coiffeur")
# --- 126351570 rosa, runde Balkone, Glaserker an der Ecke
C="#c4adab"; PK="#cf9f9f"; DK="#4a3a3c"
el=[["C",0,-.3,9.3,3.5,"#8e7674","putz"],["D",1.9,1.0,2.4,"glas","#e6e4e0"],["X",.75,1.5,.95,.75,.08,"#d5d3cd","metall"],["S",4.5,.3,2.6,2.6],["S",7.6,.3,2.8,2.6],["X",1.9,2.7,1.5,.35,.8,"#e6e2dc","putz"],["Y",6.2,2.75,[[-3.0,0],[3.0,0],[3.0,.25],[0,1.0],[-3.0,.25]],2.6,"#5a2c30","putz",.1],["T",3.6,3.5,1.5,.3,"LIFESTYLE",None,"#ece4dc"]]
for i,y in enumerate((3.7,6.55,9.45)):
    for x in(3.45,7.55): el+=[["X",x,y-.1,2.5,2.5,.04,PK,"putz"],["F",x-.62,y,.95,2.15,"zwei","kein"],["F",x+.62,y,.95,2.15,"zwei","kein"],rund(x,y) if i else ["X",x,y-.12,2.4,.12,.2,"#e0d4d0","stein"]]
    el+=[["X",5.5,y+1.45,1.5,.7,.04,PK,"putz"],["F",5.5,y+1.5,.95,.5,"zwei","kein"]]
el+=[["X",.12,0,.13,12.3,.13,"#a9a3a2","metall"],["X",4.65,12.2,9.3,.3,.5,"#d6c8c4","putz"],["X",4.65,12.5,9.3,.14,.62,"#6a4a44","metall"],mans(0,9.3,12.55,2.6,[(2.4,1.5,1.5),(6.6,1.5,1.5)],"#8a4a3c","ziegel",.4)]
eck=[["C",0,-.3,8.0,3.5,"#8e7674","putz"],["E",2.2,3.4,2.6,8.9,.8],[["F",3.5,y,2.2,2.3,"kreuz","kein"] for y in(3.7,6.6,9.5)],[["X",3.5,y,2.7,.55,.06,"#dfe3ea","putz",.82] for y in(3.1,6.0,8.95,11.85)],["S",3.5,.4,2.4,2.4],[["F",6.6,y,1.1,1.6,"zwei","kein"] for y in(4.1,7.0,9.9)]]
h(126351570,C,"#8a4a3c","ziegel",0,el,gw="#ddd0cc",fr="#eceae8",h0=3.3,oh=2.9,n=3,ax=4,w="zwei",ws=[.95,2.1],shop="Lifestyle",el2=[w2([-.51,-.86],7.9,eck)])
# --- 126351740 gelb, Balkon ueber zwei Achsen, Laden
C="#ded07f"; S_="#e9e6db"; A=[1.35,3.5,5.6,7.75]
el=[["C",0,-.4,9.0,4.0,"#e6e3da","putz"],laden(.3,8.7,2.95,[(3,"S"),(1.4,"D"),(3,"S")],"#dedad0",so="#9a958c",pw=.3,rahm="#3a3c3e"),["X",4.5,2.95,8.6,.5,.35,"#3f4346","metall"],["T",4.5,3.2,2.6,.34,"MARELLA",None,"#ece9e2"],gurt(0,9,3.6,S_,.18,.12),fr(A,4.15,.95,1.55,"zwei","flach",S_),fr([A[0],A[3]],7.0,.95,1.6,"zwei","flach",S_),["F",A[1],6.65,1.0,1.95,"zwei","flach"],["F",A[2],6.65,1.0,1.95,"zwei","flach"],["X",4.55,6.4,4.4,.24,1.05,"#e4e1d6","putz"],["B",4.55,6.62,4.3,"gitter"],["X",4.55,7.35,4.2,.3,.25,"#6a7a3e","holz",.85],[["X",2.8+.6*k,7.55,.2,.16,.2,"#c24a5a","holz",.95] for k in range(6)],["K",3.0,6.4,.3,.5,.8,S_],["K",6.1,6.4,.3,.5,.8,S_],["X",4.5,9.35,9,.26,.55,"#dcd8c8","putz"],["X",4.5,9.6,9,.14,.65,"#5d4a40","metall"],["X",8.88,.3,.12,9,.12,"#5a4a40","metall"]]
for x in(1.6,4.6,7.4): el+=[["X",x,10.1,1.25,1.15,1.8,"#a8483a","holz",-2.0],["X",x,10.2,1.0,.95,.05,W_,"holz",-.2],[["X",x+s*.24,10.27,.4,.8,.03,GL,"metall",-.14] for s in(-1,1)],["X",x,11.25,1.5,.12,2.1,"#4a3a36","ziegel",-2.1]]
h(126351740,C,"#4f3e39","ziegel",6,el,gw=S_,fr=W_,h0=3.7,oh=2.9,n=2,ax=4,w="zwei",ws=[.95,1.6],shop="Marella")
# --- 126351580 Hotel Beek: links korallenfarbenes Haus, rechts beige mit Korbbogenfenstern und Eckbalkonen
CO="#d9a184"; C="#dfcba2"; S_="#e8dcc4"; o=4.9; A=[o+1.0,o+3.0,o+4.9,o+7.3,o+9.7]
el=[["C",0,-.4,o,13.9,CO,"putz"],laden(.25,o-.2,3.1,[(3,"S"),(1.5,"D")],"#e9dfce",so="#c4b496",pw=.35,rahm="#5a3c30"),["X",o/2,3.1,o-.2,.5,.2,"#eee6d6","metall"],["T",o/2,3.35,3.4,.3,"PATISSERIE BY ANNA",None,"#7a3a30"],gurt(0,o,3.85,"#f0e8da",.22,.14)]
for y in(4.5,7.3,10.1): el+=[[["F",x,y,1.0,1.6,"zwei","kein"],[["X",x+s*.62,y-.05,.24,1.75,.09,"#f0ebe2","stein"] for s in(-1,1)],["X",x,y+1.6,1.5,.24,.1,"#f0ebe2","stein"],["X",x,y-.18,1.6,.18,.16,"#f0ebe2","stein"]] for x in(1.25,3.65)]
el+=[["Y",o/2,6.55,[[.3*math.cos(math.pi*j/6),.3*math.sin(math.pi*j/6)] for j in range(12)],.1,"#f0ebe2","stein"],kranz(0,o,13.2,"#f0ebe2",1.0,.5),mans(0,o,13.25,2.4,[(1.3,1.0,1.5),(3.6,1.0,1.5)],"#4f3e39","ziegel",.35),
 ["P",o+1.0,1.3,2.6],["D",o+1.0,1.15,2.4,"glas","#4a3428"],bogen(o+1.0,2.35,1.3,.4,S_,.2,.26)]
for x in A[1:]: el+=[["F",x,.95,1.5,2.0,"bogen","kein"],bogen(x,2.55,1.5,.45,S_,.18,.26),[["X",x+s*.88,.85,.26,1.75,.1,S_,"stein"] for s in(-1,1)],["X",x,.5,1.5,.4,.45,"#7a9a3e","holz"],["X",x-.3,.85,.8,.16,.4,"#8a3a4e","holz"]]
el+=[gurt(o,11.1,3.85,S_,.24,.16),fr(A,4.6,1.05,1.45,"zwei","flach",S_),["F",A[0],7.4,.9,1.5,"zwei","flach"],["F",A[0],10.1,.9,1.5,"zwei","flach"]]
for y in(7.05,9.8): el+=[["F",x,y,1.05,2.05,"zwei","kein"] for x in A[1:]]+[["X",(A[1]+A[2])/2,y-.24,3.9,.22,1.2,"#7a5a48","holz"],["B",(A[1]+A[2])/2,y,3.8,"gitter"],["X",(A[3]+A[4])/2,y+.35,4.6,.22,1.35,"#7a5a48","holz"] if 0 else ["X",(A[3]+A[4])/2,y-.24,4.6,.22,1.35,"#7a5a48","holz"],["B",(A[3]+A[4])/2,y,4.5,"gitter"],[["X",x,y+.85,.8,.22,.25,"#7a3a40","holz",1.1] for x in A[1:]]]
el+=[["X",o+6.05,0,.14,13.2,.14,"#5a4236","metall"],["X",o+5.55,13.1,11.1,.26,1.0,"#5a4438","holz"],["U",o+3.4,13.9,1.4,1.5],["U",o+8.3,13.9,1.4,1.5]]
h(126351580,C,"#4f3e39","ziegel",6,el,gw=S_,fr=W_,h0=3.9,oh=2.8,n=3,ax=7,w="zwei",ws=[1.0,1.6],shop="Hotel Beek")
# --- 835082884 beige, Durchgang mit Korbbogen
C="#cdb9a2"; EG="#dd9d80"; G_="#a9a8a6"
def kw2(x,y,b,hh): return [["F",x,y,b,hh,"sprossen","kein"],[["X",x+s*(b/2+.14),y-.08,.28,hh+.16,.09,"#f1f0ee","stein"] for s in(-1,1)],["X",x,y+hh,b+.56,.26,.09,"#f1f0ee","stein"],["X",x,y-.24,b+.8,.2,.2,"#c3beb4","stein"]]
el=[["C",0,-.4,4.4,4.6,EG,"putz"],["P",1.75,2.1,2.75,"bogen"],bogen(1.75,2.2,2.1,.5,G_,.2,.32),[["X",1.75+s*1.2,0,.32,2.3,.14,G_,"stein"] for s in(-1,1)],["X",1.45,.9,.65,1.6,.05,"#e8b867","licht",-.3] if 0 else ["Z",3.6,2.6],["X",3.95,-.1,.5,3.2,.12,G_,"stein"],["T",1.75,2.95,.8,.16,"38-40",None,"#77736d"],gurt(0,4.4,4.05,"#c3beb4",.26,.2),["X",3.2,3.75,.18,.22,.2,"#c9c6c0","metall"],kw2(1.35,4.9,1.05,1.75),kw2(3.4,4.9,1.0,1.75),["X",3.4,4.85,.9,.2,.28,"#b5653e","holz",.1],kw2(1.35,8.1,1.0,1.55),kw2(3.4,8.1,1.0,1.55),["X",2.2,10.75,4.4,.26,.65,"#e2dccf","holz"],["X",2.2,11.0,4.4,.14,.75,"#5b4a42","metall"]]
h(835082884,C,"#5b4a48","ziegel",1,el,gw="#f1f0ee",fr=W_,h0=4.1,oh=3.3,n=2,ax=2,w="sprossen",ws=[1.05,1.7],shop="Puppenmuseum",nurfront=True)
# --- 126351571 Juwelier: korallenrot mit weissen Rahmen, Markise, Nasenschild
C="#cf8763"; S_="#ecdccd"; DK="#2c2624"; A=[1.35,3.7,6.05]
el=[["X",3.7,-.3,7.4,.8,.08,"#8a6a5a","stein"],["S",.95,.5,1.1,2.35],["S",3.35,.5,3.0,2.35],["S",6.0,.5,1.6,2.35],[["X",x,.3,.12,2.7,.16,DK,"metall"] for x in(.32,1.6,4.95,5.15,6.85)],["X",3.35,1.4,2.9,.05,.05,"#e9c274","metall",.02],["X",3.35,2.05,2.9,.05,.05,"#e9c274","metall",.02],["X",3.7,2.85,7.0,.16,.2,DK,"metall"],["X",3.7,3.1,7.1,.35,.2,"#3a2c28","metall"],["M",3.7,3.6,6.8,"#8e1f2e"],[["X",7.15,.1+.45*k,.45,.4,.12,"#d79a7c","stein"] for k in range(7)],["T",7.15,2.2,.35,.25,"40",None,"#3a2c28"],["X",3.7,3.75,7.4,.14,.2,S_,"stein"],
 ["X",.55,4.6,.07,2.6,.07,DK,"metall",.05],["X",.55,6.9,.07,.07,1.5,DK,"metall",.05],["Y",.55,5.0,[[-.45,0],[.45,0],[.6,.75],[0,1.5],[-.6,.75]],.08,"#e9e6dd","metall",1.2],["X",.55,6.45,.05,.5,.05,DK,"metall",1.25]]
def rs(x,y,b,hh,F): return [["F",x,y,b,hh,"kreuz","kein"] if F else kw(x,y,b,hh),[["X",x+s*(b/2+.13),y-.05,.26,hh+.1,.1,S_,"stein"] for s in(-1,1)],["X",x,y+hh,b+.6,.26,.14,S_,"stein"],["X",x,y-.2,b+.7,.2,.2,S_,"stein"],["X",x,y-.42,.24,.22,.14,S_,"stein"],["X",x,y+.02,b,.6,.05,DK,"metall",.13] if 0 else ["B",x,y+.02,b,"eisen"]]
el=[["X",3.7,7.0,7.4,4.0,5.03,C,"putz",-5.0]]+el+[rs(x,4.7,1.0,1.85,True) for x in A]+[rs(x,7.8,1.0,1.65,False) for x in A]+[["X",3.7,7.05,7.4,.1,.1,S_,"stein"],["X",3.7,7.3,7.4,.05,.07,D(C,.8),"stein"],kranz(0,7.4,10.9,S_,1.0,.5),["X",3.7,11.0,7.4,.14,.7,"#5a4640","metall"]]+[["X",x,11.2,1.2,1.4,2.4,C,"putz",-2.8] for x in(2.2,5.2)]+[kw(x,11.3,.8,1.1)[0:1]+[["X",x,11.35,.7,1.0,.04,GL,"metall",-.38]] for x in(2.2,5.2)]
h(126351571,C,"#5a4640","ziegel",6,el,gw=S_,fr=W_,h0=3.8,oh=3.1,n=1,ax=3,w="kreuz",ws=[1.0,1.8],shop="Peter Schürmanns",nurfront=True)
# --- Schlossstr. 12: gelb, rote Laeden
C="#e3c78a"; R_="#b04048"; S_="#efe9dc"; A=[1.25,3.35,5.6]
el=[["X",3.5,-.7,7.0,1.95,.08,"#6f7276","putz"],[["X",x,.3,.95,.4,.1,"#3a3c3e","metall"] for x in(1.35,3.3)],["D",5.65,1.15,2.75,None,"#2b2b26"],[["X",5.65,.85+.6*k,.9,.05,.1,"#45453e","holz"] for k in range(3)],bogen(5.65,2.65,1.25,.25,"#d8bd80",.12,.12),["X",5.65,-.35,1.5,.35,.5,"#b9b4ac","stein"],["T",5.65,3.15,.4,.25,"12",None,"#3a3a38"],[["F",x,1.65,1.0,1.55,"zwei","kein"] for x in A[:2]],[["F",x,4.75,1.0,1.65,"zwei","kein"] for x in A]]
for x,y,b in [(A[0],1.65,1.55),(A[1],1.65,1.55)]+[(x,4.75,1.65) for x in A]: el+=[["X",x,y-.16,1.4,.16,.18,S_,"stein"],["X",x,y+b,1.3,.12,.1,S_,"stein"],[["X",x+s*.6,y,.16,b,.08,S_,"stein"] for s in(-1,1)],lad(x,y,1.35,b,R_),["X",x,y,.9,.2,.2,"#55603a","holz",.06]]
el+=[gurt(0,7,4.05,S_,.26,.1),["X",3.5,7.55,7,.3,.45,"#e9dfc4","putz"],["X",3.5,7.85,7,.14,.55,"#8a7a66","metall"],["X",.1,.1,.12,7.7,.12,"#4a4644","metall"]]+[["U",x,8.3,1.0,1.0] for x in(2.0,4.8)]
h(265135295,C,"#5f4a42","ziegel",6,el,gw=S_,fr=W_,la=R_,so="#6f7276",h0=4.1,oh=3.5,n=1,ax=3,w="zwei",ws=[1.0,1.6])
# --- Schlossstr. 14: grauer Putzbau mit tiefen schmalen Fenstern
C="#a99f94"; RV="#ddd6c4"; A=[1.35,3.35,5.35,7.45]
el=[["X",4.4,-.8,8.8,.9,.04,D(C,.9),"putz"]]
for i,x in enumerate(A):
    if i<3: el+=[["P",x,.95,.01] if 0 else ["F",x,.7 if i==0 else .35,.8,1.4 if i==0 else 1.75,"eins","kein"],["X",x-.5,.3,.16,1.85,.07,RV,"putz"],["X",x,.18,1.0,.14,.1,RV,"putz"]]
    for y in(3.2,6.1): el+=[["F",x,y,.8,1.5,"eins","kein"],["X",x-.5,y-.05,.16,1.6,.07,RV,"putz"],["X",x,y-.17,1.0,.12,.1,RV,"putz"],["X",x,y-.72,.8,.42,.03,"#26292c","metall"],["X",x-.5,y-.75,.16,.48,.07,RV,"putz"],["X",x,y-.87,1.0,.1,.1,RV,"putz"]]
el+=[["D",A[3],1.15,2.35,"glas",RV],[["X",A[3],.5+.5*k,1.1,.07,.09,RV,"holz"] for k in range(4)],["X",A[3]-.72,0,.18,2.5,.1,RV,"putz"],["X",A[3],2.35,1.6,.16,.08,RV,"putz"],["X",A[3],-.4,1.6,.4,.5,"#8d8882","stein"],["X",4.4,8.2,8.8,.3,.95,"#3f3733","holz"],["X",4.4,8.5,8.8,.18,1.1,"#4d4744","metall"],["X",8.6,0,.12,8.2,.12,"#4a4644","metall"]]
h(265135300,C,"#4f4744","ziegel",0,el,gw=RV,fr="#55524c",h0=2.9,oh=2.9,n=2,ax=4,w="eins",ws=[.8,1.5],nurfront=True)
# --- Schlossstr. 16: weisser Rauputz, blaugraue Rahmen und Sockel
C="#dcdde0"; S_="#9ea3ad"; SO="#717787"; A=[1.2,3.5,5.9,8.1]
def g2(x,y,b,hh,dach): return [["F",x,y,b,hh,"zwei","kein"],[["X",x+s*(b/2+.12),y-.05,.24,hh+.1,.07,S_,"stein"] for s in(-1,1)],["X",x,y+hh,b+.48,.24,.08,S_,"stein"],["X",x,y-.22,b+.55,.2,.14,S_,"stein"],["X",x,y+hh-.22,b-.05,.2,.06,"#eceef0","metall",.02],["X",x,y+.5,b,.05,.05,"#33363c","metall",.05]]+([["X",x,y+hh+.4,b+.8,.16,.24,S_,"stein"]] if dach else [])
el=[["C",0,-.8,9.2,1.9,SO,"quader"],[["X",x,.35,.8,.4,.06,"#3a3d44","metall",.02] for x in(3.5,5.6,6.6,8.2)],["P",1.2,1.3,3.1],["D",1.2,1.0,2.5,None,"#5a4a42"],[["X",1.2+s*.78,-.1,.26,3.35,.1,S_,"stein"] for s in(-1,1)],["X",1.2,3.1,1.82,.26,.1,S_,"stein"],[["X",1.2,-.1+.2*k,1.3,.2,.4,"#bdbab4","stein",-.1] for k in range(3)],["T",2.2,2.6,.4,.24,"16",None,"#3a3d44"],[g2(x,1.8,1.05,1.5,False) for x in A[1:]],[g2(x,4.85,1.05,1.65,True) for x in A],[g2(x,8.05,1.0,1.5,False) for x in A],quoin(.3,1.2,9.3,"#e9eaec",.6,.06,.5),quoin(8.9,1.2,9.3,"#e9eaec",.6,.06,.5),["X",4.6,10.5,9.2,.3,.6,"#e9e9e8","putz"],["X",4.6,10.8,9.2,.14,.7,"#7d7a78","metall"]]
h(265135314,C,"#5a4a45","ziegel",1,el,gw=S_,fr=W_,so=SO,h0=4.0,oh=3.2,n=2,ax=4,w="zwei",ws=[1.05,1.55])
# --- Schlossstr. 18: Brandgiebel vorn, reiche Sandsteinfront zur Strasse (Kachelgrenze: zwei Stuecke mit eigener Bezugshoehe)
C="#dcdad6"; T_="#cbb893"; S_="#d8c8a6"; RS="#a56a58"; A=[1.6,4.65,7.7]
el=[["X",5.6,-.8,11.2,1.6,.05,"#cfccc6","putz"],["F",2.2,6.2,.6,1.3,"eins","kein"],["F",6.4,12.6,.5,.95,"bogen","kein"],["X",11.0,-.3,.2,14.5,.1,"#e6e4df","putz"]]
st=[["C",0,-2.4,9.3,17.0,T_,"quader"],["X",4.65,-2.4,9.3,3.8,.18,RS,"quader"],[["X",x,.3,1.1,.6,.22,"#3c3836","metall"] for x in A[:2]],["D",A[2],1.3,3.0,None,"#4a3428"],["X",A[2],3.05,1.9,.25,.25,S_,"stein"],["X",A[2],-.4,1.7,.4,.6,"#b9a890","stein"],fr(A[:2],2.0,1.1,2.0,"kreuz","flach",S_,dach="segment",gitter=True),gurt(0,9.3,4.85,S_,.34,.26)]
for y,b in((5.7,2.1),(9.5,1.95)): st+=[fr([A[0],A[2]],y,1.1,b,"kreuz","flach",S_,dach="giebel" if y<6 else "konsole",brust=.45,gitter=True),["F",A[1],y-.4,1.2,b+.4,"kreuz","flach"],balk(A[1],y-.45,3.2,S_,"eisen",2,1.1),["X",A[1],y+b+.1,2.0,.2,.3,S_,"stein"],gurt(0,9.3,y+b+.95,S_,.22,.16) if y<6 else [],[["X",x,y-.6,.4,b+1.4,.16,S_,"stein"] for x in(.3,3.05,6.2,9.0)]]
st+=[kranz(0,9.3,13.6,S_,1.3,.65,mat="stein"),mans(0,9.3,13.65,2.6,[(x,1.1,1.6) for x in A],"#4e4c52")]
def stueck(el,lo,hi,dy):
    o=[]
    for e in flach(el):
        e=list(e); d=e.pop() if isinstance(e[-1],dict) else {}; n=int(d.get("n",1)); dx=float(d.get("dx",0))
        for j in range(n):
            q=list(e); t=q[0]; x=q[1]+j*dx
            if t in "LCNE": a,b=x,x+q[3]
            elif t in "XFSUBK": a,b=x-q[3]/2,x+q[3]/2
            else: a=b=x
            if b-a>2.6 and t in "XLCN":
                a,b=max(a,lo),min(b,hi)
                if b-a<.2: continue
                q[3]=b-a; x=a if t in "LCN" else (a+b)/2
            elif not lo-.1<=(a+b)/2<=hi+.1: continue
            q[1]=x-lo
            if t=="D" and dy: q=["X",x-lo,dy,q[2],3.0,.07,"#4a3428","holz",.14]
            elif t=="D": pass
            elif t=="P": pass
            else: q[2]=q[2]+dy
            o.append(q)
    return o
h(265135316,C,"#4e4c52","schiefer",1,el,gw=S_,fr=W_,so=RS,h0=4.9,oh=3.8,n=2,ax=3,w="kreuz",ws=[1.1,2.0],kante=[[132.3,-512.1],[124.4,-520.2],[117.5,-514.0]],nurfront=True,el2=[w2([-.67,-.75],2.7,stueck(st,0,2.72,0)),w2([-.69,-.73],6.8,stueck(st,2.55,9.35,1.8))])
# --- Schlossstr. 20 (Nigrum): cremeweiss, anthrazit Laeden, acht Gauben
C="#e4dcc6"; S_="#b9b4a4"; L_="#3f4249"; GR="#2f3f3c"; A=[1.35+2.28*k for k in range(9)]; w=20.6
def ld(x,y,b,hh): return [["X",x+s*(b/2+.36),y-.03,.52,hh+.06,.07,L_,"holz"] for s in(-1,1)]
el=[["X",w/2,-.6,w,2.0,.06,"#8d9094","putz"]]
for x in A: el+=[["F",x,5.1,1.0,1.55,"kreuz","flach"],ld(x,5.1,1.0,1.55),["F",x,8.4,1.0,1.6,"kreuz","flach"],ld(x,8.4,1.0,1.6)]
el+=[["F",A[0],1.6,1.0,1.4,"eins","flach"],["D",A[2]-.2,1.4,2.9,None,GR],["D",A[7]-.3,1.4,2.9,None,GR],[["X",x+s*.85,0,.26,3.1,.1,S_,"stein"] for x in(A[2]-.2,A[7]-.3) for s in(-1,1)],["S",A[4]-1.2,.3,1.1,2.3],["S",A[4]+1.6,.3,1.1,2.3],["D",A[4]+.2,1.4,2.4,"glas","#3a3a3e"],["Y",A[4]+.2,2.65,[[-2.3,0],[2.3,0],[2.1,.9],[-2.1,.9]],1.1,"#e8dfc8","putz"],["T",A[4]+.2,3.05,2.2,.36,"RESTAURANT",None,"#3a3a3e"],["T",A[4]+.2,4.1,2.6,.6,"NIGRUM",None,"#9a8a66"],["X",A[5]+1.14,.2,.13,10.8,.13,"#d3cbb6","metall"],
 ["X",w/2,11.0,w,.24,.75,"#5a4a40","holz"],["X",w/2,11.25,w,.14,.85,"#6a6460","metall"],[["U",x,11.8,1.0,1.4] for x in A[:8]]]
o=w+.8
el+=[["X",o+5.1,4.0,10.2,.1,.08,"#cfc7b2","putz"],["F",o+7.6,7.6,1.1,1.3,"zwei","flach"],["F",o+8.95,7.6,1.1,1.3,"zwei","flach"],[["X",x,7.57,.45,1.36,.07,L_,"holz"] for x in(o+6.75,o+9.8)],["X",o+8.3,7.0,3.9,.14,.12,"#8a7a68","holz"],["F",o+7.8,3.0,1.1,.7,"sprossen","flach"],["X",o+8.3,9.5,3.9,2.0,.55,"#a4503f","ziegel"],["X",o+8.3,9.85,1.1,1.2,.06,W_,"holz",.55],["X",o+8.3,9.92,.9,1.05,.04,GL,"metall",.6],["X",o+3.2,11.0,6.4,.24,.75,"#5a4a40","holz"],["X",o+3.0,-.3,5.0,2.6,.12,"#2f4a40","holz"]]
h(265135288,C,"#4e4441","ziegel",6,el,gw=S_,fr=W_,la=L_,so="#8d9094",h0=4.5,oh=3.3,n=2,ax=9,w="kreuz",ws=[1.0,1.6],shop="Nigrum",kante=[[156.4,-530.6],[141.0,-517.0],[140.4,-517.6],[132.7,-510.7]],nurfront=True)
