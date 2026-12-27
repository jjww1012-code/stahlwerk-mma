from f_lib import *
# --- Augustaplatz 8 (Bankpalais): heller Putz, Sandsteinquader, Eisenbalkone, Attika mit Gitterband, Schiefermansarde
C="#e4e0d4"; S_="#c8b696"; ST="#d2c4a8"; W="#f2f1ec"; DA="#5b6068"; EI="#2e3134"
def ft(x,y,b,hh,pal=False):   # hohes Fenster mit Oberlicht in Sandsteinrahmen
    return [["F",x,y,b,hh,"kreuz","kein","ohne"],[["X",x+s*(b/2+.16),y-.05,.3,hh+.1,.1,S_,"stein"] for s in(-1,1)],["X",x,y+hh,b+.62,.28,.14,S_,"stein"]]
def balk_(x,y,w): return [["X",x,y-.18,w,.18,.95,ST,"stein"],["X",x,y-.36,w-.5,.18,.7,ST,"stein"],["B",x,y,w-.05,"eisen"],[["K",x+s*(w/2-.55),y-.36,.3,.75,.7,S_] for s in(-1,1)]]
def bruest(x,y,w): return [["X",x,y-.75,w,.6,.1,ST,"stein"],["X",x,y-.14,w+.2,.14,.2,S_,"stein"]]
def band(a,b,hoch_=True,zk=.75,fein=True):
    m=(a+b)/2; w=b-a; r=[["X",m,-1.3,w,2.2,.14,ST,"stein"],["X",m,.85,w,.12,.2,S_,"stein"],["X",m,5.05,w,.22,.14,S_,"stein"],["X",m,5.27,w,.14,.26,S_,"stein"],["X",m,13.95,w,.18,.12,S_,"stein"],["X",m,14.13,w,.12,.22,S_,"stein"],["X",m,17.95,w,.3,.16,S_,"stein"],["X",a+.3,18.25,.27,.28,.45,S_,"stein",0,{"n":max(2,int(w/zk)),"dx":round((w-.6)/(max(2,int(w/zk))-1),3)}],["X",m,18.53,w+.04,.3,.62,ST,"stein"],["X",m,18.83,w+.08,.16,.8,"#8b8577","metall"]]
    if hoch_: r+=[["B",m,18.99,w,"eisen"],["X",m,21.75,w,.22,.12,S_,"stein"],["X",a+.25,21.97,.27,.2,.32,S_,"stein",0,{"n":max(2,int(w/zk)),"dx":round((w-.5)/(max(2,int(w/zk))-1),3)}],["X",m,22.17,w+.04,.22,.5,ST,"stein"],["X",m,22.39,w+.06,.14,.62,"#6c6f72","metall"]]
    if not fein: r=[e for e in r if not(e[0]=='X' and (e[2] in(.85,13.95,17.95,18.83) or e[2]==21.97))]
    return r
