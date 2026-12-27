from o_hilf import *
from o_05h import *
# 283400829 Gartenstr. 6: weisser Rauputz, grauer Sockel, lachsfarbene Rollladenkaesten, rotes Ziegeldach
W="#eef0f2"; SO="#8f9197"; LA="#d6a596"; WS="#f3f3f1"; DK="#5a5350"; L=11.22; BR="#7a5650"
def fg(x,y,b,hh,store=0): return [F(x,y,b,hh),X(x,y+hh,b+.06,.28,.05,LA,"putz"),X([x-b/2-.05,x+b/2+.05],y,.1,hh,.05,WS,"putz"),X(x,y-.13,b+.34,.13,.18,WS)]+([X(x+s*b/4,y+.08+.17*k,b/2-.16,.07,.02,"#9fb8ae","holz",.01) for s in(-1,1) for k in range(int(hh/.17)-1)] if store else [])
def fgi(x,y,b,hh): # kleines Fenster mit Schmiedegitter
    r=[F(x,y,b,hh,"eins"),X([x-b/2-.09,x+b/2+.09],y-.14,.03,hh+.28,.03,"#2f2d2c","metall",.1),X(x,y-.14,b+.2,.03,.03,"#2f2d2c","metall",.1),X(x,y+hh+.11,b+.2,.03,.03,"#2f2d2c","metall",.1),X([x-b/6,x+b/6],y-.12,.025,hh+.24,.025,"#2f2d2c","metall",.1)]
    return r+[band((x-b/2-.08,y+hh*k),(x+b/2+.08,y+hh*k+s),.025,.13,"#2f2d2c","metall") for k,s in((-.08,.16),(.98,.12))]+[X([x-b/2-.02,x+b/2+.02],y,.06,hh,.04,"#d9dadb","putz"),kreis(x,y+hh/2,.13,.13,"#2f2d2c",.125,"metall")]
def kf(x,y=.5,b=.75): return [X(x,y,b,.38,.065,"#2f3338","metall"),X(x,y+.38,b+.1,.05,.09,WS),X([x-b/2,x+b/2],y,.04,.38,.08,WS,"holz")]
def rau(L,P,y0,y1,n=16): # Rauputz: flache Putzflecken neben den Fenstern
    import random; q=random.Random(7); r=[]
    while len(r)<n:
        x=q.uniform(.4,L-.4); y=q.uniform(y0,y1)
        if all(abs(x-a)>b for a,b in P): r.append(X(round(x,2),round(y,2),round(q.uniform(.35,.6),2),round(q.uniform(.12,.2),2),.02,D(W,.965),"putz"))
    return r
PF=[(2.1,1.4),(5.5,1.0),(9.2,1.4)]
el=[sok(L,1.12,SO),fg(2.1,2.0,1.35,1.05,1),fg(9.2,2.0,1.45,1.1,1),fg(2.1,4.75,1.35,1.05),fg(9.2,4.75,1.45,1.1),fgi(5.6,2.15,.62,.85),fgi(5.4,5.0,.62,.95),[kf(x) for x in(3.5,6.0,6.95,9.6)],
 rohr(10.95,7.0,"#5f5754"),X(L/2,6.9,L,.14,.22,"#6a5a50","holz"),X(L/2,7.04,L,.13,.32,"#5f5754","metall"),X(3.0,.3,.3,.2,.1,"#d9dadb","metall")]
