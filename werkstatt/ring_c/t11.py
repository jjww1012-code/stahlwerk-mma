from basis import *; import math
W_="#f0eee8"; GL="#2b3641"
def e(LF,H): return [0,0,H,LF,0,H,0,LF]
def lo(x,y,b,hh,c): return [["X",x+s*(b/2+.3+.02),y-.03,.5,hh+.06,.07,c,"holz"] for s in(-1,1)]          # offene Laeden
def lz(x,y,b,hh,c): return [[["X",x+s*b/4,y,b/2-.03,hh,.07,c,"holz"] for s in(-1,1)],[["X",x+s*b/4,y+hh*k,b/2-.12,.04,.09,D(c,.85),"holz"] for s in(-1,1) for k in(.33,.66)]]  # geschlossene Laeden
def wi(x,y,b,hh,art,rc,l=None,zu=False,ra=True):   # Fenster mit Steinrahmen, Bank und Laeden
    r=[["F",x,y,b,hh,art,"kein","ohne"],["X",x,y-.16,b+.44,.15,.16,rc,"stein"]]
    if ra: r+=[["X",x,y+hh,b+.36,.18,.09,rc,"stein"]]+[["X",x+s*(b/2+.09),y,.18,hh,.08,rc,"stein"] for s in(-1,1)]
    if zu: r+=lz(x,y,b,hh,l)
    elif l: r+=lo(x,y,b+.3,hh,l)
    return r
def rohr(x,y0,y1,c="#5a4a42"): return ["X",x,y0,.12,y1-y0,.12,c,"metall"]
def trauf(x,w,y,c,r="#5c5552"): m=x+w/2; return [["X",m,y-.36,w,.24,.5,c,"holz"],["X",m,y-.12,w,.14,.66,r,"metall"]]
def tor(x,y0,b,hh,rc,c,s=.3):   # rundbogiges Holztor mit Steinrahmen (hh = Kaempferhoehe ueber y0)
    a=[[math.cos(math.pi*k/8)*b/2,math.sin(math.pi*k/8)*b/2] for k in range(9)]
    return [["Y",x,y0,[[b/2,0]]+[[p,q+hh] for p,q in a]+[[-b/2,0]],.05,c,"holz",.02],[["X",x+q*b/5,y0,.03,hh+b*.3,.03,D(c,.75),"holz",.07] for q in(-2,-1,0,1,2)],bogen(x,y0+hh,b,b/2,rc,.16,s),[["X",x+q*(b/2+s/2),y0,s,hh,.16,rc,"stein"] for q in(-1,1)]]

