from g_lib import *
# --- Sophienstrasse 32 (Foto mit Geruest): weisser Putz, rote Sandsteingewaende und Gurte, Balkon, Schiefergauben
C="#e9e5df"; RS="#a8695a"; W_="#f2f0ec"; GR="#8f8880"; L=15.0; A=[1.5,3.85,6.2,8.4,10.6,13.3]
def rf(xs,y,b,hh,art="kreuz",dach=False,bru=False):
    r=[]
    for x in xs:
        r+=[["F",x,y,b,hh,art,"kein"],[["X",x+s*(b/2+.1),y-.02,.2,hh+.02,.09,RS,"stein"] for s in(-1,1)],["X",x,y+hh,b+.42,.2,.1,RS,"stein"],["X",x,y-.16,b+.56,.16,.18,RS,"stein"]]
        if dach: r+=[["X",x,y+hh+.42,b+.62,.12,.24,RS,"stein"],["X",x,y+hh+.54,b+.74,.08,.3,D(RS,.9),"stein"],["X",x,y+hh+.2,b+.2,.22,.05,W_,"putz"]]
        if bru: r+=[["X",x,y-.75,b+.2,.52,.06,W_,"putz"]]
    return r
el=[["C",0,0,L,1.25,GR,"quader"],["X",L/2,1.2,L,.14,.14,RS,"stein"],[["F",x,.45,.85,.5,"zwei","kein"] for x in A if x!=6.2],[["X",x,.95,1.1,.12,.08,RS,"stein"] for x in A if x!=6.2],
 rf([a for a in A if a!=6.2],1.95,1.05,1.95),["D",6.2,1.25,3.2,None,"#5a3b2c"],[["X",6.2+s*.77,0,.28,3.35,.16,RS,"stein"] for s in(-1,1)],["X",6.2,3.3,1.9,.24,.2,RS,"stein"],["X",6.2,3.54,2.1,.1,.34,D(RS,.9),"stein"],[["X",6.2,.17*k,1.7,.18,.75-.22*k,"#a39a8e","stein"] for k in range(3)],
 ["X",L/2,4.5,L,.14,.1,RS,"stein"],["X",L/2,4.64,L,.12,.18,RS,"stein"],
 rf([a for a in A if a!=10.6],5.4,1.1,2.05,dach=True,bru=True),rf([10.6],4.95,1.15,2.5,dach=True),balk(10.6,4.85,2.6,RS,"eisen",2,.8),
 ["X",L/2,8.65,L,.16,.1,W_,"stein"],["X",L/2,8.81,L,.13,.2,W_,"stein"],["X",L/2,9.35,L,.12,.12,RS,"stein"],
 rf(A,9.85,1.0,1.45),kranz(0,L,12.7,W_,1.0,.55,"stein"),["X",L/2,12.66,L,.12,.6,"#5a5f63","metall"],
 [["X",x,1.3,.42,11.2,.07,W_,"putz"] for x in(.25,14.75)],["X",7.35,1.3,.1,11.3,.13,"#7d7a75","metall"],
 [[["U",x,13.0,1.15,1.35],["Y",x,14.35,[[-.8,0],[.8,0],[0,.65]],.55,"#565c66","schiefer"]] for x in(2.7,7.5,12.3)]]
h(264668339,C,"#565c66","schiefer",1,el,gw=RS,fr="#f4f3ef",so=GR,tu="#5a3b2c",h0=4.6,oh=4.1,n=2,ax=6,w="kreuz",ws=[1.05,1.9])
