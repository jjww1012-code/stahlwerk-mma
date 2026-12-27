from bau import *
def werk(e):
    A=e.append; return A,(lambda *q:A(["X",*q]))
FR="#f1f0ea"; GL="#4b5862"
def fe(X,x,y,b,h,v=0,ko=.7,mi=True):   # Holzfenster mit Kaempfer und Mittelpfosten
    X(x,y,b,h,.02,GL,"glas",v)
    for s in(-1,1): X(x+s*(b/2-.04),y,.08,h,.07,FR,"holz",v)
    X(x,y,b,.09,.07,FR,"holz",v); X(x,y+h-.08,b,.08,.07,FR,"holz",v); X(x,y+h*ko,b,.09,.09,FR,"holz",v)
    if mi: X(x,y,.1,h*ko,.08,FR,"holz",v)
def rahmen(X,x,y,b,h,c,v=.1,dach=1,d2="#7d6a59"):   # Steinrahmen, Bank mit Konsolen, Verdachung
    for s in(-1,1): X(x+s*(b/2+.11),y,.22,h,v,c,"stein")
    X(x,y+h,b+.44,.2,v,c,"stein"); X(x,y-.16,b+.6,.16,v+.1,c,"stein")
    for s in(-1,1): X(x+s*(b/2+.08),y-.38,.16,.22,v,c,"stein")
    if dach: X(x,y+h+.38,b+.75,.09,v+.14,c,"stein"); X(x,y+h+.47,b+.9,.07,v+.22,d2,"stein")
def balu(A,x,y,b,h,c,v,n):   # Balustrade
    A(["X",x,y,b,.1,.2,c,"stein",v]); A(["X",x,y+h-.12,b,.12,.22,c,"stein",v]); dx=round((b-.16)/(n-1),4)
    A(["X",x-b/2+.08,y+.1,.07,h-.22,.09,c,"stein",v+.05,{"n":n,"dx":dx}]); A(["X",x-b/2+.08,y+.2,.12,h*.32,.13,c,"stein",v+.03,{"n":n,"dx":dx}])
# ---------- Fremersbergstr. 7 ----------
e=[]; A,X=werk(e); WA="#dcc5a2"; ST="#a28c76"; SD="#84705d"; L=23.8; H=12.2
W0=[(0,2.4),(2.4,3.8),(3.8,8.0),(8.0,10.3),(10.3,13.2),(13.2,19.2),(19.2,23.8)]
for a,b in W0:
    m,w=(a+b)/2,b-a; X(m,0,w,2.7,.05,"#b8a083","stein"); X(m,2.7,w,.16,.12,ST,"stein")
for a,b in W0[2:]:
    m,w=(a+b)/2,b-a
    X(m,7.15,w,.22,.1,ST,"stein"); X(m,7.37,w+.05,.07,.16,SD,"stein"); X(m,10.55,w,.2,.1,ST,"stein"); X(m,10.75,w+.05,.07,.15,SD,"stein")
    X(m,11.75,w,.22,.12,ST,"stein"); X(m,12.0,w+.3,.13,.42,"#cfc2ad","holz"); X(m,12.13,w+.4,.1,.5,"#6b6f70","metall")
A(["X",4.0,11.85,.14,.16,.3,"#cfc2ad","holz",0,{"n":45,"dx":.44}])
# Erker aus Sandstein: kannelierte Pilaster, breite Fenster, Balustrade, Zahnschnitt
def erker(a,b,ax,pf,n):
    m,w=(a+b)/2,b-a
    for y0,h in((3.35,2.5),(7.3,2.3)):
        for x in pf:
            X(x,y0,.34,h,.16,ST,"stein"); [X(x+q,y0+.3,.035,h-.7,.19,SD,"stein") for q in(-.09,0,.09)]; X(x,y0+h-.3,.42,.3,.22,"#b09a83","stein"); X(x,y0,.4,.22,.2,"#b09a83","stein")
        for x,fb in ax: fe(X,x,y0+.15 if y0<5 else 7.35,fb,2.1 if y0<5 else 1.95,.03,.78)
    X(m,5.85,w+.25,.42,.12,ST,"stein"); X(m,6.27,w+.45,.12,.24,"#b7a28b","stein"); X(m,6.39,w+.3,.22,.1,SD,"stein"); X(m,6.62,w+.45,.1,.24,"#b7a28b","stein")
    X(m,6.7,w,.62,.02,"#5f5145","stein"); balu(A,m,6.7,w-.2,.62,"#b09a83",.05,n)
    X(m,9.6,w+.25,.4,.12,ST,"stein"); X(m,10.0,w+.3,.1,.2,"#b7a28b","stein"); X(m,10.2,w+.9,.14,.55,"#cfc2ad","holz"); X(m,10.34,w+1.0,.1,.62,"#6b6f70","metall")
    A(["X",a-.05,10.08,.1,.12,.36,"#cfc2ad","holz",0,{"n":round((w+.1)/.22),"dx":.22}])