# --- Schlossstr. 8: apricot, dunkelrote Laeden, Bossen-Erdgeschoss mit Rundboegen; Westfront 3 Geschosse, Burgstrasse 2 Geschosse
C="#dfb88c"; S_="#eadfc8"; L_="#6e3c34"; RO="#9a5f54"; w=23.8
el=[["C",0,-.8,w,3.85,"#d9b288","quader"],["X",4.2,-.9,8.4,1.0,.08,RO,"stein"],["X",8.4+7.7,-.9,15.4,1.5,.08,RO,"stein"],gurt(0,w,3.2,S_,.2,.1),gurt(0,w,6.95,S_,.18,.09)]
for x in(2.3,6.1): el+=wi(x,4.3,1.0,1.8,"kreuz",S_,L_)+wi(x,7.75,1.0,1.65,"kreuz",S_,L_)
for x in(11.1,14.9,18.6,22.0): el+=wi(x,4.3,1.1,1.8,"kreuz",S_,L_)+wi(x,7.75,1.1,1.65,"kreuz",S_,L_)
el+=[["F",2.4,.9,.9,1.6,"bogen","kein","ohne"],bogen(2.4,2.05,.9,.45,S_,.14,.22),tor(6.1,.05,1.2,1.9,S_,"#39483a"),["F",11.1,1.0,1.1,1.75,"bogen","kein","ohne"],bogen(11.1,2.2,1.1,.55,S_,.14,.24),["B",11.1,1.0,1.1,"gitter"],tor(14.9,.1,1.7,1.7,S_,"#a5573c"),tor(18.6,.35,1.6,1.6,S_,"#a5573c"),["F",22.0,1.6,1.0,1.2,"bogen","kein","ohne"],bogen(22.0,2.3,1.0,.5,S_,.14,.22),["X",7.4,1.3,.5,.6,.1,"#3a3a3a","metall"]]
o=23.8
el+=[["X",o+2.7,.0,5.4,1.75,.08,RO,"stein"],["X",o+6.6,1.0,2.4,1.7,.08,RO,"stein"],["X",o+9.4,1.8,3.2,1.9,.08,RO,"stein"],gurt(o,11,6.95,S_,.18,.09)]
el+=wi(o+2.1,7.65,1.15,1.75,"zwei",S_,L_,True)+wi(o+2.1,4.35,1.15,1.75,"zwei",S_,L_,True)+wi(o+5.7,7.7,1.1,1.6,"kreuz",S_,L_)+wi(o+9.0,7.7,1.1,1.6,"kreuz",S_,L_)+wi(o+9.0,4.35,1.1,1.7,"kreuz",S_,L_)
el+=[["B",o+9.0,7.7,1.05,"gitter"],[["X",o+9.0+k*.17,4.35,.03,1.7,.03,"#2c2c2e","metall",.1] for k in(-2,-1,0,1,2)],["X",o+3.9,3.0,.5,.25,.05,"#5e5e58","metall"],["X",o+6.3,3.6,.4,.35,.05,"#6e6a60","metall"],["T",o+3.6,6.35,.8,.22,"Burg-Str.","#2a4a86","#f2f2f2"]]
p=34.8
el+=[["C",p,6.9,5.7,3.6,"#d8bd84","backstein"],["C",p,3.0,5.7,3.9,"#c4ae8c","quader"],gurt(p,5.7,6.95,S_,.26,.14),["F",p+.95,8.0,.45,1.3,"eins","kein","ohne"],["X",p+.95,7.86,.7,.14,.12,S_,"stein"]]+wi(p+3.5,7.7,1.05,1.65,"kreuz",S_,L_)+wi(p+1.35,4.7,.95,1.7,"zwei",S_)+[[["X",p+1.35+k*.17,4.7,.03,1.7,.03,"#2c2c2e","metall",.1] for k in(-2,-1,0,1,2)],["X",p+.05,3.4,.35,6.8,.1,S_,"stein"],["X",p+5.55,4.0,.35,6.2,.1,S_,"stein"],["X",p+2.85,9.75,5.7,.4,.3,S_,"stein"]]
el+=[rohr(8.3,-.4,10.0),rohr(34.7,3.4,10.0),trauf(0,8.4,10.3,"#8a6a50"),trauf(8.4,15.4,10.3,"#8a6a50"),trauf(o,11,10.3,"#8a6a50"),["U",2.6,10.9,.9,1.0],["U",6.0,10.9,.9,1.0]]
h(265135309,C,"#a4553e","ziegel",6,el,eck=e(40.5,10.5),gw=S_,fr="#8a4a3c",so=RO,h0=3.6,oh=3.4,n=2,ax=4,w="kreuz",ws=[1.1,1.7],kante=[[93.3,-481.2],[90.1,-473.8],[95,-459.1],[104.5,-463],[109.5,-466.6]],nurfront=True)

