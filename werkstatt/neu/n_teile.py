# weitere Bausteine fuer Liste q/u/v (nach  from X_lib import *  mit exec einlesen)
def tor(x,b,hh,c="#e9e7e0",n=5,y=.02,ra=None): return [["X",x,y,b+.14,hh+.07,.03,ra or D(c,.8),"metall"],["X",x,y,b,hh,.05,c,"metall"]]+[["X",x,y+k*hh/n,b,.022,.06,D(c,.8),"metall"] for k in range(1,n)]+[["X",x,y+.75,.22,.05,.08,"#6b6e70","metall"]]
def mk(x,y,b,t,hh,c,vol=.18,n=5,st=None): # Markise: Oberkante y+hh an der Wand, vorn y in Tiefe t; Volant vol
    r=[["X",x,y+k*hh/n,b,hh/n+.015,t*(1-(k+.5)/n)+.05,D(c,.94+.03*(k%3)),"putz"] for k in range(n)]
    return r+[["X",x,y-vol,b,vol+.02,.03,D(c,.93),"putz",t-.05]]+([["X",x-b/2+(k+.5)*b/st,y-vol,b/st/2,vol,.012,"#f2efe8","putz",t-.02] for k in range(st)] if st else [])
def bb(x,y,b,t,c,n=4,hh=1.0,pl="#c9c3b6",sp=.05,mat="holz",h0=.05):   # Balkon mit waagrechten Brettern; y = Oberkante Platte
    d=(hh-h0)/n; r=[["X",x,y-.18,b,.18,t,pl,"stein"]]
    for k in range(n): u=y+h0+k*d; r+=[["X",x,u,b+.04,d-sp,.05,D(c,.96+.04*(k%2)),mat,t-.02]]+[["X",x+s*(b/2),u,.05,d-sp,t,D(c,.9),mat] for s in(-1,1)]
    return r
def bv(x,y,b,t,c,hh=1.0,st=.2,pl="#c9c3b6",br=.14,g=None): # Balkon mit senkrechten Brettern / Balustern
    n=max(2,int(b/st)); d=b/n; return [["X",x,y-.18,b,.18,t,pl,"stein"],["X",x,y+.08,b,.07,.05,D(c,.85),"holz",t-.05],["X",x,y+hh-.1,b+.1,.1,.12,D(c,.85),"holz",t-.08]]+[["X",x-b/2+(k+.5)*d,y+.02,br,hh-.1,.04,D(c,.95+.05*(k%2)),"holz",t-.02] for k in range(n)]+[["X",x+s*b/2,y+.05,.05,hh-.08,t,D(c,.88),"holz"] for s in(-1,1)]
def blu(x,y,b,z=.2,c=("#c0485a","#d88aa0","#5f7a45"),t=.16,hh=.2): # Blumen
    n=max(3,int(b/.17)); return [["X",x-b/2+(k+.5)*b/n,y+(.03 if k%2 else 0),b/n-.01,hh-(.05 if k%3==0 else 0),t,c[k%len(c)],"putz",z] for k in range(n)]
def bkas(x,y,b,z=.14,c="#6d5a48",bl=("#c0485a","#d88aa0","#5f7a45")): return [["X",x,y-.02,b,.16,.2,c,"holz",z],blu(x,y+.13,b-.06,z+.01,bl)]
def tr(L,H,c="#6b6460",v=.22): return [["X",L/2,H-.16,L+.1,.15,v,c,"metall"],["X",L/2,H-.05,L+.1,.05,v+.02,D(c,1.15),"metall"]]
def bfe(x,y,b,hh,T,w="#eceae4",gl="#41505a",r=.2,v=0,si=True,bg=None):  # Rundbogenfenster: y Unterkante, hh Gesamthoehe, Fasche r in T
    k=hh-b/2; r_=[["X",x,y,b,k,.03+v,gl,"metall"],ccw(["Y",x,y+k,[[math.cos(math.pi*j/10)*b/2,math.sin(math.pi*j/10)*b/2] for j in range(11)],.03+v,gl,"metall"]),ccw(bogen(x,y+k,b,b/2,T,.1+v,r)),ccw(bogen(x,y+k,b-.12,b/2-.06,w,.07+v,.06))]
    r_+=[["X",x+s*(b/2+r/2),y,r,k,.1+v,T,"stein"] for s in(-1,1)]+[["X",x+s*(b/2-.03),y,.06,k,.07+v,w,"holz"] for s in(-1,1)]+[["X",x,y,b,.07,.07+v,w,"holz"],["X",x,y+k-.03,b,.07,.07+v,w,"holz"]]
    if bg: r_.append(["X",x,y+.07,b-.12,k*bg,.045+v,"#c9d3cd","putz"])
    if si: r_.append(["X",x,y-.12,b+2*r+.1,.12,.18+v,T,"stein"])
    return r_
