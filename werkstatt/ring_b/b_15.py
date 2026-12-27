from hilf import *
W_="#f0eee8"
# ---- Stephanienstrasse 9: creme Villa, weissgraue Klapplaeden, Stichbogenfenster, rotes Walmdach
k="#e9d9bd"; s="#f0e7d4"; g="#ddd9cf"; g2="#c4bfb4"
def seg(xs,y,b,c,h=.22,vor=.12):   # flacher Stichbogen als Verdachung
    return [q for x in xs for q in Y(x,y,[(-b/2,0),(b/2,0),(b*.36,h*.62),(0,h),(-b*.36,h*.62)],vor,c)]
N9=[2.1,5.4,8.7]; W9=[12.35,15.05,17.8,20.55]; A=N9+W9
el=Cm(0,-.4,22.5,10,k,"putz")+Cm(0,-.4,22.5,2.05,"#d8cbb3","putz")
el+=X(W9+[5.4],.7,.75,.36,.03,"#3b3833","metall")
for y,h in ((2.15,1.95),(5.55,1.85)):
    el+=F(A,y,1.1,h,"kreuz","kein","ohne")+X(A,y-.12,1.5,.12,.2,s)+X([round(v,2) for x in A for v in (x-.61,x+.61)],y,.12,h,.08,s)+seg(A,y+h,1.4,s)+laeden_l(A,y,1.1,h,g,g2,6)
el+=B(W9+[5.4,8.7],2.17,1.1,"gitter")+B(W9+[8.7],5.57,1.1,"gitter")+balk(2.1,5.45,2.3,c=s,kt=1.0)
for a,b in ((0,10.5),(10.5,22.5)):
    m=(a+b)/2; q=b-a; el+=X(m,1.62,q,.12,.1,s)+X(m,4.75,q,.14,.1,s)+X(m,4.89,q,.1,.22,s)+X(m,7.95,q,.1,.1,s)+gesims(a,b,8.15,s,((.1,.1),(.16,.3),(.14,.62)),"#5a4a42")+[["K",a+.3,8.3,.12,.26,.5,s,{"n":int(q/.62),"dx":.62}]]
el+=X([10.25,10.75],1.7,.4,6.3,.08,s)+X([10.5,22.35],0,.11,8.2,.17,"#8d9092","metall")+U([13.2,16.4,19.6,3.8,7.1],8.9,1.0,1.25)
el+=[["X",.3,.05,.05,1.25,1.7,"#8b8a82","metall",0,{"n":52,"dx":.17}]][:0]
haus3(264014977,"Stephanienstraße 9",None,k,"#a8553f","ziegel",6,"e30/q7, Fotos a0807/0ce42",el,st=s,fr=W_,la=g,so="#d8cbb3",h0=5.0,h=3.3,n=1,ax=4,w="kreuz",ws=[1.1,1.9])

# ---- Stephanienstrasse 13: Klinker mit grauem Sandstein, Thermenfenster auf der Gartenseite, weisse Laeden zur Strasse
k="#d3a983"; s="#c3b6a2"; s2="#a99c8a"; g="#ece9e0"; g2="#d2cec3"
N_=[2.0,4.6,14.6]; A=[19.6,23.3,27.0,30.7,34.4,38.1]; M=9.35 if 0 else 9.35
from hilf import M as Mk
el=Cm(0,-.4,40.6,11.5,k,"backstein")+Cm(0,-.4,40.6,1.35,s2,"stein")+Cm(6.4,-.4,5.9,10.5,s,"stein")
a,b=0,18.1
for a,b in ((0,17.6),(17.6,40.6)):
    m=(a+b)/2; q=b-a; el+=X(m,.95,q,.12,.12,s,"stein")+X(m,4.65,q,.18,.1,s,"stein")+X(m,4.83,q,.14,.22,s,"stein")+X(m,8.3,q,.22,.08,s,"stein")+gesims(a,b,8.75,s,((.14,.12),(.18,.3),(.16,.55),(.1,.72)),"#5a5350")
