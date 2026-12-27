from t13 import *
# --- Hirschstr. 1 Bad-Hotel zum Hirsch: oranger Fugenputz mit Rundbogenfenstern, Portal mit Glasvordach, durchlaufende Balkone, Bruecke;
#     oben am Berg der Backsteinbau mit rotem Bossensockel
C="#e2b262"; S_="#e6ddcc"; BA="#d9d3c8"; BR="#d79a69"; RS="#c98f82"; RB="#ae6358"; W_="#f2f0ea"; EI="#2b2b2e"
def rf(x,y,b,hh,art="kreuz"): return [["F",x,y,b,hh,art,"gesims","ohne"]]
def fl(x,y,b,hh,art="kreuz"): return [["F",x,y,b,hh,art,"flach","ohne"]]
def bogf(x,y,b,hh): return [["F",x,y,b,hh,"bogen","kein","ohne"],bogen(x,y+hh-b/2,b,b/2,W_,.12,.26),[["X",x+s*(b/2+.13),y,.26,hh-b/2,.12,W_,"stein"] for s in(-1,1)],["X",x,y-.2,b+.8,.2,.22,BA,"stein"],["X",x,y+hh-b/2-.08,b,.16,.05,W_,"holz"]]
def balkon(x,y,w,t,ko): return [["X",x,y-.24,w,.24,t,S_,"stein"],["B",x,y,w,"eisen"],[["K",x+k,y-.36,.26,.95,t*.85,S_] for k in ko]]
el=[["C",0,-1.4,23.4,20.8,C,"quader"],["X",11.7,-1.4,23.4,2.25,.1,BA,"stein"],gurt(0,23.4,6.3,W_,.24,.16)]
el+=[bogf(2.3,.98,2.3,3.4),bogf(6.75,1.05,1.35,3.2),bogf(15.0,1.55,1.4,3.1),bogf(20.2,1.9,1.4,3.0),["T",4.6,5.55,7.4,.42,"BAD-HOTEL ZUM HIRSCH",None,"#efe6d0"],[["X",x,y,.9,.32,.03,"#6b4a40","metall",.1] for x,y in((2.0,-.2),(5.2,-.1))]]
el+=[[["X",x,.0,.7,4.95,.3,W_,"stein"] for x in(8.75,12.65)],["X",10.7,4.95,4.7,.75,.34,W_,"stein"],["X",10.7,5.7,5.1,.2,.5,W_,"stein"],["D",10.7,2.3,4.2,"glas","#d8d8d4"],[["X",10.7,-.1+.17*k,3.2,.17,1.3-.35*k,"#cfc6b4","stein"] for k in range(3)],
  ["X",10.7,4.55,5.4,.14,1.7,"#8a949a","metall"],["Y",10.7,4.69,[[1.3*math.cos(math.pi*k/8),1.1*math.sin(math.pi*k/8)] for k in range(9)],.06,"#b9d2cb","metall",1.62],bogen(10.7,4.69,2.6,1.1,"#8a949a",1.7,.12),["T",10.7,4.95,1.7,.26,"HELIOPARK",None,"#3a5560"],["X",10.7,5.2,.36,.36,.08,"#d0404a","metall",1.66],[["X",x,2.2,.07,4.2,.07,EI,"metall",1.55] for x in(8.2,13.2)]]
for x in(2.3,6.75,10.7,15.0,20.2): el+=rf(x,6.75,1.15,1.95)
for x in(2.3,20.2): el+=fl(x,10.3,1.15,1.95)+fl(x,13.8,1.15,1.9)
for x in(6.75,10.7,15.0): el+=[["F",x,10.0,1.2,2.4,"kreuz","flach","ohne"],["F",x,13.5,1.2,2.3,"kreuz","flach","ohne"]]
el+=balkon(10.9,9.95,12.6,1.45,(-5.8,-2.0,2.0,5.8))+balkon(10.9,13.45,12.6,1.3,(-5.8,-2.0,2.0,5.8))+[gurt(0,23.4,16.6,W_,.2,.12),["X",11.7,17.75,23.4,.2,.7,W_,"holz"],["X",11.7,17.95,23.4,.16,.85,"#5a5450","metall"],rohr(17.9,.8,17.2,"#d8d2c6")]
# Uebergang ueber die Strasse
el+=[["X",21.9,9.5,2.5,3.3,8.0,C,"putz"],["X",21.9,12.8,2.8,.2,8.1,"#5a5450","metall"],["X",21.9,9.3,2.6,.22,8.0,W_,"stein"],["X",20.62,11.0,.3,1.3,6.6,GL,"metall",.8],["X",23.18,11.0,.3,1.3,6.6,GL,"metall",.8]]
o=23.4
el+=[["C",o,1.5,9.3,20,"#e6bd6c","putz"],gurt(o,9.3,8.9,W_,.2,.1),gurt(o,9.3,16.6,W_,.2,.14),[fl(o+x,y,1.1,1.8) for x in(2.4,6.2) for y in(9.8,13.3)],fl(o+2.4,5.9,1.1,1.9),["D",o+6.2,1.2,2.5,"glas",W_]]
def oben(o,w,g):   # Backsteinbau: Bossensockel, Gurte, Kranzgesims
    return [["C",o,g-1.5,w,16.8,BR,"backstein"],["C",o,g-1.5,w,6.2,RS,"quader"],["X",o+w/2,g-1.4,w,2.2,.12,RB,"stein"],gurt(o,w,8.8,S_,.34,.24),["X",o+w/2,13.1,w,.34,.2,S_,"stein"],["X",o+w/2,14.4,w,.22,.07,S_,"stein"],["X",o+w/2,17.45,w,.26,.16,S_,"stein"],kranz(o,w,20.4,S_,.8,None)]
