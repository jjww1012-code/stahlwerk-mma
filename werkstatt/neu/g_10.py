from g_lib import *
# --- Vincentistrasse 2, Vincenti-Schule: Bruchsteinquader, helle Gewaende, dorischer Saeulenportikus, Giebel mit Obelisken
C="#a08c80"; H_="#c6b79f"; RS="#94786f"; W_="#eceae4"; L=59.8
w=lambda e,n,dx: [e+[{"n":n,"dx":dx}]]
def reihe(x,y,b,hh,n,dx,sturz=.38,bank=True):   # Fensterreihe mit hellem Werksteingewaende und Zahnquadern
    q=[["F",x,y,b,hh,"kreuz","kein"]]; r=[]
    r+=[["F",x+k*dx,y,b,hh,"kreuz","kein"] for k in range(n)]
    for s in(-1,1): r+=w(["X",x+s*(b/2+.13),y-.05,.26,hh+.05,.09,H_,"stein"],n,dx)
    r+=w(["X",x,y+hh,b+.62,sturz,.11,H_,"stein"],n,dx)
    if bank: r+=w(["X",x,y-.24,b+.66,.2,.2,H_,"stein"],n,dx)
    return r
def saeule(x,y,hh,v=1.3): return [["X",x,y,.72,.16,v,H_,"stein",.55],["X",x,y+.16,.54,hh-.5,v-.09,H_,"stein",.62],["X",x,y+hh-.2,.76,.2,v+.02,H_,"stein",.52]]
def obel(x,y,s=1): return [["X",x,y,.5*s,.4*s,.5,H_,"stein"],["Y",x,y+.4*s,[[-.2*s,0],[.2*s,0],[.05*s,1.25*s],[0,1.4*s],[-.05*s,1.25*s]],.42,H_,"stein"]]
def giebel(x,y,b):
    return [["Y",x,y,[[-b/2,0],[b/2,0],[b/2,1.3],[b*.34,1.3],[b*.34,2.5],[b*.17,2.5],[b*.17,3.4],[-b*.17,3.4],[-b*.17,2.5],[-b*.34,2.5],[-b*.34,1.3],[-b/2,1.3]],.3,C,"quader"],
     ["X",x,y+1.28,b+.2,.16,.42,H_,"stein"],["X",x,y+2.48,b*.68+.2,.16,.42,H_,"stein"],["X",x,y+3.38,b*.34+.2,.16,.42,H_,"stein"],["Y",x,y+3.54,[[-b*.17,0],[b*.17,0],[0,.6]],.36,H_,"stein"],
     [["X",x+k*.75,y+.35,.6,.86,.34,"#2d3846","metall"] for k in(-.6,.6)],["X",x,y+.35,.22,.86,.4,H_,"stein"],["X",x,y+.2,1.9,.15,.42,H_,"stein"],["X",x,y+1.62,.5,.7,.34,"#2d3846","metall"],
     obel(x-b/2+.3,y+1.44,.9),obel(x+b/2-.3,y+1.44,.9),obel(x-b*.34+.25,y+2.64,.7),obel(x+b*.34-.25,y+2.64,.7)]
def simse(x,w_,extra=0): return [["X",x+w_/2,1.05,w_,.18,.22+extra,H_,"stein"],["X",x+w_/2,6.3,w_,.3,.16+extra,H_,"stein"],["X",x+w_/2,6.6,w_,.14,.3+extra,D(H_,.93),"stein"],["X",x+w_/2,10.95,w_,.22,.14+extra,H_,"stein"],["X",x+w_/2,11.17,w_,.1,.24+extra,D(H_,.93),"stein"],["X",x+w_/2,15.45,w_,.5,.12+extra,H_,"stein"],["X",x+w_/2,15.95,w_,.3,.4+extra,D(H_,.95),"stein"],["X",x+w_/2,16.25,w_,.22,.75+extra,H_,"stein"],["X",x+w_/2,16.47,w_,.18,.9+extra,"#6f7f78","metall"]]
def flug(x,w_=12.2): return [["C",x,-4,w_,5.05,RS,"quader"],simse(x,w_),[["X",x+q,-4,.95,19.4,.2,H_,"quader"] for q in(.5,w_-.5)],[reihe(x+w_/2+k*3.1-.6,y,.85,hh,2,1.2) for k in(-1,0,1) for y,hh in((1.9,2.9),)][0:0],
    [reihe(x+w_/2-3.7,y,.85,hh,2,1.2)+reihe(x+w_/2-.6,y,.85,hh,2,1.2)+reihe(x+w_/2+2.5,y,.85,hh,2,1.2) for y,hh in((1.9,2.8),(7.3,2.7),(11.9,2.5))]]
