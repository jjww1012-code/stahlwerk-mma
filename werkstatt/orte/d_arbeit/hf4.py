from bau import *
WA="#d6ccbd"; BA="#a08a7f"; BE="#b9ada1"; HO="#4a3b37"; ME="#7c8c93"; WS="#e6e3da"; DK="#24262a"; RO="#c4c6c1"
e=[]; A=e.append; X=lambda *a:A(["X",*a]); C=17.15; E_=31.7
A(["C",0,0,E_,1.65,BA,"putz"]); X(E_/2,1.63,E_,.05,.03,"#6b5a53","putz")
FL=[1.65+2.75*k for k in range(5)]
def dreiteilig(x,y,b,h): A(["F",x,y,b,h,"zwei","kein"]); [X(x+s*b*.17,y,.09,h,.04,HO,"holz") for s in(-1,1)]; X(x,y-.09,b+.2,.09,.16,HO,"stein"); X(x,y+h,b+.08,.05,.05,HO,"holz")
for n,y in enumerate(FL):
    # Gebaeudeecke: Betonbalkon um die Ecke, Loggia dahinter
    if n<5:
        t=1.35; a=C-(.0 if n==0 else 1.0)
        X(19.25,y+.02,4.5,1.12,.1,BE,"stein",t-.1); X(19.25,y-.06,4.5,.12,t,"#8d8279","stein"); X(21.45,y+.02,.1,1.12,t,BE,"stein"); X(17.05+.1,y+.02,.1,1.12,t,BE,"stein")
        X(19.25,y+1.24,4.4,.05,.05,ME,"metall",t-.12)
        if n: X(16.65,y+.02,1.0,1.12,.1,BE,"stein",.9); X(16.65,y-.06,1.0,.12,.95,"#8d8279","stein"); X(16.15,y+.02,.1,1.12,.95,BE,"stein")
        A(["F",19.35,y+.12,2.0,2.1,"zwei","kein"]); X(17.5,y+1.15,.42,1.5,.95,"#d3c8b2","putz")
        dreiteilig(23.0,y+1.0,2.5,1.05); dreiteilig(27.9,y+1.0,2.5,1.05)
    if n==1: X(23.0,y+1.32,2.46,.74,.06,RO,"metall")
    # Strassenseite
    for x,b in((13.4,.6),(11.7,.95),(3.3,.95),(1.2,.95)): A(["F",x,y+1.0,b,1.1,"eins","kein"]); X(x,y+.92,b+.16,.08,.14,HO,"stein")
    A(["F",6.4,y+.7,1.3,1.5,"zwei","kein"]); X(6.4,y+.1,1.5,.9,.12,BE,"stein")
X(18.05,1.77,.65,2.05,.05,RO,"metall"); X(20.85,1.75,.75,1.75,.4,"#c9c2b6","metall")
# Treppenhausband aus hellem Glas
X(9.2,2.7,1.0,13.4,.12,"#c9d3d0","metall"); A(["X",8.7,2.7,.06,13.4,.16,WS,"metall",{"n":2,"dx":1.0}])
for k in range(10): X(9.2,3.1+k*1.4,1.0,.03,.14,"#8f9b99","metall")
# Eingang mit dunklem Vordach
A(["D",7.9,1.1,2.2,"glas","#3b3734"]); A(["S",9.0,.15,.8,2.05]); X(8.4,2.4,2.6,.22,1.3,"#3a3c42","metall"); X(9.75,1.5,.2,.3,.1,"#d6d6d2","metall")
# Garagenfront, Lueftungsgitter aus Betonformsteinen
A(["S",24.2,.05,4.2,1.35]); A(["X",22.1,.05,.09,1.4,.09,WS,"metall",{"n":5,"dx":1.05}]); X(24.2,.75,4.2,.09,.09,WS,"metall"); X(24.2,1.4,4.3,.07,.09,"#6b5a53","metall")
X(19.75,.28,2.55,1.0,.03,"#4c4745","stein"); A(["X",18.52,.26,.06,1.04,.08,"#b09a8c","stein",{"n":8,"dx":.352}]); A(["X",18.66,.26,.03,1.04,.06,"#b09a8c","stein",{"n":7,"dx":.352}]); [X(19.75,.26+k*.166,2.52,.05,.07,"#b09a8c","stein") for k in range(7)]
X(14.9,.72,1.0,.3,.03,"#4c4745","stein"); A(["X",14.42,.7,.07,.34,.06,"#b09a8c","stein",{"n":5,"dx":.24}]); X(14.9,1.02,1.05,.05,.06,"#b09a8c","stein"); X(14.9,.68,1.05,.05,.06,"#b09a8c","stein")
# Fallrohre, Handlauf der Garagenrampe, Traufe
X(16.95,1.7,.11,14.6,.13,"#cfc8ba","metall"); X(21.62,.1,.11,16.2,.13,"#c4b3a4","metall"); X(E_/2,16.34,E_,.26,.35,"#8d8279","metall")
speichern({"id":273830820,"a":"Friedhofstraße 4","col":WA,"roof":"#6b6562","rt":None,"st":0,"sv":0,"shop":None,"why":"4eacdd9d","f":{"kante":[[477.3,493.8],[463.3,503.7],[471.4,515.8]],"eck":[0,0,16.6,31.7,0,16.6],"st":"#cabfb0","fr":HO,"so":None,"la":None,"tu":"#3b3734","h0":1.65,"h":2.75,"n":5,"ax":8,"w":"zwei","ws":[2.5,1.05],"li":[],"el":e}})