erker(0,2.4,((.62,.7),(1.78,.7)),(.05,1.2,2.35),11); erker(2.3,3.9,((3.12,1.15),),(2.42,3.8),9)
# Front neben dem Erker: Fensterachse mit Segmentgiebel und Pilastern
x=5.6
for y0,h in((3.6,2.35),(7.6,2.25)):
    fe(X,x,y0,.95,h-.1,0,.68)
    for s in(-1,1): X(x+s*.68,y0-.1,.28,h+.1,.14,ST,"stein"); X(x+s*.68,y0+h-.2,.36,.18,.2,"#b7a28b","stein"); X(x+s*.95,y0-.1,.16,h,.07,"#b8a083","stein")
    X(x,y0-.22,2.0,.14,.2,ST,"stein"); X(x,y0+h,2.1,.24,.16,ST,"stein"); X(x,y0+h+.24,2.3,.08,.26,"#b7a28b","stein")
A(bogenband(x,6.28,.86,1.08,.26,"#b7a28b",0,"stein",14,0,180)); A(["Y",x,6.28,[[round(.86*math.cos(math.pi*k/12),3),round(.86*math.sin(math.pi*k/12),3)] for k in range(13)],.08,"#cbb595","stein",0])
A(["Y",x,10.1,[[-1.15,0],[1.15,0],[0,.5]],.2,ST,"stein",0]); A(["Y",x,10.16,[[-.75,0],[.75,0],[0,.3]],.03,"#cbb595","stein",.2])
# Seite: Treppenhausfenster mit farbigem Rand, daneben Wohnfenster
for y in(6.3,9.75):
    x=12.0; h=1.95 if y<9 else 1.75; X(x,y,1.3,h,.02,"#3b3550","glas"); X(x,y+.28,.78,h-.56,.03,"#4a4b4c","glas")
    for q in(-.62,-.38,.38,.62): X(x+q,y,.06,h,.07,FR,"holz")
    for q in(0,.24,h*.5-.06,h*.5+.1,h-.3,h-.07): X(x-(0 if q in(0,.24,h-.3,h-.07) else 0),y+q,1.3 if q in(0,.24,h-.3,h-.07) else .02,.06,.065,FR,"holz")
    for q in(-.5,.5): X(x+q,y+h*.5-.04,.24,.06,.07,FR,"holz"); X(x+q,y+h*.5+.12,.24,.06,.07,FR,"holz")
    rahmen(X,x,y,1.32,h,ST,.09,y<9)
for x in(15.0,17.6,21.5):
    for y in(4.55,8.05):
        fe(X,x,y,1.1,1.95,0,.6); rahmen(X,x,y,1.12,1.95,ST,.09,1)
for x in(10.2,13.1,23.7): X(x,0,.1,12.0,.12,"#6f7071","metall")
speichern({"id":273378657,"a":"Fremersbergstraße 7","col":WA,"roof":"#5b5a5c","rt":"schiefer","st":1,"sv":4,"shop":None,"why":"670ed309","f":{"kante":[[-171.1,546.8],[-174.8,548.8],[-173.5,550.5],[-179.8,553.8],[-173.3,565.8]],"glatt":False,"eck":[0,0,H,L,0,H],"st":WA,"fr":FR,"so":ST,"la":None,"tu":SD,"h0":6.9,"h":3.4,"n":1,"ax":4,"w":"kreuz","ws":[1.1,1.95],"li":[],"el":e}})
# ---------- Fremersbergstr. 5 ----------
e=[]; A,X=werk(e); WA="#e7cba0"; ST="#dabd97"; SD="#b99d7b"; L=27.2; H=11.8
S=[(0,4.6),(4.6,5.7),(5.7,7.5),(7.5,8.5),(8.5,12.9),(12.9,15.2),(15.2,27.2)]
for a,b in S:
    m,w=(a+b)/2,b-a
    X(m,0,w,.9,.08,"#c9ad86","stein"); [X(m,1.35+.45*k,w,.03,.012,SD,"putz") for k in range(3)] if w>2 else None
    X(m,5.62,w,.14,.09,ST,"stein"); X(m,5.76,w+.05,.08,.16,"#c4a883","stein")
    X(m,11.35,w+.05,.12,.12,ST,"stein"); X(m,11.62,w+.5,.16,.5,"#d9c5a3","holz"); X(m,11.78,w+.6,.09,.58,"#7d8388","metall")
