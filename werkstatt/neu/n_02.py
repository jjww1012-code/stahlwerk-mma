from n_h import *
# 108317372 Tiefenauer Str. 7: blassgruener Giebel, braune Fensterrahmen, brauner Sockel
W="#c6cfb4"; BR="#6a4436"; SO="#8a6f6a"; RL="#b9b6b4"; DK="#4a3e38"; L=13.49; B=11.05
def g7(x,y,b,hh,z,art="zwei"): return fe(x,y,b,hh,BR,z,RL,BR,art,t=.06)
el=[sok(B-.02,1.35,SO),sok(2.4,1.35,SO,"putz",B+.02),g7(2.95,2.35,1.1,1.3,.35,"eins"),g7(8.1,2.35,2.6,1.3,.75),g7(2.9,5.05,1.05,1.2,.6,"eins"),g7(8.1,5.05,2.6,1.2,.45),X(7.45,5.1,1.1,.6,.03,"#b5813f","holz"),g7(4.75,8.0,1.0,1.05,.4,"eins"),g7(6.6,8.0,1.0,1.05,1,"eins"),
 X(8.6,.75,.8,.32,.07,"#2f2624","metall"),X(7.3,.75,.3,.2,.07,"#3a302e","metall"),X(.75,3.05,.24,.24,.05,"#5a4a42","metall"),X(1.75,3.5,.12,.12,.05,"#8d927e","metall"),
 giebl(0,6.9,5.6,10.5,B,7.0,DK,"#5f4c40",.26,.14),pf([(.3,6.6),(3.6,8.85),(5.6,9.95),(7.7,8.75),(B-.3,6.65)],"#5a463a",.16),band((B,7.0),(L,5.4),.24,.22,DK,"ziegel")]
r7=[sok(8.4,1.35,SO),g7(4.7,2.35,1.4,1.3,.85),g7(4.9,5.05,1.4,1.2,.85),X(7.4,0,1.9,2.6,1.2,"#cfcfc0","putz"),X(7.4,2.6,2.1,.12,1.35,"#6a5a50","metall"),X(6.42,1.3,.04,.7,.3,"#3f3a36","metall",.4),trauf(8.4,7.0,"#5f4c40","#8d8a84","#5a463a"),rohr(.2,6.7,"#cfcfca")]
hs(108317372,L,7.01,None,W,"#574b43","ziegel",0,el,gw=BR,fr=BR,so=SO,h0=3.7,oh=2.7,n=2,ax=3,w="zwei",ws=[1.4,1.25],nurfront=True,el2=[w2([-.74,-.68],8.4,r7),w2([.74,.68],10.01,seite(10.01,6.9,SO,1.35,[2.35,5.05],[2.2,5.0,7.8],1.2,1.25,BR,"#5f4c40","#8d8a84","#5a463a",.4,RL,t=.06))])
# 284368946 Badener Str. 20: weisser Putz mit roten Fensterrahmen, Giebel in dunklem Schiefer
W="#e9e4e6"; RT="#8a2f2a"; SL="#4a4543"; BL="#3f5262"; SO="#8b8d92"; RL="#bdbfbd"; L=8.19
def g20(x,y,b,hh,z): return [fe(x,y,b,hh,RT,z,RL,RT,t=.09),X(x,y+hh-.17,b-.06,.17,.1,"#f1f0ee","metall")]
el=[sok(L,1.25,SO),["C",0,6.2,L,4.2,SL,"schiefer"],["Y",0,0,[[0,6.2],[L,6.2],[L,6.75],[4.1,10.1],[0,6.7]],.05,SL,"schiefer"],X(L/2,6.14,L,.07,.1,"#35302f","metall"),
 g20(2.05,2.2,1.5,1.25,.95),g20(5.95,2.2,1.5,1.25,.95),g20(2.05,4.9,1.5,1.05,0),X(1.75,4.92,.8,.88,.012,"#cfc8bc","holz",.0),g20(5.95,4.9,1.5,1.05,1),
 glas(4.0,7.35,1.5,1.1,.06,"#efeeec",2,False),X(4.0,7.75,1.36,.68,.12,RL,"metall"),X(4.0,8.35,1.45,.14,.2,"#f1f0ee","metall"),X(4.0,7.25,1.7,.1,.2,"#dcdad8"),
 [X(x+.12*(1 if x<4 else -1),y,.24,.07,.08,RT,"metall") for x in(0,L) for y in(1.4,2.2,3.0,3.8,4.6,5.4)],X(7.0,.55,.6,.36,.07,"#2c2b2b","metall"),[X(6.85+.15*k,.55,.03,.36,.085,"#5a5a5c","metall") for k in range(3)],X(7.75,3.6,.12,.12,.06,"#c9c5c6","metall"),
 giebl(0,6.73,4.1,10.2,L,6.8,BL,"#2f3b46",.3,.12,"schiefer"),pf([(.12,6.05),(L-.12,6.1)],"#35302f")]
