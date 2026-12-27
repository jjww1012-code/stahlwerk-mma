from f_lib import *
def ro(xs,y,b,hh,zu=1.0,c="#d5d3cd",rah="#efeeea",bank="#8b8680",art="zwei",rb=.09,rv=.07):   # Fenster mit Rollladen (zu = Anteil geschlossen), Rahmen, Bank
    r=[]
    for x in (xs if isinstance(xs,(list,tuple)) else [xs]):
        r+=[["F",x,y,b,hh,art,"kein","ohne"]]
        if zu>0:
            k=round(hh*zu,2); r+=[["X",x,round(y+hh-k,2),b,k,.05,c,"metall"]]+[["X",x,round(y+hh-k+.16+i*.24,2),b,.02,.06,D(c,.78),"metall"] for i in range(int((k-.1)/.24))]
        if rah: r+=[["X",x-b/2-rb/2,y,rb,hh,rv,rah,"putz"],["X",x+b/2+rb/2,y,rb,hh,rv,rah,"putz"],["X",x,y+hh,b+2*rb,rb,rv,rah,"putz"]]
        if bank: r+=[["X",x,y-.09,b+2*rb+.12,.09,.17,bank,"stein"]]
    return r
def dreieck(L,u,h,c,mat="putz",v=.03,a=0): return ["Y",a,u,[[0,0],[L,0],[L/2,h]],v,c,mat]   # Giebeldreieck
def kiste(x,y,b,c="#4a2c22",t=.26,h=.22): return [["X",x,y,b,h,t,c,"holz"]]
def fall(x,y0,y1,c="#8a8f92"): return ["X",x,y0,.1,y1-y0,.11,c,"metall"]
def busch(l): return [laub(x,y,r,c,t,ab,int(x*7)) for x,y,r,c,t,ab in l]
def zypresse(x,y0,hh,r,c="#22361f",ab=.5): return [["Y",x,y0,[[-r*.6,0],[r*.6,0],[r,hh*.35],[r*.7,hh*.75],[0,hh],[-r*.75,hh*.72],[-r,hh*.3]],r*1.4,c,"putz",ab],["Y",x+r*.15,y0+.2,[[-r*.5,0],[r*.5,0],[r*.8,hh*.4],[0,hh*.9],[-r*.7,hh*.4]],r*1.7,D(c,1.25),"putz",ab-.1]]
def palis(x0,x1,y,hh,c,ab=0,b=.15,s=.21): n=max(1,int((x1-x0)/s)); return [["X",x0+s/2,y,b,hh,.04,c,"holz",ab,{"n":n,"dx":round((x1-x0)/n,3)}],["X",(x0+x1)/2,y+hh-.08,x1-x0,.1,.12,D(c,.75),"holz",ab-.06],["X",(x0+x1)/2,y+.1,x1-x0,.08,.06,D(c,.75),"holz",ab-.05]]
import f_lib as _f
_f.STR.update({"0":[[(0,.2),(.15,0),(.45,0),(.6,.2),(.6,.8),(.45,1),(.15,1),(0,.8),(0,.2)]],"1":[[(.1,.75),(.35,1),(.35,0)]],"2":[[(0,.75),(.15,1),(.45,1),(.6,.75),(0,0),(.6,0)]],"4":[[(.45,0),(.45,1),(0,.3),(.6,.3)]],"5":[[(.55,1),(.1,1),(.05,.55),(.4,.6),(.6,.35),(.45,0),(.05,.05)]],"7":[[(0,1),(.6,1),(.2,0)]],"8":[[(.3,.52),(.08,.72),(.15,1),(.45,1),(.52,.72),(.3,.52),(0,.25),(.15,0),(.45,0),(.6,.25),(.3,.52)]],"9":[[(.55,.55),(.15,.5),(.03,.75),(.2,1),(.5,.95),(.57,.6),(.4,0)]]})