A(["X",.2,11.45,.16,.17,.34,"#c9b18c","holz",0,{"n":49,"dx":.55}])
def pavillon(a,b,xs):   # niedriger Eckpavillon: Pilaster, Dreiteilfenster, Balusterbruestung, Blechdach
    m,w=(a+b)/2,b-a
    X(m,5.9,w,3.6,.05,"#ebd2aa","putz"); X(m,9.05,w+.1,.14,.12,ST,"stein"); X(m,9.2,w+.1,.42,.09,"#e3c79e","stein"); X(m,9.62,w+.4,.12,.34,"#c4a883","stein"); X(m,9.74,w+.45,.06,.4,"#6c747b","metall")
    X(m,9.85,w,.95,.03,"#cbb898","putz"); A(["Y",m,10.75,[[-w/2-.25,0],[w/2+.25,0],[w/2,.62],[-w/2,.62]],.42,"#5f7084","metall",0]); 
    for k in range(int(w/.5)): X(a+.25+.5*k,10.76,.03,.6,.45,"#4c5c70","metall")
    for x in(a+.17,b-.17): X(x,5.9,.3,3.15,.13,ST,"stein"); X(x,8.8,.38,.2,.19,"#ead3ae","stein"); X(x,5.9,.36,.2,.17,"#ead3ae","stein")
    for x in xs:
        fe(X,x,6.95,1.15,2.0,.04,.7); X(x,6.85,1.35,.1,.2,ST,"stein"); balu(A,x,6.12,1.3,.7,"#e5cba4",.05,7)
        for s in(-1,1): X(x+s*.66,6.12,.12,2.9,.11,ST,"stein")
        fe(X,x,3.75,1.1,1.5,0,.62); rahmen(X,x,3.75,1.1,1.5,ST,.07,0)
pavillon(8.5,12.9,(9.75,11.65)); pavillon(12.9,15.2,(14.05,))
# Hauptwand der Seite: Giebelfenster unten, kleines Fenster mit Ziergitter oben, Quaderecken
for x in(17.7,20.6,23.5):
    fe(X,x,6.9,1.0,1.75,0,.66); rahmen(X,x,6.9,1.0,1.75,ST,.09,0); X(x,8.95,1.7,.1,.2,"#ead3ae","stein"); A(["Y",x,9.05,[[-.9,0],[.9,0],[0,.42]],.22,ST,"stein",0]); A(["Y",x,9.09,[[-.55,0],[.55,0],[0,.24]],.02,"#ecd6b0","stein",.22])
    X(x,10.1,.95,1.05,.02,GL,"glas"); [X(x+q,10.1,.07,1.05,.06,FR,"holz") for q in(-.44,.44)]; X(x,11.1,.95,.07,.06,FR,"holz"); X(x,9.98,1.15,.12,.13,ST,"stein")
    X(x,10.12,.95,.03,.03,"#e9e6dc","metall",.1); X(x,10.55,.95,.03,.03,"#e9e6dc","metall",.1); A(rund(x,10.34,.13,.02,"#e9e6dc",.1,"metall",12)); A(rund(x,10.34,.09,.01,GL,.12,"metall",12)); [X(x+q,10.14,.025,.42,.03,"#e9e6dc","metall",.1) for q in(-.4,-.25,.25,.4)]
    fe(X,x,3.75,1.0,1.4,0,.62); rahmen(X,x,3.75,1.0,1.4,ST,.07,0)
for k in range(9): X(15.42 if k%2 else 15.5,6.1+.58*k,.44 if k%2 else .6,.5,.05,"#ecd4ab","stein")
X(15.12,0,.1,11.6,.12,"#8b8a85","metall")
# Strassenseite (verdeckt, aus der Seite uebernommen)
for x in(1.15,3.45):
    fe(X,x,6.9,1.0,1.75,0,.66); rahmen(X,x,6.9,1.0,1.75,ST,.09,1); fe(X,x,3.75,1.0,1.4,0,.62); fe(X,x,10.0,.9,1.1,0,.6)
fe(X,6.6,6.9,1.1,2.0,0,.68); rahmen(X,6.6,6.9,1.1,2.0,ST,.09,1); fe(X,6.6,3.75,1.1,1.5,0,.62)
speichern({"id":273378624,"a":"Fremersbergstraße 5","col":WA,"roof":"#5f6468","rt":"schiefer","st":1,"sv":4,"shop":None,"why":"670ed309","f":{"kante":[[-149.6,532.9],[-163.2,539.4],[-156.7,552.3]],"glatt":False,"eck":[0,0,H,L,0,H],"st":WA,"fr":FR,"so":ST,"la":None,"tu":SD,"h0":5.6,"h":3.3,"n":1,"ax":4,"w":"kreuz","ws":[1.0,1.75],"li":[],"el":e}})
