from bau import *
import math
e=[]; A=e.append; X=lambda *q:A(["X",*q]); PU="#c6b28c"; ME="#c4c6bc"; ST="#8f9a9e"; DK="#20262d"; WS="#dcdad2"; BL="#33465a"; L=6.8; H=5.7
kv=lambda x:max(.15,1.95*math.sqrt(max(0,1-((x-2.0)/(2.15 if x<2 else 6.2))**2)))
# --- Erdgeschoss: Putzpfeiler, Rollladen, Stahlstuetzen, Bretterwand mit Tuer
X(.25,0,.5,3.6,.1,PU,"putz"); X(.75,0,.45,3.6,.04,"#b59d78","putz"); X(1.75,0,1.6,3.6,.05,"#c9b994","metall"); [X(1.75,.12+k*.14,1.6,.03,.08,"#a3946f","metall") for k in range(25)]
X(2.8,0,.42,3.6,.16,BL,"metall"); X(4.72,0,3.4,3.6,.05,"#8f8464","holz"); X(4.72,2.55,3.4,.04,.07,"#6a6149","holz"); X(4.72,3.25,3.4,.35,.08,DK,"metall"); X(5.42,0,.12,3.6,.09,"#4a4236","holz"); X(3.08,0,.1,3.6,.1,"#4a4236","holz")
X(4.4,.05,1.2,2.6,.1,"#dcd3a2","holz"); X(4.5,.05,.9,2.2,.13,"#e6deb2","metall"); X(4.03,.05,.07,2.2,.14,"#7b8a8c","metall"); X(4.85,1.05,.12,.05,.2,DK,"metall")
for y,b,h,c in((1.75,.26,.2,"#e2c33a"),(1.35,.3,.35,"#5b5648"),(.85,.3,.35,"#5b5648")): X(4.45,y,b,h,.14,c,"holz")
# Graffiti als farbige Felder
for x,y,b,h,c in((1.4,1.25,.5,.35,"#b8473a"),(1.95,1.0,.6,.3,"#b8473a"),(1.55,.45,.7,.3,"#b8473a"),(2.2,1.7,.35,.25,"#b8473a")): A(["Y",x,y,[[-b/2,0],[-b/6,h*.8],[b/8,.05],[b/2,h],[b/2-.07,h],[b/8,.14],[-b/6,h],[-b/2,.1]],.02,c,"putz",.085])
A(["Y",5.95,1.2,[[-.42,0],[.42,0],[.42,.75],[.2,1.05],[-.2,1.05],[-.42,.75]],.02,"#7b4a6b","putz",.055]); X(5.9,1.35,.5,.5,.02,"#c0a043","putz",.075); X(6.05,1.95,.5,.18,.02,"#b03b35","putz",.075); A(["Y",3.5,.6,[[-.3,0],[.25,.2],[.3,1.2],[0,1.6],[-.3,1.1]],.02,"#5d6f78","putz",.055]); X(3.5,1.25,.35,.16,.02,"#e4e2da","putz",.08)
X(6.62,0,.36,3.7,.12,PU,"putz")
# --- geschwungenes Vordach und gebogene Lochblech-Glashuelle aus schmalen Streifen
n=20; d=L/n
for k in range(n):
    x=d*(k+.5); v=kv(x); X(x,3.62,d+.01,.78,v,WS if k%5 else "#cfcbbd","putz"); X(x,3.58,d+.01,.05,v-.04,"#a39a86","holz")
m=17; d=5.55/m
for k in range(m):
    x=.06+d*(k+.5); v=kv(x)-.18; w=max(.35,abs(kv(x+d)-kv(x-d))/2+.12); a=max(0,v-w)
    X(x,4.62,d+.01,3.0,v-a,"#a7a698","metall",round(a,3)); X(x,7.62,d+.01,4.5,v-a,ME,"metall",round(a,3))
    for y in(4.6,7.55,9.85,12.08): X(x,y,d+.01,.08,.09,ST,"metall",round(v-.03,3))
for x in(.25,.75,2.25,3.9): X(x,4.6,.08,7.5,.1,ST,"metall",round(kv(x)-.2,3))
# feines Maschenmuster
for x in(1.1,1.55,1.95,2.6,3.0,3.4,4.25,4.65,5.05): A(["X",x-.12,4.7,.012,7.35,.03,"#9b9d94","metall",round(kv(x)-.19,3),{"n":3,"dx":.12}])
X(5.68,4.5,.2,7.75,1.45,DK,"metall",.05); X(5.5,4.5,.06,7.7,.1,ST,"metall",round(kv(5.5)-.16,3))
# dahinter: alte Putzwand mit Gesims, darueber zurueckgesetztes Gitterfeld
X(3.4,H-.1,6.8,2.4,.4,PU,"putz",-.35); X(6.25,4.5,.95,2.0,.06,"#b7a27c","putz"); X(6.25,6.55,1.05,.2,.22,"#a8926c","stein"); X(6.25,7.55,1.05,.25,.3,"#a8926c","stein"); X(6.25,7.05,.4,.35,.14,"#a8926c","stein")
X(6.25,7.95,1.0,4.1,.06,ME,"metall",-.1); [X(6.25,y,1.0,.07,.08,ST,"metall",-.08) for y in(7.95,9.4,10.7,12.0)]; A(["X",5.85,7.95,.014,4.1,.03,"#9b9d94","metall",-.05,{"n":7,"dx":.13}]); A(["Y",6.25,7.95,[[-.5,0],[-.42,0],[.5,1.4],[.42,1.4]],.05,ST,"metall",-.06])
X(6.74,0,.12,8.0,.18,"#2b2a28","metall")
speichern({"id":263292801,"a":"Lichtentaler Straße (Glashalle neben 48)","col":PU,"roof":"#8a8c88","rt":None,"st":0,"sv":0,"shop":None,"why":"7124170d","f":{"kante":[[334.9,342.0],[332.2,335.8]],"nurfront":True,"glatt":False,"eck":[0,0,H,L,0,H],"st":PU,"fr":DK,"so":None,"la":None,"tu":DK,"h0":3.6,"h":2.1,"n":1,"ax":2,"w":"zwei","ws":[1.2,1.2],"li":[],"el":e}})