N_=[4.4,14.4]
el+=fr(N_+A,1.6,1.1,2.1,"kreuz","kein",s,ohne=True)+sg(N_+A,1.6,1.1,2.1,s,.2,.1)+fr(N_+A,5.55,1.1,2.05,"kreuz","kein",s,ohne=True)+sg(N_+A,5.55,1.1,2.05,s,.2,.1)+verd(N_+A,7.8,1.7,s,.24)+B(N_+A,5.57,1.1,"gitter")
el+=laeden_l(A,5.55,1.1,2.05,g,g2,6)+laeden_l(A,1.6,1.1,2.1,g,g2,6)+rollo([14.4],1.6,1.1,2.1,.7,"#efe9d2")
el+=X([6.65,7.95,10.75,12.05],1.0,.5,3.6,.14,s2,"stein")+S([8.45,9.35,10.25],1.35,.75,2.6)+F([8.65,10.05],5.1,1.05,1.75,"zwei","kein","ohne")+X([7.95,9.35,10.75],5.0,.24,1.95,.14,s,"stein")+X(9.35,6.9,3.4,.2,.2,s,"stein")
th=[(round(1.35*math.cos(a),2),round(1.2*math.sin(a),2)) for a in [i*math.pi/14 for i in range(15)]]
el+=Y(9.35,7.1,[(round(u*1.22,2),round(v*1.22,2)) for u,v in th],.1,s2,"stein")+Y(9.35,7.13,th,.13,"#2b3644","metall")+[["Y",9.35,7.13,[[0,0],[round(1.32*math.cos(a+.03),2),round(1.17*math.sin(a+.03),2)],[round(1.32*math.cos(a-.03),2),round(1.17*math.sin(a-.03),2)]],.16,W_,"holz"] for a in [math.pi*i/6 for i in range(1,6)]]+Y(9.35,7.13,[(-.5,0),(.5,0),(.4,.32),(0,.48),(-.4,.32)],.17,W_,"holz")
el+=balk(30.7,5.3,3.2,c=s,kt=1.1)+quad(.28,1.1,8.2,.56,s,.08)+quad(17.3,1.1,8.2,.56,s,.08)+quad(17.9,1.1,8.2,.56,s,.08)+quad(40.3,1.1,8.2,.56,s,.08)+X([17.5],0,.12,8.7,.17,"#77736d","metall")+U([21.4,27.0,32.6,37.4],9.6,1.2,1.35)+[q for x in (21.4,27.0,32.6,37.4) for q in Y(x,10.95,[(-.85,0),(.85,0),(0,.5)],.6,s)]
haus3(264014971,"Stephanienstraße 13",[[393.42,-103.91],[375.45,-105.91],[373.11,-82.82]],k,"#5b5552","ziegel",6,"e36/q6, Fotos 82e88/8f1bf",el,st=s,fr=W_,la=g,so=s2,h0=4.8,h=3.9,n=1,ax=6,w="kreuz",ws=[1.1,2.05])

# ---- Stephanienstrasse 15: pfirsichgelbe Villa, weisse Eckpilaster, Ornamentband, dunkles Walmdach
k="#efcf9f"; s="#f1ebdd"; rs="#a5604a"; N_=[2.8,7.0,11.2,15.4,19.6]; A=[24.5,28.0,31.4,34.9]
el=Cm(0,-1.0,37.1,10.5,k,"putz")+Cm(21.9,-1.0,15.2,2.0,"#e6dcc6","stein")
el+=fr(N_[2:],1.35,1.1,1.95,"kreuz","kein",s,ohne=True)+X([v for x in N_[2:] for v in (x-.63,x+.63)],1.35,.16,2.05,.08,s)+X(N_[2:],3.35,1.5,.16,.14,s)+fr(N_,5.25,1.1,2.15,"zwei","kein",s,ohne=True)+X([v for x in N_ for v in (x-.63,x+.63)],5.25,.16,2.2,.08,s)+X(N_,7.45,1.42,.22,.1,s)+verd(N_,7.67,1.6,s,.3)+B(N_,5.27,1.1,"gitter")
el+=F(A,1.2,1.15,2.3,"kreuz","kein","ohne")+F(A,5.0,1.2,2.45,"kreuz","kein","ohne")+[q for x in A for q in X([x-.75,x+.75],1.0,.28,2.75,.16,s)+X([x-.78,x+.78],4.9,.3,2.75,.18,s)+X(x,3.55,1.9,.2,.24,s)+X(x,7.5,2.0,.2,.3,s)]+balk(29.7,4.85,5.0,c=s,kt=1.0)+B([24.5,34.9],5.02,1.2,"gitter")
for a,b in ((0,21.9),(21.9,37.1)):
    m=(a+b)/2; q=b-a; el+=X(m,4.0,q,.1,.12,s)+X(m,4.1,q,.42,.05,s)+X(m,4.52,q,.12,.2,s)+[["Y",a+.4,4.31,[[-.16,0],[0,.13],[.16,0],[0,-.13]],.08,"#d9cbb0","putz",0,{"n":int((q-.5)/.55),"dx":.55}]]+gs(a,b,8.85,s,.62,1.0,True,int(q/.8))
