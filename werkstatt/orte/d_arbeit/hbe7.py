from bau import *
WA="#dfcf9f"; ST="#d8d4c7"; SH="#b3ad9d"; WS="#f1efe8"; SL="#4b5060"; DK="#2a2f36"
e=[]; A=e.append; X=lambda *a:A(["X",*a]); L=30.3
S=((0,3.6),(3.6,4.9),(4.9,13.1),(13.1,19.4),(19.4,23.0),(23.0,L))
R=lambda n,d:{"n":n,"dx":d}
def reihe(x,n,d,w=1.12):   # Fensterreihe beider Geschosse mit Ohrenrahmen, Schlussstein, Konsolbank
    def Q(*a): A(["X",*a,R(n,d)] if n>1 else ["X",*a])
    for y,h in((.97,2.08),(4.8,2.15)): A(["F",x,y,w,h,"kreuz","kein"]+([R(n,d)] if n>1 else []))
    for s in(-1,1):
        Q(x+s*(w/2+.12),.85,.2,2.35,.07,ST,"stein",0); Q(x+s*(w/2+.12),4.75,.2,2.35,.07,ST,"stein",0)
        for y in(2.55,6.45): Q(x+s*(w/2+.17),y,.3,.24,.1,ST,"stein",0)
        Q(x+s*(w/2+.02),4.32,.17,.34,.2,ST,"stein",0)
    Q(x,3.05,w+.44,.2,.08,ST,"stein",0); Q(x,3.02,.26,.42,.16,WS,"stein",0); Q(x,.76,w+.6,.14,.16,ST,"stein",0); Q(x,.36,w*.8,.26,.06,SH,"stein",0); Q(x,.42,w*.45,.14,.1,ST,"stein",0)
    Q(x,6.95,w+.44,.38,.07,ST,"stein",0); Q(x,7.33,w+.7,.1,.2,ST,"stein",0); Q(x,7.43,w+.86,.09,.28,WS,"stein",0); Q(x,4.62,w+.7,.12,.26,WS,"stein",0); Q(x,4.2,w*.85,.32,.04,SH,"stein",0)
# durchlaufende Gesimse, Sockel
for u,v in S:
    c=(u+v)/2; b=v-u
    for y,h,t,f in((-3.1,3.1,.1,SH),(0,.3,.16,ST),(.68,.08,.05,ST),(3.3,.11,.09,ST),(3.8,.18,.2,WS),(8.4,.14,.16,ST),(8.54,.28,.45,WS)): X(c,y,b,h,t,f,"stein")
# Diamantquader an den Ecken
for x in(5.25,13.45,19.05,29.95): [A(["X",x,y,.52,.2,.1,ST,"stein"]) for y in(2.8,1.88,.96,7.1,6.3,5.5,4.75)]
reihe(7.05,3,2.65); reihe(1.8,1,0); reihe(21.1,1,0)
for y,h in((1.0,2.1),(4.85,2.15)): A(["F",4.25,y,.72,h,"eins","kein"]); X(4.25,y+h*.72,.72,.07,.05,WS,"holz"); X(4.25,y-.12,1.1,.12,.12,ST,"stein"); X(4.25,y+h,1.1,.16,.08,ST,"stein")
# Giebelrisalit mit Zwillingsfenster und Saeule
m=16.25
def zwil(x,giebel=1):
    for y,h in((.97,2.08),(4.8,2.15)):
        A(["F",x-.66,y,.95,h,"kreuz","kein",R(2,1.32)]); X(x,y-.05,.24,h+.1,.14,WS,"stein"); X(x,y+h*.45,.3,.2,.18,ST,"stein"); X(x,y+h-.1,.34,.16,.2,ST,"stein"); A(["X",x-1.27,y-.1,.22,h+.2,.08,ST,"stein",0,R(2,2.54)]); X(x,y+h,2.76,.3,.08,ST,"stein")
    X(x,.76,2.9,.14,.16,ST,"stein"); A(["X",x-.62,.34,.85,.28,.08,SH,"stein",0,R(2,1.24)]); X(x,4.62,2.95,.12,.26,WS,"stein"); A(["X",x-1.25,4.3,.18,.34,.2,ST,"stein",0,R(3,1.25)]); A(["X",x-.62,4.2,.85,.3,.04,SH,"stein",0,R(2,1.24)])
    if giebel:
        X(x,7.25,3.1,.1,.24,ST,"stein"); A(["Y",x,7.35,[[-1.62,0],[1.62,0],[0,.72]],.1,ST,"stein"]); A(["Y",x,7.42,[[-1.2,0],[1.2,0],[0,.52]],.14,SH,"stein"])
        for s in(-1,1): A(["Y",x,7.35,[[s*1.7,0],[s*1.7,.1],[0,.88],[0,.74]],.26,WS,"stein"])