# --- Schlossstr. 10: helle Villa, weisse Laeden, Sandsteinsockel, Portal links, zwei Balkone, Mansarde mit Gauben
C="#dccfae"; S_="#cdbd98"; RS="#a87564"; A=[1.55,4.75,7.95,11.15,14.35]
el=[["C",0,-1.2,15.9,3.4,RS,"quader"],["X",7.95,2.1,15.9,.22,.14,"#b98c78","stein"],[["X",x,.95,.9,.6,.05,"#332f2e","metall"] for x in A[1:4]],["X",14.35,-1.0,2.5,2.5,.05,"#4a332e","holz"],["X",14.35,1.5,2.9,.25,.14,"#b98c78","stein"],[["X",14.35+s*1.38,-1.1,.26,2.6,.14,"#b98c78","stein"] for s in(-1,1)]]
el+=[["X",1.55,.7,2.5,4.4,.1,S_,"stein"],tor(1.55,1.0,1.3,2.35,"#c3b28c","#3a2a24",.32),[["X",1.55+s*1.15,1.0,.3,3.9,.2,S_,"stein"] for s in(-1,1)],[["Y",1.55+s*.72,4.2,[[.22*math.cos(math.pi*k/5),.22*math.sin(math.pi*k/5)] for k in range(10)],.16,"#bfae88","stein"] for s in(-1,1)],["X",1.55,5.0,2.9,.22,.42,S_,"stein"],["X",1.55,.75,1.8,.25,.55,"#b98c78","stein"],["X",1.55,3.35,1.25,.1,.06,"#c9b98f","holz",.05]]
for x in A[1:]: el+=wi(x,3.05,1.1,2.05,"kreuz",S_,W_)+[["K",x-.6,2.9,.2,.3,.16,S_],["K",x+.6,2.9,.2,.3,.16,S_],["X",x,3.0,1.2,.22,.22,"#2c2c2e","metall",.1]]
el+=[gurt(0,15.9,6.55,S_,.3,.2)]
for k,x in enumerate(A):
    b=k in(1,3); el+=wi(x,7.25 if b else 7.75,1.1,2.8 if b else 2.3,"kreuz",S_,W_)+[["X",x,10.55,1.9,.16,.3,S_,"stein"],["X",x,10.3,1.6,.25,.16,S_,"stein"]]
    el+=balk(x,7.15,2.9,S_,"eisen",2,1.0) if b else [["X",x,7.65,1.15,.22,.2,"#2c2c2e","metall",.1]]
el+=[gurt(0,15.9,11.6,S_,.16,.08),kranz(0,15.9,12.9,S_,1.2,.55),mans(0,15.9,12.95,2.7,[(A[0],1.0,1.5),(A[1],1.0,1.5),(A[3],1.0,1.5),(A[4],1.0,1.5)],"#55504c","schiefer",.5,ug="#cfc3a4"),["X",A[2],12.95,2.0,2.4,.7,S_,"stein"],["X",A[2],13.3,1.05,1.6,.06,W_,"holz",.7],[["X",A[2]+s*.26,13.38,.42,1.42,.03,GL,"metall",.75] for s in(-1,1)],["Y",A[2],15.35,[[-1.2,0],[1.2,0],[.8,.45],[.3,.75],[-.3,.75],[-.8,.45]],.8,S_,"stein"]]
# Rueckseite zur Burgstrasse: Sandsteinloggia mit zwei Boegen
hof=[["C",0,-.5,10.4,14.5,"#d9c5a0","putz"],[wi(x,y,1.05,1.8,"kreuz","#cdbd98",W_) for x in(1.9,5.2,8.5) for y in(6.6,10.0)],gurt(0,10.4,6.0,"#cdbd98",.22,.12),kranz(0,10.4,13.4,"#cdbd98",.9,.5)]
h(265135312,C,"#55504c","schiefer",6,el,eck=e(15.9,12.9),gw=S_,fr=W_,la=W_,so=RS,h0=5.6,oh=4.2,n=2,ax=5,w="kreuz",ws=[1.1,2.1],kante=[[100.7,-495.3],[93.3,-481.2]],nurfront=True,el2=[w2([.86,.51],10.4,hof)])