def s20(L): return [sok(L,1.25,SO),[g20(x,y,1.1,1.1,z) for x in(2.4,6.4,10.4) for y,z in((2.2,.9),(4.9,.3))],["C",0,6.2,L,.6,SL,"schiefer"],trauf(L,6.7,"#35302f","#b9bcc0"),rohr(L-.25,6.3,"#cfd1d3"),band((L-1.0,6.45),(L-.25,6.0),.1,.14,"#cfd1d3","metall")]
hs(284368946,L,6.73,None,W,"#3f4a55","schiefer",0,el,gw=RT,fr="#efeeec",so=SO,h0=3.6,oh=2.7,n=2,ax=2,w="zwei",ws=[1.5,1.2],nurfront=True,el2=[w2([.66,.75],12.98,s20(12.98)),w2([-.66,-.75],12.91,s20(12.91))])
# 271076042 Kartunger Str. 10: weisser Giebel, Freitreppe, weisse Pfettenkoepfe, grauer Sockel
W="#eceef0"; UM="#cfd2d4"; ST="#8a8d92"; RL="#c9cbcd"; WS="#f3f3f2"; SO="#c9c0b2"; DK="#4a4a4e"; L=10.09
def gk(x,y,b,hh,z,art="zwei"): return fe(x,y,b,hh,UM,z,RL,"#8d9094",art,t=.05,v=.03,n=6)
el=[X(L/2,0,L,1.5,.03,SO,"putz"),X(L/2,1.5,L,.06,.06,"#3f4144","metall"),gk(1.5,2.9,.95,1.4,1,"eins"),gk(7.7,2.95,1.9,1.4,1),gk(1.5,5.85,.95,1.25,0,"eins"),gk(3.4,5.9,.9,1.2,1,"eins"),gk(7.7,5.9,1.9,1.2,1),gk(3.6,8.4,.85,.9,0,"eins"),[X(3.3+.15*k,8.42,.05,.86,.05,"#8d9094","metall") for k in range(5)],gk(6.6,8.45,.85,.9,1,"eins"),
 # Eingang mit Vordach und Freitreppe
 X(3.6,1.62,1.05,2.35,.05,"#f3f4f5","metall"),X(3.4,2.0,.16,1.6,.07,"#2b2f34","metall"),X(3.98,2.75,.05,.4,.09,"#8d9094","metall"),X(4.42,1.62,.55,2.35,.04,"#7f8d92","metall"),X([3.05,4.72],1.6,.07,2.4,.08,"#dfe1e3","metall"),X(3.9,3.98,1.75,.07,.08,"#dfe1e3","metall"),X(3.5,4.35,3.7,.07,1.4,"#aab2b6","metall"),X(3.5,4.42,3.75,.04,1.45,"#e4e8ea","metall"),X([1.95,3.5,5.05],4.24,.06,.1,1.3,"#8d9094","metall"),X(5.0,3.98,.2,.16,.2,"#35383c","metall"),
 X(3.3,0,3.7,1.45,1.5,"#9a9c9f","putz"),X(3.3,1.45,3.8,.12,1.6,"#6a6d72"),[[X(3.3,1.45-.24*k-.24,3.6,.1,.34,"#6a6d72","stein",1.5+.32*k),X(3.3,0,3.5,1.45-.24*k-.24,.3,"#b9babc","putz",1.5+.32*k)] for k in range(5)],
 [[X(x,1.57,.05,.95,.05,"#d9dbdd","metall",1.5),X(x,2.5,.05,.05,1.5,"#d9dbdd","metall"),X(x,.55,.05,.95,.05,"#d9dbdd","metall",2.95),X(x,2.05,.05,.05,1.5,"#d9dbdd","metall")] for x in(1.5,5.1)],
 X(2.35,1.57,.4,.4,.5,"#6a5f58","putz",.3),X(2.35,1.97,.7,.9,.55,"#5f7a48","holz",.25),X(4.75,1.57,.36,.4,.4,"#6a5f58","putz",.75),X(4.75,1.97,.55,1.0,.45,"#7a8a58","holz",.7),nr(9.55,3.4,"10","#5a5d62",.25),
 band((0,7.83),(5.0,11.4),.16,.22,DK,"ziegel"),band((5.0,11.4),(L,7.8),.16,.22,DK,"ziegel"),band((0,7.67),(5.0,11.24),.26,.18,WS,"holz"),band((5.0,11.24),(L,7.64),.26,.18,WS,"holz"),pf([(.35,7.55),(3.8,9.95),(5.0,10.75),(6.2,9.95),(L-.35,7.5)],WS,.2)]
