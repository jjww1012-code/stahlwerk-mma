import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__))); from p_lib import *
X=XX
def raut(x,y,b,hh,c="#e6e2da"):   # Rautengitter vor dem Fenster
    r=[]; n=3
    for k in range(n): a=x-b/2+b/n*k; r+=[schraeg(a,y,a+b/n,y+hh*.5,.025,.13,c,"metall"),schraeg(a,y+hh*.5,a+b/n,y+hh,.025,.13,c,"metall"),schraeg(a+b/n,y,a,y+hh*.5,.025,.13,c,"metall"),schraeg(a+b/n,y+hh*.5,a,y+hh,.025,.13,c,"metall")]
    return r
# --- Buehler Seite 43: blassrosa Haus mit weitem dunklem Dachueberstand, Holzfenster, Giebel mit Rolllaeden
if J(203941393):
    C="#d6c6cd"; W="#f0eeec"; H_="#6b4a35"; T="#40383a"; so="#7f7a7a"
    def hf(x,y,b,hh,n=2): return rahm(x,y,b,hh,W,.09)+[X(x,y,b,hh,.06,H_,"holz")]+[X(x-b/2+b/n*(k+.5),y+.08,b/n-.13,hh-.16,.09,"#5a666a","glas") for k in range(n)]+[X(x-b/2+b/n*(k+.5),y+.08,(b/n-.13)*.45,(hh-.16)*.8,.1,"#cfd3d0","putz") for k in range(n) if n>1]
    el=[sock(10.4,.3,so,.05),hf(6.35,1.35,1.35,1.3),hf(9.1,2.15,.38,.72,1),["X",4.4,.3,.02,3.6,.03,D(C,.82),"putz"],X(5.2,4.08,10.4,.1,.34,"#2f2a2b","holz"),koepfe(.4,10.0,3.98,11,"#5a463c",.1,.16,.22),X(5.2,4.28,10.9,.18,.5,"#4a4244","metall"),fall(10.25,-.2,4.2,"#3a3537"),X(10.05,3.9,.45,.12,.3,"#3a3537","metall"),
        zaun(2.8,10.4,1.0,(6.7,10.2)),busch([(1.0,.35,1.15,"#3f6b3c",1.5,.3),(2.1,.2,.85,"#4a7844",1.3,.35)])]
    def rf(x,y,b,hh,k): return rl(x,y,b,hh,k,W,"#cfccd0","#dedad8",2,"#4d4a4c")+rahm(x,y,b,hh,W,.08,False)
    sg=[sock(8,.35,so,.05),rf(2.4,3.8,1.05,1.4,.78),rf(4.95,3.8,1.2,1.4,.78),hf(3.7,6.45,.55,.8,1),hf(2.0,1.15,.95,1.35),hf(5.4,1.15,.95,1.35),og([(0,5.7),(4.0,8.4),(8.0,4.5)],.7,T,.35,.24),[X(x,y,.16,.2,.22,"#4f3f38","holz") for x,y in((.3,5.55),(2.2,6.8),(5.8,6.35),(7.7,4.5))],
        zaun(0,8,1.4,(.2,4.1,7.8)),busch([(1.1,.4,.9,"#5d7d3e",.9,.4),(3.9,.7,1.0,"#6f8f45",1.0,.3),(5.9,.8,1.15,"#58753a",1.1,.3),(2.6,.2,.7,"#7a9a50",1.1,.4)])]
    h(203941393,C,"#4a4244","ziegel",2,el,gw=W,fr="#efeeec",so=None,tu=H_,la=None,h0=3.0,oh=2.6,n=1,ax=2,w="zwei",ws=[1.1,1.3],el2=[w2([.02,1.0],8.0,sg)])
