from bau import *
WA="#efece4"; BR="#8d7d77"; LA="#ded6b8"; SO="#6b7482"; GR="#8f9092"; WS="#f4f3ee"; DK="#2d3034"
e=[]; A=e.append; X=lambda *a:A(["X",*a])
X(5.4,0,10.8,.88,.05,SO,"putz"); X(5.4,.88,10.8,.03,.07,"#8b919b","putz")
# zwei Fensterachsen mit gelblichen Lamellenfeldern
for y,h in((4.52,1.15),(7.2,1.15)):
    for x in(2.47,4.17):
        A(["F",x,y,1.38,h,"zwei","kein"]); X(x,y-.1,1.62,.1,.16,"#b7b0a4","stein"); X(x,y-.72,1.4,.62,.03,LA,"metall"); X(x,y+h,1.42,.45,.03,LA,"metall")
        for k in range(5): X(x,y-.66+k*.12,1.4,.025,.045,"#c4bb98","metall")
        for k in range(3): X(x,y+h+.08+k*.13,1.42,.025,.045,"#c4bb98","metall")
        X(x+.66,y,.09,h,.02,"#8b8a86","metall")
X(4.17,7.86,1.3,.49,.05,"#d8d1b6","metall"); X(2.47,8.12,1.3,.23,.05,"#e4e1d6","metall")
# Putzfuge zwischen den Geschossen, Gurt ueber dem Erdgeschoss, Kabel
X(5.4,6.22,10.8,.025,.015,"#cfccc3","putz"); X(5.4,3.5,10.4,.05,.05,"#c9b99a","putz")
# Erdgeschoss: schmale hohe Fenster mit Blumenbank
for x in(3.05,5.8,8.6):
    A(["F",x,1.2,.74,1.7,"eins","kein"]); X(x,1.12,.95,.08,.2,"#6a6d70","stein"); X(x,2.42,.7,.05,.03,WS,"metall"); X(x-.05,1.95,.3,.32,.02,"#e9e8e2","metall")
for x in(5.8,3.1): X(x,1.2,.8,.12,.2,"#9b7a55","holz"); X(x,1.3,.7,.14,.18,"#6f8a4d","putz")
A(["F",.75,2.72,.4,.42,"eins","kein"]); 
for x in(1.95,4.5,9.75): X(x,2.85,.2,.42,.16,"#a9a7a0","metall"); X(x,2.92,.14,.28,.02,"#d9d3bd","licht",.16)
A(["T",10.3,2.8,.3,.17,"77",None,"#8a8a88"])
# Attika braun, Fallrohr, Regenrohr-Schatten
X(5.4,8.86,10.8,.14,.1,"#a79a92","putz"); X(5.4,9.0,10.9,.1,.22,"#5a4a45","metall"); X(5.4,9.1,11.0,.46,.34,BR,"metall"); X(5.4,9.56,11.1,.06,.4,"#a3948c","metall")
X(1.25,2.05,.13,7.0,.16,GR,"metall"); X(1.25,1.95,.18,.16,.2,"#777a7c","metall"); X(1.0,3.4,.06,5.6,.08,GR,"metall")
# Dachterrasse mit Staketengelaender, Banner
X(5.4,10.52,10.8,.05,.06,"#8d8f8c","metall",.22); X(5.4,9.7,10.8,.04,.05,"#8d8f8c","metall",.22); A(["X",.05,9.62,.025,.9,.03,"#8d8f8c","metall",.23,{"n":72,"dx":.15}]); A(["X",.05,9.62,.05,.95,.06,"#7d7f7c","metall",.22,{"n":7,"dx":1.78}])
X(2.2,9.75,1.7,.72,.02,"#d9d5cf","metall",.28); X(2.2,10.25,1.7,.2,.01,"#c4674f","metall",.3); X(4.3,9.8,1.6,.66,.02,"#3b4568","metall",.28); X(5.6,9.8,.9,.66,.02,"#e8e6e0","metall",.28)
# Rueckspringendes Dachgeschoss mit brauner Blende
X(5.4,11.35,10.8,.55,.2,"#9b7f6c","holz"); X(5.4,11.9,10.9,.1,.28,"#6b6763","metall")
# Ausleger HONG
X(10.35,5.62,.05,.06,1.1,"#5a5552","metall"); X(10.35,4.62,.09,.95,.95,"#6e4a44","metall",.15); X(10.35,5.57,.09,.1,.8,"#6e4a44","metall",.22); X(10.4,4.75,.04,.68,.75,"#8a635b","metall",.25)
speichern({"id":264973842,"a":"Lichtentaler Straße 77","col":WA,"roof":"#8b8783","rt":None,"st":0,"sv":0,"shop":"HONG","why":"2a085e04","f":{"kante":[[447.2,542.6],[451.0,552.7]],"eck":[0,0,12.0,10.8,0,12.0],"st":"#b7b0a4","fr":WS,"so":None,"la":None,"tu":DK,"h0":3.5,"h":2.7,"n":2,"ax":2,"w":"zwei","ws":[1.4,1.15],"li":[],"el":e}})
