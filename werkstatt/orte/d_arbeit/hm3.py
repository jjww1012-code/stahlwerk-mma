from bau import *
WA="#efeeeb"; ST="#b8aea1"; SO="#c9c8c4"; FU="#8f8e8a"; LA="#7f8696"; LD="#5b6170"; WS="#f5f3ef"; DK="#2a2e30"; TI="#7a5a4d"
e=[]; A=e.append; X=lambda *a:A(["X",*a]); L=18.7
S=((0,4.75),(4.75,6.25),(6.25,12.35),(12.35,17.0),(17.0,L))
def fen(x,y,w=1.08,h=1.85,laden=1):
    A(["F",x,y,w,h,"kreuz","kein"]); [X(x+s*(w/2+.09),y-.02,.18,h+.04,.08,ST,"stein") for s in(-1,1)]; X(x,y+h,w+.36,.18,.09,ST,"stein"); X(x,y-.15,w+.44,.15,.17,ST,"stein")
    if laden:
        for s in(-1,1):
            c=x+s*(w/2+.45); X(c,y,.52,h,.05,LA,"holz",.03); X(c,y+h*.64,.36,h*.3,.02,LD,"holz",.08); X(c,y+h*.655,.32,h*.27,.02,LA,"holz",.09); X(c,y+.08,.36,h*.12,.02,LD,"holz",.08)
            for k in range(5): X(c,y+h*.27+k*.12,.34,.045,.015,LD,"holz",.08)
# Bossensockel, Abdeckplatte, Putz mit Ecklisene, Traufe
for u,v in S:
    c=(u+v)/2; b=v-u; X(c,0,b,.86,.1,SO,"stein"); [X(c,y,b,.03,.115,FU,"stein") for y in(.02,.23,.44,.65)]; X(c,.86,b,.16,.17,ST,"stein")
    if v<17.1: X(c,10.0,b,.14,.3,WS,"holz"); X(c,10.14,b,.14,.5,"#5d5148","metall")
for u,v in(S[0],S[2],S[3]): A(["X",u+.45,.06,.03,.17,.12,FU,"stein",0,{"n":int((v-u)/.75),"dx":.75}]); A(["X",u+.8,.27,.03,.17,.12,FU,"stein",0,{"n":int((v-u)/.75)-1,"dx":.75}]); A(["X",u+.45,.48,.03,.17,.12,FU,"stein",0,{"n":int((v-u)/.75),"dx":.75}])
X(11.95,1.02,.8,8.98,.07,WA,"putz"); X(.35,1.02,.7,8.98,.07,WA,"putz"); X(12.7,1.02,.7,8.98,.07,WA,"putz")
for x in(7.6,10.15): fen(x,1.5); fen(x,4.85)
fen(2.4,1.5); fen(2.4,4.85); fen(14.7,1.5); fen(14.7,4.85)
for x in(7.6,10.15,2.4,14.7): fen(x,8.0,.95,1.35,0)
# vergitterte Kellerfenster
for x in(10.15,2.4): X(x,.14,1.0,.62,.13,ST,"stein"); X(x,.2,.78,.48,.02,DK,"metall",.13); A(["X",x-.32,.2,.025,.48,.03,"#15171a","metall",.15,{"n":5,"dx":.16}]); X(x,.42,.78,.03,.04,"#15171a","metall",.15)
# Eingangsvorbau: Freitreppe, weisse Glastuer mit Oberlicht
m=17.85
for k in range(7): X(m,k*.19,1.25,.19,1.9-k*.26,"#8c7f74","stein")
X(m+.75,0,.25,1.5,1.9,ST,"stein"); X(m,1.33,1.5,3.0,.06,WS,"holz"); X(m,2.1,.82,1.35,.02,"#9fb4bd","metall",.06); X(m,3.62,1.15,.42,.02,"#9fb4bd","metall",.06)
[X(m+d,2.1,.05,1.35,.03,WS,"holz",.07) for d in(-.14,.14)]; [X(m,y,.82,.05,.03,WS,"holz",.07) for y in(2.5,2.95)]; A(["X",m-.3,3.62,.05,.42,.03,WS,"holz",.07,{"n":3,"dx":.3}]); X(m,1.42,.8,.5,.03,"#d9d8d2","holz",.06)
X(m,4.33,2.0,.14,.75,"#51483f","metall"); X(m,4.47,1.7,.12,.5,"#6b5d50","ziegel")
X(6.4,1.0,.11,9.0,.13,"#5a5048","metall")
A(["T",16.0,1.7,.01,.01,"",None,"#ffffff"]) if 0 else None
speichern({"id":315572870,"a":"Moltkestraße 3","col":WA,"roof":TI,"rt":"ziegel","st":6,"sv":0,"shop":None,"why":"d50e8797","f":{"kante":[[-624.3,246.4],[-628.3,248.8],[-628.3,251.1],[-633.6,254.3],[-631.2,258.4],[-632.6,259.2]],"glatt":False,"eck":[0,0,10.5,L,0,10.5],"st":ST,"fr":WS,"so":SO,"la":LA,"tu":WS,"h0":4.4,"h":3.2,"n":3,"ax":4,"w":"kreuz","ws":[1.08,1.85],"li":[],"el":e}})