def paar(x,b=.85): return [[["F",x+s*(b/2+.2),19.25,b,2.2,"zwei","kein","ohne"] for s in(-1,1)],["X",x,19.1,.32,2.45,.12,S_,"stein"],[["X",x+s*(b+.42),19.1,.3,2.45,.12,S_,"stein"] for s in(-1,1)],["X",x,21.5,2*b+1.2,.22,.16,S_,"stein"]]
def gau(x,y=22.75,b=1.0): return [["X",x,y-.1,b+.5,1.35,.9,ST,"stein",-.55],["Y",x,y+1.2,[[-b/2-.35,0],[b/2+.35,0],[b/2+.2,.3],[b/4,.55],[0,.62],[-b/4,.55],[-b/2-.2,.3]],1.0,"#74787d","metall",-.6],["Y",x,y,[[-b/2,0],[b/2,0],[b/2,.95],[b/4,1.25],[0,1.32],[-b/4,1.25],[-b/2,.95]],.04,"#3c4a58","glas",.36],["X",x,y,.06,1.3,.05,W,"holz",.37],["X",x,y+.75,b,.05,.05,W,"holz",.37]]
def dach_(a,b,y=22.5,hh=2.2): return [["N",a,y,b-a,hh,DA,"schiefer",.3],["X",(a+b)/2,y+hh-.06,b-a,.12,.12,"#8a8d90","metall"]]
def quad_(x,y0,y1,b=.95): n=int((y1-y0)/.55); return [["X",x,y0,b,.5,.1,S_,"quader",0]]+[["X",x,round(y0+k*(y1-y0)/n,2),b if k%2 else b*.8,round((y1-y0)/n-.05,2),.1,S_ if k%3 else D(S_,.95),"stein"] for k in range(1,n)]
def rund(x,y,b,hh): return [["S",x,y,b,hh,"bogen"],bogen(x,y+hh-b/2,b,b/2,S_,.14,.26),[["X",x+s*(b/2+.13),y,.26,hh-b/2,.14,S_,"stein"] for s in(-1,1)]]
AXL=[2.4,6.95,11.5,16.05,20.6]
el=[["C",0,-1.3,23,19.9,C,"putz"],["C",23,-1.3,6.1,23.7,C,"putz"],["C",29.1,-1.3,3.0,23.7,C,"putz"],["C",32.1,-1.3,6.1,23.7,C,"putz"],band(0,23,False,3.4,False),band(23,29.1,True,2.0,False),band(29.1,32.1,True,2.0,False),band(32.1,38.2,True,2.0,False),
 [[["F",x,y,1.25,hh,"kreuz","gesims" if y==6.1 else "flach","ohne"] for y,hh in((1.5,2.6),(6.1,2.7),(10.4,2.7),(15.0,2.4))] for x in AXL],["N",0,18.95,23,2.3,DA,"schiefer",.35],[gau(x,19.4)[:3] for x in(4.6,11.5,18.4)],
 [[ft(x,1.5,1.35,2.6),ft(x,5.65,1.35,3.25),balk_(x,5.65,3.3),ft(x,10.2,1.35,3.1),balk_(x,10.2,2.9),ft(x,14.9,1.35,2.75),balk_(x,14.9,3.3),paar(x)] for x in(26.05,35.0)],
 ft(30.6,1.5,.95,2.6),ft(30.6,6.0,.95,2.8),ft(30.6,10.6,.95,2.7),ft(30.6,15.1,.95,2.45),paar(30.6,.7),[["X",x,19.5,1.1,2.0,.05,"#efece2","putz"] for x in(24.0,37.1)],
 dach_(23,29.1),dach_(29.1,32.1),dach_(32.1,38.2),[gau(x)[:3] for x in(26.05,30.6,35.0)],
 ["X",37.72,-.5,.95,18.4,.07,S_,"quader"],["X",37.72,1.0,.97,.05,.1,D(S_,.7),"stein",0]]
