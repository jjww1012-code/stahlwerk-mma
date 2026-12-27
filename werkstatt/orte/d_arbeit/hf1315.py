from bau import *
def werk(e):
    A=e.append; return A,(lambda *q:A(["X",*q]))
SS="#8a5648"; SD="#6d4238"; SH="#a06a59"; BK="#c07a52"; GE="#e6c176"; DR="#3a302c"; GL="#5d6650"; SL="#4d5a6b"; WE="#e9e6da"
def fe(X,x,y,b,h,v=0,f=DR,ko=.7,mi=True,gl=GL):
    X(x,y,b,h,.02,gl,"glas",v)
    for s in(-1,1): X(x+s*(b/2-.035),y,.07,h,.07,f,"holz",v)
    X(x,y,b,.08,.07,f,"holz",v); X(x,y+h-.07,b,.07,.07,f,"holz",v); X(x,y+h*ko,b,.1,.1,f,"holz",v)
    if mi: X(x,y,.07,h*ko,.08,f,"holz",v)
def bogenfeld(A,X,x,y,r):   # gelbes Feld unter dem Sandsteinbogen
    A(["Y",x,y,[[round(r*math.cos(math.pi*k/10),3),round(r*.95*math.sin(math.pi*k/10),3)] for k in range(11)],.05,GE,"putz",0]); A(["Y",x,y,[[round((r+.2)*math.cos(math.pi*k/10),3),round((r+.17)*math.sin(math.pi*k/10),3)] for k in range(11)]+[[round(r*math.cos(math.pi*k/10),3),round(r*.95*math.sin(math.pi*k/10),3)] for k in range(10,-1,-1)],.12,SS,"stein",0])
def dachgaube(X,A,x,y,ab,b=1.25):
    X(x,y,b+.3,1.9,1.5,SL,"schiefer",ab-1.5); X(x,y+.1,b,1.6,.06,WE,"holz",ab)
    for s in(-1,1): X(x+s*b/4,y+.2,b/2-.14,1.4,.02,"#5a636c","glas",ab+.06); X(x+s*b/4,y+1.05,b/2-.14,.06,.03,WE,"holz",ab+.07)
    X(x,y+1.72,b+.5,.1,.3,WE,"holz",ab-.08); A(["Y",x,y+1.82,[[-b/2-.3,0],[b/2+.3,0],[0,.6]],1.6,SL,"schiefer",ab-1.4])
# ---------- Nr. 15 ----------
e=[]; A,X=werk(e); S=[(0,.8),(.8,6.5),(6.5,9.0),(9.0,12.1),(12.1,17.0),(17.0,21.6)]; L=21.6; H=13.7
for i,(a,b) in enumerate(S):
    m,w=(a+b)/2,b-a; ec=i in(2,3)
    X(m,-.3,w,3.0,.1,"#94604f","stein"); X(m,2.7,w,.2,.18,SH,"stein")
    if not ec: X(m,2.9,w,7.9,.03,BK,"backstein"); [X(m,round(3.2+.52*k,2),w,.025,.036,"#a9683f","backstein") for k in range(15)]
    X(m,7.9,w+.05,.14,.14,SS,"stein"); X(m,8.04,w+.05,.12,.22,SD,"stein")
    X(m,10.75,w,.16,.12,SS,"stein"); X(m,10.91,w,.5,.05,GE,"putz"); X(m,11.38,w+.5,.14,.62,DR,"holz"); X(m,11.5,w+.6,.1,.72,"#6d7f82","metall")
    X(m,11.6,w,2.15,.1,SL,"schiefer",0); [X(m,round(11.85+.3*k,2),w,.03,.12,"#3e4a59","schiefer") for k in range(7)]
A(["X",.2,10.88,.13,.55,.5,DR,"holz",0,{"n":43,"dx":.5}])
# Paarfenster (EG mit Rundbogenfeldern) und Einzelfenster am Sandsteinpfeiler
def paar(x):
    for s in(-1,1):
        fe(X,x+s*.55,4.45,.62,2.2,0,mi=False); bogenfeld(A,X,x+s*.55,6.78,.36); fe(X,x+s*.55,8.4,.62,2.0,0,mi=False)
    for q in(-1.0,0,1.0): X(x+q,4.4,.24,2.4,.12,SS,"stein"); X(x+q,8.3,.22,2.25,.11,SS,"stein"); X(x+q,6.62,.32,.16,.17,SH,"stein")
    X(x,4.2,2.5,.2,.2,SS,"stein"); X(x,10.45,2.35,.2,.13,SS,"stein")
def einzel(x):
    fe(X,x,4.45,.7,2.2,0,mi=False); bogenfeld(A,X,x,6.78,.42); fe(X,x,8.4,.7,2.0,0,mi=False)
    for q in(-.48,.48): X(x+q,4.4,.24,2.4,.12,SS,"stein"); X(x+q,8.3,.24,2.25,.11,SS,"stein")
    X(x,4.2,1.4,.2,.2,SS,"stein"); X(x,10.45,1.3,.2,.13,SS,"stein")