el+=lis([.35,21.5,22.3,36.7],-.4,8.0,.62,s,.12)+U([6.5,11.2,15.9,25.5,29.5,33.5],9.5,1.0,1.2)
el+=X(A,.1,.6,.45,.04,"#3b3833","metall")+X([22.05],-.6,.1,9,.2,"#cfc8b8","metall")[:0]
haus3(264014972,"Stephanienstraße 15",[[392.25,-58.36],[370.33,-60.81],[368.64,-45.63]],k,"#4f4c4d","ziegel",1,"e39/q7, Fotos 6c76e/bcf64",el,st=s,fr=W_,so="#e6dcc6",h0=4.4,h=3.8,n=1,ax=5,w="zwei",ws=[1.1,2.1])

# ---- Stephanienstrasse 15a: Wohnblock der 60er, durchlaufende Balkonstapel, Garagen im Erdgeschoss
k="#e9e4d8"; u="#d8c09a"; br="#7c675a"; wr="#eceae5"
el=Cm(0,-.4,31.8,15,k,"putz")+Cm(0,-.4,31.8,2.95,u,"putz")
E_=(3.0,5.75,8.5,11.25)
for i,y in enumerate(E_):
    el+=F([2.2,5.5,8.8],y+.85,1.3,1.25,"zwei","kein","ohne")+X([2.2,5.5,8.8],y+.72,1.5,.1,.12,"#d6d0c2")+rollo([[2.2,5.5,8.8][i%3]],y+.85,1.3,1.25,.6)
    for x in (14.0,22.0,29.4):
        w=4.0 if x<29 else 3.6; el+=F([x-.85,x+.95],y+.12,1.35,2.05,"zwei","kein","ohne")+X(x,y-.12,w,.16,1.45,wr,"putz")+X(x,y+.2,w-.12,.62,.05,br,"metall",1.36)+X(x,y+.98,w,.07,.1,wr,"metall",1.34)+[["X",round(x-w/2+.05,2),y,.05,1.0,.06,wr,"metall",1.38,{"n":4 if w>3.7 else 4,"dx":round((w-.1)/3,3)}]]+X([x-w/2+.04,x+w/2-.04],y+.2,.05,.62,1.34,br,"metall")+X([x-w/2+.04,x+w/2-.04],y+.98,.05,.07,1.42,wr,"metall")
    el+=F([17.9,25.9],y+.95,1.35,1.2,"zwei","kein","ohne")+X([17.9,25.9],y+.8,1.55,.1,.14,"#d6d0c2")+X([17.9,25.9],y+2.15,1.5,.14,.1,"#cfc9bb")+(rollo([17.9],y+.95,1.35,1.2,.7) if i%2 else rollo([25.9],y+.95,1.35,1.2,.5))
el+=blum(14.0,4.0,2.6,"#6d9048","#e8e6e0")+blum(22.0,9.5,2.2,"#5d8040","#c94a4a")+X(14.0,13.2,3.8,.14,1.3,"#3d3b3a","metall")+X(22.0,13.2,3.8,.14,1.3,"#3d3b3a","metall")
el+=X([13.1,16.0,20.4,23.3,28.0],-.05,2.4,2.1,.05,"#8a8177","metall")+[["X",x,round(.25+.35*i,2),2.4,.04,.08,"#6f675e","metall"] for x in (13.1,16.0,20.4,23.3,28.0) for i in range(6)]+tuer(18.2,-.05,1.1,2.2,"#5d5a55","#48545a")+F([2.5,7.5],1.2,1.0,.8,"zwei","kein","ohne")
el+=X(5.5,13.75,11.0,.2,.35,"#cfc9bb")+X(21.45,13.75,20.7,.2,.5,"#cfc9bb")+X([11.1,31.6],0,.1,13.7,.13,"#a9a59a","metall")
haus3(264014973,"Stephanienstraße 15a",[[383.01,-37.33],[371.99,-38.66],[369.6,-17.82]],k,"#6b6764",None,0,"e42/q7, Fotos 098eb/c9377",el,st="#d6d0c2",fr=W_,so=u,h0=3.0,h=2.75,n=4,ax=6,w="zwei",ws=[1.35,1.25])

