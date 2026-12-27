from hilf import *
W_="#f0eee8"
# ---- Stephanienstrasse 17: blassgelb, graublaue Klapplaeden und Steinrahmen, breiter Schmiedebalkon auf vier Konsolen, Zaun auf Bruchsteinmauer
k="#e7dab4"; s="#c3c2bc"; g="#9a9c97"; g2="#7f827e"; A=[1.75,4.95,8.15]
el=Cm(0,-.6,9.9,14,k,"putz")
def ax(xs,y,h,b=1.12): return F(xs,y,b,h,"kreuz","kein","ohne")+sg(xs,y,b,h,s,.17,.08,False)+X(xs,y-.18,b+.75,.18,.18,s)+laeden_l(xs,y,b+.28,h,g,g2,8,.09)+B(xs,y+.02,b,"gitter")
el+=ax(A,1.75,1.8)+ax(A,5.2,1.8)+ax([A[0],A[2]],8.75,1.75)+F(4.95,8.4,1.2,2.15,"kreuz","kein","ohne")+sg(4.95,8.4,1.2,2.15,s,.17,.08,False)+laeden_l(4.95,8.45,1.48,2.1,g,g2,9,.09)
el+=X([8.15-.31,8.15+.31],8.77,.58,1.7,.06,g,"holz")+[["X",round(8.15+v,2),round(8.9+.17*i,2),.48,.05,.09,g2,"holz"] for v in (-.31,.31) for i in range(9)]
el+=B(4.95,8.25,3.5,"eisen")+X(4.95,8.08,3.6,.17,1.05,s)+K([3.45,4.2,5.7,6.45],8.08,.24,.62,.95,s)
el+=X(4.95,4.3,9.9,.2,.1,s)+X(4.95,4.5,9.9,.08,.18,s)+X(4.95,-.5,9.9,1.0,.1,"#b9b3a4","stein")+gesims(0,9.9,11.35,s,((.14,.12),(.18,.34),(.14,.58)),"#6d6a66")+X([.12,9.78],-.4,.1,11.6,.13,"#8d8f8d","metall")
# Vorgarten: Bruchsteinmauer mit Gitterzaun
el+=X(5.4,-.6,9.0,1.2,.35,"#94756a","quader",2.4)+X(5.4,.6,9.0,.12,.45,"#8a6b60","stein",2.35)+[["X",1.0,.72,.03,1.05,.03,"#8f928f","metall",2.55,{"n":60,"dx":.148}]]+X(5.4,.95,9.0,.04,.05,"#8f928f","metall",2.54)+X(5.4,1.6,9.0,.04,.05,"#8f928f","metall",2.54)+efeu([(1.8,1.2),(2.0,2.2),(2.4,3.0)],.8,("#7d9a45","#8eac4e","#6c8a3a"),1.2)+efeu([(5.2,1.1),(5.4,1.9)],.5,("#7d9a45","#8eac4e","#6c8a3a"),1.4,5)+U([2.6,7.3],12.6,1.1,1.3)
haus3(263987917,"Stephanienstraße 17",None,k,"#6a5850","ziegel",6,"r3/r4, Fotos 6f77a/7b09d",el,st=s,fr=W_,la=g,so="#b9b3a4",h0=4.3,h=3.5,n=2,ax=3,w="kreuz",ws=[1.1,1.8])
S_=[2.3,5.6,8.9,12.1]
e2=ax(S_,1.75,1.8)+ax(S_[1:],5.2,1.8)+ax(S_[1:],8.75,1.75)+F([2.3],5.0,1.2,2.1,"kreuz","kein","ohne")+F([2.3],8.45,1.2,2.1,"kreuz","kein","ohne")
for y in (4.75,8.2): e2+=X(2.3,y-.3,3.2,.2,1.15,"#ded0b2")+X(2.3,y-.1,3.3,.14,1.25,"#ece2c8")+B(2.3,y+.04,3.2,"eisen")+Y(1.0,y-.3,[(-.12,0),(.12,0),(.12,-.7),(-.12,-.95)],.9,"#ded0b2")+Y(3.6,y-.3,[(-.12,0),(.12,0),(.12,-.7),(-.12,-.95)],.9,"#ded0b2")
e2+=X(8.6,4.3,10.3,.2,.1,s)+X(6.95,7.75,13.9,.12,.08,s)+gesims(0,13.9,11.35,s,((.14,.12),(.18,.34),(.14,.58)),"#6d6a66")+blum(2.0,9.2,1.2,"#3f6a34")
seite2(263987917,(-1.0,.05),13.9,e2)

