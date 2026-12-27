from g_lib import *
# --- Vincentistrasse 6: Sandsteinvilla ueber der Arkadenmauer
C="#9b8076"; T="#ab8f82"; TD="#83695f"; W_="#eceae4"; EI="#2a2726"; GL="#2d3846"
def rund(x,y,b,hh,laden=False,quad=True,bank=True):   # Rundbogenfenster: weisser Rahmen, tiefer Kaempfer, Quaderlaibung, Bogenring
    sp=y+hh-b/2; r=[["F",x,y,b,hh,"bogen","kein"]]
    if laden: r+=[["Y",x,y,[[-b/2,0],[b/2,0],[b/2,hh-b/2],[b*.35,hh-b*.15],[0,hh],[-b*.35,hh-b*.15],[-b/2,hh-b/2]],.05,"#c9c3bb","holz"]]+[["X",x,y+.12+k*.2,b*.96,.02,.065,"#a59e95","holz"] for k in range(int((hh-b/2)/.2))]
    else: r+=[["X",x,y,.09,hh-.05,.05,W_,"holz"],["X",x,y+hh*.24,b,.1,.055,W_,"holz"],["X",x,y+hh*.72,b,.08,.055,W_,"holz"]]
    r+=[bogen(x,sp,b,b/2,T,.12,.24)]
    if quad: r+=[["X",x+s*(b/2+(.2 if k%2 else .13)),y+k*(sp-y)/5,.4 if k%2 else .26,(sp-y)/5-.03,.13 if k%2 else .1,T if k%2 else TD,"stein"] for s in(-1,1) for k in range(5)]
    else: r+=[["X",x+s*(b/2+.12),y,.24,sp-y,.1,T,"stein"] for s in(-1,1)]
    if bank: r+=[["X",x,y-.2,b+.75,.2,.24,T,"stein"]]
    return r
def schluss(x,y,s=1): return [["Y",x+k*.36*s,y-abs(k)*.1*s,[[-.1*s-k*.05,0],[.1*s-k*.05,0],[(.17+k*.14)*s,.55*s],[(-.17+k*.14)*s,.55*s]],.2-.04*abs(k),TD if k else T,"stein"] for k in(-1,0,1)]
def simse(L): return [["C",0,-3,L,6.9,D(C,.93),"quader"],["X",L/2,3.85,L,.2,.14,T,"stein"],["X",L/2,4.05,L,.12,.24,TD,"stein"],["X",L/2,9.35,L,.16,.12,T,"stein"],kranz(0,L,14.7,T,1.1,.6,"stein"),["X",L/2,.0,L,.25,.12,TD,"stein"]]
def og2(x): return [["F",x,10.3,1.15,2.3,"kreuz","kein"],[["X",x+s*.7,10.2,.26,2.45,.1,T,"stein"] for s in(-1,1)],["X",x,12.6,1.75,.32,.13,T,"stein"],["X",x,12.92,1.9,.1,.24,TD,"stein"],["X",x,10.08,1.85,.2,.22,T,"stein"]]
def bucht(x):   # breites dreiteiliges Fenster mit Schuerze, unten Zwillingsbogen
    return [["F",x,5.0,2.15,2.75,"kreuz","kein"],[["X",x+k*.36,5.0,.11,2.75,.07,W_,"holz"] for k in(-1,1)],["X",x,5.7,2.15,.1,.08,W_,"holz"],[["X",x+s*1.27,4.17,.38,3.75,.14,T,"stein"] for s in(-1,1)],[["X",x+s*1.52,4.17,.16,3.75,.08,TD,"stein"] for s in(-1,1)],["X",x,7.75,3.1,.36,.16,T,"stein"],["X",x,8.11,3.3,.14,.3,TD,"stein"],["X",x,4.8,2.7,.2,.26,T,"stein"],["Y",x,4.17,[[-1.0,0],[1.0,0],[1.2,.63],[-1.2,.63]],.17,D(T,.92),"stein"],
     ["F",x,1.35,1.55,2.0,"bogen","kein"],["X",x,1.35,.24,1.95,.09,TD,"stein"],[["X",x+s*.42,2.45,.5,.08,.06,W_,"holz"] for s in(-1,1)],[["X",x+s*.42,1.35,.06,1.6,.055,W_,"holz"] for s in(-1,1)],bogen(x,2.575,1.55,.775,T,.12,.34),[["X",x+s*.93,1.35,.3,1.22,.1,T,"stein"] for s in(-1,1)],["X",x,1.13,2.4,.22,.22,T,"stein"],og2(x-.8),og2(x+.8)]
