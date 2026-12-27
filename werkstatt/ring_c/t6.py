from basis import *; import math
from t3 import bf
# --- Luisenstr. 32 (Knick bei x=30.7)
C="#edcb90"; S_="#efe6d2"; G_="#4f6155"; o=30.7; DK="#6b3a30"
def reihe(xs,ys,b=1.15): return [fr(xs,y,b,hh,"kreuz","flach",S_,gitter=True) for y,hh in ys]
Y3=((5.6,2.1),(9.1,2.0),(12.4,1.8)); st=[2.6,28.6]
el=[["C",o,-.3,14.4,5.0,"#ece4d2","quader"],["X",o+7.2,0,14.4,.35,.1,"#cfc3ae","stein"],["X",o+7.2,1.85,14.4,.18,.12,S_,"stein"],["D",o+1.15,1.1,2.4,None,"#7d4332"],["X",o+1.15,2.5,1.5,.14,.16,S_,"stein"],["F",o+1.15,3.0,.85,1.2,"kreuz","flach"],
 [["X",x,.55,1.1,1.0,.05,"#3c4a42","metall"] for x in(o+3.4,o+6.0,o+9.0,o+12.6)],fr([o+3.4,o+6.0,o+9.0,o+12.6],2.45,1.15,1.95,"kreuz","flach",S_,gitter=True),gurt(o,14.4,4.95,S_,.3,.2),
 reihe([o+1.15,o+12.6],Y3),reihe([o+3.4],Y3[1:]),reihe([o+9.0],Y3[2:]),R("F",[o+3.4,o+6.0,o+9.0],5.35,1.15,2.35,"kreuz","flach"),balk(o+6.2,5.3,7.6,S_,"eisen",4,.95),R("F",[o+6.0,o+9.0],8.85,1.15,2.25,"kreuz","flach"),balk(o+7.5,8.8,4.6,S_,"eisen",3,.9),["F",o+6.0,12.1,1.15,2.1,"kreuz","flach"],balk(o+6.0,12.05,2.6,S_,"eisen",2,.8),
 kranz(o,14.4,15.6,S_,1.0,.8,mat="stein"),
 laden(.8,8.6,3.9,[(3,"S"),(1.6,"D"),(3,"S")],"#ded3bd",so="#b9ae9a",pw=.4,rahm="#e9e6df"),["X",4.7,3.9,8.0,.22,1.0,G_,"metall"],["X",2.6,.5,2.4,2.2,.06,"#d9e2dc","metall",.1],["T",2.6,2.2,2.2,.4,"WINKELMANN",None,"#b3322a"],
 ["C",8.9,-.3,10.4,4.4,"#d5c8b0","putz"],[["X",x,0,.75,3.6,.35,"#cdbfa6","stein"] for x in(9.3,12.2,15.1,18.9)],["D",10.7,1.7,3.0,"glas","#6b3340"],["P",13.6,1.9,3.2],["P",17.0,2.7,3.0],[["X",17.0,.18*k,2.6,.18,1.5-.35*k,"#cfc6b8","stein"] for k in range(4)],[["X",13.6,.18*k,1.8,.18,1.4-.35*k,"#cfc6b8","stein"] for k in range(4)],["T",10.7,3.45,1.7,.5,"GETRÄNKE","#a8313a","#f0ece2"],["T",13.6,3.5,2.6,.4,"Luisen-Passage",None,"#55504a"],["T",17.0,3.5,2.6,.75,"L","#17181a","#c9c2b2"],["Z",19.25,2.6],
 ["X",14.1,3.95,11.2,.3,2.3,"#d8d2c6","putz"],["X",14.1,4.25,11.4,.16,2.45,"#3f4c44","metall"],["B",14.1,4.95,8.6,"eisen"],
 laden(19.7,30.3,3.7,[(4,"S"),(3,"S"),(1.6,"S"),(2,"S")],"#eceae4",so="#e8e4da",pw=.16,rahm="#f2f0ea",kampf=False),["X",25.0,3.7,10.8,.3,.9,"#3b3531","metall"],["X",25.0,4.0,10.8,.55,.25,"#c9bf8e","metall"],["T",21.6,2.75,3.0,.45,"PHYSIOTHERAPIE","#1c1d1f","#f2f0ea"],["T",24.9,2.75,2.6,.45,"SCHMERZTHERAPIE","#1c1d1f","#f2f0ea"],["X",21.6,.6,3.2,1.5,.05,"#d9b39a","putz",.1],["X",29.3,.6,1.6,1.5,.05,"#cfa38f","putz",.1],
 gurt(0,30.7,5.25,S_,.2,.1),reihe([6.6,10.4,14.2,18.0,21.8,25.4],Y3),[["F",x,y-.25,1.15,hh+.25,"kreuz","flach"] for x in st for y,hh in Y3],[balk(x,y-.3,3.0,S_,"eisen",2,.85) for x in st for y,hh in Y3],kranz(0,30.7,15.6,S_,1.0,.8,mat="stein"),["X",30.6,.2,.14,15,.14,"#a58a5e","metall"]]