def antenne(x,y,z=.3): return [["X",x,y-.25,.05,.35,z,"#77797b","metall"],["Y",x-.06,y,[[-.25,-.05],[-.1,-.28],[.12,-.2],[.2,.05],[.1,.27],[-.12,.26]],.05,"#c7c9ca","metall",z]]
def tuer(x,y,b,hh,c,w="#e9e8e3",gl=None,v=0): return [["X",x,y,b+.16,hh+.08,.05+v,w,"holz"],["X",x,y,b,hh,.07+v,c,"holz"],["X",x-b/2+.1,y+hh*.45,.05,.2,.12+v,"#b9bcbe","metall"]]+([["X",x+gl[0],y+gl[1],gl[2],gl[3],.085+v,"#7d8c92","metall"]] if gl else [])
def fw(x,y,b,hh,c,so=(),si=(),st=(),w=.17,v=.045,gef=None):   # Fachwerkfeld: Pfosten so (x), Riegel si (y), Streben st
    r=[["X",x+b/2,y,b,hh,.02,gef,"putz"]] if gef else []
    return r+[["X",u,y,w,hh,v,c,"holz"] for u in so]+[["X",x+b/2,u,b,w,v+.005,c,"holz"] for u in si]+[strebe(*s,c,w*.9,v-.005) for s in st]
def flach_d(x,y,b,hh,z,c,W,n=2,dach="#5a4a42",t=2.4,zu=0,so="#dddddd"):  # Schleppgaube mit n Fenstern, z m hinter der Wand
    r=[["X",x,y,b,hh,t,c,"holz",-z-t],["X",x,y+hh,b+.4,.14,t+.35,dach,"ziegel",-z-t-.1]]
    for k in range(n):
        u=x-b/2+(k+.5)*b/n; w=b/n-.3; r+=[["X",u,y+.22,w,hh-.4,.05,W,"holz",-z],["X",u,y+.29,w-.14,hh-.54,.065,so if zu else "#46525a","metall",-z]]+([["X",u,y+.29+j*.12,w-.14,.02,.075,D(so,.8),"metall",-z] for j in range(1,int((hh-.54)/.12))] if zu else [["X",u,y+.29,.06,hh-.54,.075,W,"holz",-z]])
    return r
def gieb(x,y,b,hh,z,c,W,dach,t=3,wd=0,art=2,fh=1.2,mat="putz",fw_=.9): # Giebelgaube: Breite b, Wandhoehe wd, First hh ueber y; n Fenster
    r=[ybx(x,y,([[-b/2,0],[b/2,0],[b/2,wd],[0,hh],[-b/2,wd]] if wd else [[-b/2,0],[b/2,0],[0,hh]]),t,c,mat,z)]
    for s in(-1,1): m=(hh-wd)/(b/2); q=lambda u,o:[s*u,hh-m*u+o]; r+=[ccw(["Y",x,y,[q(b/2+.25,0),q(0,0),q(0,.13),q(b/2+.25,.13)],t+.3,W,"holz",-z-t-.1]),ccw(["Y",x,y,[q(b/2+.32,.13),q(0,.13),q(0,.26),q(b/2+.32,.26)],t+.36,dach,"ziegel",-z-t-.1])]
    for k in range(art): u=x+(k-(art-1)/2)*(fw_+.14); r+=[["X",u,y+.15,fw_+.12,fh+.12,.05,W,"holz",-z],["X",u,y+.21,fw_,fh,.065,"#4d5c66","metall",-z],["X",u,y+.21,.05,fh,.08,W,"holz",-z]]
    return r
