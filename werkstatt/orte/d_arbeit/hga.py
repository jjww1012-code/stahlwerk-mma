from bau import *
e=[]; A=e.append; X=lambda *q:A(["X",*q]); CR="#d8d2be"; GR="#2f5540"; GD="#24443a"; BT="#8a806c"; L=13.5; H=2.5
R=lambda x,*q:A(["X",x,*q,0,{"n":4,"dx":3.28}])
# Pfeiler tief vor den Toren, Sturzbalken darueber
X(.62,-.5,1.24,2.75,.62,CR,"putz")
A(["X",3.92,-.5,1.12,2.75,.62,CR,"putz",0,{"n":3,"dx":3.28}]); X(13.35,-.5,.3,2.75,.62,CR,"putz"); X(L/2,2.12,L,.5,.62,CR,"putz")
# gruene Schwingtore mit senkrechten Rippen, Griff und Schloss
R(2.3,-.5,2.16,2.65,.05,GR,"holz")
for k in range(9): R(1.42+k*.22,-.45,.035,2.55,.075,GD,"holz")
R(2.3,2.05,2.16,.07,.12,GD,"metall"); R(2.3,-.5,2.16,.06,.1,GD,"metall"); R(1.26,-.5,.08,2.6,.12,GD,"metall"); R(3.34,-.5,.08,2.6,.12,GD,"metall")
R(2.3,.62,.3,.05,.13,"#c9ccc8","metall"); R(2.3,1.0,.1,.1,.12,"#c9ccc8","metall")
# auskragende Dachplatte mit Betonkante, begruent
X(L/2,2.58,L+.7,.16,1.2,CR,"putz",-.3); X(L/2,2.74,L+.8,.12,1.32,BT,"stein",-.3)
for k in range(17): h=(.2,.32,.24,.36,.28)[k%5]; A(["Y",.2+k*.82,2.84,[[-.62,0],[.62,0],[.5,h*.7],[.2,h],[-.12,h*.75],[-.4,h*.95]],1.35,("#7fa03c","#93b04a","#6d8f35")[k%3],"holz",-.35])
A(["X",.45,1.65,.12,.16,.07,"#5a564c","metall",.62]); A(["X",.45,1.86,.16,.06,.1,"#ecebe4","metall",.62])
# Natursteinmauer mit Gelaender links, vor der Treppe
for r in range(4):
    for k in range(5): x0=-3.0+k*.6-(.3 if r%2 else 0); a=max(-3.0,x0); b=min(-.04,x0+.58); A(["Y",0,-.5+r*.42,[[a,0],[b,0],[b,.4],[a,.4]],.5,("#8f7462","#9c8270","#85695a")[(r+k)%3],"stein",.1])
A(["Y",0,1.18,[[-3.05,0],[0,0],[0,.1],[-3.05,.1]],.6,"#a8937f","stein",.05])
for y in(1.55,1.85): A(["Y",0,y,[[-3.0,0],[-.05,0],[-.05,.045],[-3.0,.045]],.05,"#b9bdbb","metall",.3])
for x in(-2.9,-1.5,-.15): A(["Y",0,1.25,[[x,0],[x+.05,0],[x+.05,.65],[x,.65]],.05,"#b9bdbb","metall",.3])
speichern({"id":264018747,"a":"Vincentistraße 11 (Garagenreihe)","col":CR,"roof":"#7f9c45","rt":None,"st":0,"sv":0,"shop":None,"why":"5c8a0b09","f":{"kante":[[637.1,-334.4],[625.3,-327.0]],"nurfront":True,"glatt":False,"eck":[0,0,H,L,0,H],"st":CR,"fr":GD,"so":None,"la":None,"tu":GR,"h0":2.5,"h":2.5,"n":0,"ax":4,"w":"eins","ws":[1,1],"li":[],"el":e}})

e=[]; A=e.append; WA="#d3e0ea"; SO="#8fa5b8"; BA="#b9ccd6"; FR="#f1f4f4"; GL="#2f3b52"; L=10.8; H=9.7
X(L/2,-.4,L,2.95,.05,SO,"putz"); X(L/2,2.53,L,.05,.07,"#7d92a4","putz")
def fen(x,y,b,h,fl=1,roll=0):
    X(x,y,b,h,.02,GL,"glas",.0); 
    for s in(-1,1): X(x+s*(b/2-.035),y,.07,h,.05,FR,"holz")
    X(x,y,b,.07,.05,FR,"holz"); X(x,y+h-.07,b,.07,.05,FR,"holz")
    if fl==2: X(x+b*.08,y,.12,h,.055,FR,"holz")
    if roll: X(x,y+.07,b-.08,h-.1,.045,"#a9bfce","holz"); [X(x,y+.07+.14*k,b-.08,.02,.055,"#8fa6b6","holz") for k in range(1,int(h/.14))]
    X(x,y+h,b+.08,.13,.07,"#dfe8ec","metall"); X(x,y-.09,b+.36,.09,.2,"#e9eef0","metall"); X(x,y-.12,b+.3,.03,.12,"#5b6670","metall")
for y in(3.15,5.75,8.3): fen(2.55,y,1.15,1.12)
# leicht vorgesetztes, graublaues Fensterband ueber alle Geschosse
X(6.85,2.55,2.4,7.1,.035,BA,"putz")
for x in(5.64,8.06): X(x,2.0,.05,7.6,.06,"#a4b8c4","putz")
for i,y in enumerate((3.0,5.6,8.2)): fen(6.85,y,2.3,1.2,2,i==0)
for y in(4.45,7.05): X(6.85,y,2.4,.05,.06,"#a4b8c4","metall")
fen(6.6,1.95,.95,.42)
X(10.55,-.2,.1,9.8,.12,"#aebcc6","metall"); X(L/2,9.45,L+.3,.25,.35,"#eef2f3","holz"); X(L/2,9.62,L+.5,.12,.55,"#8b9298","metall")
speichern({"id":264018757,"a":"Vincentistraße 11","col":WA,"roof":"#6f6a66","rt":"ziegel","st":0,"sv":0,"shop":None,"why":"1345a2cd","f":{"kante":[[646.8,-332.5],[639.4,-324.8]],"glatt":False,"eck":[0,0,H,L,0,H],"st":WA,"fr":FR,"so":SO,"la":None,"tu":"#6e7f8c","h0":2.6,"h":2.6,"n":3,"ax":2,"w":"zwei","ws":[1.4,1.2],"li":[],"el":e}})