# --- Baederstr. 4 Hotel Bischoff: grau, weisse Rahmen, geschweifte Balkone, schwarzer Granitsockel
C="#a9abb4"; S_="#e4e4e6"; RB="#6a3c30"; BL="#2b2d30"; A=[2.5,6.95,11.0]
def rb4(x,y,b,hh,art="kreuz"): return [["F",x,y,b,hh,art,"kein"],[["X",x+s*(b/2+.17),y-.05,.34,hh+.05,.1,S_,"stein"] for s in(-1,1)],["X",x,y+hh,b+.68,.32,.1,S_,"stein"]]
def bank(x,y,b): return ["X",x,y-.2,b+.9,.2,.2,S_,"stein"]
def schw(x,y,w=3.2):   # geschweifter Balkon: Platte und Gitter in drei Tiefen
    r=[["Y",x,y-.22,[[-w/2,0],[w/2,0],[w/2,.22],[-w/2,.22]],.55,"#d5d6d9","putz"],["X",x,y-.22,w*.66,.22,.35,"#d5d6d9","putz",.55],["X",x,y-.36,w*.6,.16,.7,"#c9cacd","putz"],[["K",x+s*w*.36,y-.22,.2,.75,.45,"#c9cacd"] for s in(-1,1)]]
    for u,v,t in((-w/2,-w/3,.52),(-w/3,w/3,.86),(w/3,w/2,.52)): r+=[["X",x+(u+v)/2,y+.95,v-u,.06,.06,BL,"metall",t],["X",x+(u+v)/2,y+.06,v-u,.05,.05,BL,"metall",t],["X",x+u+.05,y+.06,.035,.9,.035,BL,"metall",t,{"n":max(2,int((v-u)/.18)),"dx":round((v-u-.1)/max(1,int((v-u)/.18)-1),3)}]]
    return r
el=[["X",6.95,-.7,13.9,1.35,.08,"#36383b","stein"],["C",0,.6,13.9,3.6,C,"quader"],[[rb4(x,1.1,1.45,2.55),bank(x,1.1,1.45)] for x in A],gurt(0,13.9,4.35,S_,.2,.12),gurt(0,13.9,4.75,S_,.22,.18)]
for x in(A[0],A[2]): el+=[rb4(x,5.15,1.25,1.95),bank(x,5.15,1.25),["B",x,5.15,1.2,"eisen"],["Y",x,7.42,[[-1.05,0],[1.05,0],[1.05,.14],[.6,.3],[.3,.55],[0,.62],[-.3,.55],[-.6,.3],[-1.05,.14]],.28,S_,"stein"],rb4(x,9.15,1.25,1.8,"zwei"),bank(x,9.15,1.25)]
el+=[rb4(A[1],4.85,1.35,2.45),rb4(A[1],8.75,1.35,2.3,"zwei"),schw(A[1],4.85),schw(A[1],8.75),["X",6.95,8.35,13.9,.12,.1,S_,"stein"],["T",2.75,8.15,3.9,.46,"Hotel Bischoff",None,"#4a4a52"],quoin(.3,.65,11.0,S_,.6,.08,.55),quoin(13.6,.65,11.0,S_,.6,.08,.55),["X",6.95,11.75,13.9,.18,.12,S_,"stein"],["X",.35,12.0,.24,.45,.6,S_,"holz",{"n":20,"dx":.695}],["X",6.95,12.42,13.9,.2,.8,S_,"holz"],["X",6.95,12.6,13.9,.12,.9,"#4b4c50","metall"],rohr(13.8,-.2,12.2,"#d9dadd"),["X",.35,3.15,.7,.35,.06,"#e9e9e9","metall"],[["U",x,13.2,1.2,1.5] for x in A]]
h(264651364,C,"#55565c","schiefer",1,el,eck=e(13.9,12.7),gw=S_,fr=RB,so="#36383b",h0=4.4,oh=4.0,n=2,ax=3,w="kreuz",ws=[1.35,2.2],shop="Hotel Bischoff",kante=[[330.7,-354.5],[331.5,-341]])

