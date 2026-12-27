from bau import *
WA="#dcdbde"; TU="#a5a1ab"; SL="#4a4b53"; SC="#4d4a4b"; HO="#5c4a44"; EG="#8b8689"; GB="#b9c9cb"; DK="#26282c"
e=[]; A=e.append; X=lambda *a:A(["X",*a]); L=33.1
A(["C",0,0,L,3.1,EG,"putz"]); X(L/2,3.0,L,.2,.1,"#3d3b41","putz"); X(L/2,3.2,L,.06,.14,"#c9c6c6","putz")
def fenster(x,y): A(["F",x,y,1.45,1.2,"zwei","kein"]); X(x,y-.07,1.7,.07,.15,"#a89d98","stein"); X(x,y+1.2,1.6,.22,.05,"#c9c6c8","metall")
def balkon(x,y,b):
    A(["F",x+.55,y+.25,1.5,2.05,"zwei","kein"]); X(x,y+2.42,b,.12,.02,"#c4a890","putz"); X(x,y-.12,b,.16,1.3,"#cfcbca","putz")
    for k in range(4): X(x,y+.05+k*.245,b+.06,.225,.05,SL,"holz",1.27); [A(["X",x+s*(b/2),y+.05+k*.245,.05,.225,1.27,SL,"holz"]) for s in(-1,1)]
    X(x,y+1.13,b+.1,.06,.08,HO,"holz",1.26); A(["X",x-b/2+.1,y+.98,.05,.16,.05,HO,"metall",1.27,{"n":4,"dx":round((b-.2)/3,3)}])
for x in(2.9,16.1,30.2): fenster(x,4.7); fenster(x,7.4)
for x,b in((6.15,2.9),(12.4,3.3),(19.8,3.3),(26.0,2.9)): balkon(x,3.95,b); balkon(x,6.75,b)
# Treppentuerme mit Glasbausteinen
for x in(9.1,23.05):
    X(x,2.72,2.75,8.9,.75,TU,"putz"); X(x,11.6,2.9,.16,.95,"#3f3e42","metall")
    for y,h in((3.1,2.25),(5.65,2.45),(8.5,2.45)):
        X(x,y,2.1,h,.03,GB,"metall",.75); X(x,y-.05,2.2,.05,.09,"#77727c","metall",.75); A(["X",x-.95,y,.03,h,.02,"#e3ecec","metall",.78,{"n":11,"dx":.19}])
        for k in range(1,int(h/.4)): X(x,y+k*.4,2.1,.03,.02,"#e3ecec","metall",.78)
    X(x+1.0,2.66,1.2,.06,.9,"#6e6a72","putz"); A(rund(x+.2,2.64,.14,.05,"#e8e6e0",.35,"metall"))
# Erdgeschoss: Fenster, verglaster Eingang, graue Muellboxen
for x,b in((8.9,.55),(15.2,.85),(23.0,.55),(29.6,.85),(3.2,.85)): A(["F",x,1.75,b,1.05,"eins","kein"]); X(x,1.66,b+.2,.07,.12,"#8a7f7c","stein")
for x in(11.6,20.6): A(["D",x+.45,.95,2.25,"glas","#3a3c40"]); A(["S",x-.55,.15,.85,2.1]); X(x,2.25,2.0,.09,.1,"#3a3c40","metall")
X(15.4,.0,4.6,1.35,.7,"#8f8f92","metall"); X(15.4,1.35,4.7,.05,.78,"#c3c4c6","metall"); A(["X",13.9,.05,.05,1.25,.03,"#bfc0c2","metall",.7,{"n":3,"dx":1.5}])
# Mansarde aus dunklem Schiefer mit Dachloggien
X(L/2,8.95,L,.28,.55,"#34363d","holz"); X(L/2,9.23,L,.16,.7,"#5f646b","metall")
for a,b in((0,7.7),(10.5,21.65),(24.45,L)): A(["N",a,9.4,b-a,2.7,SC,"schiefer",.5])
for x,b in((6.1,2.9),(12.4,3.3),(19.8,3.3),(26.0,2.9)):
    X(x,9.45,b,2.4,.35,"#8d8b90","putz"); X(x,9.75,b-.9,1.95,.03,DK,"metall",.35); X(x,9.75,.08,1.95,.05,"#8a8580","metall",.35)
    for k in range(4): X(x,9.5+k*.24,b,.2,.05,"#c9c8cc","metall",.85)
    X(x,10.52,b+.05,.06,.08,HO,"holz",.85); X(x,11.85,b+.2,.12,.75,"#3f3e42","metall")
X(.12,.4,.12,8.6,.14,"#c5cbd0","metall"); X(L-.12,.4,.12,8.6,.14,"#c5cbd0","metall")
speichern({"id":273618907,"a":"Friedhofstraße 14","col":WA,"roof":SC,"rt":"schiefer","st":0,"sv":0,"shop":None,"why":"a4448dd0","f":{"eck":[0,0,12.1,33.1,0,12.1],"st":"#d3d0d2","fr":"#6b5a52","so":None,"la":None,"tu":"#3a3c40","h0":3.2,"h":2.8,"n":3,"ax":8,"w":"zwei","ws":[1.45,1.2],"li":[],"el":e}})