def balkon(x,b,y=9.45):   # Eckbalkon auf Karniesplatten, reiches Eisengitter
    r=[["X",x,y-.18,b,.2,1.15,T,"stein"],["X",x,y-.42,b-.15,.24,.95,TD,"stein"],["X",x,y-.72,b-.4,.3,.7,T,"stein"],["X",x,y-1.0,b-.75,.28,.45,TD,"stein"],["X",x,y-1.25,b-1.1,.25,.24,T,"stein"]]
    r+=[["X",x,y+q,b-.06,.05,1.12,EI,"metall",1.07] for q in(.06,.8,.98)]+[["X",x-b/2+.12+k*.2,y+.02,.03,.98,1.11,EI,"metall",1.08] for k in range(int(b/.2))]+[["Y",x-b/2+.3+k*.55,y+.42,[[-.2,0],[-.07,-.07],[0,-.24],[.07,-.07],[.2,0],[.07,.07],[0,.24],[-.07,.07]],1.13,EI,"metall",1.09] for k in range(int(b/.55))]
    return r+[["Y",x+b/2-.12,y,[[-.17,0],[.2,0],[.12,.5],[.17,.75],[.12,1.12],[-.12,1.12],[-.17,.75],[-.1,.5]],1.18,TD,"stein",.95]]
L=16.5
el=[simse(L),bucht(2.05),["X",4.55,.3,.13,13.6,.17,"#3b3a3a","metall"],["X",4.25,-1,.3,14.6,.1,T,"quader"],
 rund(6.8,5.15,1.3,2.6),rund(9.9,5.15,1.3,2.6),rund(13.1,5.15,1.3,2.6),schluss(6.8,7.95),schluss(9.9,7.95),schluss(13.1,7.95),rund(9.9,1.65,.95,1.75,quad=False),rund(13.1,1.65,.95,1.75,True,quad=False),
 ["D",6.8,1.5,2.6,None,"#3a4643"],["Y",6.8,2.6,[[-.75,0],[.75,0],[.62,.42],[.36,.7],[0,.8],[-.36,.7],[-.62,.42]],.04,"#4f5d5b","holz"],bogen(6.8,2.55,1.5,.8,T,.22,.2),bogen(6.8,2.55,1.9,1.0,TD,.14,.28),[["X",6.8+s*.86,.1,.2,2.45,.22,T,"stein"] for s in(-1,1)],[["X",6.8+s*1.12,.1,.3,2.45,.14,TD,"stein"] for s in(-1,1)],schluss(6.8,3.75,1.35),["X",6.8,0,2.6,.15,.9,"#8f8078","stein"],["Z",8.15,2.3],
 og2(6.8),og2(9.9),og2(13.1),balkon(15.55,2.2)]
def seite(L,balk=True): return [simse(L),[rund(x,5.15,1.3,2.6,quad=False)+schluss(x,7.95)+rund(x,1.65,.95,1.75,quad=False)+og2(x) for x in(L*.24,L*.52,L*.8)],balkon(1.0,2.0) if balk else []]
def rueck(L): return [simse(L),[rund(x,5.15,1.2,2.4,quad=False)+rund(x,1.65,.95,1.75,quad=False)+og2(x) for x in(L*.15,L*.5,L*.85)]]
h(264018764,C,"#54565c","schiefer",1,el,eck=[0,0,14.8,L,0,14.8,0,L],gw=T,fr=W_,tu="#3a4643",h0=4.0,oh=5.2,n=2,ax=4,w="bogen",ws=[1.2,2.3],kante=[[586.6,-365.05],[571.2,-359.3]],el2=[w2([-.94,.34],14.0,seite(14.0)),w2([.94,-.35],8.4,seite(8.4,False)),w2([.36,.93],16.6,rueck(16.6))])
# --- Arkadenmauer davor (Kartenhaus 835076644): Terrasse mit Masswerkbruestung, drei Bogentore, ovale Nischen
C2="#97807a"; L=14.8
def maw(x0,b,y):   # Bruestungsfeld: Pfosten und verschlungene Boegen
    n=max(2,int(b/.5)); d=b/n; r=[["X",x0,y,.36,1.0,.42,T,"stein"],["X",x0+b/2,y,b,.12,.36,T,"stein"],["X",x0+b/2,y+.1,b-.3,.72,.03,"#3f3634","stein"]]
    for k in range(n):
        u=x0+(k+.5)*d
        for s in(-1,1): r.append(["Y",u,y+.12,[[-s*d*.55,0],[-s*d*.55+s*.12,0],[s*d*.28,.45],[s*d*.42,.7],[s*d*.42-s*.13,.7],[s*d*.1,.45]],.3 if s>0 else .27,T,"stein"])
    return r
