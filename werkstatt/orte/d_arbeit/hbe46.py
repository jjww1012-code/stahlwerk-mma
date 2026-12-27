from bau import *
e=[]; A=e.append; X=lambda *q:A(["X",*q]); WA="#e9e8e3"; WS="#f5f5f3"; SC="#cfcdc6"; SF="#8d8f8d"; GL="#3d4b56"; RO="#e3e3df"; ZI="#9a9c9b"; H=9.6; O=10.7; L=20.4
def glas(x,y,b,h,fl=(1,),ab=0):
    X(x,y,b,h,.03,GL,"metall",ab); s=sum(fl); u=x-b/2
    X(x,y,b,.08,.07,WS,"holz",ab); X(x,y+h-.08,b,.08,.07,WS,"holz",ab); X(x-b/2+.04,y,.08,h,.07,WS,"holz",ab); X(x+b/2-.04,y,.08,h,.07,WS,"holz",ab)
    for k in fl[:-1]: u+=b*k/s; X(u,y,.11,h,.07,WS,"holz",ab)
def balkon(a,b,y,v,h=1.15,n=4,seite=(1,1)):   # Platte und Bretterbruestung mit offenen Fugen
    c=(a+b)/2; w=b-a; X(c,y-.2,w,.2,v,WS,"putz"); X(c,y,w-.1,h-.05,.04,SF,"metall",v-.12); d=h/n
    for k in range(n): X(c,round(y+k*d+.03,2),w,round(d-.07,2),.06,WS,"holz",v-.06)
    X(c,y+h+.06,w,.05,.05,ZI,"metall",v-.06)
    for s,x in((seite[0],a),(seite[1],b)):
        if s:
            for k in range(n): X(x+(.03 if x==a else -.03),round(y+k*d+.03,2),.06,round(d-.07,2),v,WS,"holz")
# --- Suedwestseite zur Vincentistrasse (x ab O)
X(O+.95,4.72,1.55,.08,.14,WS,"stein"); glas(O+.95,4.8,1.45,1.2,(1.6,1)); X(O+.95,7.1,1.45,1.25,.05,RO,"metall"); A(["X",O+.95,7.1,1.45,.02,.065,ZI,"metall",0]); [X(O+.95,7.2+k*.16,1.45,.02,.065,ZI,"metall") for k in range(1,7)]; X(O+.95,7.02,1.55,.08,.14,WS,"stein"); X(O+.95,8.35,1.55,.12,.07,WS,"metall")
a,b=O+1.9,O+6.85; c=(a+b)/2
for y,yo in((4.05,6.55),(6.95,9.0)): X(c,y,b-a,yo-y,.02,SC,"putz")
glas(O+4.35,4.1,2.9,2.2,(1.2,1.6)); glas(O+6.3,4.1,.95,2.2); glas(O+4.2,7.0,2.6,1.85,(1,1.4)); glas(O+6.15,7.0,.95,1.85)
[X(O+6.1+k*.13,4.95,.02,1.25,.05,ZI,"metall",.07) for k in range(4)]
balkon(a-.3,b,4.05,1.5,1.1,4,(1,0)); balkon(a,b,6.95,1.5,1.1,4,(1,0)); X(O+5.4,6.35,2.6,.16,.3,WS,"metall",.05); X(c,8.95,b-a,.65,1.5,WA,"putz")
X(O+2.4,3.0,.9,.85,.05,"#4d504e","metall"); X(O+4.6,3.0,3.3,.85,.04,"#77797a","putz")
X(O+7.2,2.55,.7,7.05,1.5,WA,"putz"); X(O+7.62,2.8,.1,6.6,.12,ZI,"metall")
for y in(4.65,7.3): X(O+8.75,y-.08,1.75,.08,.15,WS,"stein"); glas(O+8.75,y,1.65,1.3,(1,1.1))
X(O+8.7,9.05,2.0,.1,.12,SC,"putz"); X(O+8.7,3.45,2.0,.05,.03,ZI,"putz"); X(O+4.85,2.55,9.7,.5,.05,"#d5d3cc","putz")
# Dachterrasse: Bretterbruestung, zurueckgesetztes weisses Dachgeschoss
def brett(a,b,v): c=(a+b)/2; X(c,9.6,b-a,.1,v+.1,ZI,"metall",-.1); [X(c,9.75+k*.28,b-a,.2,.05,WS,"holz",v-.08) for k in range(3)]; X(c,10.62,b-a,.05,.05,ZI,"metall",v-.08)
brett(O+0,O+7.6,1.5); brett(O+7.6,O+9.7,.05); 
T=12.3; P=O+6.4; X(P,T-.14,6.8,.14,.35,ZI,"metall"); X(O+1.45,T-.1,2.9,.1,.1,ZI,"metall"); X(5.35,T-.1,10.7,.1,.1,ZI,"metall")
X(O+1.45,9.65,2.9,2.4,.02,"#b9bab6","putz"); glas(O+1.45,9.7,1.9,1.9,(1,1)); X(O+4.95,9.65,3.4,2.0,.02,SC,"putz"); glas(O+4.95,9.7,2.9,1.75,(1,1)); X(O+4.95,11.5,3.9,.16,1.2,WS,"putz"); X(O+8.4,9.7,1.7,1.8,.05,RO,"metall"); [X(O+8.4,9.85+k*.2,1.7,.02,.065,ZI,"metall") for k in range(1,9)]
X(5.35,9.65,9.6,2.3,.02,"#b9bab6","putz"); glas(3.4,9.7,3.0,1.9,(1,1,1)); glas(8.0,9.7,2.4,1.9,(1,1))
for x,r in((O+1.0,.42),(O+2.3,.3),(O+6.6,.28)): X(x,9.7,.5,.5,.5,"#8a6a52","ziegel",.75); A(rund(x,10.55,r,.5,"#4d6b35",.75,"holz"))
# --- Nordwestseite: durchgehende Balkone mit weissen Bretterbruestungen
for y in(4.05,6.95): X(6.2,y,6.6,2.4,.02,SC,"putz"); glas(5.0,y+.05,2.8,2.15,(1,1)); glas(8.2,y+.05,1.7,2.15); balkon(2.9,9.5,y,1.4,1.1,4)
for y in(4.65,7.3): X(1.4,y-.08,1.5,.08,.15,WS,"stein"); glas(1.4,y,1.4,1.3,(1,1.4))
brett(0,O,.9); X(5.35,3.45,10.7,.05,.03,ZI,"putz")
speichern({"id":279407907,"a":"Bernhardstraße 46","col":WA,"roof":"#8f9190","rt":None,"st":0,"sv":0,"shop":None,"why":"693a5b5b","f":{"kante":[[642.9,-67.4],[636.0,-59.4],[643.4,-53.0]],"glatt":False,"eck":[0,2.55,12.3,L,2.55,12.3],"st":WS,"fr":WS,"so":None,"la":None,"tu":WS,"h0":6.9,"h":2.9,"n":1,"ax":4,"w":"zwei","ws":[1.5,1.3],"li":[],"el":e}})
