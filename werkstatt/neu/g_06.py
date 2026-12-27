from g_lib import *
# --- Schlossbergstrasse 1: weisses Haus ueber Bruchsteinmauer, Sandsteintreppe, Glasgiebel aus Holz, Eisengestell
C="#ece9e2"; HO="#7a4631"; DU="#3f302a"; ZG="#9c5a44"; SA="#b08a6c"; GR="#8f877b"; EI="#3b3d3f"
FL=["#9a8b7a","#857a6d","#a5745f","#93806a","#7d7469","#ad8a72"]
def bruch(x0,x1,y0,y1,v=.3,seed=1):   # Bruchsteinmauer mit unregelmaessigen Steinen
    import random; r_=random.Random(seed); r=[["X",(x0+x1)/2,y0,x1-x0,y1-y0,v,GR,"stein"]]; y=y0+.05; j=0
    while y<y1-.25:
        hh=r_.uniform(.34,.6); hh=min(hh,y1-y-.04); x=x0+.04
        while x<x1-.3:
            b=min(r_.uniform(.5,1.15),x1-x-.04); r.append(["Y",x+b/2,y+hh/2,[[-b/2+.03,-hh/2+.05],[b/2-.05,-hh/2+.02],[b/2-.02,hh/2-.06],[-b/2+.06,hh/2-.03]],v+.05,FL[r_.randrange(6)],"stein"]); x+=b; j+=1
        y+=hh
    return r
def rahm(x,y,b,hh,art="zwei",tief=.09): return [["F",x,y,b,hh,art,"kein"],[["X",x+s*(b/2+.06),y-.06,.14,hh+.16,tief,HO,"holz"] for s in(-1,1)],["X",x,y+hh,b+.26,.13,tief+.02,HO,"holz"],["X",x,y-.12,b+.36,.12,.18,HO,"holz"]]
def linie(x0,y0,x1,y1,d=.05,v=.9,c=EI,ab=.84):
    l=math.hypot(x1-x0,y1-y0); a=-(y1-y0)/l*d/2; b=(x1-x0)/l*d/2; return ["Y",x0,y0,[[a,b],[x1-x0+a,y1-y0+b],[x1-x0-a,y1-y0-b],[-a,-b]],v,c,"metall",ab]
def traufe(x,L,y): return [["X",x+L/2,y,L,.12,.95,DU,"holz"],["X",x+L/2,y+.12,L,.1,1.05,"#4c4a49","metall"],["X",x+.3,y-.2,.14,.2,.88,DU,"holz",0,{"n":int(L/.8),"dx":.8}]]
L=9.4; Gx=6.1
el=[bruch(0,5.3,-.3,3.05,.3,3),["X",2.65,3.05,5.4,.16,.42,"#a89a86","stein"],bruch(8.2,9.4,-.3,1.5,.45,7),["X",8.8,1.5,1.3,.1,.55,"#a07a66","stein"],
 [["X",6.05,-.2+.22*k,1.4,.24,1.5-.17*k,"#a58f80" if k%2 else "#93806f","stein"] for k in range(8)],["X",6.05,1.55,1.4,1.5,.06,"#c9a487","stein"],["X",7.45,-.3,1.4,3.75,.34,SA,"quader"],["X",7.45,3.45,1.5,.13,.46,"#5b5f63","metall"],linie(5.45,1.0,6.8,2.5,.05,.5,EI,.44),
 [["X",7.0+((k*.37)%1.0),.2+.32*k,.4,.26,.37,[SA,"#c09b7e","#9d7359"][k%3],"stein"] for k in range(10)],["X",8.35,1.5,.34,2.0,.2,C,"putz"],["D",8.95,.75,2.0+.6,None,HO],
 rahm(1.35,3.75,1.05,.95),["X",1.35,3.75,.95,.95,.06,HO,"holz"],[["X",1.35,3.8+.15*k,.9,.05,.08,D(HO,.8),"holz"] for k in range(6)],["Y",.75,3.3,[[-.24,.45],[-.3,.35],[-.2,0],[.2,0],[.3,.35],[.24,.45]],.45,"#b9694a","stein",.1],["X",.75,3.72,.5,.2,.4,"#5d7a45","holz",.15],
 ["Z",2.75,4.9],["X",2.4,4.35,.2,.24,.04,"#5a5f63","metall"],rahm(4.0,3.35,1.25,2.15),rahm(6.2,3.75,1.25,1.4),rahm(8.1,3.75,1.0,1.4),
 [["X",4.0,3.5,1.1,.05,.06,"#8b8d8f","metall"]],
 # Eisengestell vor der Mauer
 [["X",x,3.1,.09,3.0,.95,EI,"metall",.86] for x in(.2,2.9,5.2)],["X",2.7,6.05,5.1,.09,.95,EI,"metall",.86],["X",2.7,3.75,5.1,.05,.94,EI,"metall",.88],linie(.2,6.05,2.9,3.75),linie(2.9,3.75,5.2,6.05),linie(.2,3.75,1.4,3.2),
 ["C",0,6.2,L,1.8,ZG,"ziegel"],traufe(0,L,6.12),
 # Glasgiebel
 ["Y",Gx,6.4,[[-2.6,0],[2.6,0],[2.6,.7],[0,2.7],[-2.6,.7]],.75,C,"putz"],["X",Gx,6.6,4.7,.1,.86,HO,"holz"],["X",Gx,7.35,4.7,.12,.86,HO,"holz"],[["X",Gx+k*.93,6.6,.12,.85,.86,HO,"holz"] for k in(-2.5,-1.5,-.5,.5,1.5,2.5)],[["X",Gx+k*.93,6.7,.8,.65,.79,"#9fb0b8","metall"] for k in(-2,-1,0,1,2)],["Y",Gx,7.47,[[-1.75,0],[1.75,0],[0,1.4]],.79,"#93a5ae","metall"],[["X",Gx+k*.85,7.4,.1,1.0 if k==0 else .75,.86,HO,"holz"] for k in(-1,0,1)],
 linie(Gx-2.95,6.95,Gx,9.25,.22,1.15,DU,.1),linie(Gx,9.25,Gx+2.95,6.95,.22,1.15,DU,.1),linie(Gx-3.0,7.12,Gx,9.42,.14,1.2,"#b0593f",.05),linie(Gx,9.42,Gx+3.0,7.12,.14,1.2,"#b0593f",.05)]
S_=[["X",4.6,-.2,9.2,1.5,.05,"#cfc9bd","putz"],bruch(1.2,4.2,.2,1.55,.7,11),["X",2.7,1.55,3.1,.1,.8,"#a07a66","stein"],["D",.65,.95,2.6,None,HO],["X",.65,2.62,1.2,.12,.12,HO,"holz"],["D",5.4,1.0,3.3,None,"#5a3527"],["X",5.4,3.3,1.3,.13,.12,HO,"holz"],rahm(3.0,3.9,1.1,1.35),rahm(5.6,4.1,1.1,1.25),rahm(7.7,4.1,1.0,1.25),["C",0,6.55,9.2,1.6,ZG,"ziegel"],traufe(0,9.2,6.45),["X",9.05,.8,.1,5.7,.12,"#4c4a49","metall"]]
h(265135302,C,"#9c5a44","ziegel",1,el,eck=[0,0,8,L,0,8,0,L],gw=C,fr="#6b4030",tu=HO,h0=3.8,oh=3.2,n=1,ax=3,w="zwei",ws=[1.1,1.35],kante=[[131.5,-469.5],[135.4,-461.0]],el2=[w2([-.34,.94],9.2,S_)])