h(264956753,C,"#5e4a42","ziegel",6,el,gw=S_,fr="#6e3b2e",h0=5.0,oh=3.5,n=3,ax=12,w="kreuz",ws=[1.15,2.0],shop="Luisen-Passage",kante=[[-74.8,-389.7],[-64.0,-361.06],[-56.6,-348.74]])
# --- Luisenstr. 34 Stadtbuecherei: Nordseite 0..15, Westfront 15..31.7
C="#e4cd96"; S_="#efe6cf"; g="#2f4338"; w=15.0
def la(x,y,b,hh): return [["X",x+s*(b/2+.3),y-.03,.5,hh+.06,.07,g,"holz"] for s in(-1,1)]
def fl(xs,y,b,hh,**k): return [fr(xs,y,b,hh,"kreuz","flach",S_,ohne=True,**k)]+[la(x,y,b,hh) for x in xs]
el=[[["X",7.5,.6+.42*k,15,.05,.03,D(C,.86),"putz"] for k in range(7)],["X",7.5,-.3,15,.6,.1,"#c9b78e","stein"],["D",2.0,1.9,2.9,None,"#2f4a3c"],bogen(2.0,2.1,1.9,.95,S_,.2,.3),["X",2.0,3.35,3.0,.1,1.5,"#2c3a34","metall"],["T",2.0,3.75,3.6,.4,"STADTBÜCHEREI",None,"#3a3a34"],["Z",3.9,2.6],bf([6.2,9.4,12.6],1.2,.8,1.9,S_),
 gurt(0,15,4.05,S_,.24,.14),fl([2.0,4.75,7.5,10.25,13.0],4.6,1.0,2.0),gurt(0,15,7.15,S_,.18,.1),fl([2.0,4.75,7.5,10.25,13.0],7.7,1.0,1.75),kranz(0,15,10.4,S_,1.0,.7),
 [["X",w+x,-.3,3.0,11,.02,C,"putz"] for x in(1.6,15.2)],["X",w+8.4,-.6,16.8,.7,.12,"#b9a583","stein"],bf([w+4.9,w+7.3,w+9.7,w+12.1],.7,1.1,2.4,S_),bf([w+1.6,w+15.2],.8,.9,2.1,S_),
 [["X",w+3.4+2.5*k,0,.42,3.35,.45,"#efe7d3","stein",1.6] for k in range(5)],[["X",w+3.4+2.5*k,3.1,.6,.25,.6,S_,"stein",1.53] for k in range(5)],["X",w+8.4,3.35,10.8,.5,2.3,S_,"stein"],["X",w+8.4,3.85,11.1,.14,2.45,S_,"stein"],[["B",w+4.9+2.45*k,4.0,2.4,"stein"] for k in range(4) if 0],[["X",w+3.4+2.5*k,3.99,.45,1.05,.4,"#efe7d3","stein",1.95] for k in range(5)],[["X",w+3.95+.36*k,4.1,.16,.75,.16,"#efe7d3","stein",2.08] for k in range(26)],["X",w+8.4,4.85,10.4,.15,.3,S_,"stein",2.0],
 [["F",w+x,4.05,1.2,2.55,"kreuz","flach","ohne"] for x in(4.9,7.3,9.7,12.1)],fl([w+1.6,w+15.2],4.6,1.0,2.0),["X",w+11.4,4.6,1.5,4.6,.06,"#eceae6","putz",.9],gurt(w,16.8,7.15,S_,.18,.1),fl([w+1.6,w+4.9,w+8.5,w+12.1,w+15.2],7.7,1.0,1.75),["B",w+8.5,7.65,3.2,"eisen"],["X",w+8.5,7.4,3.4,.18,1.0,S_,"stein"],kranz(w,16.8,10.4,S_,1.0,.7),[["U",w+x,11.0,1.2,1.2] for x in(3.4,7,10.6,14)]]