# ---- Stephanienstrasse 22: Eckvilla aus gelbem Quaderputz, abgeschraegte Ecke mit drei Balkonen, achteckiger Turmhaube, rote Mansarde
k="#ead9ab"; s="#ece1c4"; w="#efece4"; st="#7d5047"; z="#e3cf9c"
a0,a1,a2=0,7.5,9.4; LF=17.2; m=8.45
el=Cm(0,-1.0,LF,15,k,"putz")+Cm(0,4.95,LF,8.8,z,"quader")
def bf(xs,y,b,h,d=.2):   # Stichbogenfenster mit breitem hellem Putzrahmen
    r=[]
    for x in xs: r+=F(x,y,b,h,"bogen","kein","ohne")+X([x-b/2-d/2,x+b/2+d/2],y-.05,d,h-.3,.1,w)+bogen(x,y+h-.42,b,w,.1,d,.42)+X(x,y-.22,b+.75,.2,.2,w)
    return r
def zw(xs,y,h,b=.66,d=.98):   # Zwillingsfenster mit Pfosten
    r=[]
    for x in xs: r+=F([x-d/2,x+d/2],y,b,h,"eins","kein","ohne")+X([x-d/2-b/2-.08,x,x+d/2+b/2+.08],y-.02,.16,h+.1,.09,s)+X(x,y+h+.02,d+b+.35,.18,.12,s)+X(x,y-.18,d+b+.5,.18,.2,s)+K([x-d/2,x+d/2],y-.18,.18,.24,.14,s)+X([x-d/2,x+d/2],y+h*.68,b,.07,.05,W_,"holz")
    return r
def ei(xs,y,h,b=1.0): return F(xs,y,b,h,"kreuz","kein","ohne")+sg(xs,y,b,h,s,.15,.09,False)+X(xs,y+h+.15,b+.45,.12,.18,s)+X(xs,y-.18,b+.6,.18,.2,s)+K([v for x in xs for v in (x-.35,x+.35)],y-.18,.18,.24,.14,s)
# Eichstrasse (rechts) und Stephanienstrasse (links)
el+=bf([12.6],1.55,1.55,2.55)+X([12.6],1.6,.12,2.2,.06,W_,"holz")+bf([15.9],1.75,1.0,2.35,.22)+rollo([15.9],1.75,1.0,1.9,.45,"#d9d4c6")+bf([1.9,5.3],1.7,1.35,2.45)
el+=S(10.35,.75,1.35,2.9,"bogen")+X([9.62,11.08],.6,.12,2.6,.09,s)
el+=ei([10.7],5.75,1.95)+rollo([10.7],5.75,1.0,1.95,.45,"#d9d2bf")+zw([13.4],5.75,1.95)+ei([15.95],5.75,1.95)+ei([10.7],9.25,1.85)+zw([13.4],9.25,1.85)+ei([15.95],9.25,1.85)
el+=zw([1.9,5.4],5.75,1.95)+zw([1.9,5.4],9.25,1.85)+[q for x in (1.9,5.4) for q in bogen([x-.49,x+.49],11.05,.66,s,.09,.12,.2)]
# abgeschraegte Ecke
el+=tuer(m,1.0,1.15,2.0,"#ece7dc","#53606a")+F(m,3.08,1.15,.75,"bogen","kein","ohne")+X([m-.68,m+.68],.9,.18,2.6,.12,s)+bogen(m,3.42,1.15,s,.12,.2,.42)+X(m,.78,1.5,.22,.6,st,"stein")
for y,h in ((5.35,2.25),(8.85,2.15)): el+=F(m,y+.05,1.15,h,"kreuz","kein","ohne")+sg(m,y+.05,1.15,h,s,.16,.1,False)+X(m,y+h+.25,1.75,.14,.24,s)+X(m,y-.2,2.35,.2,1.15,s)+K([m-.85,m+.85],y-.2,.24,.75,.95,s)+B(m,y,2.2,"eisen")
el+=bogen(m,11.0,1.15,s,.14,.18,.35)+blum(m,6.15,2.1,"#3f6b35","#c65a5a")+blum(m-.5,6.3,.9,"#557f3a")
# Sockel, Gurte, Traufe
for a,b in ((0,7.5),(7.5,9.4),(9.4,17.2)):
    c=(a+b)/2; q=b-a; el+=X(c,4.55,q,.16,.12,w)+X(c,4.71,q,.14,.24,w)+X(c,8.35,q,.08,.07,s)+gesims(a,b,12.75,s,((.12,.12),(.16,.34),(.14,.62)),"#6b5a50",s)
    if a!=7.5: el+=X(c,-.9,q,1.65,.06,st,"stein")