def br(x,y,b,hh): return [F(x,y,b,hh,"eins"),X([x-b/2-.04,x+b/2+.04],y,.08,hh,.05,WS,"putz"),X(x,y-.12,b+.26,.12,.16,WS),rollo(x,y,b-.03,hh,BR,5,None)]
no1=lambda L:[sok(L,1.12,SO),br(2.4,2.0,.95,1.2),fg(2.4,4.65,.95,1.0),X(3.15,7.55,.8,1.05,.05,BR,"metall") if 0 else br(3.2,7.5,.75,1.0),rohr(4.35,6.7,"#d9dadb"),kf(1.6),X([2.9,3.7],.3,.7,.6,.3,"#cfd0d2","metall"),band((0,7.1),(4.72,10.4),.2,.22,"#5a4a42","holz"),band((0,6.95),(4.72,10.25),.1,.14,"#7a6052","holz")]
no2=lambda L:[sok(L,1.12,SO),br(.75,7.5,.8,1.05),kf(1.1),band((0,10.4),(4.81,7.0),.2,.22,"#5a4a42","holz"),band((0,10.25),(4.81,6.85),.1,.14,"#7a6052","holz")]
su=[sok(9.53,1.12,SO),fg(2.6,2.0,1.35,1.05,1),fg(6.9,2.0,1.35,1.05),fg(2.6,4.75,1.35,1.05),fg(6.9,4.75,1.35,1.05),br(4.0,7.5,.75,1.0),br(5.6,7.5,.75,1.0),band((0,7.0),(4.8,10.4),.2,.22,"#5a4a42","holz"),band((4.8,10.4),(9.53,7.1),.2,.22,"#5a4a42","holz")]
os_=[sok(11.52,1.12,SO),[fg(x,y,1.35,1.05) for x in(2.2,5.8,9.3) for y in(2.0,4.75)],X(5.76,6.9,11.52,.14,.22,"#6a5a50","holz"),X(5.76,7.04,11.52,.13,.32,"#5f5754","metall")]
hs(283400829,L,7.23,None,W,"#b5553c","ziegel",0,el,gw=WS,fr=WS,so=SO,h0=3.9,oh=2.75,n=2,ax=3,w="zwei",ws=[1.35,1.05],nurfront=True,el2=[w2([.37,-.93],4.72,no1(4.72)),w2([.35,-.94],4.81,no2(4.81)),w2([-.35,.94],9.53,su),w2([.94,.35],11.52,os_)])
# 283400805 Roemerstr. 11: gelbe Traufseite, dunkler Sockel, wenige Fenster
W="#d9c184"; SB="#5f5248"; SO="#3f3a38"; RB="#7d463d"; L=11.91; PI="#5a3a30"
def fr_(x,y,b,hh,z,art="zwei"): return [F(x,y,b,hh,art),X([x-b/2-.03,x+b/2+.03],y,.06,hh,.04,D(W,.78),"putz"),X(x,y+hh,b+.12,.06,.04,D(W,.78),"putz"),X(x,y-.1,b+.24,.1,.15,SB)]+(rollo(x,y+hh*(1-z),b-.03,hh*z,RB,5,None) if z else [])
TR=[X(L/2,6.55,L,.14,.22,"#6a5442","holz"),X(L/2,6.69,L,.14,.34,"#5a4a40","metall")]
el=[sok(L,.6,SO),fr_(1.35,4.05,1.6,1.22,.62),fr_(4.4,4.1,1.12,1.25,0,"eins"),fr_(.75,1.35,.62,1.0,0,"eins"),fr_(3.8,1.15,1.6,1.32,.82),rohr(11.1,6.6,PI,.0),X(5.1,.64,.05,2.0,.03,D(W,.86),"putz"),X(10.8,1.7,.18,.26,.08,"#c9b27c","metall"),X(10.8,1.4,.04,.3,.06,"#8d7a58","metall"),TR,pf([(.6+1.07*j,6.38) for j in range(11)],"#6a5442"),X(4.4,4.1,.05,1.25,.03,"#4a4440","holz")]
gi=lambda L,a,b,X_=[]:[sok(L,.6,SO),band((0,a),(L,b),.2,.22,"#5a4a40","ziegel"),band((0,a-.15),(L,b-.15),.1,.14,"#7a6250","holz")]+X_
ba=[sok(11.92,.6,SO),[fr_(x,y,1.5,1.25,z) for x in(2.2,6.0,9.7) for y,z in((1.15,.5),(4.05,.3))],X(5.96,6.55,11.92,.14,.22,"#6a5442","holz"),X(5.96,6.69,11.92,.14,.34,"#5a4a40","metall")]
hs(283400805,L,6.93,None,W,"#6b5e54","ziegel",0,el,gw=SB,fr="#ece8df",so=SO,h0=3.3,oh=2.9,n=2,ax=3,w="zwei",ws=[1.6,1.25],nurfront=True,el2=[w2([-.65,-.76],4.08,gi(4.08,6.8,9.15,[fr_(2.4,4.05,1.1,1.2,.5),fr_(2.4,1.2,1.1,1.2,.5)])),w2([-.65,-.76],4.07,gi(4.07,9.15,6.8,[fr_(1.7,4.05,1.1,1.2,0),fr_(1.7,1.2,1.1,1.2,.5)])),w2([-.76,.65],11.92,ba)])
# 832846801 Hinterhaus von Nr. 13: glatte altrosa Waende, dunkles Fensterchen, Gauben im Dach
W="#c9b0ab"; SO="#7d7a7c"; L=17.27
el=[X(.84,0,1.66,.75,.05,SO,"quader"),F(.85,1.55,.95,.85,"eins"),X(.85,1.55,.95,.85,.03,"#3a3536","metall") if 0 else rahm(.85,1.55,.95,.85,"#5a4a48",.05,.03,.1),X(.84,.75,1.66,.05,.08,"#9a9496"),X(.84,4.15,1.66,.12,.25,"#6a4a40","metall"),rohr(1.58,4.1,"#c4aaa5"),X(13.1,0,8.26,.75,.05,SO,"putz"),X(13.1,6.35,8.26,.14,.22,"#7a6055","holz"),X(13.1,6.49,8.26,.12,.3,"#5a4440","metall")]
S=12.64   # Hofseite: fensterlos bis auf Kleinigkeiten, wie auf dem Foto
ho=[X(S/2,0,S,.35,.04,D(W,.75),"putz"),X(7.1,2.4,.16,.24,.08,"#8a6a62","metall"),X(6.3,2.1,.16,.24,.08,"#8a6a62","metall"),X(6.7,1.0,.2,.3,.1,"#e2dcd8","metall"),band((0,9.1),(2.0,10.3),.18,.22,"#6a4a40","ziegel"),band((2.0,10.3),(S,4.1),.18,.22,"#6a4a40","ziegel"),band((2.0,10.15),(S,3.95),.08,.12,"#e2d6d2","putz"),X(7.9,0,.65,1.05,.6,"#3a3c40","metall"),X(8.7,0,.65,1.05,.6,"#45474b","metall"),X([7.9,8.7],1.05,.7,.07,.65,"#2c2e31","metall"),rohr(12.4,4.0,"#c4aaa5")]
hs(832846801,L,6.58,None,W,"#7d5444","ziegel",0,el,gw="#a48d88",fr="#5a4a48",h0=3.0,oh=2.6,n=1,ax=5,w="eins",ws=[.95,.85],nurfront=True,el2=[w2([.78,-.62],S,ho)])
