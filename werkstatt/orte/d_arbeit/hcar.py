from bau import *
BE="#b3ab93"; BD="#968e78"; BL="#c4bca5"; IN="#17181b"; GN="#5d6f4b"
e=[]; A=e.append; X=lambda *a:A(["X",*a]); L=16.12; S=5.95
# offener Beton-Carport: dunkle Tiefe, Pfeilerscheiben, schwerer Sturzbalken mit Schalungsfugen
X(L/2,0,L,3.05,.02,IN,"metall"); X(L/2,0,L,.05,.45,"#7b7770","stein")
for x,b in((.3,.45),(6.55,.42),(11.4,.42),(15.92,.4)): X(x,0,b,3.05,.55,BE,"stein"); X(x,0,b+.06,.12,.58,BD,"stein")
[X(x+.45,0,.5,3.05,.06,"#5f5a4e","stein",.02) for x in(6.55,11.4)]
X(L/2,2.98,L,1.32,.75,BE,"stein"); X(L/2,2.94,L,.05,.78,BD,"stein"); X(L/2,4.24,L+.1,.09,.82,BL,"stein")
A(["X",1.4,3.02,.025,1.2,.012,BD,"stein",.75,{"n":7,"dx":2.25}]); X(L/2,3.6,L,.02,.01,BD,"stein",.75)
for x,h in((1.1,.7),(1.8,.95),(2.5,.6),(3.1,.85),(3.8,.5),(4.6,.7),(9.6,.35)): X(x,4.22-h,.13,h,.008,"#77705f","stein",.752)
A(["X",10.9,3.75,.09,.09,.02,"#6d6656","metall",.75,{"n":2,"dx":-4.5}])
# geparkte Tiefe: Rueckwandlicht und Bodenschwelle
A(["X",3.4,.12,1.7,.12,.1,"#8b877e","stein",.05,{"n":3,"dx":5.1}])
# Stirnwand mit Kletterpflanze
X(L+S/2,0,S,4.3,.06,BE,"stein"); X(L+S/2,4.24,S+.1,.09,.14,BL,"stein"); A(["X",L+1.5,.05,.025,4.15,.01,BD,"stein",.06,{"n":3,"dx":1.5}]); X(L+S/2,2.98,S,.02,.01,BD,"stein",.06)
for x,y,b,h,v in((.9,0,1.0,2.1,.22),(1.7,0,1.3,3.1,.3),(2.7,0,1.2,3.6,.26),(3.6,0,1.3,2.7,.32),(4.5,0,1.1,3.2,.24),(5.3,0,.9,2.2,.3),(1.9,2.9,.7,.8,.2),(3.1,3.3,.6,.7,.18),(4.7,3.0,.6,.8,.16)): X(L+x,y,b,h,v,GN if int(x*10)%2 else "#6e7d55","putz",.06)
X(L+2.9,0,5.6,.4,.7,"#7e4638","putz",.06)
speichern({"id":835838963,"a":"Carport Lange Straße","col":BE,"roof":"#8d8878","rt":None,"st":0,"sv":0,"shop":None,"why":"88b85a49","f":{"kante":[[-11.2,-594.3],[-3.2,-580.3],[2.0,-583.2]],"nurfront":True,"eck":[0,0,4.3,L+S,0,4.3],"st":BD,"fr":BD,"so":None,"la":None,"tu":"#444444","h0":3.0,"h":3.0,"n":0,"ax":0,"w":"eins","ws":[1,1],"li":[],"el":e}})
