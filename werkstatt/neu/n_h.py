from n_hilf import *
def pf(P,t="#4a3a30",b=.13): return [X(x,y,b,.17,.22,t,"holz") for x,y in P]
def nr(x,y,t,c,h=.4): return [["T",x,y,.7,h,t,None,c]]
def sok(L,h,c,m="putz",x0=0): return [X(x0+L/2,0,L,h,.05,c,m),X(x0+L/2,h,L,.04,.07,D(c,.85),"putz")]
def fe(x,y,b,hh,um,z=0,rc="#c3c4c6",sb=None,art="zwei",t=.1,v=.05,n=4):   # Fenster mit Rahmenfeld, Sohlbank, Rollladen zu Anteil z
    r=[F(x,y,b,hh,art),X([x-b/2-t/2,x+b/2+t/2],y,t,hh,v,um,"putz"),X(x,y+hh,b+2*t,t,v,um,"putz"),X(x,y-.1,b+2*t+.1,.1,.15,sb or um)]
    return r+(rollo(x,y+hh*(1-z),b-.03,hh*z,rc,n,None) if z else [])
def laeden(x,y,b,hh,c,w=.5,t=.1): return [[X(x+s*(b/2+t+w/2),y-.03,w,hh+.1,.06,c,"holz"),X(x+s*(b/2+t+w/2),y+.1,w-.14,hh*.38,.075,D(c,.75),"holz"),X(x+s*(b/2+t+w/2),y+hh*.55,w-.14,hh*.36,.075,D(c,.75),"holz")] for s in(-1,1)]
def giebl(xl,yl,xg,yg,xr,yr,c,c2,b=.24,b2=.1,m="ziegel"):   # Ortgang mit hellerer Unterseite
    return [band((xl,yl),(xg,yg),b,.22,c,m),band((xg,yg),(xr,yr),b,.22,c,m),band((xl,yl-b),(xg,yg-b),b2,.16,c2,"holz"),band((xg,yg-b),(xr,yr-b),b2,.16,c2,"holz")]
def trauf(L,H,c,c2,pc=None): return [X(L/2,H-.28,L,.14,.22,c,"holz"),X(L/2,H-.14,L,.12,.3,c2,"metall")]+(pf([(.6+1.1*j,H-.45) for j in range(int(L/1.1))],pc) if pc else [])
def seite(L,H,so,sh,ys,xs,b,hh,um,c,c2,pc=None,z=0,rc="#c3c4c6",la=None,**k):   # Traufseite
    return [sok(L,sh,so),[[fe(x,y,b,hh,um,z,rc,**k)]+(laeden(x,y,b,hh,la,.42) if la else []) for x in xs for y in ys],trauf(L,H,c,c2,pc),rohr(L-.15,H-.3,c2)]
