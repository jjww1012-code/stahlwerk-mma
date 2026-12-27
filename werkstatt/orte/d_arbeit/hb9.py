from bau import *
import math
e=[]; A=e.append; X=lambda *q:A(["X",*q]); BR="#e2c79c"; FU="#a98f68"; PL="#cbbfa0"; DK="#2d2c29"; ZA="#4f3a2c"; S=[23.1,11.3]; L=34.4; H=3.2; O=15.0
def bretter(a,b,y0,y1,c,f,t=.17):   # Stuelpschalung: jede Reihe ein Brett mit Schattenfuge
    m=(a+b)/2; n=round((y1-y0)/t); d=(y1-y0)/n
    for k in range(n): X(m,round(y0+k*d+.02,3),b-a,round(d-.02,3),.045,c if k%4 else "#dcc093" if c==BR else c,"holz"); X(m,round(y0+k*d,3),b-a,.025,.02,f,"holz")
# --- Badehaus-Fluegel an der Bertholdstrasse
for a,b in((O,O+3.7),(O+3.82,O+6.65),(O+6.77,23.0),(23.2,29.0),(29.12,L)): bretter(a,b,1.2,2.55,BR,FU)
for x in(O+.06,O+3.76,O+6.71,29.06,L-.06): X(x,1.1,.14,2.05,.07,"#ead2a8","holz")
for a,b in((O,23.1),(23.1,L)): X((a+b)/2,0,b-a,1.14,.05,PL,"putz"); X((a+b)/2,1.12,b-a,.07,.1,"#d8c7a0","holz"); X((a+b)/2,2.55,b-a,.05,.1,"#ead2a8","holz"); X((a+b)/2,2.95,b-a,.25,.05,"#dcbf90","holz")
# Reihe kleiner Lamellenluken unter der Traufe
for a,n in((O+.5,11),(23.55,15)):
    A(["X",a,2.62,.5,.3,.02,DK,"metall",0,{"n":n,"dx":.72}]); A(["X",a+.36,2.6,.2,.36,.06,"#e6cc9f","holz",0,{"n":n,"dx":.72}])
    for y in(2.67,2.75,2.83): A(["X",a,y,.5,.03,.05,"#6b5c49","holz",0,{"n":n,"dx":.72}])
# Traufe mit Rinne, Fallrohr an der Knickstelle
for a,b in((O-.2,23.1),(23.1,L+.2)): X((a+b)/2,3.12,b-a,.09,.5,"#b99b70","holz"); X((a+b)/2,3.17,b-a,.12,.62,"#6e6250","metall"); A(["K",0,0,0,0,0,"#000000"]) if 0 else None
X(22.95,.3,.1,2.55,.14,"#d9bd90","metall"); A(["Y",22.95,2.85,[[-.05,0],[.05,0],[.05,.05],[-.18,.33],[-.28,.33]],.2,"#d9bd90","metall"])
# Schwimmer und Wellen als Reliefbild
W=lambda y,c,vor,ph:A(["Y",O+5.0,y,[[round(-1.6+3.2*k/24,3),round(.05*math.sin(k*1.05+ph),3)] for k in range(25)]+[[round(-1.6+3.2*k/24,3),round(.05*math.sin(k*1.05+ph)+.055,3)] for k in range(24,-1,-1)],vor,c,"holz",.045])
W(1.32,"#2f3b39",.02,0); W(1.4,"#79a596",.015,.4); W(1.5,"#2f3b39",.02,.8)
A(rund(O+5.35,1.7,.1,.025,DK,.045,"holz")); A(["Y",O+5.7,1.62,[[-.28,0],[.1,.02],[.24,-.03],[.24,.05],[.0,.24],[-.12,.26],[-.16,.2],[-.02,.12],[-.28,.09]],.025,DK,"holz",.045])
A(["T",24.0,1.78,.85,.2,"Zum Bad",None,"#3a342b"]); X(23.42,1.86,.16,.03,.02,"#3a342b","metall",.05); A(["Y",23.33,1.875,[[-.05,0],[.05,.06],[.05,-.06]],.02,"#3a342b","metall",.05])
# --- Bretterzaun links, dunkelbraun auf Betonsockel, Efeukrone
X(O/2,0,O,.85,.1,"#b9b09c","putz"); bretter(0,O-.05,.85,2.75,ZA,"#2c2019",.19); A(["X",.1,.85,.12,1.95,.09,"#3d2c21","holz",0,{"n":7,"dx":2.45}])
for k in range(10): A(["Y",.75+1.5*k,2.7,[[-.8,0],[.8,0],[.7,.22],[.35,.34],[.05,.24],[-.3,.38],[-.65,.2]],.55,"#6f8a35" if k%2 else "#5b7a2e","holz",-.15])
X(O/2,2.95,O,.27,.03,"#4b5f2a","holz")
speichern({"id":263896328,"a":"Bertholdstraße 9 (Bertholdbad, Eingangsflügel)","col":BR,"roof":"#b58545","rt":"ziegel","st":0,"sv":0,"shop":None,"why":"57b106f9","f":{"kante":[[150.3,523.6],[127.3,523.3],[117.1,528.2]],"glatt":False,"eck":[0,0,H,L,0,H],"st":BR,"fr":DK,"so":PL,"la":None,"tu":"#6e5a42","h0":3.1,"h":3,"n":0,"ax":4,"w":"eins","ws":[.5,.3],"li":[],"el":e}})
