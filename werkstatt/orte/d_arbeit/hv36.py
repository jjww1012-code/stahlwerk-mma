from bau import *
e=[]; A=e.append; X=lambda *q:A(["X",*q]); WA="#eceeef"; BE="#a9adb0"; AN="#39434c"; GL="#4c5c64"; GB="#6f9a9c"; RO="#aab2b8"; HE="#d6d9d8"; GO="#b99b62"; ZI="#7d858b"; DK="#262c31"
H=9.4; S=[(0,10.0),(10.0,30.0)]; L=30.0; O=10.0; G=25.1; Q=1.7
def YY(x0,pts,vor,c,m,ab): A(["Y",x0,0,[[round(a-x0,3),round(b,3)] for a,b in pts],vor,c,m,ab])
def R(x0,a,b,u,o,vor,c,m,ab): YY(x0,[(a,u),(b,u),(b,o),(a,o)],vor,c,m,ab)   # Rechteck a..b, u..o mit Bezug x0
def gitter(a,b,u,o,n,m,auf=()):   # Fenster mit Metallsprossen, tief in der Laibung
    c=(a+b)/2; X(c,u,b-a,o-u,.02,GL,"metall"); 
    for k in range(n+1): X(a+(b-a)*k/n,u,.07 if k in(0,n) else .05,o-u,.06,AN,"metall")
    for k in range(m+1): X(c,u+(o-u)*k/m-(.03 if k else 0),b-a,.06,.06,AN,"metall")
    for f in auf: X(a+(b-a)*(f+.5)/n,o-(o-u)/m+.04,(b-a)/n-.08,(o-u)/m-.1,.08,DK,"metall")
    X(c,u-.1,b-a+.25,.09,.14,AN,"metall"); X(a-.09,u,.12,o-u,.03,WA,"putz"); X(b+.09,u,.12,o-u,.03,WA,"putz"); X(c,o,b-a+.3,.1,.03,WA,"putz")
# --- Suedwand: Loggia oben, Rollladen unten, Gitterfenster
X(1.8,5.55,2.8,2.95,.02,"#7f8b94","putz"); X(1.25,5.6,1.6,2.8,.03,GL,"metall"); X(2.75,5.6,.9,2.85,.07,RO,"metall"); A(["X",2.75,5.75,.9,.03,.09,ZI,"metall",0]); [X(2.75,5.75+k*.3,.9,.035,.09,ZI,"metall") for k in range(1,9)]
X(.32,5.4,.2,3.2,.12,WA,"putz"); X(3.3,5.4,.14,3.2,.08,WA,"putz"); X(1.8,8.5,3.1,.14,.12,WA,"putz")
A(["X",.45,5.45,.05,1.2,.05,AN,"metall",.12,{"n":4,"dx":.9}]); [X(1.8,5.55+k*.17,2.75,.03 if k<6 else .06,.05,AN,"metall",.13) for k in range(7)]
X(1.8,5.15,3.0,.3,.1,BE,"stein"); X(1.8,1.2,2.8,3.9,.05,RO,"metall"); [X(1.8,1.3+k*.32,2.8,.035,.07,ZI,"metall") for k in range(12)]
X(3.5,8.55,.25,.3,.35,"#e8e8e8","metall"); gitter(O-3.4,O-1.0,5.6,7.75,3,4,(1,))
# --- Garagenvorbau aus Sichtbeton (LA CABANA)
R(O+1,9.7+O-O,O,.0,.01,.01,BE,"stein",0) if 0 else None
VB=4.6; a,b=O-2.35,O+4.35; T=5.35
R(O+.6,a,b,0,T,VB,BE,"stein",0); R(O+.6,a-.05,b+.05,T,T+.07,VB+.1,ZI,"metall",0)
for y in(4.45,4.95): R(O+.6,a,b,y,y+.03,.012,"#868b8f","stein",VB)
for y in(1.0,2.35,3.7): A(["X",O+.6,y,.05,.05,.012,"#6d7276","stein",VB,{"n":4,"dx":1.15}])
def wort(x,y,h):   # LA CABANA aus einzelnen Balken
    w=h*1.25; s=h*.2; q=lambda p:YY(O+.6,[(x+a_*w,y+b_*h) for a_,b_ in p],.05,GO,"metall",VB)
    for c in "LA CABANA":
        t=s/w; r=s/h
        if c==" ": x+=w*.55; continue
        if c=="L": q([(0,0),(.85,0),(.85,r),(t,r),(t,1),(0,1)])
        if c=="C": q([(0,0),(1,0),(1,r),(t,r),(t,1-r),(1,1-r),(1,1),(0,1)])
        if c=="A": q([(0,0),(t,0),(.42,.75),(.58,.75),(1-t,0),(1,0),(.62,1),(.38,1)]); q([(.2,.2),(.8,.2),(.72,.38),(.28,.38)])
        if c=="B": q([(0,0),(t,0),(t,1),(0,1)]); [q([(t,b_),(.95,b_),(.95,b_+r*.9),(t,b_+r*.9)]) for b_ in(0,.42,1-r*.9)]; q([(.95-t,r*.9),(.95,r*.9),(.95,.42),(.95-t,.42)]); q([(.95-t,.6),(.9,.6),(.9,1-r),(.95-t,1-r)])
        if c=="N": q([(0,0),(t,0),(t,1),(0,1)]); q([(1-t,0),(1,0),(1,1),(1-t,1)]); q([(t,.75),(1-t,0),(1-t,.28),(t,1)])
        x+=w*1.12
