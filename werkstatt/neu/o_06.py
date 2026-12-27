from o_hilf import *
from o_05h import *
# 659069633 Hauptstr. 17: rosa Putz, weisse Putzrahmen, dunkle Fenster
W="#d9c9cb"; RA="#f0ecea"; AN="#2f3238"; DK="#3f2f2b"; SO="#8c7f72"; SB="#8f8684"; L=8.11
def fw(x,y,b,hh,z=0,rc="#5a3a32",art="zwei"): return [F(x,y,b,hh,art)]+rahm(x,y,b,hh,RA,.13,.04,None)+[X([x-b/2+.03,x+b/2-.03],y,.06,hh,.035,AN,"metall"),X(x,y+hh-.06,b,.06,.035,AN,"metall"),X(x,y,b,.06,.035,AN,"metall"),X(x,y-.13,b+.3,.1,.16,SB)]+([X(x,y,.07,hh,.035,AN,"metall")] if art=="zwei" and b>1 else [])+(rollo(x,y+hh*(1-z),b-.1,hh*z,rc,3,None) if z else [])
el=[sok(L,.85,SO),[X(x,.72,w,.1,.055,"#cfc3b6","putz") for x,w in((1.7,.3),(3.2,.2),(4.9,.25),(6.6,.4))],
 fw(2.15,1.85,1.55,1.28),fw(6.1,1.8,1.45,1.25),fw(2.25,4.6,1.5,1.2),fw(6.2,4.55,1.4,1.2),F(4.05,7.05,.85,.9,"eins"),rahm(4.05,7.05,.85,.9,RA,.12,.05,.1),rollo(4.05,7.05,.82,.9,"#5a332a",4,None),
 nr(7.55,3.35,"17","#f4f0ee",.42),X(7.45,1.7,.3,.2,.04,"#e6ecf2","metall"),X(7.45,1.78,.22,.03,.05,"#4a78b0","metall"),X(7.45,1.72,.22,.03,.05,"#4a78b0","metall"),
 ort(L,6.66,4.0,8.9,6.6,.24,.22,DK,"ziegel"),band((0,6.42),(4.0,8.66),.1,.14,"#5a3f36","holz"),band((4.0,8.66),(L,6.36),.1,.14,"#5a3f36","holz"),pf([(.12,6.2),(2.0,7.25),(6.05,7.25),(7.98,6.15)],"#4a352e")]
S=12.82   # Hofseite rechts mit Eingang und Vordach
ho=[sok(S,.85,SO),fw(1.55,1.85,1.0,1.3,.55,"#a08d86"),fw(1.55,4.55,1.0,1.3),fw(5.0,4.7,.6,1.05,0,"","eins"),fw(8.0,4.75,.6,.95,0,"","eins"),fw(8.0,2.0,.6,1.0,.4,"#a08d86","eins"),
 X(5.1,0,2.2,.18,1.3,"#b0a89e"),X(5.1,.18,1.9,.18,.95,"#b0a89e"),X(5.1,.36,1.6,.18,.6,"#b0a89e"),["D",5.1,1.1,2.65,"glas","#5a3c30"],X([4.48,5.72],.54,.12,2.12,.06,RA,"putz"),X(5.5,3.0,3.4,.1,1.3,"#d9c08a","metall"),X(5.5,3.1,3.4,.07,1.36,"#efe7d2","metall"),X([4.3,6.7],2.75,.06,.28,1.0,"#c9b48a","metall"),X(4.25,1.5,.3,.4,.12,"#e9e4de","metall"),
 ["C",9.4,.85,3.3,5.8,"#e4dad8","putz"],F(10.9,4.35,1.05,1.95,"eins"),X(10.9,4.35,1.05,.95,.08,"#7a3f33","holz"),X([10.36,11.44],4.35,.07,1.95,.08,"#6a3a30","holz"),fw(10.9,1.7,1.1,1.15,.5,"#c98f7a"),
 rohr(9.3,6.3,"#e4dfda"),X(S/2,6.28,S,.14,.22,DK,"holz"),X(S/2,6.42,S,.12,.3,"#8d7a70","metall"),pf([(.6+1.05*j,6.1) for j in range(12)],"#5a3f36")]