paar(3.1); einzel(5.75); paar(14.0); einzel(16.1); paar(19.3)
for k in range(9): X(.42,3.1+.85*k,.8,.3,.12,SS,"stein")
# Eckbau aus Buntsandstein: grosse Bogenfenster unten, dreiteiliges Fachwerkfenster oben
for m,w in((7.75,2.5),(10.55,3.1)):
    X(m,2.9,w+.1,5.0,.1,SS,"stein"); [X(m,round(3.35+.5*k,2),w+.1,.03,.115,SD,"stein") for k in range(8)]
    for s in(-1,1): fe(X,m+s*.6,4.35,.95,2.35,.1,ko=.72,mi=False); X(m+s*1.16,4.2,.22,2.7,.14,SH,"stein",.08)
    X(m,4.2,.24,2.7,.14,SH,"stein",.08); X(m,4.05,w-.05,.18,.24,SH,"stein",.05); X(m,6.72,w-.1,.16,.16,SH,"stein",.08)
    A(["Y",m,6.88,[[round(1.12*math.cos(math.pi*k/12),3),round(.8*math.sin(math.pi*k/12),3)] for k in range(13)],.03,GE,"putz",.12]); A(["Y",m,6.88,[[round(1.32*math.cos(math.pi*k/12),3),round(.98*math.sin(math.pi*k/12),3)] for k in range(13)]+[[round(1.12*math.cos(math.pi*k/12),3),round(.8*math.sin(math.pi*k/12),3)] for k in range(12,-1,-1)],.1,SH,"stein",.1]); X(m,7.62,.2,.32,.2,SH,"stein",.08)
    X(m,8.16,w+.1,2.7,.14,"#5a3b33","holz")
    for q,b in((-.95,.5),(0,.95),(.95,.5)): fe(X,m+q,8.4,b,2.0,.14,ko=.66,mi=b>.6); X(m+q,10.5,b,.62,.03,GE,"putz",.14)
    for q in(-1.25,-.62,.62,1.25): X(m+q,8.2,.13,3.0,.12,DR,"holz",.14)
    X(m,8.2,w+.1,.14,.16,DR,"holz",.12)
    # Turmhelm in Stufen
    for k in range(8): X(m,11.6+.62*k,(w+.3)*(1-.115*k),.64,1.3-.14*k,SL if k%2 else "#465262","schiefer",-1.05+.02*k)
    fe(X,m,11.95,.8,1.35,.3,f=DR,mi=False,gl="#c9b27a"); bogenfeld(A,X,m,13.3,.44)
for x in(3.0,14.4,19.3): dachgaube(X,A,x,11.75,.35)
X(6.42,0,.1,11.3,.14,"#5d6466","metall"); X(.1,0,.12,11.3,.16,"#6d7f82","metall")
speichern({"id":273585346,"a":"Fremersbergstraße 15","col":BK,"roof":SL,"rt":"schiefer","st":1,"sv":5,"shop":None,"why":"b66f1791","f":{"kante":[[-214.6,581.5],[-219.5,586],[-222,589],[-219.3,592.6],[-212.3,599.4]],"nurfront":True,"glatt":False,"eck":[0,0,H,L,0,H],"st":BK,"fr":DR,"so":SS,"la":None,"tu":SD,"h0":7.9,"h":3.4,"n":1,"ax":6,"w":"kreuz","ws":[.7,2.1],"li":[],"el":e}})
# ---------- Nr. 13 ----------
e=[]; A,X=werk(e); L=9.2; H=14.0; BG="#cda067"; WM="#e8e6e0"
X(L/2,-.3,L,3.0,.1,"#94604f","stein"); X(L/2,2.7,L,.2,.18,SH,"stein"); X(L/2,2.9,L,7.9,.03,BG,"backstein"); [X(L/2,round(3.2+.52*k,2),L,.025,.036,"#b3854f","backstein") for k in range(15)]
X(L/2,7.75,L,.16,.14,SS,"stein"); X(L/2,10.75,L,.16,.12,SS,"stein"); X(L/2,10.91,L,.5,.05,GE,"putz"); X(L/2,11.38,L+.1,.14,.62,DR,"holz"); X(L/2,11.5,L+.1,.1,.72,"#6d7f82","metall"); A(["X",.2,10.88,.13,.55,.5,DR,"holz",0,{"n":18,"dx":.52}])
X(L/2,11.6,L,2.4,.1,SL,"schiefer"); [X(L/2,round(11.85+.3*k,2),L,.03,.12,"#3e4a59","schiefer") for k in range(8)]
# Sandsteinvorbau mit zwei Fenstern, Karyatidkonsolen und Balkon
X(4.6,2.9,4.6,4.75,.45,SS,"stein"); [X(4.6,round(3.4+.5*k,2),4.6,.03,.465,SD,"stein") for k in range(8)]
for x in(3.55,5.65):
    fe(X,x,4.1,.95,2.5,.45,f="#e2d6a8",ko=.68,mi=False,gl="#4f574c"); X(x,3.88,1.35,.2,.22,SH,"stein",.45); X(x,6.6,1.3,.2,.14,SH,"stein",.45)
    for s in(-1,1): X(x+s*.6,4.1,.2,2.55,.12,SH,"stein",.45)