el+=X([.1,17.05],-.8,.1,13.4,.14,"#8f897b","metall")
# Souterrain-Laden an der Eichstrasse mit kleinem Glasvordach
el+=X(14.6,.35,4.9,.16,.35,"#d8d0bd")+X([13.0,14.2],-.85,1.0,1.15,.08,"#33383c","metall")+tuer(15.6,-.85,.95,1.95 if 0 else 1.2,"#5a2f2a")+X(15.0,1.0,2.1,.05,.95,"#c5cfd2","metall")+X([14.0,16.0],.75,.05,.3,.9,"#2f2d2b","metall")
# Turmgeschoss auf der Ecke mit Haube und Spitze, Mansardgauben
el+=X(m,13.3,2.6,2.3,2.0,k,"putz",-1.1)+fx([m],13.45,1.0,1.75,s,W_,.06,.9)+fx([m],13.45,.95,1.7,s,"#5e7fa8",.03,.95)[:0]+B(m,13.35,2.1,"eisen")+X(m,13.15,2.5,.2,1.35,s)+X([m-1.22,m+1.22],13.3,.2,2.3,.98,s)+X(m,15.55,2.9,.2,2.3,s,"putz",-1.2)
el+=turm(m,15.75,[(2.8,.3),(2.65,.3),(2.4,.3),(2.05,.28),(1.6,.26),(1.1,.24),(.6,.25),(.22,.5),(.08,1.2)],"#4c4a4c","schiefer",1.0)
for x in (2.0,5.2,11.6,14.6): el+=X(x,13.35,1.5,1.75,.35,"#8f3f38","ziegel")+fx([x],13.55,.95,1.35,s,W_,.4)+X(x,15.1,1.8,.14,.6,"#7a4a40","ziegel")
haus3(263985289,"Stephanienstraße 22",None,k,"#6a5650","schiefer",1,"r3/r4, Fotos 7b09d/6f77a/0b96b",el,st=s,fr=W_,so=st,h0=4.8,h=3.5,n=2,ax=4,w="kreuz",ws=[1.0,1.9],shop="Brautmoden")