el+= [["X",37.72,1.8+k*1.35,.98,.05,.09,D(S_,.72),"stein"] for k in range(0)]
el+= [["X",37.6,-.6,.13,11.4,.13,"#eef0f2","metall",3.6],["X",36.6,5.4,1.85,5.1,.04,"#54598f","putz",3.64],[["X",36.6,7.75+k*.3,.9,.14,.03,"#f3f4f8","putz",3.69] for k in range(3)],laub(34.6,2.0,2.3,"#3f5f35",1.6,2.0,1),laub(33.6,1.2,1.5,"#35522c",1.3,2.2,0)]
# Nordseite zum Park: Quaderputz, Fensterachse, Mittelpavillon mit Loggia und Balkonen
def quaderung(L,g=1.05,u=1.0): return [["X",x,y,L/2-g_,.045,.07,D(ST,.82),"stein"] for y,g_ in [(1.4+k*.7,u) for k in range(5)]+[(6.0+k*1.1,g if 6+k*1.1<14.6 else g+.6) for k in range(11)] for x in((L/2-g_)/2,L-(L/2-g_)/2)]
def seite(L): x=L/2; return [["C",0,-1.3,L,23.7,ST,"quader"],quaderung(L),band(0,L),ft(x,1.4,1.3,2.0),["Y",x,3.75,[[-.65,0],[.65,0],[.55,.35],[0,.55],[-.55,.35]],.06,"#4a4742","glas"],ft(x,6.4,1.3,2.5),bruest(x,6.4,1.7),ft(x,10.9,1.3,2.5),bruest(x,10.9,1.7),[ft(x+s*.72,15.4,.95,2.2) for s in(-1,1)],bruest(x,15.4,2.9),paar(x,.95),dach_(0,L),gau(x),["X",L-.35,.6,.12,17.4,.14,"#ddd8ca","metall"]]
P3=[1.45,3.85,6.25]
pav=[["C",0,-1.3,7.7,23.7,ST,"quader"],[["X",.2,1.4+k*1.1,.4,.045,.07,D(ST,.82),"stein"] for k in range(15)],[["X",7.5,1.4+k*1.1,.4,.045,.07,D(ST,.82),"stein"] for k in range(15)],band(0,7.7),[ft(x,5.65,1.3,3.2) for x in P3],[ft(x,10.2,1.3,3.1) for x in P3],[ft(x,14.9,1.3,2.75) for x in P3],[[["X",3.85,y-.18,7.5,.18,1.05,ST,"stein"],["B",3.85,y,7.4,"eisen"],[["K",x,y-.18,.32,.8,.85,S_] for x in(.45,2.65,5.05,7.25)]] for y in(5.65,10.2,14.9)],
 [["X",x,19.25,1.9,2.4,.05,"#3d4146","glas"] for x in P3],[["X",x+.42,19.25,.95,2.4,.09,W,"putz"] for x in P3],[["X",x,19.0,.34,2.75,.35,ST,"stein"] for x in(.25,2.65,5.05,7.45)],[["X",x,21.5,.5,.25,.45,S_,"stein"] for x in(.25,2.65,5.05,7.45)],
 ["S",1.45,1.2,1.5,2.9,"glatt"],[[["X",x,.2,1.75,3.95,.06,"#2a2e31","glas"],["X",x,.2,.09,3.2,.1,"#5a4a3a","holz"],["X",x,3.35,1.75,.12,.1,"#5a4a3a","holz"]] for x in(3.85,6.25)],[["X",x,.2,.4,4.2,.38,ST,"stein"] for x in(2.65,5.05,7.4)],[["X",x,4.3,.58,.25,.5,S_,"stein"] for x in(2.65,5.05,7.4)],[["X",5.05,-.55+k*.2,5.2,.2,2.2-k*.4,"#a99c88","stein"] for k in range(4)],
 [["X",x,.2,.06,.95,.06,EI,"metall",1.9] for x in(2.6,7.5)],dach_(0,7.7),gau(2.3),gau(5.4)]
def rest(L,h_): 
    n=max(1,int(L/4.6)); xs=[L*(k+.5)/n for k in range(n)]; r=[["C",0,-1.3,L,h_+1.3,C,"putz"],band(0,L,h_>20)]
    for x in xs: r+=[ft(x,1.5,1.25,2.6),ft(x,6.1,1.25,2.7),ft(x,10.4,1.25,2.7),ft(x,15.0,1.15,2.4)]+([paar(x)] if h_>20 else [])
    return r+[["N",0,22.5 if h_>20 else 18.95,L,2.2,DA,"schiefer",.32]]+([gau(x,22.75 if h_>20 else 19.4) for x in xs[::2]] if n<4 else [gau(x,22.75 if h_>20 else 19.4) for x in xs[1::2]])
h(114804525,C,DA,"schiefer",1,el,gw=S_,fr=W,so=ST,tu="#4a4036",h0=5.2,oh=4.4,n=3,ax=9,w="kreuz",ws=[1.3,2.7],el2=[w2([.01,-1.0],5.9,seite(5.9)),w2([.01,-1.0],7.7,pav),w2([-.01,-1.0],3.1,[["C",0,-1.3,3.1,23.7,ST,"quader"],quaderung(3.1,.85,.3),band(0,3.1),ft(1.55,6.4,.95,2.5),ft(1.55,10.9,.95,2.5),dach_(0,3.1)]),w2([-1.0,0],15.9,rest(15.9,22.4)),w2([-1.0,0],23.4,rest(23.4,18.6)),w2([-.01,1.0],20.0,rest(20.0,18.5)),w2([-.01,1.0],2.7,[["C",0,-1.3,2.7,19.9,C,"putz"],band(0,2.7,False),["N",0,18.95,2.7,2.2,DA,"schiefer",.32]])])