o=32.7
el+=oben(o,13.8,4.3)+[rf(o+x,5.5,b,2.7) for x,b in((2.4,1.7),(6.6,1.2),(10.4,1.2))]+[rf(o+x,10.2,1.15,2.1) for x in(2.4,10.4)]+[rf(o+x,14.6,1.15,2.0) for x in(2.4,10.4)]+[["F",o+6.6,y,1.6,2.5,"kreuz","flach","ohne"] for y in(9.6,14.1)]+[fl(o+x,18.3,1.0,1.15,"zwei") for x in(2.4,6.6,10.4)]+balkon(o+6.6,9.3,4.4,1.4,(-1.7,1.7))+balkon(o+6.6,13.8,4.4,1.3,(-1.7,1.7))+quoin(o+13.35,9.2,8.2,S_,.8,.1,1.35)
el+=[[["X",o+x,4.0,.38,3.3,.38,S_,"stein",3.0] for x in(1.0,6.0,11.0)],["X",o+6.0,7.3,11.4,.24,.2,"#6f6a66","holz",3.1],["X",o+.6,7.5,.12,.18,3.7,"#6f6a66","holz",{"n":4,"dx":3.4}]]
o=46.5
el+=oben(o,16.9,4.6)+quoin(o+16.4,9.2,8.2,S_,.8,.1,1.35)
el+=[rf(o+1.8,4.9,1.3,3.1),["D",o+5.2,1.5,3.6,"glas",W_],[["X",o+5.2+s*.92,4.0,.3,4.1,.14,S_,"stein"] for s in(-1,1)],["X",o+5.2,8.0,2.2,.3,.18,S_,"stein"],["X",o+5.2,4.0,2.4,.25,.9,RB,"stein"],["Z",o+6.9,6.5],rf(o+10.1,5.9,1.15,2.2),[["F",o+x,6.3,1.0,1.9,"zwei","kein"] for x in(13.9,15.2)],["X",o+14.55,8.2,3.4,.4,.16,S_,"stein"],[["X",o+x,5.6,.4,2.7,.16,S_,"stein"] for x in(13.05,16.05)]]
for y,q in((10.2,2.1),(14.6,2.0)): el+=[rf(o+x,y,1.15,q) for x in(1.8,10.1)]+[["F",o+5.2,y-.6,1.5,q+.5,"kreuz","flach","ohne"],[["F",o+x,y,1.0,q,"zwei","kein","ohne"] for x in(13.9,15.2)],["X",o+14.55,y-.17,3.0,.17,.2,S_,"stein"],["X",o+14.55,y+q,3.0,.26,.14,S_,"stein"]]
el+=[fl(o+x,18.3,1.0,1.15,"zwei") for x in(1.8,5.2,10.1,14.5)]+balkon(o+5.2,9.3,4.2,1.4,(-1.6,1.6))+balkon(o+5.2,13.8,4.2,1.3,(-1.6,1.6))+balkon(o+14.5,13.8,4.2,1.3,(-1.6,1.6))+[["X",o+x,y,b,q,.5,c,"holz",.05] for x,y,b,q,c in((3.4,4.4,.7,3.0,"#4a6b34"),(3.3,6.6,1.5,2.0,"#55783a"),(12.4,6.2,1.3,2.2,"#4a6b34"))]
el=[q for q in flach(el)]
h(264960014,C,"#54504e","schiefer",6,el,eck=e(63.4,18.1),gw=S_,fr=W_,h0=6.3,oh=3.5,n=3,ax=14,w="kreuz",ws=[1.15,2.0],shop="Bad-Hotel zum Hirsch",kante=[[15.6,-418.2],[22.8,-411.4],[25.6,-408.5],[32.6,-402.2],[40.1,-405.6],[45.9,-393.1],[57.1,-380.4]],nurfront=True,el2=[w2([.90,-.44],25.9,[["C",0,-3,25.9,30,BR,"backstein"]])])
print(zahl(el))
if __name__=="__main__":
    k=knapp(el); w=[q for q in el if q not in k]; print(len(w)); [print(q) for q in w]