# --- rosa Nachbarhaus: drei breite Fenster mit Rolllaeden, unten kleine Fenster mit Rautengitter
if J(203941532):
    C="#d9aeb4"; W="#ece0df"; H_="#4a3a34"; T="#4a3a36"
    def of(x,y,k,b=1.7,hh=1.22,t=2):
        r=rahm(x,y,b,hh,W,.09)+[X(x,y,b,hh,.06,H_,"holz"),X(x,y,.2,hh,.115,H_,"holz")]
        for s in(-1,1): z=x+s*(b/4+.04); w=b/2-.2; r+=[X(z,y+.07,w,hh-.14,.08,"#566068","glas"),X(z,y+hh*(1-k),w,hh*k,.105,"#cfcacb","metall"),X(z,y+hh*(1-k)+hh*k*.33,w,.02,.112,"#a9a4a6","metall"),X(z,y+hh*(1-k)+hh*k*.66,w,.02,.112,"#a9a4a6","metall")]
        return r
    def uf(x,y,b=1.0,hh=.88): return rahm(x,y,b,hh,W,.08)+[X(x,y,b,hh,.06,H_,"holz"),X(x-b/4,y+.06,b/2-.1,hh-.12,.08,"#7f858a","glas"),X(x+b/4,y+.06,b/2-.1,hh-.12,.08,"#7f858a","glas"),raut(x,y,b,hh)]
    el=[sock(11,.42,"#8a7678",.05),of(1.5,3.2,.78),of(5.1,3.32,.86),of(8.85,3.4,.82),uf(1.5,1.12),uf(5.15,1.2),uf(8.7,1.25),X(3.55,1.75,.16,.16,.08,"#e8e4e2","metall"),X(.35,4.35,.18,.2,.12,"#6b4a42","metall"),
        X(5.5,5.22,11,.12,.24,"#3f3230","holz"),koepfe(.5,10.6,5.1,10,"#54423a",.1,.16,.2),X(5.5,5.36,11.4,.14,.42,"#574643","metall"),fall(.12,2.9,5.3,"#3d3436"),fall(.12,-.3,2.9,"#3d3436"),X(.3,.3,.07,3.0,.12,"#7d7578","metall"),
        zaun(0,11,1.0,(.1,3.7,7.4,10.8),y=.15)]
    h(203941532,C,"#5d443e","ziegel",2,el,gw=W,fr="#e8e4e2",so=None,tu=H_,la=None,h0=2.8,oh=2.5,n=1,ax=3,w="zwei",ws=[1.6,1.2])
# --- cremefarbenes Mansardhaus: Giebel mit grau-lila Fensterrahmen und Dreiecksverdachung, Rosenbeet
if J(203941537):
    C="#e4ddc9"; R="#a9a9b2"; S="#8f867d"; Z="#a8503e"; RO="#c9c9cd"
    def pf(x,y,b,hh,k,gi=True,gr=0):
        r=rahm(x,y,b,hh,R,.2)+[["F",x,y,b,hh,"zwei","kein","ohne"]]+([X(x,y+hh*(1-k),b,hh*k,.075,RO,"metall")]+[X(x,y+hh*(1-k)+hh*k*q,b,.02,.085,D(RO,.84),"metall") for q in(.25,.5,.75)] if k else [])
        if gi: r+=[["Y",x,y+hh+.2,[[-b/2-.22,0],[b/2+.22,0],[b/2+.22,.1],[0,.34],[-b/2-.22,.1]],.1,R,"stein"],["Y",x,y+hh+.2,[[-b/2-.28,.08],[b/2+.28,.08],[b/2+.28,.15],[0,.41],[-b/2-.28,.15]],.15,D(R,1.08),"stein"],["Y",x,y+hh+.31,[[-.15,0],[0,-.08],[.15,0],[0,.08]],.18,"#4d5a78","stein"]]
        return r
    q=lambda L:[["C",0,-.3,L,.92,S,"stein"]]+[X(a+.42,y,.78,.26,.065,D(S,f),"stein",0,{"n":max(1,int((L-a-.8)/1.8)+1),"dx":1.8}) for a,y,f in((.05,-.2,1.1),(.95,-.2,.92),(.4,.1,.96),(1.3,.1,1.12),(.05,.36,.9),(.95,.36,1.08))]
    el=[q(9.7),pf(3.2,1.5,1.1,1.55,.38),pf(7.0,1.5,1.05,1.55,.5),pf(3.35,4.75,1.1,1.65,1),pf(6.9,4.75,1.05,1.65,1),pf(5.0,8.35,1.55,1.05,1),
        [["N",a,3.55,1.15,.5,Z,"ziegel",.6] for a in(-.05,8.6)],[X(a+.575,3.45,1.2,.12,.62,"#d9d2c0","holz") for a in(-.05,8.6)],og([(0,6.9),(4.9,11.8),(9.7,6.9)],.25,"#8a4638",.22,.16),X(.55,2.75,.4,.32,.06,"#6b6660","metall"),
        busch([(.9+k*1.05,.3+.12*(k%3),.75,c,.8,.25) for k,c in enumerate(("#4d6b38","#5c7a42","#46632f","#587640","#4d6b38","#5f7d45","#4a6733"))]),[["Y",.8+k*.62,.5+.28*((k*5)%4)/3,kreis(.09,6),.2,"#c23a48","putz",1.0] for k in range(12)]]
    def man(L,gau,fen):
        r=[q(L),X(L/2,3.62,L+.3,.14,.5,"#e2dccd","holz"),X(L/2,3.76,L+.4,.1,.55,"#6d625c","metall"),["N",0,3.86,L,.5,Z,"ziegel",.35],["C",0,4.3,L,2.6,Z,"ziegel"],X(L/2,6.72,L+.2,.16,.2,D(Z,.7),"ziegel"),[X(L/2,4.5+k*.37,L,.03,.075,D(Z,.8),"ziegel") for k in range(6)]]
        for x in fen: r+=rahm(x,1.5,1.0,1.5,R,.14)+rl(x,1.5,1.0,1.5,.9,"#efeeec",RO,None,2)
        for x in gau: r+=[X(x,4.35,1.4,1.75,.5,"#6a5f58","schiefer"),["Y",x,6.1,[[-.85,0],[.85,0],[.55,.45],[0,.75],[-.55,.45]],.62,"#5d534d","schiefer"],X(x,4.55,1.0,1.4,.54,"#efeeec","holz"),X(x,4.62,.86,1.26,.56,RO,"metall")]+[X(x,4.62+1.26*a,.86,.02,.57,D(RO,.84),"metall") for a in(.33,.66)]
        return r
    h(203941537,C,Z,"ziegel",1,el,gw=R,fr="#efeeec",so=None,tu="#6d5a4c",la=None,h0=3.6,oh=3.2,n=1,ax=2,w="zwei",ws=[1.05,1.6],el2=[w2([-.38,-.93],10.9,man(10.9,(4.35,8.1),(4.35,8.0))),w2([.37,.93],11.1,man(11.1,(),(3.2,7.6)))])
