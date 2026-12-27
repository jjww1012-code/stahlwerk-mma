from bau import *
WA="#d3b99f"; CR="#e4dcc9"; CD="#b9ae9a"; DK="#2a2e35"; WS="#f0ece2"; RO="#6d6a69"; TI="#8f5a4c"; ST="#8d8c88"
e=[]; A=e.append; X=lambda *a:A(["X",*a]); L=13.15; a,b=3.25,6.75
def fen(x,y,w,h,art="sprossen"):
    A(["F",x,y,w,h,art,"kein"]); [X(x+s*(w/2+.13),y-.05,.25,h+.05,.06,CR,"stein") for s in(-1,1)]; X(x,y+h,w+.52,.2,.07,CR,"stein"); X(x,y+h+.2,w+.62,.07,.14,WS,"stein"); X(x,y-.17,w+.66,.14,.18,CR,"stein"); X(x,y-.21,w+.5,.04,.09,CD,"stein")
    X(x,y+h-.2,w,.2,.05,CD,"holz")
for x in(1.95,8.9,11.6): fen(x,4.62,1.22,2.45); fen(x,9.12,1.22,2.05)
for x in(8.9,11.6): A(["F",x,1.9,1.0,1.2,"zwei","kein"]); X(x,1.78,1.3,.1,.14,CR,"stein"); X(x,3.1,1.3,.12,.07,CR,"stein")
for u,v in((0,a),(b,L)): X((u+v)/2,8.08,v-u,.09,.08,CD,"stein"); X((u+v)/2,8.17,v-u,.36,.04,CR,"putz"); X((u+v)/2,8.53,v-u,.1,.14,WS,"stein")
# Risalit: cremefarbenes gequadertes Erdgeschoss, Gesims, Eckstreifen, breites Fenster
m=(a+b)/2; w=b-a
A(["C",a,0,w,4.36,CR,"putz"]); [X(m,y,w,.035,.012,CD,"putz") for y in(.75,1.2,1.65,2.1,2.55,3.0,3.45)]
X(m,3.88,w,.07,.05,CD,"stein"); X(m,4.36,w+.1,.1,.1,CD,"stein"); X(m,4.46,w+.22,.14,.2,WS,"stein")
[X(m+s*(w/2-.17),4.6,.32,3.5,.05,CR,"putz") for s in(-1,1)]; [X(m+s*(w/2-.17),8.62,.32,2.7,.05,CR,"putz") for s in(-1,1)]
A(["F",m+.55,1.55,.95,2.0,"kreuz","kein"]); X(m+.55,1.42,1.2,.12,.16,CR,"stein"); X(m+.55,1.55,1.2,.28,.28,"#6c4a3a","holz"); X(m+.55,1.83,1.15,.42,.36,"#4d6340","putz")
A(["D",m-.75,1.0,2.35,"holz","#5a4a40"]); X(m-.75,2.4,1.3,.14,.12,CR,"stein")
fen(m,4.75,1.6,2.4,"kreuz"); X(m,8.08,w,.09,.08,CD,"stein"); X(m,8.17,w,.36,.04,CR,"putz"); X(m,8.53,w+.1,.1,.16,WS,"stein"); fen(m,9.12,1.6,2.05,"kreuz")
# Freitreppe mit Stahlgelaender, graue Muellboxen
for k in range(5): X(m-.55-.0,k*.2,2.5,.2,1.9-k*.32,"#a8a49b","stein")
[X(m-.55+s*1.22,1.0,.05,.95,1.7,"#8b8f92","metall") for s in(-1,1)]; A(["X",m-1.6,1.0,.035,.95,.035,"#8b8f92","metall",1.6,{"n":5,"dx":.16}])
X(1.35,0,2.6,1.15,.95,"#8b9092","metall"); X(1.35,1.15,2.7,.05,1.02,"#75797b","metall"); A(["X",.7,.05,.025,1.05,.02,"#6b6f71","metall",.95,{"n":3,"dx":.65}])
X(3.0,0,.55,1.05,.6,"#3d5fa0","metall",.98); X(3.0,1.05,.6,.07,.68,"#3a5690","metall",.95)
# Fallrohre, Traufe
X(.12,1.2,.12,10.3,.14,"#77787b","metall"); X(.12,0,.13,1.2,.15,"#74503f","metall"); X(6.95,.0,.12,11.5,.14,"#8b6f5c","metall")
for u,v in((0,a),(a,b),(b,L)): X((u+v)/2,11.42,v-u,.18,.12,CR,"putz"); X((u+v)/2,11.6,v-u,.16,.36,WS,"putz"); X((u+v)/2,11.76,v-u+.05,.18,.6,"#5d5a58","metall")
# zurueckgesetztes Dachgeschoss mit Fenstern
for u,v,q in((.2,a,-.4),(a,6.5,-1.25),(6.62,L-.2,-.4)):
    c=(u+v)/2; X(c,11.9,v-u,2.35,.05,"#dcc3a2","putz",q); X(c,14.25,v-u+.02,.16,.75,"#6b6866","metall",q)
    for x in((1.95,) if u<1 else (m,) if u<4 else (8.9,11.6)): X(x,12.35,1.0,1.55,.05,WS,"holz",q+.05); [X(x+s*.23,12.43,.38,1.38,.03,DK,"metall",q+.1) for s in(-1,1)]
speichern({"id":273830763,"a":"Friedhofstraße 26","col":WA,"roof":TI,"rt":"ziegel","st":1,"sv":0,"shop":None,"why":"a712e16d","f":{"glatt":False,"kante":[[631.0,376.7],[621.5,385.8]],"eck":[0,0,12.0,L,0,12.0],"st":CR,"fr":WS,"so":None,"la":None,"tu":"#5a4a40","h0":4.4,"h":3.9,"n":2,"ax":4,"w":"sprossen","ws":[1.22,2.4],"li":[],"el":e}})
