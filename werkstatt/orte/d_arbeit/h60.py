from bau import *
WA="#e6e0d5"; ST="#b7ab98"; GR="#a3978a"; DK="#2e3033"; GI="#4b4c4d"; FR="#e9e4da"
e=[]; A=e.append; X=lambda *a:A(["X",*a])
def gelaender(x,y,b):
    A(["B",x,y,b-.1,"gitter"]); X(x,y,b,.07,.36,GI,"metall"); X(x,y+.62,b,.09,.09,GI,"metall",.27); X(x,y+.5,b,.04,.05,GI,"metall",.29)
    for s in(-1,1): X(x+s*(b/2-.03),y,.06,.7,.34,GI,"metall")
    X(x,y-.12,b-.4,.08,.14,"#cfc8bb")
for y in(5.28,9.1,12.92,16.6):
    for k in range(7 if y<16 else 5): x=10.45+2.7*k; A(["F",x,y+.02,1.2,2.12,"eins","kein"]); gelaender(x,y,1.75)
    if y>16: continue
    for x in(3.98,5.35): A(["F",x,y,.86,1.95,"eins","kein"])
    gelaender(4.67,y-.05,2.85); A(["F",1.0,y,.86,1.95,"eins","kein"]); gelaender(1.0,y-.05,1.45)
# halb geschlossene Rolllaeden wie im Foto
X(10.45,9.75,1.14,1.45,.03,"#d8d2c6","metall"); X(15.85,10.3,1.14,.9,.03,"#d8d2c6","metall"); X(3.98,6.0,.8,1.2,.03,"#d8d2c6","metall"); X(5.35,6.0,.8,1.2,.03,"#d8d2c6","metall")
# Treppenhaus: durchgehendes Glasband
for k in range(8): A(["F",8.12,5.02+k*1.42,1.3,1.36,"zwei","kein"])
X(8.12,4.92,1.6,.09,.12,"#cfc8bb"); X(7.4,5.0,.08,11.4,.08,FR,"metall"); X(8.84,5.0,.08,11.4,.08,FR,"metall")
# Fallrohr, Traufe
X(11.62,7.9,.2,11.6,.24,"#8e9396","metall"); X(11.62,7.75,.26,.22,.3,"#7d8386","metall"); [X(x,y,b,.14,.45,"#d6cfc2") for x,y,b in((4.65,16.25,9.3),(15.6,19.5,12.6),(25.95,17.3,8.2))]; [X(x,y,b,.18,.6,"#4a4b4d","metall") for x,y,b in((4.65,16.4,9.4),(15.6,19.65,12.8),(25.95,17.45,8.3))]
# auskragende weisse Wand ueber dem Laden, Schattenfuge, Granitsturz
X(19.65,3.98,20.7,.12,.3,DK,"metall"); X(19.65,4.1,20.7,.12,.16,WA,"putz")
A(["C",0,0,9.3,3.95,ST,"quader"]); A(["C",9.3,0,20.7,3.95,GR,"stein"]); X(19.65,3.48,20.7,.42,.06,GR,"stein"); X(4.65,3.84,9.3,.1,.1,"#cfc4b0")
# Ladenfront mit schwarzen Stahlpfosten
A(["S",17.0,.1,9.4,3.3]); A(["S",25.85,.1,7.7,3.3]); X(21.0,.02,17.7,.12,.12,DK,"metall"); X(21.0,3.36,17.7,.13,.14,DK,"metall"); X(21.0,2.52,17.7,.11,.1,DK,"metall")
for k in range(16): X(12.2+k*1.173,.1,.17,3.3,.2,DK,"metall")
for x in(17.4,19.75,24.4): A(["T",x,1.78,.72,.2,"PENNY",None,"#c9cdd0"])
# Eingang links mit Tafel der Oeffnungszeiten
A(["S",3.0,.1,2.3,3.2]); A(["D",5.1,1.9,2.55,"glas","#26282b"]); A(["S",7.4,.1,2.3,3.2]); X(5.1,2.6,1.95,.72,.08,DK,"metall"); X(5.1,3.3,7.0,.16,.14,DK,"metall")
for x in(1.82,4.17,6.06,6.24,8.57): X(x,.05,.16,3.3,.14,DK,"metall")
X(3.3,2.62,2.6,.55,.12,"#c8d6cf","metall"); A(["T",3.3,2.9,2.4,.26,"PENNY Markt",None,"#4c7a6a"])
X(10.42,.05,3.2,3.35,.1,"#8a8176","metall"); A(["T",10.35,2.45,2.4,.26,"Montag - Samstag",None,"#efece6"]); A(["T",10.35,1.98,2.7,.36,"7:30 bis 21 Uhr",None,"#f0b92e"])
X(.3,5.0,.16,.9,1.0,"#c3202c","metall",.2)
speichern({"id":263896309,"a":"Lichtentaler Straße 60","col":WA,"roof":"#5a5654","rt":None,"st":0,"sv":0,"shop":"PENNY","why":"d2748485","f":{"eck":[0,0,19.85,30,0,19.85],"st":"#dcd6ca","fr":FR,"so":None,"la":None,"tu":"#2e3033","h0":4.0,"h":3.85,"n":4,"ax":10,"w":"eins","ws":[1.2,2.1],"li":[],"el":e}})