sk=lambda L:[X(L/2,0,L,1.5,.03,SO,"putz"),X(L/2,1.5,L,.06,.06,"#3f4144","metall"),[gk(x,y,1.2,1.3,z) for x in(1.8,7.0) for y,z in((2.9,.5),(5.85,0))],trauf(L,7.83,WS,"#8d9094",WS)]
bk=[X(4.4,4.75,3.0,.18,1.4,"#d9dbdd","putz"),X(4.4,4.95,3.0,1.0,.04,"#c4ccd2","metall",1.36),X([2.92,5.88],4.95,.04,1.0,1.36,"#c4ccd2","metall"),X(4.4,5.95,3.05,.05,.07,"#8d9094","metall",1.33),gk(4.4,4.98,1.5,2.1,0)]
hs(271076042,L,7.83,None,W,"#4c4a4d","ziegel",0,el,gw=UM,fr=WS,so=SO,h0=4.6,oh=2.9,n=2,ax=3,w="zwei",ws=[1.4,1.3],nurfront=True,el2=[w2([-.45,-.89],8.97,sk(8.97)+bk),w2([.45,.89],8.98,sk(8.98))])
# 108414326 Dr.-Wolman-Str. 13: weisse Plattenverkleidung mit Fugen, roter Ortgang, Halbrundfenster
W="#dfe3ea"; UM="#b9b4ae"; SO="#e0cdb8"; RT="#a8452f"; FU="#a9b0ba"; L=7.95
def gw_(x,y,b,hh): return [fe(x,y,b,hh,UM,0,None,"#c9c2b8","eins",t=.07),X(x,y+.02,b-.12,hh*.45,.012,"#e6e8ea","holz"),X(x,y+hh-.14,b,.14,.07,"#d2cfca","metall")]
FE=[(2.1,1.7,1.25,1.4),(5.75,1.7,1.25,1.4),(2.45,5.0,1.15,1.35),(5.4,5.0,1.15,1.35)]
def fugw(L,ya,yb,dx,oben=None):
    r=[]; n=int(L/dx)
    for k in range(1,n):
        x=k*L/n; yo=oben(x) if oben else yb; sp=sorted((y-.15,y+hh+.12) for a,y,b,hh in FE if abs(a-x)<b/2+.14); s=ya
        for a,b in sp+[(yo,yo)]:
            if a-s>.1: r.append(X(round(x,2),round(s,2),.05,round(min(a,yo)-s,2),.03,FU,"metall"))
            s=b
    return r
og=lambda x:min(6.95 if abs(x-3.95)<.9 else 7.6,(4.9+x*1.02 if x<3.9 else 4.9+(L-x)*1.0))
el=[X(L/2,-.7,L,1.3,.05,SO,"putz"),X(L/2,.6,L,.07,.09,"#c9ccd2","metall"),[gw_(*q) for q in FE],fugw(L,.67,5,.72,og),X(L/2,4.42,L,.06,.04,FU,"metall"),
 ["Y",0,0,[[2.7,7.95],[5.2,7.95],[3.9,9.2]],.12,"#b5664a","ziegel"],halb(3.95,7.1,1.1,.45,"#2f3944",.05),bogen(3.95,7.1,1.1,.45,UM,.1,.09),X(3.95,7.01,1.4,.09,.14,"#c9c2b8"),X([3.7,4.2],7.1,.05,.36,.08,"#e6e8ea","holz"),
 [band(a,b,.26,.22,RT,"ziegel") for a,b in(((0,5.2),(1.1,6.15)),((1.1,6.15),(3.0,8.15)),((3.0,8.15),(4.9,8.2)),((4.9,8.2),(6.85,6.2)),((6.85,6.2),(L,5.2)))],nr(.4,2.4,"13","#4a4f58",.28)]