# ---- Hirschstrasse 4 (Bad-Hotel zum Hirsch): gelb, Efeu, Dachterrasse mit Streifenmarkise, Schriftzug auf der Traufe
k="#ecca7e"; s="#f1ebdd"; gr="#4e7434"; gr2="#5f8640"
el=Cm(0,-.5,21.3,21.5,k,"putz")
for y in (3.4,6.0,8.9): el+=F([1.2,3.0],y,.85,1.5,"kreuz","kein","ohne")+sg([1.2,3.0],y,.85,1.5,s,.12,.08)
el+=tuer(5.9,1.35,1.1,2.3,"#4a3429")+sg(5.9,1.3,1.1,2.4,s,.18,.1,False)+lis([4.4,7.25],2.2,16.0,.34,s,.1)+[["X",2.4,round(1.9+.18*i,2),1.8,.18,round(1.9-.2*i,2),"#a08b7a","stein"] for i in range(7)]+X([1.55,3.25],3.1,.04,1.0,1.0,"#3a3733","metall")+Y(5.8,15.0,[(-.13,-.35),(.13,-.35),(.13,.25),(0,.4),(-.13,.25)],.04,"#d3a852")
# Gartenfront
AX=[9.6,12.1,14.7]; rx=19.7
for i,y in enumerate((1.25,3.9,6.5,9.05,11.6,14.0)):
    if y<14: el+=F(AX,y,1.2,1.65,"zwei","kein","ohne")+sg(AX,y,1.2,1.65,s,.1,.07)
    if i in (0,1): el+=F(rx,y,1.6 if i==0 else 1.15,1.65,"kreuz","kein","ohne")+sg(rx,y,1.6 if i==0 else 1.15,1.65,s,.14,.09)+F(18.05,y+.3,.55,1.2,"eins","kein","ohne") *(i==1)
    elif y<14: el+=F(rx,y-.1,1.1,2.0,"zwei","kein","ohne")+sg(rx,y-.1,1.1,2.0,s,.12,.08,False)+balk(rx,y-.15,2.3,"eisen",s,.85)
for y in (6.4,8.95,11.5): el+=B([12.1],y+.08,1.3,"gitter")+X(14.7,y+2.05,2.3,.12,.9,"#b9bcc0","metall")
el+=X(12.2,14.2,9.4,.2,1.2,s)+X(12.2,14.4,9.3,.95,.07,"#e6ebf0","metall",1.1)+[["X",12.2,round(14.52+.24*i,2),9.3,.09,.09,"#8fa5bd","metall",1.1] for i in range(4)]+F([9.6,12.1,14.7],14.45,1.4,1.75,"zwei","kein","ohne")+F(rx,14.35,1.15,1.8,"zwei","kein","ohne")+balk(rx,14.1,2.3,"eisen",s,.85)
el+=lis([17.15,21.0],.2,14.0,.4,s,.12)+X(14.4,6.15,13.8,.14,.12,s)[:0]+X(19.2,5.75,4.0,.16,.14,s)+X(19.2,13.75,4.0,.14,.12,s)
# Efeu
el+=efeu([(8.4,.6),(8.5,6.0),(8.7,12.5),(9.3,15.2)],.8)+efeu([(9.0,9.4),(12.0,10.7),(14.6,10.4),(16.2,9.6)],.8,saat=5)+efeu([(15.6,1.2),(15.3,5.0),(15.8,8.8),(14.2,12.2),(11.6,13.4)],.95,saat=7)+efeu([(13.4,1.5),(13.5,6.0),(13.3,10.0)],.7,saat=9)+efeu([(8.9,5.9),(11.0,6.2),(13.0,6.1)],.7,saat=11)+efeu([(8.4,.2),(10.8,.6)],1.0,saat=13)
el+=X(10.75,16.35,21.0,.01,.01,k)[:0]+gesims(0,7.5,16.0,s)+gesims(7.5,21.3,16.35,s,((.14,.3),(.16,.6),(.12,.85)))+X(14.4,16.8,13.8,1.4,.05,k)[:0]+T(13.4,17.15,6.5,.75,"Bade-Hotel zum Hirsch",None,"#4a4238")
el+=[["X",7.7,-.3,.9,1.35,.9,"#3f6230","putz",1.6,{"n":15,"dx":.92}]]
haus3(265132454,"Hirschstraße 4",None,k,"#6a5148","ziegel",1,"e36/q6, Fotos e78b7/b6657/027d0 (Bad-Hotel zum Hirsch)",el,st=s,fr=W_,so=k,h0=3.6,h=2.6,n=5,ax=4,w="zwei",ws=[1.2,1.65],shop="Bade-Hotel zum Hirsch")

