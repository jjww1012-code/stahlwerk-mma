import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__))); from h_lib import *
import math, f_lib as _f
_f.STR.setdefault("3",[[(.03,1),(.57,1),(.28,.6),(.5,.55),(.6,.3),(.45,.03),(.15,0),(0,.15)]]); _f.STR.setdefault("6",[[(.5,1),(.15,.7),(0,.3),(.15,0),(.45,0),(.6,.25),(.45,.5),(.1,.45)]])
def lad(xs,y,b,hh,c,ra=None,lb=.36,v=.08,nur=(-1,1),gap=.13):   # Klapplaeden mit Lamellenfeldern
    r=[]; ra=ra or D(c,.8)
    for x in (xs if isinstance(xs,(list,tuple)) else [xs]):
        for s in nur: X=x+s*(b/2+lb/2+gap); r+=[["X",X,y-.03,lb,hh+.06,v,c,"holz"]]+[["X",X,y+a*hh,lb-.12,q*hh,v+.015,ra,"holz"] for a,q in((.05,.42),(.53,.42))]
    return r
def rahm(xs,y,b,hh,c,d=.14,bank=True): xs=xs if isinstance(xs,(list,tuple)) else [xs]; return [["X",x+s*(b/2+d/2),y-.02,d,hh+.04,.07,c,"stein"] for x in xs for s in(-1,1)]+[["X",x,y+hh,b+2*d,d,.08,c,"stein"] for x in xs]+([["X",x,y-.13,b+2*d+.12,.13,.16,c,"stein"] for x in xs] if bank else [])
def koepfe(x0,x1,y,n,c="#5a4334",b=.12,hh=.17,t=.2): d=(x1-x0)/max(1,n-1); return [["X",x0,y,b,hh,t,c,"holz",0,{"n":n,"dx":round(d,3)}]]
def df(x,y,b,hh,n=2,an="#3a3d42",gl="#5d6970",bk="#8a8680"): return [["X",x,y,b,hh,.06,an,"metall"],[["X",x-b/2+b/n*(k+.5),y+.07,b/n-.12,hh-.14,.09,gl,"glas"] for k in range(n)]]+([["X",x,y-.08,b+.15,.08,.14,bk,"stein"]] if bk else [])
def sock(L,h,c,v=.05,x0=0,mat="putz"): return [["X",x0+L/2,-.35,L,h+.35,v,c,mat]]
def orth(L,u,h,c,d=.2,v=.2): return [schraeg(0,u,L/2,u+h,d,v,c,"holz"),schraeg(L/2,u+h,L,u,d,v,c,"holz")]   # Ortgangbretter
def tuer(x,y,b,hh,c,rah,gl=()): return [["X",x,y,b+.2,hh+.1,.06,rah,"holz"],["X",x,y,b,hh,.09,c,"holz"]]+[["X",x+a,y+q,w_,h_,.12,"#4a555c","glas"] for a,q,w_,h_ in gl]+[["X",x+b/2-.12,y+1.0,.04,.3,.16,"#b8bbbd","metall"]]
def stufen(x,y0,y1,b,t,c,n=4): return [["X",x,y0-.3,b,.3+(y1-y0)*(k+1)/n,t+(n-1-k)*.28,c,"stein"] for k in range(n)]
def stein(x0,x1,y0,y1,c,sx=.6,sy=.3,v=.05):   # Natursteinflaeche: Platte plus versetzte Einzelsteine
    r=[["X",(x0+x1)/2,y0,x1-x0,y1-y0,v,c,"stein"]]; j=0; y=y0+.02
    while y<y1-.1:
        x=x0+.1+(j%2)*sx*.5; k=0
        while x<x1-sx*.6: r.append(["X",x+sx*.35,y+.03,sx*(.55+.25*((k*7+j*3)%3)/2),min(sy,y1-y)-.08,v+.03,D(c,(.86,1.08,.95,1.15)[(k*5+j*3)%4]),"stein"]); x+=sx*1.05; k+=1
        y+=sy; j+=1
    return r
def nummer(t,x,y,c="#4a4a4a",b=.16,hh=.24): return [buch(z,x+k*(b+.07),y,b,hh,c,.05) for k,z in enumerate(t)]
def lampe(x,y,c="#3f4246"): return [["X",x,y,.14,.24,.16,c,"metall"],["X",x,y+.24,.2,.05,.2,D(c,.8),"metall"]]
