from bau import *
e=[]; A=e.append; X=lambda *q:A(["X",*q]); WS="#e6e8ea"; TO="#dfe3e6"; FU="#a9b0b6"; TR="#4e5560"; G1="#b3b5b5"; DT="#3a3f45"; L=6.1; H=2.9
# Sektionaltor weiss mit Kassetten, tief in der Laibung
X(2.95,-.7,4.9,2.95,.03,TO,"holz")
for k in range(1,5): X(2.95,round(-.05+.46*k,2),4.9,.03,.045,FU,"holz")
for y in(.0,.46,.92,1.38,1.84): A(["X",1.0,round(y+.1,2),.95,.24,.055,"#eef1f3","holz",0,{"n":4,"dx":1.3}]); A(["X",1.0,round(y+.14,2),.83,.16,.062,"#d3d9dd","holz",0,{"n":4,"dx":1.3}])
X(2.95,-.05,4.9,.06,.09,"#4a4f55","metall"); X(2.95,2.24,5.0,.05,.16,"#5b636c","metall"); X(5.42,-.7,.05,2.95,.16,"#5b636c","metall"); X(.48,-.7,.05,2.95,.16,"#5b636c","metall")
X(.22,-.7,.46,3.3,.16,WS,"putz"); X(5.78,-.7,.64,3.3,.16,WS,"putz"); X(L/2,2.28,L,.35,.16,WS,"putz")
# Rauputz: kleine Putzwarzen am rechten Pfeiler
for k in range(16): X(round(5.55+.1*((k*3)%5),2),round(.1+.135*k,2),.07,.03,.172,"#d6dade","putz")
# Trauf- und Ortgangbrett, Biberschwanz-Schieferreihen
X(L/2,2.6,L+.7,.32,.5,TR,"schiefer"); X(L/2,2.9,L+.9,.06,.6,"#6b7280","schiefer")
for r in range(2): A(["Y",.15+.17*(r%2),round(2.95+.13*r,2),[[-.17,.16],[-.17,.05],[-.1,-.02],[0,-.05],[.1,-.02],[.17,.05],[.17,.16]],round(.52-.16*r,2),("#767f8c","#6a7380")[r],"schiefer",0,{"n":18-r,"dx":.34}])
X(6.28,2.15,.16,.42,.3,"#23262a","metall")
# grauer Nebenbau rechts mit begruentem Flachdach und zweifluegeliger Stahltuer
Y=lambda x0,y0,b,h,v,c,m,ab=0:A(["Y",L,y0,[[round(x0-L,3),0],[round(x0-L+b,3),0],[round(x0-L+b,3),h],[round(x0-L,3),h]],v,c,m,ab])
Y(6.15,-.7,2.75,3.0,.4,"#a7a9a9","putz",0); Y(6.15,-.7,.45,3.0,.35,G1,"putz",.4); Y(8.42,-.7,.48,3.0,.35,G1,"putz",.4); Y(6.6,2.0,1.82,.3,.35,G1,"putz",.4)
Y(6.1,2.3,2.95,.12,.85,G1,"putz",0); Y(6.05,2.42,3.05,.05,.92,"#dfe1e2","metall",0)
Y(6.6,-.05,1.78,2.05,.05,DT,"metall",.4); Y(7.48,-.05,.02,2.05,.02,"#22262a","metall",.45); Y(6.6,1.92,1.78,.05,.08,"#2b2f34","metall",.4)
Y(7.56,.95,.05,.2,.03,"#c8cacb","metall",.45); Y(7.54,1.05,.14,.03,.07,"#d5d7d8","metall",.45)
for y in(.3,1.6): Y(8.33,y,.04,.22,.04,"#c8cacb","metall",.45)
Y(6.6,-.12,1.82,.09,.6,"#8f9192","stein",.1)
for k in range(9): A(["Y",L,2.47,[[round(.35+.27*k,2),0],[round(.72+.27*k,2),0],[round(.66+.27*k,2),.1],[round(.52+.27*k,2),.15],[round(.38+.27*k,2),.09]],.6,("#a8a453","#8f9a4a","#b8ac5e")[k%3],"holz",.1])
Y(6.35,2.45,2.45,.05,.7,"#6f7a3c","holz",.08)
# Gartentor daneben
Y(8.95,-.1,.5,1.35,.05,"#3c4248","metall",.6); Y(9.45,-.1,.07,1.4,.08,"#2f3439","metall",.58); Y(9.1,1.15,.18,.14,.02,"#eef0f0","metall",.66)
speichern({"id":263950776,"a":"Vincentistraße 40 (Garage)","col":WS,"roof":"#6b7480","rt":"schiefer","st":0,"sv":0,"shop":None,"why":"7146a97f","f":{"nurfront":True,"glatt":False,"eck":[0,0,H,L,0,H],"st":WS,"fr":TO,"so":None,"la":None,"tu":TO,"h0":2.9,"h":2.9,"n":0,"ax":1,"w":"eins","ws":[1,1],"li":[],"el":e}})
