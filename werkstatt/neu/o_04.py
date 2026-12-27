from o_hilf import *
# 1199254312 Ortenaustr. 4a: lachsrote und weisse Zeile, Cafe Bar und Pizza Kebap im Vorbau, Dachgauben mit Gittern
PI="#d08a74"; WE="#e3e4e6"; G_="#efe7d8"; RL="#c2c0bb"; DK="#4b4745"; RO="#c02a3e"; L=16.38
def fe(x,y,b,hh,g,z=0,s=None): return [F(x,y,b,hh),rahm(x,y,b,hh,g,.12,.06,.13)]+(rollo(x,y+hh*(1-z),b-.03,hh*z,RL,4,None) if z else [])
def gau(x,w):   # Gaube an der Traufe mit franzoesischem Balkon
    return [X(x,10.35,w,2.35,.28,"#5b6166","schiefer"),glas(x,10.55,w-.75,1.95,.3,"#eceae6",2,False),X(x,12.55,w+.5,.16,.85,"#54504d","schiefer"),X(x,12.5,w+.5,.06,.9,"#8b8782","metall"),
      X(x,10.2,w-.3,.12,.72,"#8b8f90","metall"),X(x,11.35,w-.35,.05,.05,"#9a9d9e","metall",.62),X(x,10.8,w-.35,.04,.04,"#9a9d9e","metall",.62),X(x,10.35,w-.35,.98,.02,"#b9bdbe","metall",.6)]