vb=lambda S,n:[sok(S,.85,SO),[fw(S*(j+.5)/n,y,1.1,1.2,z,"#a08d86") for j in range(n) for y,z in((1.85,.4),(4.6,0))],X(S/2,6.28,S,.14,.22,DK,"holz"),X(S/2,6.42,S,.12,.3,"#8d7a70","metall"),pf([(.5+1.0*j,6.1) for j in range(int(S))],"#5a3f36")]
hs(659069633,L,6.66,None,W,"#4c3b35","ziegel",0,el,gw=RA,fr=AN,h0=3.2,oh=2.75,n=2,ax=2,w="zwei",ws=[1.5,1.25],nurfront=True,el2=[w2([-.85,.53],S,ho),w2([.86,-.51],4.77,vb(4.77,1)),w2([.86,-.52],7.85,vb(7.85,2))])
# 659069557 Hauptstr. 19: cremefarben, Klinkersockel, Giebel in Schieferschindeln
W="#e8cfa4"; SL="#4b4f55"; SL2="#5a5e63"; RL="#cfd2d6"; KL="#a8573a"; DK="#6a6d70"; SB="#6b5648"; L=7.65
def fc(x,y,b,hh,z,rc=RL,sb=SB): return [F(x,y,b,hh),X([x-b/2-.03,x+b/2+.03],y,.06,hh,.04,sb,"holz"),X(x,y+hh,b+.12,.06,.04,sb,"holz"),X(x,y-.1,b+.22,.09,.15,sb)]+(rollo(x,y+hh*(1-z),b-.03,hh*z,rc,5,None) if z else [])
def schi(P,ya,yb,dy=.3):   # Schindelreihen im Giebel; P(y) gibt linke und rechte Kante, Fenster werden ausgespart
    r=[];y=ya
    while y<yb:
        a,b=P(y+.05); w=[(1.95,3.25),(4.3,5.5)] if 4.85<y+.03<6.2 else []
        s=a
        for p,q in w+[(b,b)]:
            if p-s>.15: r.append(X((s+p)/2,y,p-s,.035,.06,"#3a3d42","schiefer"))
            s=q
        y+=dy
    return r
Pk=lambda y:(max(0,(y-4.53)/(8.2-4.53)*3.6),L if y<6 else 3.6+(8.2-y)/2.2*4.05)
el=[X(L/2,0,L,.8,.06,KL,"backstein"),X(L/2,.8,L,.05,.08,"#8f4a33","backstein"),fc(2.25,1.75,1.65,1.45,.8),fc(5.75,1.75,1.35,1.3,.78),
 ["Y",0,0,[[0,4.4],[L,4.4],[L,5.95],[3.6,8.15],[0,4.5]],.04,SL,"schiefer"],["C",0,4.4,L,3.9,SL,"schiefer"],X(L/2,4.3,L,.12,.12,"#3a3d42","schiefer"),
 schi(Pk,4.7,7.9),glas(2.6,5.0,.95,1.0,.06,"#e9e9e6",1,False),rollo(2.6,5.28,.82,.7,"#eef0f2",3,None,.17) if 0 else X(2.6,5.3,.82,.68,.16,"#eef0f2","metall"),glas(4.9,5.0,.85,1.0,.06,"#e9e9e6",1,False),X(4.9,5.3,.72,.68,.16,"#d7dade","metall"),X([2.6,4.9],4.92,1.1,.08,.16,"#3a3d42","schiefer"),glas(3.75,7.05,.4,.55,.06,"#33363b",1,False),
 ort(L,4.53,3.6,8.2,6.0,.18,.22,"#8d8f92","schiefer"),band((0,4.3),(3.6,7.95),.14,.12,"#55595e","schiefer"),band((3.6,7.95),(L,5.75),.14,.12,"#5a4438","holz"),
 X(.2,1.15,.14,.2,.06,"#8a7050","metall"),X(7.2,1.6,.26,.24,.04,"#3f6fae","metall"),X(7.42,1.6,.12,.24,.04,"#e9ecef","metall"),X(7.45,2.9,.08,.35,.08,"#8a6a4a","metall")]