# --- Gernsbacher 25: creme, lachsrote Gewaende, blaugruene Laeden, Ladenfront aus rotem Sandstein
C="#e9e4d9"; S_="#c98472"; L_="#7fa0a8"; RS="#a5625a"; A=[1.15,3.15,5.15]
el=[laden(.12,6.2,3.0,[(1.9,"S"),(1.15,"D"),(1.9,"S")],RS,so="#8d5049",pw=.34,rahm="#3b2c28"),["X",3.15,3.0,6.3,.2,.2,RS,"stein"],["Y",3.15,3.0,[[-.75,0],[.75,0],[.55,.2],[0,.28],[-.55,.2]],.16,RS,"stein"],["T",1.2,3.28,1.3,.26,"JONI",None,"#6a4038"]]
for x in A: el+=wi(x,4.05,.95,1.6,"sprossen",S_,L_)+wi(x,7.05,.95,1.5,"sprossen",S_,L_)+[["X",x,4.08,.95,.2,.04,"#2c2c2e","metall",.12]]
el=[q for q in el]+[["X",2.15,3.45,.06,.06,.7,"#2a2a2c","metall"],["X",2.15,2.95,.3,.5,.3,"#2a2a2c","metall",.45],["X",3.15,3.62,6.3,.14,.1,S_,"stein"],["X",.45,9.3,.18,.3,.55,"#7c5a48","holz",{"n":9,"dx":.67}],trauf(0,6.3,9.95,"#8a6450"),rohr(6.2,.1,9.6,"#8a8078"),["U",2.0,10.7,1.1,1.3],["U",4.5,10.7,1.1,1.3]]
h(264651361,C,"#6a4a3e","ziegel",6,el,eck=e(6.3,10.1),gw=S_,fr=W_,la=L_,h0=3.7,oh=3.0,n=2,ax=3,w="sprossen",ws=[.95,1.55],shop="Joni Accessoires",kante=[[344.2,-337.4],[348.9,-341.4]],nurfront=True)

# --- Gernsbacher 27 Frietsch: gelb, weisse Laeden, Ornamentfries, Markise, weisse Schmiedegitter
C="#dfcf8d"; S_="#ece6d4"; A=[1.0,2.9,4.8,6.7,8.6]
def git(x,w):   # weisses Rankengitter vor dem Schaufenster
    r=[["X",x,.25,w,.06,.05,W_,"metall",.16],["X",x,2.45,w,.06,.05,W_,"metall",.16]]
    for s in(-1,0,1): r.append(["X",x+s*w/2.15,.25,.05,2.25,.05,W_,"metall",.16])
    for k in range(3):
        for s in(-1,1): r.append(["Y",x+s*w*.23,.68+k*.72,[[.3*math.cos(math.pi*j/6),.3*math.sin(math.pi*j/6)] for j in range(0,11)]+[[.23*math.cos(math.pi*j/6),.23*math.sin(math.pi*j/6)] for j in range(10,-1,-1)],.04,W_,"metall",.16])
    return r
