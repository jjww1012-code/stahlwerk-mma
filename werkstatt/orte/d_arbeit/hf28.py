from bau import *
WA="#c6bcae"; DU="#a4958c"; ZI="#76838f"; ME="#8a96a0"; GL="#7d8b98"; WS="#ece8de"; DK="#2b3036"; TO="#dcdad2"
e=[]; A=e.append; X=lambda *a:A(["X",*a]); C=13.8
# gestreifter Putz
for y in(3.05,3.97,4.92): X(12.03,y,3.5,.46,.012,DU,"putz"); X(1.85,y,2.2,.46,.012,DU,"putz"); X(15.3,y,3.0,.46,.012,DU,"putz")
for a,b in((0,.75),(2.85,3.3),(5.3,5.9),(7.8,8.3),(10.2,10.75),(12.65,C),(C,16.8)): X((a+b)/2,0,b-a,2.55,.012,DU,"putz")
# Garagen mit Lueftungsloechern
for x in(1.8,4.3,6.85,9.25,11.7):
    A(["G",x,1.9,2.45]); X(x,.05,1.84,2.35,.03,TO,"metall"); X(x,2.42,2.0,.09,.06,"#6f655f","putz"); X(x+.97,0,.1,2.45,.03,"#8f827a","putz")
    for k in(-1,0,1): A(["X",x+.15+k*.16,1.82,.06,.08,.02,"#5e6266","metall",.03,{"n":2,"dx":.0}] if 0 else ["X",x+.15+k*.16,1.86,.05,.36,.015,"#6a6e71","metall",.03])
# drei franzoesische Fenster mit grauen Brüstungstafeln, Rollladenkasten
for x in(4.12,6.7,9.1):
    A(["F",x,2.92,2.15,2.25,"zwei","kein"]); X(x+.35,2.92,.12,2.25,.05,WS,"metall"); X(x,5.15,2.35,.17,.16,WS,"metall"); X(x,2.86,2.3,.08,.2,"#a9a39a","stein")
    A(["X",x-.72,2.98,.66,.78,.03,GL,"metall",.2,{"n":3,"dx":.72}]); X(x,3.84,2.3,.05,.06,ME,"metall",.19); X(x,2.94,2.3,.04,.05,ME,"metall",.19)
    A(["X",x-1.1,2.88,.05,1.0,.06,ME,"metall",.19,{"n":4,"dx":.733}])
A(["F",1.95,3.9,.9,1.4,"eins","kein"]); X(1.95,4.4,.86,.9,.05,"#cfcbc2","metall"); X(1.95,5.3,1.1,.13,.14,WS,"metall"); X(1.95,3.82,1.1,.08,.14,WS,"stein")
# grosser Balkon auf Schraegstreben, Tueröffnung mit Markise
A(["F",7.5,5.85,2.3,2.2,"zwei","kein"]); X(7.4,7.72,2.3,.32,.5,"#c9c3b6","metall"); A(["X",6.5,7.62,.2,.12,.52,"#b7b1a5","metall",{"n":9,"dx":.24}])
X(6.1,5.62,5.7,.16,2.0,"#48525c","metall"); X(6.1,5.78,5.7,.05,2.05,ME,"metall"); X(6.1,5.86,5.6,.95,.04,GL,"metall",1.94); X(6.1,6.9,5.75,.07,.09,"#a7b0b7","metall",1.93)
A(["X",3.28,5.8,.06,1.12,.06,"#a7b0b7","metall",1.96,{"n":6,"dx":1.13}])
for x in(3.27,8.93): X(x,5.86,.04,.95,1.95,GL,"metall"); X(x,6.9,.07,.07,1.98,"#a7b0b7","metall")
A(["K",3.7,5.62,.12,1.5,1.7,"#4b545d",{"n":3,"dx":2.35}]); X(6.4,6.95,2.6,.3,.25,"#5b7048","putz",1.6)
# Zinkmansarde mit drei Rundgauben
X(4.85,8.86,9.7,.22,.34,"#4f5862","metall"); A(["N",0,9.08,9.7,1.6,ZI,"metall",.28]); A(["X",.45,9.1,.035,.75,.27,"#8f9ba6","metall",.05,{"n":17,"dx":.56}])
for x in(1.7,5.2,7.0):
    X(x,9.2,1.36,1.15,.62,ZI,"metall"); A(["Y",x,10.35,[[round(.68*math.cos(math.pi*k/10),3),round(.62*math.sin(math.pi*k/10),3)] for k in range(11)],.7,"#8492a0","metall"])
    X(x,9.42,.92,.98,.03,DK,"metall",.62); X(x,9.42,.09,.98,.05,WS,"metall",.62); X(x,10.3,1.0,.07,.05,WS,"metall",.62); [X(x+s*.46,9.42,.08,.98,.05,WS,"metall",.62) for s in(-1,1)]; X(x,9.34,1.1,.08,.12,"#5c6670","metall",.62)
    A(["Y",x,10.37,[[round(.44*math.cos(math.pi*k/8),3),round(.38*math.sin(math.pi*k/8),3)] for k in range(9)],.02,DK,"metall",.7])