S=8.95   # Traufseite links: Eingang, Schieferband, Schleppgaube
li=[X(S/2,0,S,.8,.06,KL,"backstein"),["C",0,.8,S,3.8,W,"putz"],F(6.3,1.6,.75,1.1,"eins"),rahm(6.3,1.6,.75,1.1,SB,.07,.05,.12),["D",3.2,1.05,2.35,"glas","#4a342a"],X([2.6,3.8],0,.1,2.4,.08,SB,"holz"),X(3.2,2.4,1.3,.1,.08,SB,"holz"),X(3.2,0,1.5,.17,.7,"#a49c90"),F(1.2,1.5,.7,1.2,"eins"),rahm(1.2,1.5,.7,1.2,SB,.07,.05,.12),X(7.6,1.5,.16,.3,.1,"#d9d4c4","metall"),
 X(S/2,3.6,S,.55,.22,SL2,"schiefer"),[X(S/2,3.72+.15*k,S,.03,.24,"#3a3d42","schiefer") for k in range(3)],X(S/2,4.15,S,.12,.32,"#5a4a42","metall"),rohr(.2,3.6,"#5a4a42"),X(S/2,3.5,S,.1,.24,"#7a5a42","holz")]
re=[X(9.13/2,0,9.13,.8,.06,KL,"backstein"),[fc(x,1.75,1.1,1.25,z) for x,z in((1.8,.6),(4.6,1),(7.4,.4))],X(9.13/2,4.4,9.13,1.5,.05,SL,"schiefer"),[X(9.13/2,4.55+.3*k,9.13,.035,.07,"#3a3d42","schiefer") for k in range(5)],X(9.13/2,5.8,9.13,.12,.3,"#5a4a42","metall"),rohr(8.95,5.8,"#5a4a42")]
hs(659069557,L,4.53,None,W,"#7a4434","ziegel",0,el,gw=SB,fr="#e9e6e0",so=KL,h0=3.1,oh=2.5,n=1,ax=2,w="zwei",ws=[1.5,1.4],nurfront=True,el2=[w2([.85,-.53],S,li),w2([-.85,.53],9.13,re)])
# 832846803 Scheune hinter Nr. 9: orange, Ziegeldach, zwei Garagen
W="#dd9a62"; GT="#d5d2cf"; L=13.81
def tor(x,b,h,c=GT,n=8): return [["G",x,b,h],X(x,.02,b,h,.05,c,"metall"),[X(x,.02+h*(k+.98)/n,b-.04,.025,.065,D(c,.82),"metall") for k in range(n-1)],X([x-b/2-.05,x+b/2+.05],0,.1,h+.08,.09,"#e9dcc8","putz"),X(x,h+.02,b+.2,.1,.09,"#e9dcc8","putz"),X(x,.95,.12,.05,.11,"#55555a","metall")]
def flach(L): return [X(L/2,0,L,.35,.04,D(W,.75),"putz"),X(L/2,4.2,L,.1,.22,"#7a5a42","holz"),X(L/2,4.3,L,.12,.3,"#8d8580","metall")]
el=[flach(L),F(7.75,2.05,1.15,.85),rahm(7.75,2.05,1.15,.85,"#4a342a",.08,.06,.12),X(7.75,2.05,.06,.85,.05,"#4a342a","holz"),tor(10.1,2.4,2.9),X(12.75,0,2.1,3.95,.12,"#ecd2a0","putz"),X(12.75,3.95,2.15,.12,.22,"#8a4a30","ziegel"),X(12.75,.02,1.9,2.95,.16,GT,"metall"),[X(12.75,.37*k,1.86,.025,.175,D(GT,.82),"metall") for k in range(1,8)],X([11.77,13.74],0,.09,3.05,.19,"#e9dcc8","putz"),
 X(8.4,1.45,.9,.05,.22,"#c05a35","metall"),[X(x,.95,.04,.5,.2,"#c05a35","metall") for x in(8.0,8.8)],X(9.0,3.2,.14,.2,.12,"#e9e4de","metall"),rohr(6.0,4.2,"#c9a98a"),pf([(5.9+.95*j,4.05) for j in range(9)],"#6a4c38"),X(6.6,.35,.7,.5,.3,"#5f7a3c","holz"),X(9.0-.35,.2,.5,.4,.3,"#6b8542","holz")]
