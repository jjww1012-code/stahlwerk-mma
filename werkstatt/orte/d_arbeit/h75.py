from bau import *
WA="#d9a03c"; WS="#e9e7e2"; RO="#b8583f"; HO="#5e4236"; SO="#64707f"; DK="#2a2b2d"; GN="#7f8a84"
e=[]; A=e.append; X=lambda *a:A(["X",*a])
AX=[1.6,3.5,6.75,9.45,11.25,13.55,15.3]
X(8.5,0,17,.52,.05,SO,"putz")
def fe(E,x,y,b,h):   # Fenster mit breitem weissen Rahmen und Bank
    E.append(["F",x,y,b,h,"eins","kein","ohne"]); [E.append(["X",x+s*(b/2+.09),y,.18,h,.05,WS,"putz"]) for s in(-1,1)]; E.append(["X",x,y+h,b+.36,.14,.05,WS,"putz"]); E.append(["X",x,y-.14,b+.46,.14,.12,WS,"stein"]); E.append(["X",x,y+.02,b-.1,.24,.02,"#b9b6ae","metall"])
for x in AX: fe(e,x,4.3,.8,1.2); fe(e,x,1.52,.84,1.28)
X(12.4,2.72,.32,.34,.03,"#8a7f66","metall")
# Traufe: helles Kastengesims mit Sparrenkoepfen, Rinne, Fallrohre
X(8.5,5.72,17,.1,.3,"#d8d2c4","holz"); A(["X",.5,5.64,.12,.12,.42,"#8f8778","holz",{"n":19,"dx":.89}]); X(8.5,5.82,17.3,.1,.55,"#cfc8b8","holz"); X(8.5,5.92,17.4,.13,.68,GN,"metall")
for x in(.4,16.8): X(x,.4,.1,4.9,.12,"#a9b0b2","metall"); A(["Y",x,5.3,[[-.05,0],[.05,0],[.05,.05],[.05,.55],[-.05,.55]],.1,GN,"metall",.3]); X(x,5.2,.1,.12,.42,GN,"metall")
# vier Schleppgiebelgauben mit Ziegelhaube, im Dach zurueckgesetzt
for x in(2.4,6.05,9.7,13.35):
    X(x,6.75,1.12,1.5,2.0,HO,"holz",-2.85); X(x,6.9,.62,1.12,.02,"#9fb0b6","metall",-.85); X(x+.17,6.9,.05,1.12,.04,HO,"holz",-.85)
    for s in(-1,1): X(x+s*.36,6.86,.1,1.2,.05,"#8c6c59","holz",-.85)
    X(x,8.02,.82,.1,.06,"#8c6c59","holz",-.85); X(x,6.76,1.2,.09,.16,"#b9aea0","metall",-.85)
    A(["Y",x,8.1,[[-1.0,0],[-.94,-.1],[0,.5],[.94,-.1],[1.0,0],[0,.68]],2.7,RO,"ziegel",-3.1]); A(["Y",x,8.1,[[-.56,.1],[.56,.1],[0,.46]],1.9,HO,"holz",-2.8])
# Giebelseite: gelb, oben dunkler Balken und Freigespaerre-Konsole; Laube davor mit zwei Rundboegen
G=[["X",3.8,0,7.6,.52,.05,SO,"putz"],["X",3.8,5.55,7.6,.2,.12,HO,"holz"],["C",0,5.75,7.6,.25,"#dcdde2","putz"]]
for x in(2.0,5.2): fe(G,x,3.95,.72,1.2)
G+=[["Y",7.35,4.2,[[-.12,0],[.12,0],[.12,1.7],[-.9,1.7],[-.9,1.5],[-.45,1.1],[-.12,.55]],.35,"#4a3a34","holz"]]
B=[["X",3.05,3.12,6.3,.28,.4,"#a9afbb","holz"],["X",3.05,3.4,6.3,.08,.5,HO,"metall"],["X",3.05,0,6.1,.75,.12,"#c9c2b2","stein"]]
for x,b in((1.95,2.1),(4.6,2.3)): B+=[["S",x,.95,b,1.95,"bogen"],["X",x,.88,b+.1,.07,.16,"#b9b4a8","stein"]]
for x in(.62,3.25,5.9): B+=[["X",x,2.0,.42,.12,.08,"#e4ddcc","stein"]]
B+=[["X",3.05,1.55,5.6,.06,.1,"#b9b9b4","metall",.1],["X",.4,.9,.05,.65,.05,"#b9b9b4","metall",.12,{"n":28,"dx":.196}],["X",.6,2.98,.14,.14,.3,"#d6cdb8","holz",{"n":6,"dx":.98}]]
speichern({"id":264973841,"a":"Lichtentaler Straße 75","col":WA,"roof":RO,"rt":"ziegel","st":0,"sv":0,"shop":None,"why":"2a085e04","f":{"kante":[[441.2,526.8],[447.2,542.6]],"eck":[0,0,6.0,17.0,0,6.0],"st":WS,"fr":"#6a4a3c","so":None,"la":None,"tu":HO,"h0":3.6,"h":2.6,"n":1,"ax":7,"w":"eins","ws":[.8,1.2],"li":[],"el":e,"el2":[{"b":[-.35,-.94],"L":7.6,"el":G},{"b":[-.81,.59],"L":6.1,"el":B}]}})