zwil(m)
X(26.65,5.5,7.3,3.0,1.03,WA,"putz",-1.0); k=len(e); zwil(27.35)
for n,q in enumerate(e[k:]):   # Westwand ist in den Daten niedriger: obere Fenster als Koerper
    if q[0]=="F" and q[2]>4: q[:]=["X",q[1],q[2],q[3],q[4],.05,DK,"metall",.03,R(2,1.32)]
A(["X",26.69,4.8,.08,2.15,.09,WS,"holz",.03,R(2,1.32)]); X(27.35,6.35,2.3,.08,.09,WS,"holz",.03); A(["X",26.24,4.8,.07,2.15,.09,WS,"holz",.03,R(2,.9)]); A(["X",27.56,4.8,.07,2.15,.09,WS,"holz",.03,R(2,.9)])
A(["Y",m,8.83,[[-3.3,0],[3.3,0],[0,2.6]],.05,WA,"putz"])
for s in(-1,1): A(["Y",m,8.83,[[s*3.45,0],[s*3.45,.22],[0,2.95],[0,2.62]],.42,WS,"stein"]); A(["Y",m,8.83,[[s*2.9,0],[s*2.9,.1],[0,2.4],[0,2.25]],.2,ST,"stein"])
X(m,9.15,.95,1.25,.09,DK,"metall"); [X(m+s*.5,9.1,.16,1.35,.14,ST,"stein") for s in(-1,1)]; X(m,10.4,1.3,.12,.2,WS,"stein"); X(m,9.15,.07,1.25,.12,WS,"holz")
# Veranda an der Nordwestecke
v0,v1=23.0,25.8; c=(v0+v1)/2; b=v1-v0
for y,h in((-3.1,3.98),(3.05,1.6),(7.1,1.45)): X(c,y,b,h,.95,WA if y<0 else ST,"stein")
for y,h in((.88,2.17),(4.65,2.45)):
    X(c,y,b,h,.8,"#8fa3b8","metall"); A(["X",v0+.12,y,.24,h,.96,ST,"stein",0,R(3,1.255)]); X(c,y+h*.72,b,.09,.9,WS,"holz"); A(["X",v0+.75,y,.07,h,.88,WS,"holz",0,R(2,1.255)])
X(c,3.8,b+.1,.2,1.1,WS,"stein"); X(c,8.5,b+.2,.3,1.2,WS,"stein"); A(["X",v0+.75,.3,.75,.3,1.02,ST,"stein",0,R(2,1.255)])
# Schiefermansarde, Volutengauben, Fallrohr
for u,v in((0,3.6),(4.9,13.1),(19.4,L)): A(["N",u,8.83,v-u,2.9,SL,"schiefer",.42])
for x in(7.05,12.0,27.8):
    X(x,8.9,1.3,1.95,.5,ST,"stein"); X(x,9.15,.8,1.3,.03,DK,"metall",.5); X(x,9.15,.86,.07,.06,WS,"holz",.5); X(x,10.6,1.55,.14,.62,WS,"stein"); X(x,10.74,1.1,.2,.55,ST,"stein"); [X(x+s*.78,8.9,.28,.7,.42,ST,"stein") for s in(-1,1)]
X(19.55,-2.8,.12,11.2,.16,"#c9c6bb","metall")
speichern({"id":263896327,"a":"Bertholdstraße 7","col":WA,"roof":SL,"rt":"schiefer","st":1,"sv":0,"shop":None,"why":"166cf39e","f":{"kante":[[233.4,531.5],[230.5,529.5],[229.8,530.6],[221.6,530.5],[215.2,530.0],[211.6,530.9],[211.5,538.1]],"glatt":False,"eck":[0,-3.1,10.5,L,-3.1,10.5],"st":ST,"fr":WS,"so":None,"la":None,"tu":DK,"h0":6.9,"h":3.9,"n":2,"ax":8,"w":"kreuz","ws":[1.1,2.1],"li":[],"el":e}})