h(264958348,C,"#5a4c48","schiefer",6,el,gw=S_,fr="#eceadf",so="#c9b78e",tu="#2f4a3c",h0=4.0,oh=3.1,n=2,ax=5,w="kreuz",ws=[1.0,1.9],shop="Stadtbibliothek",kante=[[-53.5,-470.6],[-68.4,-469.0],[-73.5,-453.1]])
# --- Luisenstr. 36: Terrassenhaus auf Stuetzen
C="#e2bd73"; W="#e8e6e0"
el=[["C",0,-.6,20.6,3.7,"#6b655e","putz"],[["P",1.75+3.42*k,2.7,2.7] for k in range(6)],[["X",.25+3.42*k if k<6 else 20.35,-.5,.42,3.4,.9,"#cbbfa6","putz"] for k in range(7)],["X",10.3,2.85,20.6,.35,1.5,W,"putz"],["B",10.3,3.2,20.2,"eisen"],[["S",1.75+3.42*k,3.4,3.1,2.5] for k in range(6)],[["X",.1+3.42*k,3.2,.2,2.9,.12,W,"metall"] for k in range(7)],["M",10.3,6.0,19.6,"#d8663a"]]
for k in range(5):
    y=6.2+2.72*k; el+=[["X",10.3,y-.2,20.6,.22,1.45,W,"putz"],[["X",.0+x,y+.05,3.2,.85,.07,"#ece9df","metall",1.36] for x in(1.8,5.22,8.64,12.06,15.48,18.8)],["X",10.3,y+1.0,20.4,.06,.08,"#6f7478","metall",1.36],[["F",x,y+.08,2.3,2.2,"zwei","kein"] for x in(1.9,5.3,8.7,12.1,15.5,18.9)],[["X",x,y,.12,2.5,1.4,"#d8d3c6","putz"] for x in(6.95,13.75)]]
el+=[["X",10.3,19.55,20.6,.3,1.6,W,"putz"],["X",10.3,19.85,20.6,.12,1.7,"#6a6c6e","metall"]]
h(264958918,C,"#8b8a86",None,0,el,gw="#d9cdb4",fr="#f0efea",h0=3.2,oh=2.8,n=6,ax=6,w="zwei",ws=[2.2,2.2],shop="Ganesha")
# --- Ludwig-Wilhelm-Platz 3 Augusta-Apotheke: Ost 0..15.8, Eckerker, Nord 18.4..24, Eckerker, West 26.6..42
C="#cdb68d"; S_="#c4ad86"; D2="#4c5058"; Y3=((5.6,2.2),(9.5,2.1),(13.3,1.95))
def seit(o,w,xs,bk):
    e=[["C",o,4.6,w,12.4,"#e6dcc6","putz"],laden(o+.2,o+w-.2,4.0,[(3,"S"),(1.6,"D"),(3,"S"),(3,"S"),(1.6,"H"),(3,"S")],"#c9b28a",so="#a08a68",mat="quader",pw=.5,rahm="#4a4540"),gurt(o,w,4.7,S_,.4,.3)]
    for y,hh in Y3: e+=[fr([o+x for x in xs if x not in bk],y,1.05,hh,"zwei","flach",S_,dach="gerade" if y<13 else None),[["F",o+x,y-.3,1.1,hh+.3,"zwei","flach"] for x in bk],[balk(o+x,y-.35,2.3,S_,"eisen",2,.8) for x in bk],gurt(o,w,y+hh+.75,S_,.22,.14)]
    return e+[kranz(o,w,17.0,S_,1.2,.6,mat="stein"),mans(o,w,17.05,2.7,[(o+x,1.1,1.6) for x in xs],D2)]
def ecke(o,w=2.6):
    m=o+w/2; e=[["C",o,-.2,w,4.9,C,"quader"],["D",m,1.3,3.3,"glas","#4a4540"],["X",m,3.35,1.9,.2,.2,S_,"stein"],["E",o+.12,4.8,w-.24,12.0,.7],["K",m-.7,4.8,.35,.9,.7,S_],["K",m+.7,4.8,.35,.9,.7,S_]]
    for y,hh in Y3: e+=[["F",m,y,1.5,hh,"eins","flach"],["X",m,y-.95,1.9,.8,.09,D(S_,.93),"stein",.7],[["X",m-.7+.23*k,y-.85,.1,.6,.07,"#ddcba6","stein",.79] for k in range(7)],["X",m,y-.2,w-.1,.16,.16,S_,"stein",.7],["X",m,y+hh+.35,w-.1,.22,.18,S_,"stein",.7]]
    return e+[["X",m,16.7,w,.35,1.1,S_,"stein"],["N",o,17.05,w,2.8,D2,"schiefer",.9],["U",m,17.5,1.2,1.6]]