wort(O-1.3,3.35,.3)
# Garagentor auf der Suedseite des Vorbaus (2,3 m vor der Suedwand)
g=O-.5; v=2.32; R(g,O-1.75,O+3.95,.35,3.8,.02,AN,"metall",v); R(g,O-1.05,O+3.9,.35,3.75,.03,HE,"metall",v)
for k in range(6): u=.35+k*.57; R(g,O-1.05,O+3.9,u,u+.09,.05,ZI,"metall",v)
R(g,O-1.05,O+3.9,3.22,3.75,.045,AN,"metall",v)
for k in range(8): x=O-1.05+k*4.95/7; R(g,x-.03,x+.03,.35,3.75,.055,ZI,"metall",v)
for x in(O-.1,O+2.3): YY(g,[(x-.03,4.55),(x+.3,4.35),(x+.03,4.05)],.3,AN,"metall",v)
# --- Ostwand: Gitterfenster, zweigeschossiges Glasfeld, Putzwand, dunkler Glasstreifen
gitter(O+.35,O+3.0,5.6,7.75,5,4,(3,))
a,b=O+8.5,O+12.0; X((a+b)/2,.6,b-a,7.4,.02,GB,"metall"); [X(a+(b-a)*k/4,.6,.06,7.4,.07,AN,"metall") for k in range(5)]; [X((a+b)/2,y,b-a,.07,.07,AN,"metall") for y in(.6,2.9,5.3,7.95)]; X((a+b)/2,4.15,b-a,.5,.05,ZI,"metall"); X(a+1.3,.6,.95,2.25,.09,AN,"metall"); X(a+1.3,.7,.75,2.05,.11,GL,"metall")
A(["F",O+13.2,2.6,.9,.75,"eins","ohne"]); X(O+13.2,2.6,.9,.06,.05,AN,"metall")
X(O+14.45,3.1,1.1,5.6,.03,GL,"metall"); [X(O+14.45,3.1+k*1.12,1.1,.05,.06,AN,"metall") for k in range(6)]
# --- grauer Betonkubus, 1,7 m vor der Wand, mit Eingangsportal
KB=6.2; c=G+KB/2; Z=lambda x,y,b,h,vor,col,m,ab=0: R(G+2,x-b/2,x+b/2,y,y+h,vor,col,m,round(ab,3))
Z(c,0,KB,H-.1,Q+1.2,BE,"stein",-1.2); Z(c,H-.1,KB+.1,.1,Q+1.3,ZI,"metall",-1.2); [Z(c,y,KB,.03,.012,"#868b8f","stein",Q) for y in(4.25,4.6)]
for y in(5.2,6.3,7.4,8.5): A(["X",G+.7,y,.05,.05,.012,"#6d7276","stein",Q,{"n":4,"dx":1.33}]); Z(G+.7+5.32,y,.05,.05,.012,"#6d7276","stein",Q)
Z(G+KB-.55,8.4,.24,.4,.12,HE,"metall",Q); Z(G+KB-.55,8.35,.24,.1,.13,"#8c2f2c","metall",Q)
PO="#c9ccca"; Z(G+.45,0,.3,3.95,1.5,PO,"stein",Q); Z(G+2.75,0,.3,3.95,1.5,PO,"stein",Q); Z(G+1.6,3.6,2.6,.4,1.52,PO,"stein",Q); Z(G+1.6,.55,2.0,3.05,.06,"#8f9594","stein",Q); Z(G+1.1,.6,.95,2.5,.09,AN,"metall",Q); Z(G+1.45,1.5,.05,.6,.14,HE,"metall",Q); Z(G+1.7,3.42,2.2,.04,1.75,"#bcd0d0","metall",Q)
[Z(G+1.6,0,2.6+k*.3,.55-.18*k,1.5+.35*k,"#b7bbba","stein",Q) for k in range(3)]; Z(G+4.0,0,2.0,1.9,1.6,BE,"stein",Q)
# --- Attika, Rundoberlicht, Kamine
for u,w in S: X((u+w)/2,H-.13,w-u+.06,.13,.1,ZI,"metall")
X(O-1.6,H,3.2,.28,.02,ZI,"metall",-1.8); A(["Y",O-1.6,H,[[-1.6,0],[1.6,0],[1.6,.3],[1.1,.5],[.5,.62],[-.5,.62],[-1.1,.5],[-1.6,.3]],2.6,"#5a666c","metall",-4.2])
X(O+5.3,H,.18,1.0,.18,"#c4c9cc","metall",-1.5); X(O+5.3,H+.95,.28,.1,.28,"#c4c9cc","metall",-1.55); X(O+3.9,H,.3,.35,.3,"#c4c9cc","metall",-1.5); X(O+7.6,H,1.2,.45,1.0,"#c9cdcf","metall",-2.6)
A(["Y",O+13.8,H-.05,[[-3.2,0],[1.4,0],[1.4,.62],[.6,.6],[-1.4,.4]],3.0,"#7f8990","metall",-4.2])
speichern({"id":313476212,"a":"Vincentistraße 36 (La Cabana)","col":WA,"roof":"#8b9094","rt":None,"st":0,"sv":0,"shop":None,"why":"7146a97f","f":{"kante":[[598.2,69.4],[609.8,65.9],[605.3,51.5],[604.0,46.0]],"glatt":False,"eck":[0,0,H,L,0,H],"st":BE,"fr":AN,"so":None,"la":None,"tu":AN,"h0":5.2,"h":4.2,"n":1,"ax":4,"w":"sprossen","ws":[2.4,2.1],"li":[],"el":e}})