T=1.4
el=[["C",0,0,11.5,11.57,PI,"putz"],["C",0,3.7,1.3,7.9,WE,"putz"],["C",11.5,3.7,4.9,7.9,WE,"putz"],
 # Cafe-Vorbau mit Terrasse
 X(3.15,0,6.3,3.75,T,"#d9cfba","putz"),X(3.15,3.75,6.5,.2,T+.1,"#e6e2d8","putz"),X(3.15,3.95,6.4,1.15,.04,"#cfcfca","metall",T+.02),X(3.15,5.1,6.45,.06,.08,"#b5b5b0","metall",T),X(6.33,3.95,.04,1.15,T,"#cfcfca","metall"),X(.05,3.95,.04,1.15,T,"#cfcfca","metall"),rep([.9+1.12*j for j in range(5)],3.95,.05,1.15,.03,"#a9a9a4","metall",T+.05),
 X(3.15,4.2,3.5,.72,.05,RO,"metall",T+.07),wort(2.2,4.42,.3,"CAFE","#f4f1ea",.03,T+.12,1.0),wort(4.2,4.42,.3,"BAR","#f4f1ea",.03,T+.12,.85),kreis(3.15,4.56,.34,.34,"#a08fb0",T+.13,"metall"),
 glas(.75,1.6,1.3,1.5,T,"#f1efe8",1,False),glas(2.35,1.6,1.55,1.5,T,"#f1efe8",1),glas(4.0,1.6,1.0,1.5,T,"#f1efe8",1,False),X(4.0,1.75,.72,1.15,T+.06,"#2a2526","metall"),X(4.0,2.55,.6,.26,T+.075,"#b32a35","metall"),X(4.0,2.1,.3,.28,T+.075,"#dcdcd8","metall"),
 X(5.75,.05,1.05,2.9,T+.03,"#23211f","holz"),X(5.18,.05,.1,2.95,T+.06,"#efe9da","holz"),X(6.3,.05,.1,2.95,T+.06,"#efe9da","holz"),mark(1.55,3.66,3.0,T,"#eceae4",1.5),mark(4.75,3.66,3.1,T,"#eceae4",1.5),
 # Pizza-Vorbau mit Ziegeldach
 X(8.95,0,5.1,3.6,T,PI,"putz"),[X(8.95,3.6+.17*j,5.1,.19,T+.25-.4*j,"#7d5a4c","ziegel") for j in range(4)],X(8.95,3.52,5.1,.1,T+.35,"#5a4a42","metall"),
 X(11.35,3.95,5.3,1.02,.08,RO,"metall",T+.12),wort(10.05,4.2,.52,"PIZZA","#f7f4ee",.04,T+.2,1.55),wort(12.9,4.2,.52,"KEBAP","#f7f4ee",.04,T+.2,1.65),kreis(11.4,4.46,.46,.46,"#b49ac0",T+.23,"metall"),kreis(9.05,4.46,.3,.38,"#dcb7b4",T+.215,"metall"),
 glas(7.75,1.5,1.45,1.55,T,"#e7dfd0",1),X(9.75,.05,1.25,3.0,T+.03,"#39434a","metall"),X(9.1,.05,.09,3.05,T+.07,"#efe9da","holz"),X(10.4,.05,.09,3.05,T+.07,"#efe9da","holz"),X(10.95,.05,1.0,3.0,T+.03,"#1f1d1c","holz"),X(6.72,1.5,.26,.5,T+.05,"#dcdad4","metall"),mark(9.2,3.5,4.4,T+.1,"#eceae4",1.5),
 # Obergeschosse
 fe(3.4,5.0,1.65,1.25,G_,.8),fe(7.45,4.95,1.55,1.3,G_,.75),fe(10.22,4.95,1.65,1.35,G_,1),fe(13.05,4.95,1.5,1.35,PI,.5),fe(16.1,4.95,.5,1.35,PI,0) if 0 else [],
 F(3.4,7.2,1.7,2.05),rahm(3.4,7.2,1.7,2.05,G_,.1,.06,None),fe(7.45,7.85,1.6,1.25,G_,.5),fe(10.22,7.8,1.7,1.35,G_,1),fe(13.05,7.8,1.6,1.3,PI),
 X(2.9,6.95,4.2,.2,1.25,PI,"putz"),X(2.9,7.15,4.2,.98,.05,"#26282c","metall",1.22),[X(x,7.1,.05,1.08,.03,"#e4e4e0","metall",1.27) for x in(.82,1.85,2.9,3.95,4.98)],X(2.9,8.13,4.25,.05,.06,"#a8a8a4","metall",1.22),X(.82,7.15,.04,.98,1.2,"#c9c9c4","metall"),X(4.98,7.15,.04,.98,1.2,"#c9c9c4","metall"),
 kreis(6.75,6.25,.46,.52,"#e4e2dc",.6,"metall"),kreis(2.75,12.35,.36,.4,"#c9654a",.75,"metall"),rohr(11.5,11.3,"#c9c9c6",5.0),rohr(.1,11.3,"#a9a9a6",5.1),
 X(L/2,11.3,L,.08,.3,DK,"holz"),X(L/2,11.38,L,.15,.5,"#5a5552","metall"),[gau(3.4,2.4),gau(8.7,2.4),gau(13.05,2.5)]]
vb=lambda L:[["C",0,0,L,3.7,PI,"putz"],glas(L*.27,1.5,L*.42,1.5,.02,"#efe9da",2,False),glas(L*.74,1.5,L*.4,1.5,.02,"#efe9da",2,False),X(L/2,3.2,L,.3,.25,"#7d5a4c","ziegel"),mark(L/2,3.2,L-.3,.05,"#eceae4",1.4)]
hs(1199254312,L,11.57,None,PI,"#565250","ziegel",0,el,gw=G_,fr="#f0eee9",so=PI,h0=4.6,oh=2.9,n=3,ax=5,w="zwei",ws=[1.5,1.3],shop="Pizza Kebap",nurfront=True,
 el2=[w2([-.06,1.0],3.64,vb(3.64)),w2([-.99,.12],2.95,[["C",0,0,2.95,3.7,PI,"putz"]]),w2([-.94,-.35],10.01,[["C",0,0,10,12,WE,"putz"],[fe(x,y,1.0,1.25,G_,z) for x in(2.6,7.4) for y,z in((5.0,.6),(7.85,1))],ort(10.0,10.4,4.7,13.2,11.6,.24,.2,DK)])])