el=[["C",0,0,9.6,3.0,"#d3c48c","putz"],["S",1.0,.2,1.5,2.4],["S",4.6,.2,4.6,2.4],["S",8.3,.2,1.9,2.4],[["X",x,0,.35,2.75,.18,"#d8cda4","stein"] for x in(.17,2.05,7.15,9.43)],git(1.0,1.4),git(8.3,1.9),["M",4.8,3.25,9.3,"#d9d2c0"],["X",4.8,3.15,9.4,.22,.3,"#e9e4d6","metall"],["T",7.0,3.6,2.6,.55,"Frietsch",None,"#3a3f3a"],["X",4.8,3.92,9.6,.16,.14,S_,"stein"]]
for k,x in enumerate(A): el+=wi(x,4.15,1.0,1.65,"sprossen",S_,W_,True)+(wi(x,7.0,.95,1.45,"zwei",S_,W_,k in(0,1)))
el+=[["X",4.8,6.28,9.6,.34,.04,"#c98f7c","putz"],["X",.2,6.36,.2,.18,.06,"#e9dcb4","putz",{"n":24,"dx":.4}],["X",.3,8.55,.18,.35,.6,"#cdbf98","holz",{"n":14,"dx":.69}],trauf(0,9.6,9.15,"#cfc3a0","#6a5a50")]
h(264651360,C,"#7a5a48","ziegel",6,el,eck=e(9.6,9.2),gw=S_,fr=W_,la=W_,h0=3.6,oh=2.8,n=2,ax=5,w="sprossen",ws=[1.0,1.6],shop="Frietsch",kante=[[349.6,-341.9],[359,-350.6]],nurfront=True)
# --- Gernsbacher 29: vorspringender Teil von Frietsch mit Eckquadern, Nasenschild, grossem Schaufenster
A=[2.0,4.1]
el=[["C",0,-.2,9.0,2.95,"#d3c48c","putz"],["S",4.2,.15,6.9,2.2],["X",.4,-.2,.8,2.7,.16,"#d8cda4","stein"],["X",8.3,-.2,1.3,2.7,.16,"#d8cda4","stein"],["X",4.2,.0,7.0,.15,.14,"#8e8264","stein"],["M",4.4,2.75,8.0,"#d9d2c0"],["X",4.4,2.65,8.1,.2,.28,"#e9e4d6","metall"],["X",4.5,3.05,9.0,.18,.18,S_,"stein"]]
for x in A: el+=wi(x,3.4,1.1,1.5,"sprossen",S_)+wi(x,5.75,1.05,1.3,"sprossen",S_)+[["B",x,3.4,1.1,"eisen"]]
el+=[["X",4.5,5.15,9.0,.32,.04,"#c98f7c","putz"],["X",.2,5.22,.2,.18,.06,"#e9dcb4","putz",{"n":22,"dx":.4}],quoin(.28,3.25,4.1,S_,.55,.07,.5),quoin(8.72,3.25,4.1,S_,.55,.07,.5),["X",.3,7.15,.18,.32,.6,"#cdbf98","holz",{"n":13,"dx":.69}],trauf(0,9.0,7.78,"#cfc3a0","#6a5a50"),
 ["X",.5,3.3,.06,2.0,.06,BL,"metall",.08],["X",.5,5.2,.05,.05,1.5,BL,"metall",.08],["X",.5,3.6,.05,.05,1.0,BL,"metall",.08],["X",.5,4.0,.05,.9,.9,"#c9a24a","metall",.6],["X",.5,4.9,.05,.32,.05,BL,"metall",1.0]]