for x in(2.45,4.6,6.75):
    for k,(v,h) in enumerate(((.35,.3),(.6,.3),(.85,.28))): X(x,6.75+.3*k,.34,h,v,(SH,SS,SH)[k],"stein",.45)
    A(rund(x,7.35,.17,.14,"#b07a66",1.05,"stein",10))
X(4.6,7.62,5.4,.24,1.55,SD,"stein"); X(4.6,7.84,5.5,.08,1.65,"#9a8f86","stein")
# weisses Schmiedegelaender mit Kreuzen und Voluten
for v,h in((8.95,.06),(8.0,.05),(8.72,.035)): X(4.6,v,5.3,h,.05,WM,"metall",1.52)
A(["X",1.97,7.92,.04,1.08,.04,WM,"metall",1.52,{"n":11,"dx":.526}])
A(["Y",2.23,8.05,[[-.24,0],[-.2,0],[.24,.64],[.2,.64]],.03,WM,"metall",1.52,{"n":10,"dx":.526}]); A(["Y",2.23,8.05,[[.24,0],[.2,0],[-.24,.64],[-.2,.64]],.03,WM,"metall",1.52,{"n":10,"dx":.526}]); q=rund(2.23,8.37,.09,.05,WM,1.52,"metall",10); A(q+[{"n":10,"dx":.526}])
for x in(1.97,7.23):
    for y in(8.0,8.95): X(x,y,.05,.05,1.5,WM,"metall",.05)
    A(rund(x,9.08,.07,.07,WM,1.5,"metall",8)); [X(x,8.0,.03,.95,.03,WM,"metall",v) for v in(.4,.8,1.2)]
# Obergeschoss: Sandsteinfenster, Balkontuer, holzgedecktes Vordach auf Streben
for x in(1.05,8.15):
    for y,h in((4.45,2.2),(8.4,2.0)):
        fe(X,x,y,.8,h,0,f=WE,mi=False)
        for s in(-1,1): X(x+s*.53,y-.05,.24,h+.2,.12,SS,"stein")
        X(x,y+h,1.35,.2,.14,SH,"stein"); X(x,y-.2,1.45,.16,.2,SS,"stein")
X(4.6,7.95,3.4,2.8,.08,SS,"stein")
for x,b,y in((3.55,.8,8.4),(4.6,.95,7.98),(5.65,.8,8.4)): fe(X,x,y,b,10.4-y,.08,f=WE,mi=False); [X(x+s*(b/2+.08),7.98,.16,2.6,.14,SH,"stein",.05) for s in(-1,1)]
for x in(2.2,7.0): X(x,7.95,.14,2.8,.14,DR,"holz",1.35); A(["Y",x,9.9,[[-.06,0],[.06,0],[.06,.95],[-.06,.95]],1.3,DR,"holz",.1])
X(4.6,10.72,5.5,.16,1.7,DR,"holz"); A(["Y",4.6,10.88,[[-2.95,0],[2.95,0],[0,2.1]],1.75,SL,"schiefer",0]); A(["Y",4.6,10.95,[[-2.3,0],[2.3,0],[0,1.6]],.05,GE,"putz",1.75]); X(4.6,10.95,.13,1.6,.05,DR,"holz",1.79); [A(["Y",4.6,10.95,[[s*.1,.1],[s*.22,.1],[s*1.3,.72],[s*1.18,.78]],.05,DR,"holz",1.79]) for s in(-1,1)]
dachgaube(X,A,1.3,11.75,.3,1.0); dachgaube(X,A,7.9,11.75,.3,1.0); X(9.08,0,.12,11.3,.16,"#6d7f82","metall")
speichern({"id":273585374,"a":"Fremersbergstraße 13","col":BG,"roof":SL,"rt":"schiefer","st":1,"sv":5,"shop":None,"why":"226daaf2","f":{"kante":[[-207.1,576.4],[-214.6,581.5]],"nurfront":True,"glatt":False,"eck":[0,0,H,L,0,H],"st":BG,"fr":WE,"so":SS,"la":None,"tu":SD,"h0":7.7,"h":3.4,"n":1,"ax":4,"w":"kreuz","ws":[.8,2.1],"li":[],"el":e}})