s13_=lambda L:[X(L/2,-.7,L,1.3,.05,SO,"putz"),X(L/2,.6,L,.07,.09,"#c9ccd2","metall"),[X(.9*k,.67,.05,4.2,.03,FU,"metall") for k in range(1,int(L/.9)+1) if min(abs(.9*k-a) for a in(3.2,6.8,10.4))>.7],[gw_(a,1.7,1.1,1.35) for a in(3.2,6.8,10.4)],X(L/2,4.9,L,.14,.22,"#c9ccd2","holz"),X(L/2,5.04,L,.13,.3,RT,"metall"),rohr(.2,4.9,"#c9ccd2")]
hs(108414326,L,5.18,None,W,"#b5664a","ziegel",0,el,gw=UM,fr="#e9e9e6",so=SO,h0=3.7,oh=2.8,n=1,ax=2,w="eins",ws=[1.25,1.4],nurfront=True,el2=[w2([.9,-.43],12.78,s13_(12.78)),w2([-.9,.43],12.7,s13_(12.7))])
# 108414356 Dr.-Wolman-Str. 15: gelber Putz, gruene Klapplaeden, Giebel und Ecken in braunen Schindeln
W="#e6c587"; GR="#2f5a4c"; WS="#efeee8"; SH="#7d5646"; SH2="#5a3f3a"; L=11.86; o=1.35; B=8.75
def g15(x,y,b=1.3,hh=1.3): return [fe(o+x,y,b,hh,WS,0,sb=WS,t=.13),X(o+x,y+hh*.52,b-.04,.05,.035,WS,"holz"),laeden(o+x,y,b,hh,GR,.58,.13)]
def zeil(ya,yb,P,c,dy=.24,v=.075):
    r=[];y=ya
    while y<yb:
        a,b=P(y); r+=[X((a+b)/2,round(y,2),b-a,.03,v,c,"schiefer")] if b-a>.3 else []; y+=dy
    return r
Pk=lambda y:(o+max(0,(y-5.35)/1.09)+.1,o+B-max(0,(y-5.25)/1.09)-.1)
el=[X(o+B/2,-.2,B-.02,.8,.05,"#c9b490","putz"),g15(2.45,1.7),g15(6.2,1.7),g15(2.65,4.5,1.2,1.25),g15(6.05,4.5,1.2,1.25),
 ["Y",o,0,[[1.05,6.4],[7.7,6.4],[4.3,9.95]],.06,SH,"ziegel"],X(o+4.38,6.3,6.9,.1,.14,"#6a4a3c","holz"),zeil(6.62,9.6,Pk,D(SH,.8)),glas(o+4.3,7.75,.6,.65,.08,"#4a342c",1,False),
 X(o+.42,-.2,.82,5.2,.12,SH2,"schiefer"),X(o+B-.42,-.2,.82,5.2,.12,SH2,"schiefer"),[X([o+.42,o+B-.42],.2+.3*k,.82,.03,.135,"#43302c","schiefer") for k in range(16)],X([o+.42,o+B-.42],5.0,.9,.08,.18,"#6a4a3c","holz"),
 X(o+4.3,4.05,.35,.26,.05,"#f1f1ef","metall"),X(o+1.0,2.3,.2,.2,.05,"#3f6fae","metall"),
 band((o,5.3),(o+4.3,10.0),.18,.22,"#8d8f90","metall"),band((o+4.3,10.0),(o+B,5.2),.18,.22,"#8d8f90","metall"),
 # Windfang links im Ruecksprung
 F(.68,1.5,.85,1.3,"eins"),X([.2,1.16],1.45,.1,1.4,.05,SH2,"holz"),X(.68,2.85,1.3,.1,.12,SH2,"holz"),X(.68,3.7,1.33,.12,.2,"#7a5a4a","ziegel"),F(o+B+.85,1.6,.9,1.25),X(o+B+.88,3.1,1.7,.12,.2,"#7a5a4a","ziegel")]
hs(108414356,L,5.21,None,W,"#6a4c40","ziegel",0,el,gw=WS,fr=WS,so="#c9b490",la=GR,h0=3.6,oh=2.8,n=1,ax=3,w="zwei",ws=[1.3,1.3],nurfront=True,
 el2=[w2([.9,-.43],7.01,[X(3.5,-.2,7.0,.8,.05,"#c9b490","putz"),fe(3.5,1.5,1.2,1.2,WS,0,t=.12),laeden(3.5,1.5,1.2,1.2,GR,.5,.12),X(3.5,3.05,7.0,.14,.25,"#7a5a4a","metall")]),w2([-.9,.43],3.5,[X(1.75,-.2,3.5,.8,.05,"#c9b490","putz"),fe(1.75,1.5,1.1,1.25,WS,0,t=.12),laeden(1.75,1.5,1.1,1.25,GR,.45,.12),X(1.75,5.05,3.5,.14,.25,"#7a5a4a","metall")])])
