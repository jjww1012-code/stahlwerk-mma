from bau import *
FE="#cbc4b8"; TA="#ab9f94"; WS="#eceae5"; BL="#2b2c2e"; ZN="#6f7779"; FA="#c9c4bb"; GR="#97948f"; RO="#c9c6c0"
e=[]; A=e.append; X=lambda *a:A(["X",*a]); K=6.1; E_=23.5
# Wandfelder: helle Putzfelder, taupefarbene Baender und Treppenhausstreifen
for a,b in((.0,K),(K,13.45),(15.85,E_)):
    for y0,y1 in((3.9,6.45),(6.75,9.3),(9.6,12.2)): X((a+b)/2,y0,b-a-.02,y1-y0,.03,FE,"putz")
R=((4.8,1.3,.0,.0,.0,.0,.12),(7.65,1.35,.5,.5,.12,.0,.5),(10.55,1.35,.92,.68,.12,.36,.62))
for y,h,r1,r2,r4,r5,r0 in R:
    for x,b,r,t in((3.3,1.9,r0,"zwei"),(8.4,2.05,r1,"zwei"),(11.7,1.4,r2,"eins"),(18.27,2.15,r4,"zwei"),(21.4,1.42,r5,"eins")):
        A(["F",x,y,b,h,t,"kein"]); X(x,y-.09,b+.2,.09,.16,"#9b9086","stein")
        if r: X(x,y+h-r,b-.04,r,.06,RO,"metall")
        if r>.4: A(["X",x,y+h-r+.1,b-.04,.015,.07,"#a5a29c","metall"])
for y in(4.27,7.1,9.92): A(["F",14.68,y,1.85,.88,"eins","kein"]); X(14.68,y-.1,2.0,.1,.16,"#9b9086","stein")
# Traufe mit Sparrenkoepfen
A(["X",.3,12.68,.13,.26,.55,"#cfc6b8","holz",{"n":34,"dx":.698}]); X(11.75,12.93,23.5,.07,.75,"#b3a898","holz"); X(11.75,13.0,23.5,.12,.85,"#8d9290","metall")
# Fallrohre
X(.12,3.9,.12,8.2,.14,"#9aa3a6","metall"); X(.12,12.05,.12,.12,.6,"#9aa3a6","metall"); X(18.7,0,.11,3.35,.12,"#8d9193","metall",.85)
# Vordaecher: Blechdach mit Falzen, helle Blende
for a,b,y in((0,13.35,3.2),(13.4,E_,2.66)):
    m,w=(a+b)/2,b-a; X(m,y,w,.27,1.0,FA,"metall"); X(m,y-.05,w-.1,.05,.95,"#5c5a57","metall"); X(m,y+.27,w,.07,1.08,"#565c5e","metall"); X(m,y+.34,w,.3,.6,ZN,"metall"); X(m,y+.64,w,.07,.2,"#565c5e","metall")
A(["X",.6,3.54,.04,.12,.98,"#8f979a","metall",{"n":18,"dx":.75}]); A(["X",13.9,3.0,.04,.12,.98,"#8f979a","metall",{"n":13,"dx":.78}])
# Barbershop: Glasfronten, schwarzes Schriftband, weisse Bank, Mosaiksockel
A(["C",0,0,13.35,3.2,"#8b8884","stein"]); A(["C",13.35,0,10.15,2.7,GR,"backstein"])
for x,b in((3.2,5.6),(7.25,2.2),(11.4,3.6)):
    A(["S",x,1.48,b,1.6]); X(x,.95,b+.05,.53,.12,BL,"metall"); X(x,.74,b+.1,.21,.2,WS,"stein"); X(x,.0,b+.05,.74,.06,"#b3b1ab","backstein"); X(x,2.8,b,.28,.04,"#77777a","metall"); X(x,3.06,b,.06,.1,"#a9a7a2","metall")
for x in(.42,1.0,3.9,6.05,8.33,9.58,13.22): X(x,.95,.07,2.15,.11,"#a9aaa8","metall")
for x,t,w in((1.2,"TRIMS",.9),(3.0,"SHAVES",1.1),(4.9,"HAIRSTYLES",1.5),(6.8,"TRIMS",.8),(7.85,"SHAVES",.9),(10.1,"SHAVES",.9),(11.45,"HAIRSTYLES",1.3),(12.75,"TRIMS",.7)): A(["T",x,1.2,w,.24,t,None,"#e6e5e0"])
A(["T",7.4,2.64,1.05,.2,"BARBERSHOP",None,"#d9d7d0"])
for x,y,r in((7.4,2.1,.5),(11.4,2.12,.58),(2.9,2.1,.45)): A(bogenband(x,y,r-.09,r,.02,"#b08a4a",.03,"metall",10,205,335)); A(bogenband(x,y,r-.09,r,.02,"#b08a4a",.03,"metall",8,130,200)); A(bogenband(x,y,r-.09,r,.02,"#b08a4a",.03,"metall",8,-20,50))
A(["D",9.05,.98,2.35,"glas","#2c2a29"]); X(9.0,0,1.35,.1,.45,"#a5a19b","stein"); X(8.5,.1,.1,2.3,.1,WS,"metall"); X(9.0,2.38,1.2,.08,.1,WS,"metall"); X(9.0,2.46,1.1,.6,.03,"#343a3d","metall"); X(9.05,1.5,.26,.5,.03,"#c9c4bd","metall",.02)
# Haustuer Nr. 1 im Mosaikfeld
A(["D",14.25,.92,2.0,"glas","#a9aa92"]); A(["D",15.2,.66,2.0,"glas","#9aa3a6"]); X(14.62,2.0,1.86,.09,.1,WS,"metall")
for x in(13.75,14.76,15.52): X(x,0,.09,2.05,.1,WS,"metall")
X(15.2,1.02,.66,.2,.05,WS,"metall"); X(15.2,.62,.66,.09,.05,WS,"metall"); X(15.78,1.2,.36,.3,.12,"#8f8d88","metall"); A(["T",15.76,1.98,.12,.17,"1",None,"#222222"])
# Second Hand Shop
A(["S",16.85,.42,1.45,2.2]); A(["D",18.15,1.05,2.6,"glas","#2b2b2c"]); A(["S",21.05,.42,4.1,2.2]); X(16.85,.2,1.55,.22,.16,"#d5d2cb","stein"); X(21.05,.2,4.2,.22,.16,"#d5d2cb","stein"); A(["T",20.0,.31,1.4,.16,"Second Hand",None,"#8a817b"])
for x in(16.05,17.58,18.9,23.12): X(x,.2,.09,2.45,.12,WS,"metall")
X(19.6,2.6,7.1,.06,.12,"#a9a7a2","metall")
speichern({"id":264973826,"a":"Bertholdstraße 1","col":TA,"roof":"#7d5a4c","rt":"ziegel","st":0,"sv":0,"shop":"Traditional Gent's Barbershop","why":"f472b358","f":{"kante":[[426.3,538.2],[423.17,532.6],[405.9,530.6]],"eck":[0,0,13.1,23.5,0,13.1],"st":"#9b9086","fr":WS,"so":None,"la":None,"tu":"#2c2a29","h0":3.9,"h":2.87,"n":3,"ax":5,"w":"zwei","ws":[2.0,1.35],"li":[],"el":e}})
