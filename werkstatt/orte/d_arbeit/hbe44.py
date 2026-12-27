from bau import *
e=[]; A=e.append; X=lambda *q:A(["X",*q]); WA="#f0dfb8"; SA="#d2a08c"; SD="#b98573"; WS="#f6f4ee"; SL="#59606a"; IR="#3a3f42"; GR="#b9b3a4"
S=[1.6,1.5,1.5,7.6,4.1,4.0,6.4]; U=[0]
for s in S: U.append(round(U[-1]+s,2))
L=U[-1]; H=12.4
def rahmen(x,y,b,h,w=.22,mat="stein",gesims=1):   # Fenstergewaende aus rotem Sandstein
    X(x-b/2-w/2,y-.05,w,h+.05,.1,SA,mat); X(x+b/2+w/2,y-.05,w,h+.05,.1,SA,mat); X(x,y+h,b+2*w,.26,.12,SA,mat); X(x,y-.22,b+2*w+.14,.18,.18,SA,mat)
    if gesims: X(x,y+h+.26,b+2*w+.2,.1,.22,SD,mat)
def fen(x,y,b,h,art="kreuz",g=1): A(["F",x,y,b,h,art,"ohne"]); rahmen(x,y,b,h,.2 if b<1 else .24,gesims=g)
# --- Turm: drei Seiten eines Achtecks
for i in(0,1,2):
    m=(U[i]+U[i+1])/2; w=S[i]
    for y in(2.0,5.6,9.75): fen(m,y,.72,1.95,"zwei" if y>9 else "kreuz",0)
    for y in(1.2,5.0,9.05,12.35): X(m,y,w+.06,.24,.12,SA,"stein"); X(m,y+.24,w+.1,.07,.18,SD,"stein")
    X(m,13.0,.34,.85,.05,"#33373c","metall"); [X(m+d,12.95,.14,.95,.08,SA,"stein") for d in(-.25,.25)]; X(m,13.95,w+.1,.3,.16,WS,"stein"); X(m,14.25,w+.3,.16,.42,SL,"schiefer")
    X(m,0,w+.05,1.0,.12,GR,"quader")
# Glockenhelm aus Schiefer mit langer Spitze (abgestufte, um 45 Grad gedrehte Koerper ergeben ein Achteck)
for i in(0,1):
    m=(U[i]+U[i+1])/2
    for y,h,b in((14.4,.22,3.2),(14.62,.3,2.75),(14.92,.35,2.35),(15.27,.4,2.0),(15.67,.45,1.72),(16.12,.5,1.5),(16.62,.14,1.72),(16.76,.45,.62),(17.21,.7,.42),(17.91,.8,.26),(18.71,.9,.12)): X(m,y,b,h,b,SL if y<16.6 else "#4c5a58","schiefer" if y<16.6 else "metall",round(-1.75-b/2,3))
X((U[1]+U[2])/2,18.0,.36,.3,.36,"#4c5a58","metall",-1.93); X((U[1]+U[2])/2,19.5,.24,.24,.24,"#4c5a58","metall",-1.87)
# --- Westwand: Balkon mit schmiedeeisernem Gelaender im 2. OG auf Konsolen
a=U[3]; b=U[4]
X(a+.12,.9,.12,11.1,.14,"#8c7f6d","metall")
A(["F",a+3.6,8.85,1.25,2.6,"zwei","ohne"]); rahmen(a+3.6,8.85,1.25,2.6); A(["F",a+3.6,5.15,1.25,2.5,"zwei","ohne"]); rahmen(a+3.6,5.15,1.25,2.5)
X(a+3.0,8.5,5.0,.2,1.45,WS,"stein"); X(a+3.0,8.34,4.7,.16,1.3,"#d9d3c6","stein")
for x in(a+.95,a+5.05): X(x,7.95,.26,.4,1.05,GR,"stein"); X(x,7.5,.24,.45,.65,GR,"stein"); X(x,7.05,.22,.45,.32,GR,"stein")
def gitter(x0,x1,y,v,sch=1):   # Eisengitter mit Kreisornamenten
    c=(x0+x1)/2; w=x1-x0; X(c,y+.95,w,.06,.07,IR,"metall",v); X(c,y+.08,w,.04,.04,IR,"metall",v); X(c,y+.72,w,.03,.03,IR,"metall",v); n=round(w/.16); A(["X",x0,y,.022,.97,.025,IR,"metall",v,{"n":n+1,"dx":round(w/n,4)}])
    if sch:
        for k in range(round(w/.8)): A(bogenband(x0+.4+k*.8,y+.4,.2,.235,.03,IR,v+.01,"metall",10,0,360))