# ---- Eichstrasse 14: hellrosa Putz mit Pilastern und Gebaelk, vier Sprossenfenster, hohe Schiefermansarde
k="#ded3cb"; s="#eae3dc"; sl="#3d434c"; A=[1.35,3.2,4.9,6.5]
el=Cm(0,-.8,7.6,5.9,k,"putz")
el+=F(A,3.15,.78,1.4,"kreuz","kein","ohne")+sg(A,3.15,.78,1.4,s,.13,.07,False)+X(A,2.97,1.25,.18,.16,s)+B(A,3.17,.78,"gitter")
el+=X(3.8,2.35,7.6,.12,.18,s)+X(3.8,2.47,7.6,.1,.34,s)+X(3.8,2.0,7.6,.35,.08,s)+lis([.35,2.6,5.05,7.25],-.5,2.0,.4,s,.14)
el+=tuer(1.45,-.45,1.2,2.2,"#4b5450","#7c8b8c")+X(3.85,.35,1.5,1.4,.06,"#4a3f3a","holz")+S(3.85,.42,1.3,1.25)+X([3.85],.42,.06,1.25,.08,s,"holz")+S(6.15,.42,1.4,1.25)+X([6.15],.42,.06,1.25,.08,s,"holz")+X([3.85,6.15],.2,1.8,.15,.16,s)+X(6.15,1.72,1.9,.3,.55,"#3b4542","metall")
el+=[["Y",1.45,2.02,[[-.95,0],[.95,0],[.75,.2],[.35,.32],[-.35,.32],[-.75,.2]],.95,"#8fa0a0","metall"]]+X(.45,3.35,.05,.05,.9,"#2e2c2a","metall")+gesims(0,7.6,4.75,s,((.1,.12),(.12,.3),(.1,.5)),"#3f4349")
el+=N(0,5.05,7.6,3.5,sl,"schiefer",.35)+[["X",3.8,round(5.35+.34*i,2),7.5,.03,round(.36-.028*i,3),"#343a43","schiefer"] for i in range(10)]+fx([2.1,5.5],5.95,.85,1.4,s,W_,.42)+X([2.1,5.5],5.68,1.3,.16,.5,sl,"schiefer")+X([2.1,5.5],7.5,1.35,.12,.55,sl,"schiefer")+X([7.5],-.5,.09,5.4,.14,"#a39a94","metall")
haus3(264964618,"Eichstraße 14","7",k,"#43474f","schiefer",1,"r2, Fotos 0b96b/3ae31/4c4a6",el,st=s,fr=W_,so="#cfc4bb",h0=2.8,h=2.6,n=1,ax=4,w="kreuz",ws=[.8,1.4])

# ---- Eichstrasse 12: dunkelrot, weisse Klapplaeden und Rahmen, breites weisses Gesims, Giebelgeschoss
k="#a93f3f"; s="#eae5dc"; g="#e4e1da"; g2="#c5c1b8"; A=[1.55,4.3,7.0]
el=Cm(0,-1.1,8.6,12,k,"putz")
el+=F(A,3.15,1.0,1.65,"kreuz","kein","ohne")+sg(A,3.15,1.0,1.65,s,.16,.08,False)+X(A,2.98,1.6,.17,.18,s)+laeden_l(A,3.15,1.28,1.65,g,g2,8,.1)+blum(1.55,3.0,.9,"#6b7c4a")
el+=tuer(1.45,-.55,1.05,2.3,"#8a7f74","#59636a")+sg(1.45,-.6,1.05,2.4,s,.2,.1,False)+tuer(4.0,-.5,1.0,2.25,"#dcd8cf","#525d66")+sg(4.0,-.55,1.0,2.35,s,.2,.1,False)+F(6.8,.3,1.75,1.4,"kreuz","kein","ohne")+X([6.45,7.15],.3,.05,1.4,.07,W_,"holz")+sg(6.8,.3,1.75,1.4,s,.18,.09)+X(6.8,-.6,2.0,.75,.08,s)
el+=X(4.9,2.25,1.5,.5,.12,"#23372f","metall")+T(4.9,2.5,1.2,.25,"EICHSTÜBLE",None,"#c9b98a")[:0]+T(4.0,2.92,1.1,.2,"Atelier",None,"#2a2422")[:0]+Z([8.35],2.6)
el+=gesims(0,8.6,5.15,s,((.12,.1),(.16,.24),(.14,.44),(.1,.6)),"#5a5350")
# Giebelgeschoss
el+=X(4.6,5.7,5.6,2.6,.12,k,"putz",-.3)+Y(4.6,8.3,[(-3.1,0),(3.1,0),(0,1.75)],.35,s,"putz",-.3)+Y(4.6,8.42,[(-2.5,0),(2.5,0),(0,1.4)],.42,k,"putz",-.3)+fx([3.1,4.6,6.1],6.35,.72,1.3,s,W_,.14,.0)+X([round(x+v,2) for x in (3.1,4.6,6.1) for v in (-.62,.62)],6.3,.42,1.42,.2,g,"holz")+[["X",round(x+v,2),round(6.45+.2*i,2),.32,.05,.23,g2,"holz"] for x in (3.1,4.6,6.1) for v in (-.62,.62) for i in range(6)]
el+=X([.08],-.6,.1,5.9,.14,"#7d6a64","metall")
haus3(264964620,"Eichstraße 12","0",k,"#5d5753","ziegel",6,"r2, Fotos fc9c0/4c4a6/3ae31",el,st=s,fr=W_,la=g,so=k,h0=2.9,h=2.9,n=1,ax=3,w="kreuz",ws=[1.0,1.65])