# Dachterrasse mit Glasbruestung
X(11.75,9.0,4.1,.12,.12,"#5a6068","metall"); X(15.3,9.0,3.0,.12,.12,"#5a6068","metall"); X(11.75,9.12,4.0,.72,.03,"#c8d6dd","metall",.05); X(15.3,9.12,2.9,.72,.03,"#c8d6dd","metall",.05); A(["X",9.85,9.12,.05,.78,.06,"#a7b0b7","metall",.04,{"n":6,"dx":1.38}])
# Eckloggia und Eckfenster ueber Eck mit Stahlstuetze
for x,b in((C-.27,.5),(C+.5,.9)):
    A(["F",x,5.95,b,2.1,"eins","kein"]); A(["F",x,3.82,b,1.38,"eins","kein"]); X(x,3.68,b+.16,.13,.2,"#5c6772","metall"); X(x,5.86,b+.1,.86,.05,GL,"metall",.22); X(x,6.72,b+.16,.06,.1,"#a7b0b7","metall",.22); X(x,5.76,b+.12,.1,.3,"#56606a","metall"); X(x,8.05,b+.1,.07,.05,"#8f857b","putz")
X(C-.07,3.7,.14,4.4,.14,"#7f8c98","metall",.02); X(C+.07,3.7,.14,4.4,.14,"#7f8c98","metall",.02)
A(["T",13.25,2.22,.55,.36,"28",None,"#e4ded3"])
# Seitenwand
X(16.35,6.9,.72,1.35,.03,DK,"metall"); X(16.35,8.25,.98,.1,.08,WS); X(16.35,6.8,.98,.1,.12,WS); [X(16.35+s*.42,6.9,.12,1.35,.06,WS) for s in(-1,1)]
A(["F",16.35,3.95,.85,1.35,"eins","kein"]); X(16.35,3.97,.86,1.33,.05,"#d9d3c7","metall"); X(16.35,5.3,1.02,.13,.14,WS,"metall"); X(16.35,3.86,1.0,.09,.12,WS); A(["D",15.4,.72,2.35,"holz","#4c4542"])
speichern({"id":273618952,"a":"Friedhofstraße 28","col":WA,"roof":ZI,"rt":None,"st":0,"sv":0,"shop":None,"why":"a712e16d","f":{"kante":[[643.8,361.9],[634.9,372.5],[642.35,379.0]],"eck":[0,0,10.7,23.7,0,10.7],"st":"#b9aea2","fr":WS,"so":None,"la":None,"tu":"#4c4542","h0":2.8,"h":3.0,"n":3,"ax":4,"w":"zwei","ws":[2.1,2.2],"li":[],"el":e}})