gitter(a+.55,a+5.45,8.7,1.4)
for x in(a+.53,a+5.47): X(x,9.65,.06,.06,1.45,IR,"metall"); [X(x,8.75,.03,.9,.03,IR,"metall",.15+.22*k) for k in range(6)]
for x in(a+1.35,a+6.3): [fen(x,y,1.0,1.95) for y in(1.95,5.55)]
fen(a+6.3,9.2,1.0,1.95); fen(a+3.6,1.95,1.0,1.95)

# --- Suedwand des Haupthauses und Seitenfluegel
c=U[4]
for y in(1.95,5.55,9.2): fen(c+2.05,y,1.1,1.95)
d=U[5]
for y in(1.95,5.55): fen(d+2.0,y,1.0,1.95)
f=U[6]; m=f+3.2
for y in(1.95,5.55): fen(m-1.5,y,1.05,1.95); fen(m+1.5,y,1.05,1.95)
# Giebel mit weissen Ortgaengen, Doppelbogentuer und Terrasse mit weissem Stabgelaender
A(["Y",m,8.55,[[-3.15,0],[3.15,0],[0,4.1]],1.6,WA,"putz",-1.55])
for s in(-1,1): A(["Y",m,8.3,[[-3.75*s,0],[-3.3*s,0],[0,4.4],[0,4.95]],.3,WS,"holz",.35]); A(["Y",m,8.42,[[-3.9*s,0],[-3.72*s,-.05],[0,4.85],[0,5.05]],3.0,SL,"schiefer",-2.3])
X(m,8.72,2.1,2.35,.05,WS,"holz")
for s in(-1,1):
    x=m+s*.5; X(x,8.78,.62,1.8,.03,"#5b6a80","metall",.05); A(["Y",x,10.58,[[-.31,0],[.31,0],[.24,.14],[0,.22],[-.24,.14]],.03,"#5b6a80","metall",.05]); X(x,10.2,.62,.05,.03,WS,"holz",.08)
A(["Y",m,11.07,[[-1.2,0],[1.2,0],[.6,.22],[-.6,.22]],.08,WS,"holz"]); X(m,11.7,.18,.4,.3,WS,"holz")
X(m,8.45,6.9,.2,1.5,GR,"stein"); X(m,9.65,6.9,.05,.05,WS,"metall",1.42); X(m,8.72,6.9,.04,.04,WS,"metall",1.42); A(["X",m-3.42,8.65,.025,1.0,.025,WS,"metall",1.43,{"n":46,"dx":.152}])
for s in(-1,1): X(m+3.42*s,9.65,.05,.05,1.45,WS,"metall"); [X(m+3.42*s,8.65,.025,1.0,.025,WS,"metall",.2+.2*k) for k in range(6)]
# Sockel, Gurtgesims, Traufe
for i in(3,4,5,6): X((U[i]+U[i+1])/2,0,S[i],.85,.12,GR,"quader"); X((U[i]+U[i+1])/2,4.6,S[i],.22,.1,SA,"stein")
for i in(3,4): X((U[i]+U[i+1])/2,12.0,S[i]+.1,.22,.4,"#b7ab93","holz"); X((U[i]+U[i+1])/2,12.22,S[i]+.3,.15,.62,"#4a4f55","metall")
X(U[4]+3.6,16.2,.95,2.3,.95,"#5a5552","metall",-5.5); X(U[4]+3.6,18.6,1.3,.1,1.3,"#3d3b3a","metall",-5.7)
speichern({"id":279407901,"a":"Bernhardstraße 44","col":WA,"roof":SL,"rt":"schiefer","st":1,"sv":0,"shop":None,"why":"f09afb3b","f":{"kante":[[643.7,-101.2],[642.2,-100.2],[641.9,-98.6],[643.0,-97.1],[641.8,-89.8],[646.2,-89.1],[645.5,-84.9],[651.8,-83.9]],"glatt":False,"eck":[0,0,H,L,0,H],"st":SA,"fr":WS,"so":GR,"la":None,"tu":"#5b4636","h0":5.1,"h":3.6,"n":2,"ax":6,"w":"kreuz","ws":[1.05,1.95],"li":[],"el":e}})