h(264651362,C,"#6e5648","ziegel",6,el,eck=e(9.0,7.8),gw=S_,fr=W_,h0=3.1,oh=2.4,n=2,ax=2,w="sprossen",ws=[1.1,1.4],shop="Frietsch",kante=[[359.8,-351.4],[366,-357.5]],nurfront=True)
# --- Gernsbacher 31: links graurosa Altbau, dann Goldenes Kreuz / Hotel am Friedrichsbad ueber Eck
C="#e3dfcf"; S_="#ddd3be"; L_="#d08a70"; PK="#bd9f9b"
def kf31(x,y,b,hh,l=L_,vd=True): return [["F",x,y,b,hh,"kreuz","kein","ohne"],[["X",x+s*(b/2+.12),y,.24,hh,.09,S_,"stein"] for s in(-1,1)],["X",x,y+hh,b+.5,.2,.1,S_,"stein"]]+([["X",x,y+hh+.38,b+.8,.15,.32,S_,"stein"]] if vd else [])+(lo(x,y,b+.42,hh,l) if l else [])
el=[["C",0,-.4,9.1,12.3,"#b3a59b","putz"],["X",4.55,-.4,9.1,1.0,.08,"#8e8a86","stein"],["S",5.2,.75,6.4,1.95],["X",5.2,2.7,6.7,.18,.16,"#a09488","stein"],["X",5.2,.6,6.7,.15,.18,"#a09488","stein"],["D",.95,1.0,2.4,"glas","#5a4a42"],["X",4.55,3.7,9.1,.16,.12,"#a8988c","stein"],[[wi(x,y,1.0,1.6,"zwei","#c2a48c") for y in(4.3,7.6)] for x in(1.4,3.5,5.6,7.7)],["X",4.55,11.1,9.1,.3,.5,"#6e5a50","holz"]]
o=9.1; B3=[o+1.6,o+4.15,o+6.7]
el+=[["C",o,-.4,8.3,4.3,PK,"putz"],["X",o+4.15,-.4,8.3,.75,.1,"#9c8280","stein"],[kf31(x,1.05,1.3,1.9,None,False) for x in(o+2.3,o+5.9)],gurt(o,8.3,3.95,S_,.3,.22),[kf31(x,4.5,1.1,2.1,None) for x in B3],gurt(o,8.3,7.45,S_,.2,.12),[kf31(x,8.0,1.1,1.95,L_,False) for x in B3],["T",o+1.1,7.0,1.7,.5,"HOTEL","#1f5a48","#e8e4d4"],kranz(o,8.3,11.75,S_,1.1,.4)]
o=17.4; B4=[o+1.9,o+4.65,o+7.5]
el+=[["C",o,-.2,9.35,4.1,PK,"putz"],["X",o+4.7,-.2,9.35,.55,.1,"#9c8280","stein"],[["S",x,.45,1.7,2.65,"bogen"] for x in(B4[0],B4[2])],[bogen(x,2.65,1.7,.5,S_,.14,.24) for x in(B4[0],B4[2])],[["X",x+s*.98,.35,.24,2.35,.14,S_,"stein"] for x in(B4[0],B4[2]) for s in(-1,1)],[["X",x+q*.42,.5,.05,2.2,.05,W_,"holz",.0] for x in(B4[0],B4[2]) for q in(-1,0,1)],["D",B4[1],1.4,2.6,"glas","#e4e0d6"],[["X",B4[1]+s*.95,0,.4,3.1,.22,S_,"stein"] for s in(-1,1)],["X",B4[1],3.1,2.5,.24,.35,S_,"stein"],["X",B4[1],3.38,1.9,.42,.14,"#ece6d6","metall"],["T",B4[1],3.58,1.7,.28,"GOLDENES KREUZ",None,"#5a3a2a"],[["X",x,.7,.6,.75,.07,"#33528a","metall"] for x in(o+3.3,o+6.0)],[["X",x,1.7,.5,.65,.07,"#d8d2c4","metall"] for x in(o+3.3,o+6.0)],[["Z",x,2.75] for x in(o+3.3,o+6.0)],
 gurt(o,9.35,3.95,S_,.24,.18),["X",o+4.7,4.12,8.4,.2,1.05,S_,"stein"],["B",o+4.7,4.32,8.3,"eisen"],[["K",x,4.12,.24,.55,.85,S_] for x in(o+.9,o+3.4,o+6.0,o+8.5)],[kf31(x,4.45,1.15,2.15,L_ if k else None) for k,x in enumerate(B4)],gurt(o,9.35,7.45,S_,.2,.12),kf31(B4[0],8.0,1.05,1.85,L_,False),kf31(B4[2],8.0,1.05,1.85,L_,False),kf31(B4[1],7.95,1.1,2.0,L_,False),["X",B4[1],7.72,3.5,.2,1.0,S_,"stein"],["B",B4[1],7.9,3.4,"eisen"],[["K",B4[1]+s*1.3,7.72,.24,.6,.8,S_] for s in(-1,1)],["X",B4[1],10.2,2.6,.55,.12,"#2f6b55","metall"],["T",B4[1],10.47,2.4,.4,"RESTAURANT",None,"#e8e4d4"],kranz(o,9.35,11.75,S_,1.1,.4),["U",B4[1],12.3,1.5,1.5],["U",11.0,12.3,1.1,1.4],["U",15.0,12.3,1.1,1.4]]
h(264651358,C,"#4b4a4c","schiefer",6,el,eck=e(26.8,11.8),gw=S_,fr=W_,la=L_,so="#9c8280",h0=3.9,oh=3.6,n=2,ax=3,w="kreuz",ws=[1.1,2.1],shop="Hotel am Friedrichsbad",kante=[[367.7,-359.6],[379.1,-370.9],[371.6,-377.5]],nurfront=True)
