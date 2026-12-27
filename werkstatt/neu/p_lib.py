import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__))); from l_lib import *
LAM=[(.33,.66)]
def rl(x,y,b,hh,k=.6,an="#f1f1ef",ro="#c9cbcd",bk="#d9d7d2",n=2,gl="#46525b"):   # Fenster mit Rollladen: k = Anteil zu, wenige Teile
    xs=x if isinstance(x,(list,tuple)) else [x]; r=[]
    for X in xs:
        if k<1: r+=df(X,y,b,hh,n,an,gl,None)
        if k>0: r+=[["X",X,round(y+hh*(1-k),2),b,round(hh*k,2),.11,ro,"metall"]]+[["X",X,round(y+hh*(1-k)+hh*k*q,2),b,.025,.12,D(ro,.84),"metall"] for q in LAM[0]]
        if bk: r.append(["X",X,round(y-.08,2),b+.16,.08,.16,bk,"stein"])
    return r
def gaube(x,y,b,hh,g,wand,dach,fen="#f0efea",roll="#e8e8e6",vorn=.42,tief=2.0,mat="holz",u=.22,fb=None,fy=.25,fh=None):   # Giebelgaube: x Mitte, y Fuss, b Breite, hh Wandhoehe, g Giebelhoehe
    ab=vorn-tief; fb=fb or b-.45; fh=fh or hh-.35; d=.13; w=b/2+u; k=g/(b/2)
    return [["Y",x,y,[[-b/2,0],[b/2,0],[b/2,hh],[0,hh+g],[-b/2,hh]],tief,wand,mat,ab],["Y",x,y+hh,[[-w,-u*k],[0,g],[w,-u*k],[w,-u*k+d*1.5],[0,g+d*1.5],[-w,-u*k+d*1.5]],tief+.25,dach,"ziegel",ab],
     ["X",x,y+fy,fb+.16,fh+.14,.05,fen,"holz",vorn],["X",x,y+fy+.07,fb,fh,.05,roll,"metall",vorn+.03]]
def kbalk(x0,x1,y,t=1.5,bh=1.05,c="#b9b6ad",dach=None,saeule=None,d=.16,mat="stein"):   # Betonbalkon: Platte, Bruestung vorn und seitlich, Deckplatte
    m=(x0+x1)/2; w=x1-x0; r=[["X",m,y-.22,w,.24,t,c,mat],["X",m,y,w,bh,d,D(c,1.04),mat,t-d]]+[["X",x,y,d,bh,t-d,D(c,.95),mat] for x in(x0+d/2,x1-d/2)]
    if dach: r.append(["X",m,y+dach,w,.2,t,D(c,.92),mat])
    if saeule is not None and dach: r.append(["X",saeule,y,.3,dach,.3,D(c,.97),mat,t-.32])
    return r
def gbalk(x0,x1,y,t=1.2,bh=.95,c="#a83a44",pl="#cfccc4",stab=None,n=6):   # Balkon mit farbiger Bruestungsplatte oder Staeben
    m=(x0+x1)/2; w=x1-x0; r=[["X",m,y-.18,w,.18,t,pl,"stein"],["X",m,y+bh,w,.05,.06,"#8e9092","metall",t-.06]]
    if stab: r+=[["X",x0+.05,y,.03,bh,.03,stab,"metall",t-.05,{"n":int(w/.16),"dx":.16}],["X",m,y+.08,w,.04,.04,stab,"metall",t-.05]]
    else: r+=[["X",m,y+.05,w,bh-.12,.06,c,"metall",t-.06]]+[["X",x,y+.05,.06,bh-.12,t-.06,D(c,.92),"metall"] for x in(x0+.03,x1-.03)]
    return r
def gibel(L,u,g,ueb=.35,c="#5b4a40",dach="#7a4a3f",v=.3): return [schraeg(L/2,u+g,-ueb,u-ueb*g/(L/2),.2,v,c,"holz"),schraeg(L/2,u+g,L+ueb,u-ueb*g/(L/2),.2,v,c,"holz")]
nur=set(map(int,sys.argv[1:])); J=lambda i:not nur or i in nur
def og(pts,ueb=.35,c="#5b4a40",v=.3,d=.2,x0=0):   # Ortgangbretter entlang des echten Giebelumrisses, Ende verlaengert, Anker am hoeheren Punkt
    r=[]
    for k,((a,b),(e,f)) in enumerate(zip(pts,pts[1:])):
        s=(f-b)/(e-a)
        if k==0: a,b=a-ueb,b-ueb*s
        if k==len(pts)-2: e,f=e+ueb,f+ueb*s
        r.append(schraeg(x0+a,b,x0+e,f,d,v,c,"holz") if b>f else schraeg(x0+e,f,x0+a,b,d,v,c,"holz"))
    return r
def dfen(x,y,b,hh,an="#34373c",gl="#56626b",bk="#d8d5cd",rol=0,ro="#c8cacc"):   # Fenster mit dunklem Rahmen
    r=[["X",x,y,b,hh,.06,an,"metall"]]+[["X",x+s*b/4,y+.07,b/2-.1,hh-.14,.09,gl,"glas"] for s in(-1,1)]
    if rol: r.append(["X",x,y+hh*(1-rol),b-.04,hh*rol,.11,ro,"metall"])
    return r+([["X",x,y-.08,b+.16,.08,.16,bk,"stein"]] if bk else [])
def blumen(x,y,b,c="#9a3f55"): return [["X",x,y-.24,b,.22,.3,"#6b4a3a","holz"],busch([(x-b*.25,y+.02,b*.22,"#5b7a45",.42,.05),(x+b*.22,y,b*.24,c,.45,.05),(x,y+.05,b*.16,c,.48,.05)])]
XX=lambda x,y,b,hh,v,c,m="putz",*r: ["X",x,y,b,hh,v,c,m,*r]   # Kurzform Kasten
def zaun(x0,x1,ab=1.0,pf=(),c="#3a3d3f",so="#8d8a86",ps="#a08d86",y=0): return [XX((x0+x1)/2,y-.7,x1-x0,.95,.2,so,"stein",ab),XX((x0+x1)/2,y+.62,x1-x0,.04,.04,c,"metall",ab+.08),XX(x0+.1,y+.25,.025,.4,.03,c,"metall",ab+.08,{"n":int((x1-x0)/.22),"dx":.22})]+[XX(p,y-.7,.34,1.55,.32,ps,"stein",ab-.05) for p in pf]
def zwerch(x,y,b,g,wand,dach,tief=4.5,ueb=.35,d=.22,vor=.45,holz=None):   # Quergiebel: Wanddreieck buendig ueber der Traufe, Dachflaechen dahinter bis in das Hauptdach
    k=g/(b/2); w=b/2+ueb; r=[["Y",x,y,[[-b/2,0],[b/2,0],[0,g]],tief+.03,wand,"putz",-tief],["Y",x,y,[[-w,-ueb*k],[0,g],[w,-ueb*k],[w,-ueb*k+d*1.4],[0,g+d*1.4],[-w,-ueb*k+d*1.4]],tief+vor,dach,"ziegel",-tief]]
    return r+([["Y",x,y,[[-w,-ueb*k-.02],[0,g-.02],[w,-ueb*k-.02],[w,-ueb*k+d],[0,g+d],[-w,-ueb*k+d]],.06,holz,"holz",vor-.02]] if holz else [])