# ---- Marktplatz 6: hellgrau, tuerkise Laeden, dunkle Haustuer, schwarzes Dach mit Giebelgauben
k="#e8e4e2"; s="#dad4d0"; g="#8fb6b0"; g2="#729a95"; r="#a7776c"; A=[1.95,5.1,8.4,11.35]
el=Cm(0,-.5,20.5,9.5,k,"putz")+Cm(0,-.5,20.5,1.25,r,"stein")
el+=F([1.95],1.25,1.1,1.95,"kreuz","kein","ohne")+X([1.95-.36,1.95+.36],1.22,.7,2.0,.09,g,"holz")+[["X",x,round(1.45+.2*i,2),.55,.05,.12,g2,"holz"] for x in (1.59,2.31) for i in range(9)]+X(1.95,1.05,1.9,.16,.18,s)+X(1.95,3.25,1.7,.14,.12,s)
el+=tuer(5.0,.15,1.15,2.45,"#3a2b26")+X(5.0,2.62,1.15,.6,.05,"#2b2f33","metall")+gi(5.0,2.62,1.1,.55,"#8c8478")+sg(5.0,.1,1.15,3.15,"#d9c9c0",.2,.13,False)+X(5.0,3.6,.22,.2,.05,"#39435e","metall")+X(5.0,-.05,1.7,.2,.5,r,"stein")
el+=F([8.3,11.2],1.95,1.35,1.05,"kreuz","kein","ohne")+sg([8.3,11.2],1.95,1.35,1.05,s,.12,.08)
el+=F(A,4.85,1.1,1.85,"kreuz","kein","ohne")+X(A,4.67,2.6,.16,.18,s)+X(A,6.75,1.5,.12,.1,s)+laeden_l([1.95],4.85,1.1,1.85,g,g2,7)
for x in A[1:]: el+=X([x-.36,x+.36],4.82,.7,1.92,.09,g,"holz")+[["X",round(x+v,2),round(5.0+.2*i,2),.55,.05,.12,g2,"holz"] for v in (-.36,.36) for i in range(9)]
S6=[15.1,18.3]; el+=F(S6,4.85,1.1,1.85,"kreuz","kein","ohne")+X(S6,4.67,1.5,.16,.18,s)+laeden_l(S6,4.85,1.1,1.85,g,g2,7)+F(S6,1.5,1.1,1.6,"kreuz","kein","ohne")+X(S6,1.34,1.5,.16,.18,s)+laeden_l(S6,1.5,1.1,1.6,g,g2,6)
for a,b in ((0,13.1),(13.1,20.5)): el+=gesims(a,b,7.45,"#e6ddd0",((.14,.12),(.18,.3),(.12,.5)),"#6a6560","#cfc3b2")
for x in (4.0,9.9): el+=X(x,8.25,1.5,1.55,.45,"#3f3a3a","schiefer")+fx([x],8.4,.95,1.15,"#efece6",W_,.5)+Y(x,9.8,[(-1.0,0),(1.0,0),(0,.95)],.7,"#3f3a3a","schiefer")
el+=X([1.0,3.2],1.6,.05,.4,.12,"#8a8a86","metall")+X([12.95],.1,.11,7.4,.15,"#5a5552","metall")+X(1.7,.15,1.6,.45,.05,"#5f4038","metall")+X(1.0,3.6,.6,.4,.04,"#e9e9e6","metall")
haus3(835082878,"Marktplatz 6",None,k,"#3f3a3a","ziegel",6,"e33, Fotos e81c3/5301b/d5c7b",el,st=s,fr=W_,la=g,so=r,h0=3.9,h=3.6,n=1,ax=4,w="kreuz",ws=[1.1,1.85])