hs(832846803,L,4.49,None,W,"#5a4d47","ziegel",0,el,gw="#4a342a",fr="#efe9df",h0=4.0,oh=2.8,n=1,ax=5,w="zwei",ws=[1.1,.9],nurfront=True,el2=[w2([.8,-.61],10.67,[X(5.33,0,10.67,.35,.04,D(W,.75),"putz"),band((0,4.4),(5.2,9.2),.2,.2,"#5a4438","holz"),band((5.2,9.2),(10.67,4.4),.2,.2,"#5a4438","holz")]),w2([-.8,.61],10.63,[X(5.31,0,10.63,.35,.04,D(W,.75),"putz"),band((0,4.4),(5.4,9.2),.2,.2,"#5a4438","holz"),band((5.4,9.2),(10.63,4.4),.2,.2,"#5a4438","holz")]),w2([.6,.8],13.83,flach(13.83))])
# 832955093 Garagenhaus hinter Nr. 14: blaue Tore, Schiefermansarde, breites Ziegeldach
W="#ddd6c4"; SL="#45464b"; ZI="#6b5a4c"; BL="#7f98a6"; L=9.68
el=[["C",0,2.3,L,5.0,ZI,"ziegel"],["Y",0,0,[[2.0,2.75],[L,2.75],[L,5.15],[4.35,5.15]],.1,SL,"schiefer"],[X((2.2+.95*j*0+L)/2+.48*j,2.95+.42*j,L-2.2-.96*j,.035,.125,"#33343a","schiefer") for j in range(2)],[X((4.0+4.9)/2,3.8+.4*j,.7,.035,.125,"#33343a","schiefer") for j in range(0)],
 X(L/2,2.25,L,.38,.22,SL,"schiefer"),X(L/2,2.63,L,.12,.3,"#3a3b40","metall"),X(6.9,5.1,5.4,.14,.22,"#3a3b40","metall"),
 glas(5.6,3.45,1.3,1.18,.12,"#e9e9e6",1,False),X(5.6,3.75,1.16,.86,.22,"#eceef0","metall"),glas(7.1,3.45,1.35,1.18,.12,"#e9e9e6",1,False),X(7.1,3.75,1.2,.86,.22,"#eceef0","metall"),X([5.6,7.1],3.36,1.45,.09,.25,"#5f7f95","metall"),
 [[X(7.0,5.45+.3*k,5.2-.0*k,.05,.05,D(ZI,.8),"ziegel")] for k in range(0)],[X(x,3.0+.28*k,w,.04,.05,D(ZI,.8),"ziegel") for k,(x,w) in enumerate(((1.0,1.8),(1.35,2.1),(1.75,2.0),(2.2,1.8),(2.7,1.6)))],
 band((0,3.1),(6.8,7.1),.18,.2,SL,"schiefer"),band((6.8,7.1),(L,6.2),.18,.2,SL,"schiefer"),
 [[["G",x,2.4,1.95],X(x,.02,2.4,1.95,.05,BL,"metall"),[X(x+.3*j,.04,.03,1.9,.065,D(BL,.84),"metall") for j in(-3,-2,-1,0,1,2,3)],X([x-1.25,x+1.25],0,.1,2.02,.08,"#efeadd","putz"),X(x,1.97,2.6,.08,.08,"#efeadd","putz"),X(x,.95,.14,.05,.1,"#33363b","metall")] for x in(2.5,5.7)],
 ["D",8.5,.95,2.05,"glas","#4a3a32"],X([7.95,9.05],0,.09,2.1,.08,"#4a3a32","holz"),X(9.4,0,.12,2.2,.3,"#4a3a32","holz"),X(4.1,0,.4,.75,.4,"#3f4246","metall"),X(.75,.1,.9,2.1,.18,"#4f6b38","holz"),X(.45,1.5,.7,.8,.24,"#5d7a42","holz"),X(7.35,0,.35,1.7,.2,"#4f6b38","holz"),X(9.2,0,.6,.5,.55,"#8a6a52","putz"),X(9.2,.5,.8,.55,.5,"#6d8a3f","holz"),X(4.1,1.55,.16,.24,.12,"#33363b","metall")]
hs(832955093,L,6.31,None,W,"#5f5046","ziegel",0,el,gw="#4a3a32",fr="#efefec",h0=2.6,oh=2.6,n=2,ax=3,w="zwei",ws=[1.3,1.1],nurfront=True)