def med(x,y): return [["Y",x,y,[[.3,0],[.21,.21],[0,.3],[-.21,.21],[-.3,0],[-.21,-.21],[0,-.3],[.21,-.21]],.45,TD,"stein"],["Y",x,y,[[.22,0],[.15,.15],[0,.22],[-.15,.15],[-.22,0],[-.15,-.15],[0,-.22],[.15,-.15]],.49,"#7b7f76","metall"]]
def oval(x,y): return [["Y",x,y,[[-.42,-.85],[.42,-.85],[.42,.6],[.25,.8],[-.25,.8],[-.42,.6]],.12,T,"stein"],["Y",x,y-.05,[[.23,0],[.17,.42],[0,.6],[-.17,.42],[-.23,0],[-.17,-.42],[0,-.6],[.17,-.42]],.14,"#2e2827","stein"]]
def tor(x,u): return [["Y",x,u,[[-.65,0],[.65,0],[.65,1.55-u-.3],[.5,1.55-u+.1],[.25,1.55-u+.33],[0,1.55-u+.4],[-.25,1.55-u+.33],[-.5,1.55-u+.1],[-.65,1.55-u-.3]],.03,"#55483f","holz"],bogen(x,1.25,1.3,.7,T,.16,.3),[["X",x+s*.8,u,.3,1.25-u,.16,T,"stein"] for s in(-1,1)],[["X",x,u+k*.33,1.3,.02,.05,"#3b312b","holz"] for k in range(1,int((1.5-u)/.33)+1)],schluss(x,1.9,.6)]
el=[["C",0,-2.5,L,4.9,C2,"quader"],["X",L/2,2.38,L,.14,.18,T,"stein"],["X",L/2,2.52,L,.24,.38,TD,"stein"],["X",.5,2.76,1.0,1.0,.4,T,"stein"],med(.5,3.25),[maw(x,2.3,2.76) for x in(1.15,3.45,5.75,8.05,10.35)],maw(12.65,2.1,2.76),["X",L/2,3.66,L+.1,.2,.5,TD,"stein"],
 [oval(x,.95) for x in(1.35,5.4,9.45)],tor(3.35,-.7),tor(7.4,-1.1),tor(11.5,-1.5),["X",.3,-2.5,.6,4.9,.14,D(C2,1.06),"quader"]]
SE=[["C",0,-2.5,4,4.9,C2,"quader"],["X",2,2.38,4,.14,.18,T,"stein"],["X",2,2.52,4,.24,.38,TD,"stein"],["X",2,2.76,4,.9,.4,T,"stein"],med(1.2,3.2),med(3.0,3.2),["X",2,3.66,4.1,.2,.5,TD,"stein"],["X",1.7,.9,.42,.42,.04,"#efeee9","metall"],["T",1.7,1.08,.38,.26,"No 6",None,"#2a2a2c"]]
h(835076644,C2,"#8d8076",None,3,el,gw=T,fr="#55483f",n=0,ax=0,hmax=3.86,el2=[w2([.94,-.35],4.0,SE)])
# --- Weisser Wohnblock, Seitenfluegel mit Lattenbalkonen
C="#e4e4e0"; W_="#f5f5f3"; L=10.1
def lat(x,y,b,v=1.5): return [["X",x,y-.2,b,.2,v,"#d5d5d1","putz"]]+[["X",x,y+.02+k*.25,b,.19,v+.04,W_,"holz",v-.02] for k in range(4)]+[["X",x+s*(b/2-.04),y,.08,1.02,v,"#c9c9c6","metall",v-.08] for s in(-1,1)]+[["X",x,y+1.06,b,.05,v+.05,"#c4c6c8","metall",v-.03]]
def gf(x,y,b,hh,roll=False): return [["F",x,y,b,hh,"zwei","kein"],[["X",x+s*(b/2+.05),y-.05,.1,hh+.1,.05,W_,"holz"] for s in(-1,1)],["X",x,y+hh,b+.2,.1,.05,W_,"holz"],["X",x,y-.1,b+.3,.07,.18,"#c8cacb","metall"]]+([["X",x,y+k*.14,b,.12,.05,"#f0efec","holz"] for k in range(int(hh/.14))] if roll else [])
def att(L): return [["X",L/2,10.0,L,.62,.05,W_,"putz"],["X",L/2,10.6,L+.1,.09,.16,"#b9bcbe","metall"],["X",L/2,9.94,L,.05,.03,"#b7b7b3","putz"],["C",0,-1,L,5.3,W_,"putz"],["X",L/2,4.28,L,.05,.03,"#bdbdb9","putz"]]
el=[att(L),lat(5.9,6.9,6.4),lat(5.9,4.2,6.4),lat(5.9,1.5,6.4),[["X",5.2,y,3.4,2.2,.04,"#38444f","metall"] for y in(1.6,4.3,7.0)],[["X",5.2+k,y,.09,2.2,.07,W_,"holz"] for y in(1.6,4.3,7.0) for k in(-1.7,-.55,.6,1.7)],[gf(8.1,y,.95,1.35) for y in(2.4,5.1,7.8)],["X",5.9,9.55,6.4,.2,1.5,W_,"putz"],gf(1.2,7.85,1.3,1.35),gf(1.2,5.1,1.3,1.35),gf(1.2,2.4,1.3,1.35),["X",2.45,0,.1,10.0,.12,"#c4c6c8","metall"]]
S5=[att(5.6),gf(2.9,8.05,1.9,1.35,True),gf(2.9,5.3,1.9,1.4),["X",2.9,5.35,1.8,1.3,.02,"#aebccb","metall"],["X",2.55,5.35,.02,1.3,.03,"#e9eef2","holz"],["X",.2,-1,.1,11,.12,"#c4c6c8","metall"]]
S5=[e for e in flach(S5) if not(e[0]=="X" and e[5]==.02)]
h(835238052,C,"#b4b4b0",None,3,el,gw=W_,fr=W_,h0=4.2,oh=2.7,n=3,ax=3,w="zwei",ws=[1.5,1.35],el2=[w2([-.49,.87],5.6,S5)])