# 309626236 Ortenaustr. 21: glatte Giebelwand mit vier kleinen Fenstern (so auf dem Foto)
W="#cfc9bc"; DK="#3d3734"; L=10.38
def kl(x,y,b,hh,z): return [F(x,y,b,hh,"eins"),X(x,y-.1,b+.16,.09,.12,"#b9b4aa"),X(x,y+hh-.2*(z<1)-hh*(z==1)*0,b,.2,.05,"#dcd8cd","metall")]+(rollo(x,y,b-.03,hh,"#bdb9ae",4,None) if z==1 else [])
el=[kl(4.0,1.65,.72,1.02,1),kl(4.08,4.95,.7,.92,0),kl(4.15,7.9,.7,.88,0),kl(4.25,10.85,.7,.85,0),X(.58,1.3,.6,.75,.04,"#f1f1ee","metall"),X(.5,1.75,.16,.16,.05,"#5a6f8a","metall"),X(.58,1.45,.42,.04,.05,"#8d8d8a","metall"),X(.58,1.58,.42,.04,.05,"#8d8d8a","metall"),
 ort(L,12.42,5.3,15.55,12.42,.2,.22,DK,"ziegel"),band((0,12.2),(5.3,15.33),.1,.14,"#e3ded2","holz"),band((5.3,15.33),(L,12.2),.1,.14,"#e3ded2","holz"),X(L/2,0,L,.3,.03,D(W,.86),"putz"),[X(x,12.0,.12,.35,.22,DK,"holz") for x in(.08,L-.08)]]
