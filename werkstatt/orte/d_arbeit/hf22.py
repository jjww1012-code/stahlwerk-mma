from bau import *
WA="#ccd0d6"; EG="#aeb0bb"; SA="#b5937c"; SD="#8f7261"; CR="#dedfdf"; AN="#454956"; DK="#2a2e35"; WS="#eceae4"; ZI="#8d99a8"; RE="#5b5d64"; TI="#a9604f"
e=[]; A=e.append; X=lambda *a:A(["X",*a]); L=13.3; a,b=4.7,7.88
def fen(x,y,w,h,art="sprossen"):
    A(["F",x,y,w,h,art,"kein"]); [X(x+s*(w/2+.11),y-.02,.2,h+.02,.05,CR,"stein") for s in(-1,1)]; X(x,y+h,w+.44,.17,.06,CR,"stein"); X(x,y+h+.17,w+.52,.05,.1,WS,"stein"); X(x,y-.12,w+.52,.12,.15,CR,"stein"); X(x,y-.16,w+.44,.04,.08,"#8f939a","stein")
# Sockelgeschoss mit Fugen, Gurtgesims
for u,v in((0,a),(b,L)): A(["C",u,-2.8,v-u,5.92,EG,"putz"])
A(["X",(b+L)/2,.55,L-b,.025,.012,"#8d8f9b","putz",0,{"n":7,"dx":0}] if 0 else ["X",(b+L)/2,.5,L-b,.025,.012,"#8d8f9b","putz"])
for y in(-2.02,-1.6,-1.18,-.76,-.34,.08,.92,1.34,1.76,2.18,2.6,3.0): X((b+L)/2,y,L-b,.025,.012,"#8d8f9b","putz")
for u,v in((b,L),): X((u+v)/2,3.12,v-u,.16,.09,CR,"stein"); X((u+v)/2,3.28,v-u,.05,.14,WS,"stein")
# Wohngeschosse
for x in(3.0,10.9): fen(x,4.8,1.05 if x<5 else 1.2,1.95); fen(x,8.22,1.05 if x<5 else 1.2,1.72)
A(["F",3.0,2.3,.95,.95,"eins","kein"]); X(3.0,3.25,1.15,.1,.08,CR,"stein"); A(["F",10.7,1.72,.95,1.35,"zwei","kein"]); X(10.7,1.6,1.45,.1,.16,CR,"stein"); [X(10.7+s*.57,1.7,.18,1.38,.05,CR,"stein") for s in(-1,1)]
for u,v in((0,a),(b,L)): X((u+v)/2,7.58,v-u,.09,.08,CR,"stein"); X((u+v)/2,7.67,v-u,.26,.04,CR,"putz"); X((u+v)/2,7.93,v-u,.09,.13,WS,"stein")
# Erker: Sandstein-Erdgeschoss mit Fugen, Gesims, gerundete Kanten
m=(a+b)/2; w=b-a
A(["C",a,-2.8,w,7.78,SA,"stein"]); A(["D",5.75,1.0,.05,"glas",WS] if 0 else ["F",5.75,2.02,.85,2.1,"zwei","kein"]); X(5.75,2.02,.82,.55,.04,WS,"holz"); A(["F",7.0,2.65,.72,1.5,"kreuz","kein"])
for y in(2.45,2.83,3.21,3.59,3.97,4.3): [X((u+v)/2,y,v-u,.03,.012,SD,"stein") for u,v in((a,5.28),(6.22,6.6),(7.4,b))]
X(7.0,2.54,.9,.1,.1,"#c4a48e","stein"); X(m,4.42,w,.1,.05,SD,"stein"); X(m,4.52,w,.32,.03,"#bd9c85","stein"); X(m,4.84,w+.1,.08,.1,SD,"stein"); X(m,4.92,w+.24,.12,.2,"#c0a18b","stein")
fen(m,5.18,1.25,1.95,"kreuz"); X(m,6.02,1.25,.09,.05,WS,"holz")
X(m,7.62,w,.1,.08,CR,"stein"); X(m,7.72,w,.3,.04,CR,"putz"); X(m,8.02,w+.2,.1,.18,WS,"stein"); X(m,8.12,w+.26,.05,.24,"#9aa2ac","metall"); fen(m,8.3,1.25,1.64)
# Terrasse mit anthrazitem Sockel und Stahlgelaender
X(4.0,-2.8,8.0,4.66,1.35,AN,"putz",0); X(4.0,1.86,8.1,.1,1.42,"#d8d2c6","stein"); 
for k in range(4): X(4.0,2.2+k*.24,7.9,.025,.025,RE,"metall",1.33)
A(["X",.1,1.96,.04,1.0,.04,RE,"metall",1.32,{"n":7,"dx":1.3}]); [X(x,2.92,.04,.04,1.3,RE,"metall") for x in(.08,7.92)]
A(["X",6.35,1.5,.5,1.7,.4,"#46563f","putz",1.4,{"n":2,"dx":1.35}]); A(["X",6.35,3.2,.28,.6,.26,"#4e5f46","putz",1.46,{"n":2,"dx":1.35}])
# Fallrohre, Kehle, Traufe, Ziegelmansarde mit Zinkgaube
for x in(.22,L-.25): X(x,-1.4,.11,11.7,.13,"#c3c8ce","metall")
X(L/2,10.12,L,.2,.12,"#dcdcda","putz"); X(L/2,10.32,L,.2,.3,"#d3d4d4","putz"); X(L/2,10.52,L,.12,.55,"#c6c8ca","putz"); X(L/2,10.64,L,.17,.68,"#565c66","metall")
A(["N",0,10.8,L,2.5,TI,"ziegel",.3])
for x in(1.7,m,11.4):
    X(x,11.0,1.45,1.75,.42,ZI,"schiefer"); X(x,11.15,1.0,1.4,.03,WS,"holz",.42); [X(x+s*.23,11.24,.36,1.22,.02,DK,"metall",.45) for s in(-1,1)]; X(x,11.82,.9,.05,.03,WS,"holz",.46); X(x,12.75,1.7,.12,.6,"#76828f","metall")
speichern({"id":273830762,"a":"Friedhofstraße 22","col":WA,"roof":TI,"rt":"ziegel","st":1,"sv":0,"shop":None,"why":"c5046cf4","f":{"kante":[[607.2,398.8],[597.1,407.4]],"eck":[0,-2.8,10.8,L,-2.8,10.8],"st":CR,"fr":WS,"so":None,"la":None,"tu":WS,"h0":6.0,"h":3.4,"n":3,"ax":3,"w":"sprossen","ws":[1.15,1.95],"li":[],"el":e}})