o=18.4; el=[seit(0,15.8,[1.6,4.6,7.7,10.9,14.0],[4.6,10.9]),ecke(15.8),["C",o,-.2,5.6,17.1,C,"quader"],["S",o+2.8,.55,4.5,3.0],["X",o+2.8,.35,4.7,.2,.2,S_,"stein"],["X",o+2.8,1.0,.09,2.5,.06,"#4a4540","metall"],["T",o+2.8,4.05,4.0,.42,"AUGUSTA APOTHEKE",None,"#8a6a34"],gurt(o,5.6,4.7,S_,.4,.3)]
for y,hh in Y3: el+=[fr([o+1.2,o+4.4],y,1.15,hh,"kreuz","flach",S_,brust=.5),["X",o+2.8,y,.75,hh,.05,D(C,.93),"stein"],gurt(o,5.6,y+hh+.75,S_,.25,.16)]
el+=[kranz(o,5.6,17.0,S_,1.2,.5,mat="stein"),mans(o,5.6,17.05,2.7,[(o+1.4,1.1,1.6),(o+4.2,1.1,1.6)],D2),ecke(24.0),seit(26.6,15.4,[1.5,4.5,7.6,10.7,13.8],[4.5,10.7])]
h(263289108,C,"#4c5058","schiefer",1,el,gw=S_,fr="#f3f2ee",so="#a08a68",h0=4.7,oh=4.0,n=3,ax=5,w="zwei",ws=[1.1,2.1],shop="Augusta-Apotheke",kante=[[256.9,178.8],[248.4,165.4],[246.0,164.3],[240.5,165.5],[239.2,167.8],[241.6,183.0]])
# --- Lichtentaler Str. 35 weiss-rot modern
C="#dcdedf"; RD="#b4553f"; DK="#2c3135"; w=25.0
def xf(x,y,b,hh): return [["X",x,y,b+.16,hh+.16,.05,"#eef0f0","metall"],["X",x-b/4+.02,y+.08,b/2-.06,hh,.07,"#2b3641","metall"],["X",x+b/4-.02,y+.08,b/2-.06,hh,.07,"#2b3641","metall"]]
el=[["C",0,-.6,w,4.8,DK,"metall"],[["S",1.6+3.1*k,.3,2.6,3.1] for k in range(8)],[["X",.1+3.1*k,-.3,.4,3.9,.7,"#9aa0a4","putz"] for k in range(9)],["X",w/2,3.5,w,.3,1.5,"#4a4d50","metall"],["C",0,3.8,w,3.0,RD,"putz"],["X",w/2,3.8,w,1.0,.5,RD,"putz"],[xf(1.7+3.1*k,4.95,2.4,1.5) for k in range(8)]]
for k in range(4):
    y=6.95+2.85*k
    for j in range(3):
        o=.4+8.4*j; el+=[["X",o+2.1,y-.12,4.4,.2,.75,"#c4c8ca","putz"],["X",o+2.1,y+.08,4.2,.85,.65,RD,"putz"],xf(o+2.1,y+1.0,3.6,1.45)]+([xf(o+5.55,y+1.0,1.3,1.35),xf(o+7.25,y+1.0,1.0,1.35),["X",o+6.3,y+.82,3.0,.12,.12,"#b9bdc0","stein"]] if o+7<w else [])
        if k==0: el+=[["X",o-.05,6.8,.25,11.6,.8,"#e6e8e9","putz"],["X",o+4.25,6.8,.25,11.6,.8,"#e6e8e9","putz"]]
el+=[["X",w/2,18.35,w,.75,.85,RD,"putz"],["X",w/2,19.1,w,.2,1.0,"#d0d3d4","metall"]]
h(284222359,C,"#8c8d8c",None,2,verschiebe(el,16.5),gw="#c9cccd",fr="#eef0f0",h0=3.9,oh=2.9,n=5,ax=7,w="zwei",ws=[1.8,1.5],shop="Augusta Textilreinigung",nurfront=True,kante=[[251.25,139.33],[271.5,175.56]])