def lang(L,n): d=L/n; return [X(L/2,0,L,.9,.03,D(W,.86),"putz"),[[F(d*(j+.5),y,1.3,1.3),X(d*(j+.5),y-.12,1.46,.1,.13,"#b9b4aa")] for j in range(n) for y in(1.6,4.75,7.75,10.7)],X(L/2,12.2,L,.2,.22,DK,"metall")]
hs(309626236,L,12.42,None,W,"#4a413d","ziegel",0,el,gw="#b9b4aa",fr="#efeee9",h0=3.9,oh=3.0,n=3,ax=1,w="zwei",ws=[1.3,1.3],nurfront=True,el2=[w2([-1.,.09],28.73,lang(28.73,9)),w2([1.,-.09],23.52,lang(23.52,8))])
# 336688347 Ortenaustr. 8a: Neubau mit tuerkisem Glas, Staffelgeschoss
W="#bdbdbd"; AN="#3a4046"; GL="#a9cfcd"; o=22.73; RL="#b4b6b8"; WS="#eeeeec"
def fm(x,y,b,hh,z=0,g=0): return [F(x,y,b,hh,"eins"),X(x-b/2,y,.06,hh,.05,AN,"metall"),X(x+b/2,y,.06,hh,.05,AN,"metall"),X(x,y+hh-.03,b,.06,.05,AN,"metall"),X(x,y-.08,b+.1,.07,.1,AN,"metall")]+([X(x,y+hh*(1-z),b-.05,hh*z,.05,RL,"metall")] if z else [])+([X(x,y+.02,b-.08,1.0,.06,GL,"metall")] if g else [])
def gb8(x,y,w,t,ab=0): return [X(x,y-.22,w,.24,t,"#e9e9e7","putz",ab),X(x,y+.05,w+.04,1.05,.05,GL,"metall",ab+t),X(x,y+1.1,w+.06,.04,.07,"#dfe5e4","metall",ab+t)]
A,Bf,Cf=o+1.98,o+4.15,o+5.8; YR=((10.0,1.1,.0,.0),(7.1,1.1,.55,.95),(4.1,1.1,.5,.2),(1.2,1.1,1,1))
el=[[fm(A,y,1.3,hh,a) for y,hh,a,b in YR],[fm(Bf,y-.1,.55,1.3,b) for y,hh,a,b in YR],[fm(Cf,y-.1,.55,1.3,b) for y,hh,a,b in YR],
 [X(o+x,y+1.05,.22,.3,.2,WS,"metall") for y in(1.3,4.2,7.2,10.15) for x in(3.0,5.1)],
 # Treppenhaus im Ruecksprung
 [[fm(o+7.84,y,1.5,hh),X(o+7.84,y+.02,1.4,.95,.06,"#6fa3b8","metall"),X(o+7.55,y+.95,.06,hh-.95,.06,AN,"metall")] for y,hh in((8.4,2.35),(5.6,2.45),(2.95,2.25))],["D",o+7.84,1.45,2.45,"glas",AN],X(o+7.4,.05,.06,2.35,.06,AN,"metall"),X(o+7.84,2.45,1.6,.12,.5,AN,"metall"),
 # rechter Teil
 fm(o+10.5,8.8,1.5,2.3,0,1),fm(o+10.5,6.0,1.5,2.25,1),fm(o+10.5,2.95,1.5,2.2,0,1),fm(o+10.5,1.1,1.5,1.2,1),fm(o+13.5,9.75,.9,1.35),fm(o+13.5,6.8,.9,1.35),fm(o+13.5,3.85,.9,1.3),fm(o+13.5,1.0,.9,1.3,1),fm(o+16.9,8.8,.85,2.25,0,1),fm(o+16.9,5.9,.85,2.2,0,1),fm(o+16.9,2.95,.85,2.1),fm(o+16.9,1.1,.85,1.2,1),
 [X(o+x,y,.22,.3,.2,WS,"metall") for y in(2.2,5.1,8.0,10.85) for x in(9.4,12.4)],
 # Staffelgeschoss: helle Wand, Glasbruestung, Dachplatte, an den Knicken geteilt
 [[["C",o+a,11.65,b,3.25,"#d9d9d6","putz"],X(o+a+b/2,11.55,b,.12,.12,"#d3d3d0","metall"),X(o+a+b/2,11.67,b-.03,1.08,.04,GL,"metall",.06),X(o+a+b/2,12.75,b,.04,.08,"#e2e8e7","metall",.04),X(o+a+b/2,14.65,b,.2,.45,"#e8e8e5","metall"),X(o+a+b/2,14.85,b,.05,.5,"#77797a","metall")] for a,b in((0,6.97),(6.97,1.75),(8.72,9.99))],
 [fm(o+x,11.75,b,2.4) for x,b in((1.6,1.8),(5.0,2.2),(10.6,2.4),(15.4,2.4))],
 # linke Balkone im Ruecksprung
 [[gb8(1.75,y,4.3,2.7),F(1.6,y+.05,2.6,2.2),X(1.6,y+.05,.06,2.2,.05,AN,"metall")] for y in(2.75,5.65,8.6,11.65)],F(1.6,.1,2.6,2.1),X(1.6,.9,2.5,1.3,.05,RL,"metall"),X(3.8,0,.14,11.6,.12,WS,"metall"),rohr(o+18.55,11.6,"#9b9d9e")]
se_=[[[gb8(2.0,y,4.3,2.4),F(2.0,y+.05,2.8,2.2),X(2.0,y+.05,.06,2.2,.05,AN,"metall")] for y in(2.75,5.65,8.6,11.65)],F(2.0,.1,2.8,2.1),[fm(x,y,.9,1.35,z) for x in(6.6,9.6) for y,z in((1.1,1),(4.0,0),(6.9,.5),(9.85,0))],X(6,11.55,12.0,.12,.12,"#d3d3d0","metall"),X(6,14.65,12.0,.2,.4,"#e8e8e5","metall")]
hs(336688347,41.45,14.87,None,W,"#8d8f90","schiefer",0,el,gw=AN,fr=AN,so=None,h0=3.0,oh=2.95,n=4,ax=6,w="eins",ws=[1.3,1.3],nurfront=True,
 el2=[w2([.99,.13],12.06,se_),w2([-.99,-.13],12.45,se_)])
