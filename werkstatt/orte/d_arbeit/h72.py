from bau import *
WA="#b9a99f"; DK="#34383e"; FA="#b9b3a6"; BL="#4b5d7c"; WS="#dcd8d0"; ME="#8d8b87"
e=[]; A=e.append; X=lambda *a:A(["X",*a])
for y,h in((5.2,1.8),(8.9,1.82),(12.6,1.8),(16.2,1.75)):
    for x in(1.95,5.9,9.8):
        A(["F",x,y,1.95,h,"zwei","kein"]); X(x,y-.09,2.15,.09,.17,"#6e6864","metall"); X(x,y+h-.2,1.9,.2,.05,"#8b8580","metall"); X(x+1.02,y,.06,h,.03,"#c9bbb1","putz")
X(9.8,5.75,1.9,1.05,.06,"#a59f9a","metall"); X(9.8,17.2,1.9,.55,.06,"#8b8580","metall")
A(["X",9.8,5.85,1.9,.015,.07,"#8b8580","metall"]); [X(9.8,5.85+k*.16,1.9,.015,.07,"#8b8580","metall") for k in range(1,6)]
# glatte Attika
X(6.55,18.42,13.1,.18,.16,"#5e6064","metall"); X(6.55,18.3,13.1,.12,.06,"#a5968c","putz")
# gewoelbte dunkle Haube ueber dem Vordach (Stufen eines Viertelkreises)
for k in range(6): X(6.9,2.98+k*.17,12.2,.175,round(1.35*math.cos(math.asin(min(.98,(k+.3)/6))),2),DK if k<5 else "#4c5157","metall")
# Vordach: Betonblende, rechts blaues Feld, Unterseite Holz
X(4.85,2.42,9.7,.55,1.5,FA,"metall"); X(11.4,2.42,3.4,.55,1.5,BL,"metall"); X(6.55,2.34,13.1,.08,1.44,"#5a4c44","holz"); A(["X",2.4,2.42,.025,.55,1.51,"#989285","metall",{"n":4,"dx":2.4}])
A(["T",7.6,3.32,4.6,.5,"Berthold-Apotheke",None,"#cfd6d8"]); X(7.6,3.02,4.8,.06,1.42,"#6d7276","metall")
# Pfeiler mit Plakat, dunkler zurueckliegender Eingangsbereich
A(["C",0,0,13.1,2.36,"#4a4644","stein"]); X(1.55,0,3.1,2.34,1.0,"#3c4048","stein"); X(1.55,.5,2.8,1.72,.03,"#c9b7bb","metall",1.0); X(1.2,.62,1.2,.5,.02,"#3f5f96","metall",1.03); X(1.4,1.0,1.1,.35,.02,"#d9cc9a","metall",1.04); X(.9,1.5,.35,.3,.02,"#a8434a","metall",1.03); X(2.1,1.48,.35,.3,.02,"#a8434a","metall",1.03)
A(["S",5.0,.1,3.2,2.2]); A(["S",8.25,.72,2.7,1.6]); X(8.25,.55,2.85,.17,.16,ME,"metall"); X(8.25,.0,2.8,.55,.06,"#8c7d6d","putz")
A(["D",10.65,1.35,2.2,"glas","#5e5a56"]); A(["S",12.3,.4,1.2,1.9]); X(10.65,.05,1.2,.75,.06,"#7e7b77","metall")
for x in(3.3,6.72,9.72,11.5,12.98): X(x,.0,.16,2.34,.14,ME,"metall")
# Apotheken-A als Leuchtzeichen im Fenster, Plakat, Aushang
A(["Y",8.0,1.35,[[-.42,.0],[-.3,.12],[-.36,.3],[-.3,.62],[-.1,.84],[.16,.84],[.34,.66],[.36,.3],[.5,.1],[.3,-.04],[.18,.14],[.12,.34],[-.08,.34],[-.12,.12],[-.24,-.06]],.06,"#e0262f","licht",.1]); A(["Y",7.95,1.6,[[-.13,.24],[.13,.24],[.03,.1],[.03,-.06],[.1,-.12],[-.1,-.12],[-.03,-.06],[-.03,.1]],.03,"#f0d860","licht",.17])
X(8.2,.78,1.0,.55,.02,"#8d9a95","metall",.04); A(rund(10.65,1.6,.2,.03,"#e6e0dc",.1,"metall")); A(rund(10.65,1.6,.1,.02,"#c03038",.13,"metall")); X(10.65,1.0,.6,.4,.03,"#2a2c2f","metall",.08)
# Leuchten unter dem Vordach
A(["X",9.3,2.3,.22,.04,.22,"#fff1cf","licht",.6,{"n":4,"dx":1.0}])
# senkrechter Ausleger CAFE links, rundes Schild
X(.1,4.6,.1,.95,.95,"#c9c2b6","metall",.1); A(["X",.1,5.7,.1,.82,.95,"#33404c","metall",.1]); [X(.1,5.7+k*.95,.1,.82,.95,"#33404c","metall",.1) for k in(1,2,3)]; X(.1,3.75,.1,.75,.85,"#8e2f35","metall",.15)
speichern({"id":264973839,"a":"Lichtentaler Straße 72","col":WA,"roof":"#6f6c69","rt":None,"st":0,"sv":0,"shop":"Berthold-Apotheke","why":"2a085e04","f":{"eck":[0,0,18.6,13.1,0,18.6],"st":"#a5968c","fr":WS,"so":None,"la":None,"tu":"#5e5a56","h0":4.0,"h":3.67,"n":4,"ax":3,"w":"zwei","ws":[1.95,1.8],"li":[],"el":e}})