def flug2(x,w_=12.2):   # sparsam: 6 Fenster je Geschoss ueber eine Wiederholung
    r=[["C",x,-4,w_,5.05,RS,"quader"],simse(x,w_),[["X",x+q,-4,.95,19.4,.2,H_,"quader"] for q in(.5,w_-.5)]]
    for y,hh in((1.9,2.8),(7.3,2.7),(11.9,2.5)): r+=[["F",x+w_/2+g+s,y,.85,hh,"kreuz","kein"] for g in(-3.1,0,3.1) for s in(-.6,.6)]+w(["X",x+w_/2-3.1,y+hh,2.35,.38,.11,H_,"stein"],3,3.1)+w(["X",x+w_/2-3.1,y-.24,2.4,.2,.2,H_,"stein"],3,3.1)+w(["X",x+w_/2-3.1,y-.05,.32,hh+.05,.09,H_,"stein"],3,3.1)+w(["X",x+w_/2-3.1-1.15,y-.05,.24,hh+.05,.09,H_,"stein"],3,3.1)+w(["X",x+w_/2-3.1+1.15,y-.05,.24,hh+.05,.09,H_,"stein"],3,3.1)
    return r
XR=0; M=16.55
def reih3(x,y,hh): return reihe(x,y,1.0,hh,3,2.55)
MI=[ ["C",XR,-3,33.1,4.05,RS,"quader"],simse(XR,33.1),
 [reih3(x,y,hh) for x in(2.9,25.1) for y,hh in((1.9,2.8),(7.3,2.7),(11.9,2.5))],reihe(M-3.25,7.45,1.25,2.9,3,3.25),reihe(M-3.25,11.9,1.25,2.6,3,3.25),
 # Portikus
 [["X",M,.17*k,14.2-.0*k,.17,2.3-.3*k,"#b3a693","stein"] for k in range(3)],[saeule(M+p+s,.5,4.5) for p in(-6.1,-2.05,2.05,6.1) for s in(-.42,.42)],
 ["X",M,5.0,14.0,.5,1.5,H_,"stein"],["X",M,5.5,14.1,.1,1.58,D(H_,.93),"stein"],["X",M,5.6,14.0,.6,1.48,H_,"stein"],["X",M,6.2,14.5,.22,1.85,D(H_,.96),"stein"],["X",M,6.42,14.7,.1,2.0,"#7c7d75","metall"],
 ["Y",M,6.42,[[-1.9,0],[1.9,0],[0,1.05]],1.7,H_,"stein"],["Y",M,6.56,[[-1.35,0],[1.35,0],[0,.72]],1.74,D(H_,.85),"stein"],["X",M,7.45,.3,.5,1.3,D(H_,.9),"stein",.9],
 [["D",M+p,2.2,4.0,None,"#4f3f33"] for p in(-4.07,0,4.07)][1:2],[["X",M+p,.5,2.2,3.7,.05,"#4a423b","holz"] for p in(-4.07,4.07)],[["X",M+p,1.4,1.7,2.6,.08,"#2d3846","metall"] for p in(-4.07,4.07)],[["X",M+p,1.4,.09,2.6,.1,W_,"holz"] for p in(-4.07,4.07)],
 ]
FL=[flug2(0),giebel(6.1,16.6,5.6)]
el=[flug2(0),[e for e in teil(einzeln(MI),0,33.1)]]
def seite(LS): return [["C",0,-5,LS,6.05,RS,"quader"],simse(0,LS),[["X",q,-5,.95,20.4,.2,H_,"quader"] for q in(.5,LS-.5)],[reihe(2.6,y,1.0,hh,3,1.55)+reihe(LS/2-.775,y,1.0,hh,2,1.55)+reihe(LS-5.7,y,1.0,hh,3,1.55) for y,hh in((1.9,2.8),(7.3,2.7),(11.9,2.5))],reihe(2.6,-2.1,1.0,1.7,3,1.55),reihe(LS-5.7,-2.1,1.0,1.7,3,1.55),giebel(LS/2,16.6,6.2)]
if __name__=="__main__": print("Teile",len(einzeln(MI)),len(einzeln(FL)),len(einzeln(seite(19.5))))
h(126351563,C,"#5f6064","schiefer",1,el,gw=H_,fr=W_,so=None,tu="#4f3f33",h0=6.2,oh=4.7,n=3,ax=12,w="kreuz",ws=[1.0,2.6],kante=[[506.7,-340.5],[495.3,-336.0],[495.6,-334.9],[464.9,-322.6],[464.5,-323.6],[453.2,-319.0]],el2=[w2([-.37,-.93],12.2,FL),w2([-.37,-.93],33.1,MI),w2([-.94,.34],1.1,simse(0,1.1)),w2([.92,-.40],1.0,simse(0,1.0)),w2([-.93,.37],19.5,seite(19.5)),w2([.93,-.37],19.7,seite(19.7))])