# ---- Marktplatz 9: hellgelb, grauweisse Laeden, breiter Schmiedebalkon, vier schwarze Giebelgauben
k="#efdcab"; s="#dcd2b8"; g="#d5d5d2"; g2="#bcbcb8"; A=[1.75,3.95,6.15,8.55]
el=Cm(0,-.5,9.9,10.2,k,"putz")+Cm(0,-.5,9.9,1.55,"#c3bba9","stein")
el+=X([1.75,3.95,6.15],.15,1.5,.72,.06,"#d3ccbb","stein")+fr(A[:3],1.35,1.1,1.95,"sprossen","kein",s,ohne=True)+sg(A[:3],1.35,1.1,1.95,s,.12,.07,False)
for x in A[:3]: el+=lad(x,1.33,1.3,2.0,.42,g,g2)
el+=tuer(8.65,-.1,1.25,2.75,"#7a3f2a","#6d5648")+sg(8.65,-.15,1.25,2.85,s,.2,.12,False)+X(8.65,2.65,1.25,.05,.1,"#5e2f20","holz")
el+=X(4.95,3.95,9.9,.12,.1,s)+X(4.95,4.07,9.9,.1,.2,s)+F([1.75,8.55],4.85,1.05,1.8,"sprossen","kein","ohne")+sg([1.75,8.55],4.85,1.05,1.8,s,.12,.08)+F([3.95,6.15],4.45,1.05,2.2,"sprossen","kein","ohne")+sg([3.95,6.15],4.45,1.05,2.2,s,.12,.08,False)
for x in A: el+=lad(x,4.82 if x in (1.75,8.55) else 4.45,1.25,1.85 if x in (1.75,8.55) else 2.2,.42,g,g2)
el+=balk(5.05,4.35,4.9,"eisen",s,1.1)+X(5.05,4.2,5.0,.15,1.15,"#6a655c","metall")+blum(8.55,4.85,.9,"#5b7a3c","#e0c24a")+blum(1.75,4.85,.9,"#5b7a3c")
el+=X(4.95,7.35,6.4,.12,.6,"#cfc09a","metall")+X(4.95,7.47,6.4,.18,.35,"#dccf9f","metall")+gesims(0,9.9,8.45,"#e6d5a8",((.12,.12),(.16,.3),(.12,.5)),"#5c4a40")
for x in (1.6,3.9,6.2,8.5): el+=X(x,9.2,1.35,1.45,.5,"#3b302d","holz")+fx([x],9.35,.8,1.1,"#8c5a4c",W_,.55)+Y(x,10.65,[(-.95,0),(.95,0),(0,.85)],.8,"#3b302d","holz")
el+=X([9.75],-.2,.12,8.7,.17,"#5a4a42","metall")+X([.1],-.2,.1,8.7,.13,"#c9b98c","metall")+Z([.35],3.6)
haus3(264955460,"Marktplatz 9",None,k,"#5a4640","ziegel",6,"e52, Fotos cb623/e81c3/5301b",el,st=s,fr=W_,la=g,so="#c3bba9",h0=4.2,h=3.9,n=1,ax=4,w="sprossen",ws=[1.05,1.8])

# ---- Sophienstrasse 26: schwarzer Ladenpavillon mit weit auskragendem weissem Dach (Sanatkar)
d="#26282a"; wd="#e3e4e3"
el=Cm(0,-.7,16.8,5,d,"metall")
for x,b in ((1.7,2.2),(4.3,2.5),(7.1,2.5),(9.6,1.9),(14.0,1.75),(15.8,1.5)): el+=S(x,.55 if x<8 else .3,b,1.9 if x<8 else 2.1)+X([x-b/2-.06,x+b/2+.06],.3,.07,2.4,.1,"#c9cccb","metall")+X(x,.95,b*.7,.35,.03,"#b8906a","metall")
el+=tuer(11.6,-.35,1.7,2.75,"#33373a","#5b6a72")+X([6.0,11.7],2.35,1.5,.6,.2,"#f0efec","metall")+T(15.0,2.75,2.6,.4,"SANATKAR",None,"#d9a441")+T(4.0,2.72,3.0,.3,"AS Luxury & Vintage",None,"#d9d9d5")
el+=X(6.45,3.05,12.9,.5,2.0,wd,"putz")+X(14.85,3.05,3.9,.5,2.0,wd,"putz")+X(6.45,3.0,12.7,.06,1.8,"#b9bab8","metall")+X(14.85,3.0,3.8,.06,1.8,"#b9bab8","metall")+X(6.45,3.55,12.9,.08,2.1,"#a9adad","metall")+X(14.85,3.55,3.9,.08,2.1,"#a9adad","metall")
el+=X([2.4,8.7],2.93,.2,.06,1.0,"#fff3d0","licht")
haus3(264014974,"Sophienstraße 26",None,d,"#9da09f",None,0,"e32, Fotos 93c42/bb580 (Sanatkar)",el,st=wd,fr="#c9cccb",so=d,h0=3.5,h=3.0,n=0,ax=5,w="eins",ws=[2.0,1.9],shop="Sanatkar")
