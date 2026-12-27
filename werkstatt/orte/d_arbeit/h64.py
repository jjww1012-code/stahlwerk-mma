from bau import *
WA="#d3ccb8"; ST="#b9ab90"; BR="#7f6a55"; SO="#76624f"; LA="#c9bfa8"; DK="#25211f"; WS="#e9e6de"
e=[]; A=e.append; X=lambda *a:A(["X",*a])
AX=[5.65,8.25,10.8,13.4]
# Sockel
for a,b in((0,1.15),(4.25,15)): X((a+b)/2,0,b-a,.98,.07,SO,"putz"); X((a+b)/2,.98,b-a,.05,.1,"#8c7863")
A(["X",8.3,.2,1.0,.42,.09,"#3a322b","metall",{"n":3,"dx":2.55}])
# Eckpilaster links, Fallrohr
X(.68,1.03,.8,3.7,.06,"#dcd5c2","putz"); X(.68,5.05,.8,6.9,.06,"#dcd5c2","putz"); X(14.7,1.03,.55,3.7,.06,"#dcd5c2","putz"); X(14.7,5.05,.55,6.9,.06,"#dcd5c2","putz")
X(.12,3.35,.17,8.8,.2,"#c4bca8","metall"); X(.12,3.2,.24,.18,.26,"#a89f8c","metall")
# Stichbogenportal: Gewaende, Bogen, tiefer Eingang mit Kaempfer und Oberlicht
def stich(b,h,s,n=10): return [[round(-b/2+b*k/n,3),round(h+s*(1-(2*k/n-1)**2),3)] for k in range(n+1)]
def rahmen(x,y,b,h,s,d,vor,col,mat="stein",ab=0):   # Rahmen mit Stichbogen aus einem Umriss
    a=stich(b,h,s); o=stich(b+2*d,h+d*.55,s*1.12); A(["Y",x,y,[[-b/2,0]]+a+[[b/2,0],[b/2+d,0]]+o[::-1]+[[-b/2-d,0]],vor,col,mat,ab])
A(["D",2.72,1.55,2.62,"holz","#7b6f60"]); A(["F",2.72,2.86,1.9,.62,"eins","kein"])
X(2.72,2.66,2.2,.09,.2,ST); X(2.72,2.75,2.36,.1,.28,ST); A(["Y",2.72,2.88,[[-.98,0],[.98,0],[.98,.5]]+stich(1.96,.5,.32)[::-1][1:-1]+[[-.98,.5]],.04,"#e2ddcf","putz"]); A(["T",2.72,3.2,1.7,.2,"KINDERKUNSTWERKSTATT",None,"#8a8071"])
for s in(-1,1): X(2.72+s*1.08,0,.24,3.4,.08,"#5d4b3f"); X(2.72+s*.5,.3,.42,2.1,.05,"#6d5c4c","holz"); 
A(["X",2.38,.35,.05,2.0,.09,"#cfc6b4","metall",{"n":4,"dx":.23}]); X(3.36,1.05,.05,.3,.1,"#b8974e","metall")
rahmen(2.72,0,2.45,3.42,.36,.29,.2,BR); X(1.35,0,.36,.55,.26,"#6c5847"); X(4.09,0,.36,.55,.26,"#6c5847"); X(2.72,0,2.4,.12,.3,"#8f8371")
# vier Stichbogenfenster mit Steinrahmen, darunter Schaukasten
for x in AX:
    A(["F",x,1.98,1.32,1.62,"zwei","kein"]); rahmen(x,1.03,1.34,2.5,.2,.2,.1,ST); A(["Y",x,3.42,[[-.67,.0],[-.67,.12]]+stich(1.34,.11,.2)[1:-1]+[[.67,.12],[.67,0]]+[[.4,.14],[0,.19],[-.4,.14]],.03,WS,"metall"])
    X(x,1.9,1.4,.07,.16,ST)
    X(x,1.05,1.34,.82,.13,BR,"holz"); X(x,1.14,1.14,.64,.02,"#dfe3e2","metall",.13); X(x-.26,1.2,.46,.5,.01,"#f3f1ea","metall",.15); X(x+.3,1.24,.38,.44,.01,"#5d7f9b","metall",.15); X(x,1.86,1.42,.05,.19,"#8c7863","holz")
    for s in(-1,1): X(x+s*.8,3.0,.05,.12,.16,"#4b443c","metall"); X(x+s*.8,2.05,.05,.12,.16,"#4b443c","metall")
# Gurtgesims
X(7.5,4.66,15,.07,.07,"#a08f76"); X(7.5,4.73,15,.09,.14,ST); X(7.5,4.82,15,.13,.22,"#d8ceb8"); 
A(["Y",2.35,4.55,[[0,.05],[.95,-.3],[.95,-.38],[-.05,.0]],.1,"#6b6558","metall",.02])
# Obergeschosse: Fenster mit Steinrahmen, Klapplaeden, Bruestungsgitter
for y,h in((5.02,2.05),(8.7,2.0)):
    for x in [2.72]+AX:
        A(["F",x,y,1.02,h,"kreuz","kein","ohne"])
        for s in(-1,1):
            X(x+s*.58,y,.15,h+.12,.09,ST); X(x+s*.93,y+.03,.52,h-.02,.05,LA,"holz",.03); X(x+s*.93,y+.12,.36,.42,.015,"#bdb299","holz",.08); X(x+s*.93,y+.66,.36,h-.86,.012,"#9b917d","holz",.08)
            A(["X",x+s*.93,y+.0,.02,.02,.02,LA,"holz"]) if 0 else None
        X(x,y+h,1.34,.15,.11,ST); X(x,y+h+.15,1.5,.06,.17,"#cbbfa6")
        X(x,y+.36,1.0,.04,.13,DK,"metall"); X(x,y+.05,1.0,.03,.13,DK,"metall"); X(x,y+.1,.96,.24,.02,"#302b2b","metall",.09)
    if y>8: X(7.5,y-.12,15,.1,.12,ST)
# Traufgesims
X(7.5,11.72,15,.1,.1,ST); X(7.5,11.82,15,.14,.22,"#d8ceb8"); X(7.5,11.96,15,.12,.34,ST); X(7.5,12.3,15,.16,.5,"#77706a","metall"); A(["K",.4,12.3,.14,.22,.42,ST,{"n":20,"dx":.745}])
speichern({"id":263896313,"a":"Lichtentaler Straße 64","col":WA,"roof":"#6a5148","rt":"ziegel","st":6,"sv":2,"shop":"Kinderkunstwerkstatt","why":"9caeea60","f":{"eck":[0,0,12.5,15,0,12.5],"st":ST,"fr":WS,"so":None,"la":None,"tu":"#7b6f60","h0":4.8,"h":3.4,"n":2,"ax":5,"w":"kreuz","ws":[1.0,2.0],"li":[],"el":e}})