# ---- Eichstrasse 4 (Loehr Hotel Garni): heller Putz, Natursteinsockel mit Zwillingsbogenfenstern hinter Rautengittern, zwei Balkone
k="#ece0c2"; s="#83848a"; st="#a59b8a"; q_="#8a7f6f"
el=Cm(0,-.7,8.1,10,k,"putz")+Cm(0,-.7,8.1,3.95,st,"quader")
for x in (1.3,2.45,4.9,6.0,7.3): el+=F(x,.75,.85,2.0,"bogen","kein","ohne")+bogen(x,2.33,.85,q_,.1,.16)+X(x,.6,1.15,.15,.18,q_,"stein")+[["Y",round(x-.32+.16*i,2),round(.86+.32*j,2),[[-.08,0],[0,.16],[.08,0],[0,-.16]],.05,"#cfcabd","metall"] for i in range(5) for j in range(1)]+gi(x,.78,.85,1.1,"#cfcabd")
el+=X(4.05,3.2,8.1,.12,.16,s,"stein")+T(1.4,3.02,1.5,.34,"OLIVIER","#e8e4da","#3a3632")+X(7.6,3.3,.8,.35,.95,"#23402f","metall")+T(7.6,3.48,.7,.24,"Löhr",None,"#e6dfca")+Z([7.95],2.2)
el+=F([1.35,2.35],3.95,.85,1.35,"eins","kein","ohne")+sg([1.35,2.35],3.95,.85,1.35,s,.12,.09,False)+X(1.85,3.8,2.3,.15,.18,s,"stein")
for y in (3.55,6.2): el+=F([5.3,6.3],y+.05,.95,1.95 if y<6 else 1.4,"eins","kein","ohne")+X([4.75,5.8,6.85],y,.12,2.0 if y<6 else 1.45,.08,s)+X(5.8,y+(2.0 if y<6 else 1.45),2.3,.12,.1,s)+X(5.8,y-.2,3.3,.2,1.2,"#74757a","putz")+B(5.8,y,3.2,"eisen")+X([4.7,6.9],y+.02,.45,.8,.5,"#4a3f38","holz",.4)
el+=F([1.35,2.35],6.3,.85,1.25,"eins","kein","ohne")+sg([1.35,2.35],6.3,.85,1.25,s,.12,.09,False)+X(1.85,6.15,2.3,.15,.18,s,"stein")+gesims(0,8.1,7.75,"#d9cdb2",((.1,.12),(.14,.35),(.12,.55)),"#5a5350")+X([3.65],-.5,.12,8.2,.15,"#4c4a4a","metall")
el+=X(7.75,5.4,.12,1.9,.6,"#e4dcc8","metall")+T(7.75,6.4,.4,1.5,"H",None,"#b3322c")
haus3(263987939,"Eichstraße 4","0",k,"#5a4d48","ziegel",1,"r1, Foto 839a9 (Löhr Hotel Garni)",el,st=s,fr=W_,so=st,h0=3.3,h=2.6,n=1,ax=3,w="zwei",ws=[.9,1.4],shop="Löhr Hotel Garni")