# --- Reblandstrasse 5: cremefarbenes Haus mit Quergiebel, Vordach, Freitreppe, zwei Garagen, Glasbausteinen und Wandbild
if J(203941267):
    C="#e5dbc6"; R="#a9a9ad"; T="#c99a52"; S="#9a9086"; W="#f0efec"
    def tf(x,y,b,hh,k,fuss=True):
        r=rahm(x,y,b,hh,R,.16)+[X(x,y,b,hh,.05,W,"holz"),X(x,y+.06,b-.14,hh-.12,.07,"#5f6a6e","glas"),X(x,y,.05,hh*(1-k),.09,W,"holz"),X(x,y+hh*(1-k)/2,b-.1,.03,.09,W,"holz")]
        return r+([X(x,y+hh*(1-k),b-.04,hh*k,.1,T,"holz")]+[X(x,y+hh*(1-k)+hh*k*q,b-.04,.02,.11,D(T,.8),"holz") for q in(.33,.66)] if k else [])
    def gb(x,y,b,hh,nx,ny): return [X(x,y-.05,b+.1,hh+.1,.05,"#e4e3df","stein")]+[X(x-b/2+b/nx*.5,y+hh/ny*j+.02,b/nx-.04,hh/ny-.04,.07,"#93a3a6","glas",0,{"n":nx,"dx":round(b/nx,3)}) for j in range(ny)]
    def tor(x,b,hh): return [X(x,-.1,b+.1,hh+.15,.05,"#c4c6c9","metall"),X(x,-.1,b,hh+.1,.07,"#e6e8ea","metall"),X(x-b/2+b/6,-.05,.025,hh,.085,"#b3b7bb","metall",0,{"n":4,"dx":round(b/6,3)}),X(x+b/2-.25,.9,.06,.22,.12,"#7d8185","metall")]
    M="#8f8468"; bild=[["Y",18.2,5.35,[[-.95,-.1],[-.75,.3],[-.35,.42],[.35,.45],[.8,.35],[1.0,-.05],[.8,.05],[.5,.15],[-.5,.12],[-.8,0]],.04,M,"putz"],["Y",18.2,3.75,[[-.75,.05],[-.4,.2],[.4,.12],[.8,.25],[.65,-.1],[.3,-.12],[-.4,-.05],[-.8,-.2]],.04,M,"putz"],["Y",18.2,4.05,[[-.32,.55],[-.38,.1],[-.2,0],[.2,0],[.38,.1],[.32,.55]],.045,D(M,.9),"putz"],["Y",18.2,4.6,[[-.28,0],[.28,0],[.12,.3],[.05,.85],[0,1.0],[-.05,.85],[-.12,.3]],.04,D(M,1.12),"putz"],schraeg(17.35,5.3,17.5,4.5,.07,.04,M,"putz"),schraeg(19.1,5.3,18.95,4.5,.07,.04,M,"putz")]
    st=[X(6.0,-.3,12.0,1.55,.06,S,"stein")]+[X(a,y,.62,.3,.08,D(S,f),"stein",0,{"n":n,"dx":2.4}) for a,y,f,n in((.4,.88,1.12,4),(1.6,.88,.93,4),(.75,.54,.95,4),(1.95,.54,1.1,4),(.4,.2,1.05,4),(1.6,.2,.9,4))]
    gl=[X(x,1.25,.03,.9,.04,"#33373a","metall",1.25) for x in(2.3,2.9,3.5,4.1,4.7,5.1)]+[X(3.7,2.13,3.0,.05,.05,"#33373a","metall",1.24),schraeg(5.2,2.15,6.7,1.0,.05,.05,"#33373a","metall",1.24)]+[X(5.5+k*.4,.95-k*.3+.2,.03,.8,.04,"#33373a","metall",1.25) for k in range(3)]
    el=[st,zwerch(4.9,7.15,9.8,4.1,C,"#6a4a40",4.6,.35,.2,.45,"#4d3b34"),tf(1.0,5.25,1.1,1.45,.78),tf(4.75,5.25,1.1,1.45,.85),tf(8.25,5.25,1.1,1.45,.85),tf(.95,2.35,1.05,1.4,.75),tf(9.1,2.05,.95,1.45,0),[X(9.1+s*.24,2.05,.03,1.45,.09,W,"holz") for s in(-1,1)],
        ["Y",4.75,9.15,kreis(.42),.09,R,"stein"],["Y",4.75,9.15,kreis(.3),.12,"#6f7a80","glas"],
        X(5.0,1.25,1.0,2.1,.06,"#dadada","holz"),X(5.0,1.25,.86,2.02,.09,W,"holz"),[X(5.0+s*.16,1.5+k*.42,.24,.32,.11,"#3f474b","glas") for s in(-1,1) for k in range(4)],X(3.45,1.25,.8,2.3,.5,"#6d5a45","holz"),X(6.05,2.3,.55,.35,.18,"#26282a","metall"),lampe(5.85,3.2),
        ["N",1.1,4.0,5.2,.4,"#2c2f33","schiefer",1.35],X(3.7,3.85,5.2,.17,1.4,"#33363a","metall"),X(3.7,.0,3.3,1.2,1.3,"#d8d2c4","putz"),X(3.7,1.12,3.4,.14,1.36,S,"stein"),[X(5.45+k*.32+.16,-.2,.34,1.2-k*.28,1.3,D(S,1.05),"stein") for k in range(4)],gl,X(8.3,.5,.75,.2,.09,"#2f3133","metall"),
        rahm(14.4,4.75,2.35,1.4,R,.08),X(14.4,4.75,2.35,1.4,.08,T,"holz"),[X(14.4,4.75+1.4*q/7,2.35,.02,.09,D(T,.8),"holz") for q in (2,4,6)],gb(14.05,2.35,1.95,.75,7,3),gb(17.95,2.35,1.7,.65,6,2),tor(13.75,3.0,2.1),tor(17.6,2.2,2.1),X(15.85,-.3,.8,1.1,.06,S,"stein"),X(19.65,-.3,1.3,.8,.06,D(S,.85),"stein"),X(16.0,2.1,.25,.25,.14,"#e3e3e1","metall"),bild,
        X(15.1,6.95,10.4,.14,.42,"#6b564c","metall"),koepfe(10.6,19.7,6.75,7,"#5b4636",.11,.17,.2),fall(20.15,-.2,6.9,"#5b4a42")]
    h(203941267,C,"#5f4840","ziegel",2,el,gw=R,fr=W,so=None,tu="#6d5a45",la=None,h0=3.6,oh=3.0,n=1,ax=4,w="zwei",ws=[1.1,1.45])
