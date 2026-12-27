from basis import *; import math
from t7 import lad
from t3 import bf
W_="#f0eee8"
# --- 126351562 Gernsbacher Str.: lachsfarbenes Erdgeschoss mit Korbbogenfenstern, eingeschossiger Anbau mit Terrasse
C="#cdb9a2"; S_="#a9a8a6"; EG="#dd9d80"; A=[1.9,5.3,8.7,12.0]; w=14.3
def kf(x,y,b,hh,c=S_): return [["S",x,y,b,hh,"bogen"],bogen(x,y+hh-.45,b,.45,c,.2,.3),[["X",x+s*(b/2+.15),y-.1,.3,hh-.3,.12,c,"stein"] for s in(-1,1)],["X",x,y-.18,b+.5,.18,.2,"#eceeee","stein"],["X",x,y+.25,b*.62,hh-.85,.05,"#cfd6d6","metall",.03]]
el=[["C",0,-.4,19.8,5.0,EG,"putz"],["X",9.9,-.4,19.8,1.0,.12,"#a5a5a4","stein"],[kf(x,.85,2.0,2.35) for x in A],kf(17.0,.85,2.4,2.35),gurt(0,19.8,4.35,"#bcbab6",.28,.24),[["X",x,4.0,.18,.22,.2,"#c9c6c0","metall"] for x in(3.6,7.0,10.4,15.2,18.9)],["X",w,.0,.14,9.6,.14,"#2c2a2b","metall"],["Z",19.3,2.7],["Z",w+.5,5.0]]
for x in A: el+=[["F",x,4.75,1.25,2.35,"sprossen","kein"],[["X",x+s*.8,4.65,.28,2.75,.09,"#f1f0ee","stein"] for s in(-1,1)],["X",x,7.1,1.9,.3,.09,"#f1f0ee","stein"],["B",x,4.75,1.2,"gitter"],["X",x,8.1,1.05,1.5,.05,W_,"holz",.06],[["X",x+s*.26,8.18,.42,1.34,.03,"#2b3641","metall",.1] for s in(-1,1)],["X",x,7.95,1.5,.16,.14,"#c9c4bb","stein"],[["X",x+s*.65,8.05,.2,1.65,.07,"#c9c4bb","stein"] for s in(-1,1)],["X",x,9.62,1.5,.18,.07,"#c9c4bb","stein"]]
el=[["X",w/2,7.7,w,2.3,5.03,C,"putz",-5.0]]+el
el+=[["X",w/2,10.0,w,.22,.6,"#5b4a42","holz"],["X",A[1],4.72,1.1,.22,.3,"#a8623c","holz",.1],["X",17.0,4.6,5.2,.1,.4,"#d9d7d2","stein"],[["X",x,4.7,.5,.45,.5,"#4f6b35","holz",-.7] for x in(15.4,16.4,17.4,18.4)]]
h(126351562,C,"#5b4a48","schiefer",1,el,gw=S_,fr=W_,so="#a5a5a4",h0=4.4,oh=3.4,n=2,ax=5,w="sprossen",ws=[1.25,2.1],shop="Puppenmuseum",kante=[[373.0,-356.4],[359.7,-343.1],[359.4,-341.8]])
# --- Stiftsgasse 2 Paedagogium: Hofseite gestreift mit Lisenen und Medaillons, Giebel mit Schriftzug
C="#d6cdc4"; G_="#a49c94"; S_="#a59683"; BR="#5a3a2c"; o=21.7
el=[]
for x0,w in((0,14.4),(14.4,7.3)):
    n=3 if w>10 else 2; d=w/n
    el+=[["X",x0+w/2,-.5,w,1.0,.12,"#8d8780","stein"],[["X",x0+w/2,.75+.55*k,w,.24,.03,G_,"putz"] for k in range(17) if k!=8],["X",x0+w/2,5.15,w,.3,.2,G_,"stein"],["X",x0+w/2,5.45,w,.1,.3,"#c9bfb4","stein"]]
    for k in range(n+1):
        x=x0+min(max(d*k,.32),w-.32); el+=[["X",x,.3,.62,9.9,.14,"#d9d0c7","putz"],[["Y",x,y,[[.26*math.cos(math.pi*j/6),.26*math.sin(math.pi*j/6)] for j in range(12)],.18,G_,"stein"] for y in(3.6,8.1)]]
    for k in range(n): el+=[["F",x0+d*(k+.5),6.2,1.15,2.3,"bogen","flach"],bogen(x0+d*(k+.5),7.95,1.15,.55,G_,.18,.2),["X",x0+d*(k+.5),6.0,1.6,.18,.18,G_,"stein"]]
    el+=[["X",x0+w/2,10.1,w,.18,1.0,"#c6bbb0","holz"],[["X",x0+.5+1.2*k,9.75,.14,.35,.85,"#b3a79a","holz"] for k in range(int(w/1.2))]]
el+=[["X",o+3.5,-.5,7.0,1.0,.1,"#a89c90","stein"],fr([o+1.5,o+3.5,o+5.6],1.9,1.0,2.0,"eins","flach",S_),["X",o+3.5,2.3,.9,1.5,.04,"#d9cdb8","metall",.02],["X",o+1.5,2.5,.9,1.3,.04,"#d9cdb8","metall",.02],["T",o+3.5,4.85,4.2,.5,"PÄDAGOGIUM",None,"#8a2f2a"],["T",o+3.5,4.4,2.2,.28,"BADEN-BADEN",None,"#8a2f2a"],["X",o+3.5,5.35,7.0,.16,.08,G_,"stein"],[["X",o+3.5,5.75+.5*k,7.0,.22,.03,G_,"putz"] for k in range(13)],fr([o+1.5,o+3.5,o+5.6],6.2,.95,1.7,"eins","flach",S_),fr([o+1.7,o+3.5,o+5.3],9.2,.8,1.3,"eins","flach",S_)]
h(264955442,C,"#5a5350","schiefer",1,el,gw=S_,fr=BR,so="#a89c90",h0=5.2,oh=4.0,n=2,ax=4,w="eins",ws=[1.0,1.9],shop="Pädagogium",kante=[[117.9,-437.1],[107.8,-447.4],[103.0,-452.9],[97.6,-448.5]])
# --- Schlossstr. 11: hellgrau, ocker Gewaende, geschwungener Zwerchgiebel
C="#dcd6ca"; S_="#b39c72"; RB="#7c4534"; A=[1.7,5.0,8.4]
def gf(x,y,b,hh,art="kreuz"): return [["F",x,y,b,hh,art,"kein"],[["X",x+s*(b/2+.12),y-.05,.24,hh+.1,.1,S_,"stein"] for s in(-1,1)],["X",x,y+hh,b+.6,.26,.12,S_,"stein"],["X",x,y-.24,b+.7,.22,.18,S_,"stein"]]
el=[["X",8.3,-1.2,16.6,1.5,.1,"#c4bcae","stein"],["P",1.7,1.3,2.5],["D",1.7,1.1,2.3,None,"#4c3a2c"],[["X",1.7+s*.78,0,.26,2.6,.12,S_,"stein"] for s in(-1,1)],["X",1.7,2.5,1.9,.28,.14,S_,"stein"],["X",2.8,1.4,.25,.4,.05,"#3b4a5a","metall"],[gf(x,.9,1.25,1.75) for x in(5.0,8.4,13.2)],gurt(0,16.6,3.35,S_,.26,.1),[gf(x,4.2,1.15,1.75) for x in A+[12.1,14.4]],[gf(x,7.8,1.15,1.75) for x in A],gf(13.2,7.8,2.9,1.75,"sprossen"),[["X",13.2+s*.75,7.8,.2,1.75,.1,S_,"stein"] for s in(-1,1)],["X",10.3,-.5,.13,11.6,.13,"#c3bdb2","metall"],["X",8.3,11.3,16.6,.24,.55,"#e6e1d6","holz"],["X",8.3,11.55,16.6,.12,.65,"#8a8178","metall"]]
for x in(2.6,6.0,9.6,13.6): el+=[["X",x,12.35,2.2,1.25,1.9,RB,"holz",-2.2],["X",x,13.6,2.6,.14,2.3,"#6b4338","ziegel",-2.3],[["X",x+s*.5,12.5,.8,.95,.06,W_,"holz",-.32] for s in(-1,1)],[["X",x+s*.5,12.6,.62,.75,.04,"#2b3641","metall",-.25] for s in(-1,1)]]
o=16.9
el+=[["X",o+2.1,-1.2,4.0,1.5,.1,"#c4bcae","stein"],gf(o+2.1,1.45,1.0,1.4),gurt(o,4.1,3.3,S_,.26,.1),gf(o+2.1,4.1,1.15,1.8),gf(o+2.1,7.4,1.15,1.8),["Y",o+2.05,10.2,[[-2.05,0],[2.05,0],[2.0,.7],[1.45,1.1],[1.3,2.0],[.9,2.75],[0,3.05],[-.9,2.75],[-1.3,2.0],[-1.45,1.1],[-2.0,.7]],.45,S_,"stein",-.35],["Y",o+2.05,10.25,[[-1.8,0],[1.8,0],[1.75,.5],[1.2,.95],[1.05,1.9],[.7,2.5],[0,2.75],[-.7,2.5],[-1.05,1.9],[-1.2,.95],[-1.75,.5]],.12,C,"putz",.1],["X",o+2.05,10.7,.75,1.4,.06,S_,"stein",.22],["X",o+2.05,10.8,.55,1.2,.05,"#2b3641","metall",.28],["X",o-.2,3.0,1.6,.16,1.1,"#d9d3c6","stein"],["B",o-.2,3.15,1.6,"gitter"]]
h(264960023,C,"#5c4640","ziegel",1,el,gw=S_,fr=W_,so="#c4bcae",h0=3.4,oh=3.6,n=2,ax=5,w="kreuz",ws=[1.15,1.75])
# --- 1572018739: Schulbau, zwei Geschosse, Flachdach mit Gelaender
C="#d9d5ca"; WR="#eef0ee"; DK="#55524e"
def sf(x,y,b,hh,n): return [["F",x,y,b,hh,"kreuz" if n>1 else "zwei","kein"],["X",x,y-.14,b+.2,.14,.16,WR,"stein"]]
def dach(w): return [["X",w/2,6.05,w,.5,.16,"#e6e3da","putz"],["X",w/2,6.5,w,.12,.3,"#8a8780","metall"],["X",w/2,7.45,w,.05,.05,DK,"metall",.05],["X",w/2,7.0,w,.04,.04,DK,"metall",.05],[["X",.1+(w-.2)*k/max(1,int(w/1.4)),6.6,.05,.9,.05,DK,"metall",.05] for k in range(int(w/1.4)+1)],["X",w/2,-.3,w,.75,.08,"#9d9a92","putz"],["X",w/2,3.2,w,.12,.08,"#c6c1b5","putz"]]
el=[dach(5.8),[["X",x,.4,.32,5.7,.1,"#e9e6de","putz"] for x in(.16,2.65,5.64)],sf(1.45,3.85,1.95,1.5,2),sf(4.1,3.85,2.5,1.6,2),sf(1.45,.85,1.95,1.45,2),sf(4.1,.85,2.5,1.5,2),["X",3.9,5.75,1.3,.42,.06,"#2f3f66","metall",.16],["X",3.9,2.65,.7,.35,.05,"#f2f2ee","metall"]]
def gang(w):
    n=max(3,round(w/1.95)); d=w/n; return [dach(w),[["X",d*k+(.15 if k==0 else -.15 if k==n else 0),.4,.3,5.7,.1,"#e9e6de","putz"] for k in range(n+1)],[[sf(d*(k+.5),3.85,1.4,1.55,1),sf(d*(k+.5),.85,1.4,1.5,1)] for k in range(n)]]
h(1572018739,C,"#8a8780",None,0,el,gw=WR,fr=WR,h0=3.2,oh=3.0,n=1,ax=2,w="kreuz",ws=[1.9,1.5],el2=[w2([-.69,.73],7.6,gang(7.6)),w2([-.7,.72],8.8,gang(8.8))])
# --- 265135304: Turnhalle mit Sandsteinsockel, Oberlichtband, Ballfang und Treppenturm
C="#dccfae"; RS="#94675a"; w=15.5
def hz(x,b,n=2): return [["F",x,2.85,b,1.1,"zwei","kein"],["X",x,2.7,b+.2,.14,.14,"#d9d4c6","stein"]]
el=[["C",0,-1.2,w+1.8,3.3,RS,"quader"],["X",w/2,2.05,w+.2,.12,.12,"#a8796a","stein"],[hz(x,b) for x,b in((1.6,1.2),(4.4,2.6),(7.7,2.6),(10.8,1.7),(13.2,1.7))],["F",w+.9,2.6,.8,1.3,"eins","kein"],["X",w/2+.8,4.4,w+1.8,.26,.7,"#6a5648","holz"],["X",w/2+.8,4.65,w+1.8,.14,.85,"#7b6d63","metall"],[["X",.3+2.8*k,4.7,.1,4.2,.1,"#3c5a48","metall",.1] for k in range(7)],[["X",w/2+.8,y,w+1.6,.05,.05,"#4a6656","metall",.12] for y in(5.9,7.3,8.8)]]
T_="#d9dcdc"; el+=[["X",14.9,2.4,2.6,7.4,2.6,T_,"putz",-3.4],["X",14.9,9.8,2.9,.2,2.9,"#b9bcbc","stein",-3.55],[["X",14.9+s*1.15,10.0,.4,.95,.4,"#b05a45","backstein",-1.2] for s in(-1,1)],[["X",14.9,y,.42,1.05,.06,"#3a3230","metall",-.8] for y in(5.6,7.8)],["X",9.0,9.0,9.4,.35,1.4,"#6b5a50","holz",-3.0],["X",9.0,10.3,9.4,.05,.05,"#444","metall",-1.7] if 0 else ["X",9.0,10.3,9.4,.05,.05,"#444444","metall",-1.7],[["X",4.4+1.15*k,9.35,.05,1.0,.05,"#444444","metall",-1.7] for k in range(9)],["X",4.6,4.6,.5,4.4,.5,"#8c8a86","putz",-2.6]]
h(265135304,C,"#6f6d69",None,0,el,gw="#d9d4c6",fr=W_,so=RS,h0=3.2,oh=3.0,n=1,ax=5,w="zwei",ws=[2.0,1.1],kante=[[131.2,-458.7],[117.9,-466.6],[116.1,-466.4]])
# --- 265135286: gelber Trakt mit rotem Sandstein
C="#dccf9f"; RS="#a88578"; w=11.5
def rw(x,y,b,hh): return [[["X",x+s*(b/2+.15),y-.1,.3,hh+.15,.12,RS,"stein"] for s in(-1,1)],["X",x,y+hh,b+.6,.32,.13,RS,"stein"],["X",x,y-.3,b+.8,.28,.2,"#8f7f70","stein"]]
el=[["X",w/2,-1.6,w,1.9,.08,"#c5b88c","stein"],["D",3.6,1.25,2.35,"glas",W_],[["X",3.6+s*.8,-.1,.32,3.4,.14,RS,"stein"] for s in(-1,1)],["X",3.6,2.4,1.3,.16,.12,RS,"stein"],["X",3.6,2.56,1.25,.6,.06,W_,"holz"],["X",3.6,3.15,1.95,.36,.16,RS,"stein"],[["X",3.6,-.35+.17*k,2.2-.2*k,.17,1.0-.35*k,"#8d8a85","stein"] for k in range(2)],["X",4.75,1.9,.35,.35,.05,"#3f9a55","metall"],
 ["F",6.5,1.2,.9,1.9,"kreuz","kein"],["F",7.65,1.2,.9,1.9,"kreuz","kein"],rw(7.07,1.2,2.05,1.9),["X",7.07,1.2,.24,1.9,.12,RS,"stein"],["F",10.1,1.2,.85,1.9,"kreuz","kein"],rw(10.1,1.2,.85,1.9),
 ["X",w/2,5.05,w,.3,.75,"#5a4334","holz"],[["X",.7+1.1*k,4.75,.2,.32,.65,"#4d382b","holz"] for k in range(10)],["X",w/2,5.35,w,.16,.95,"#4b4a48","metall"],[["X",.2+1.85*k,5.5,.05,1.0,.05,"#777a78","metall",.3] for k in range(7)],["X",w/2,6.5,w,.05,.05,"#777a78","metall",.3],["X",w/2,6.0,w,.03,.03,"#8a8d8a","metall",.3],["X",11.3,-.6,.12,5.6,.12,"#d6caa0","metall"],["Z",5.3,3.7]]
h(265135286,C,"#6b5a50",None,6,el,gw=RS,fr=W_,h0=5.0,oh=3.5,n=0,ax=4,w="kreuz",ws=[.9,1.9],kante=[[163.5,-452.2],[157.1,-451.0],[152.4,-451.9]])
# --- Sophienstr. 38: creme, Eckquader, graue Laeden, rote Schilder
C="#e9dfbd"; S_="#b6afa0"; L_="#b9bfb8"; R_="#b8323a"
def seite(o,w,giebel):
    A=[o+w*k for k in(.13,.38,.63,.87)]; e=[["X",o+w/2,-.4,w,2.0,.06,"#dedbd2","putz"],fr(A if not giebel else [A[0],A[1],A[3]],2.35,1.0,1.75,"kreuz","flach",S_),[lad(x,2.35,1.0,1.75,L_) for x in(A if not giebel else [A[0],A[1],A[3]])],gurt(o,w,5.0,S_,.2,.1),fr(A,5.8,1.0,1.85,"kreuz","flach",S_),[lad(x,5.8,1.0,1.85,L_) for x in A],quoin(o+.28,-.3,9.0,S_,.6,.07,.5),quoin(o+w-.28,-.3,9.0,S_,.6,.07,.5)]
    if giebel: e+=[["D",A[2],1.2,2.4,"glas","#5a4a3c"],["X",A[2],3.3,2.6,.08,1.5,"#7f8a88","metall"],[["X",A[2],.2*k,2.2,.2,1.5-.3*k,"#b98d7e","stein"] for k in range(4)],["X",A[0]+.2,1.45,3.0,.42,.1,R_,"metall"],["T",A[0]+.2,1.66,2.6,.26,"KREDITBANK" if 0 else "BERATUNG",None,"#f3efe8"],["X",A[1]+1.6,2.3,.7,.9,.1,R_,"metall"],fr([o+w/2-1.5,o+w/2+1.5],9.4,.9,1.4,"kreuz","flach",S_)]
    else: e+=[["X",o+w/2,8.45,w,.3,.6,"#d9ceac","putz"],["X",A[3],1.45,1.8,.4,.1,R_,"metall"],["X",A[3],-.1,2.4,1.45,.09,"#e9e9e6","holz"]]
    return e
el=[seite(0,12.5,True)[:-4],fr([4.6,7.6],9.4,.9,1.4,"kreuz","flach",S_),seite(12.5,12.9,False),seite(25.4,12.7,True)]
h(264668325,C,"#7a4a3c","ziegel",6,el,gw=S_,fr=W_,la=L_,h0=5.1,oh=3.6,n=1,ax=4,w="kreuz",ws=[1.0,1.8],kante=[[451.1,-309.3],[444.6,-320.0],[433.5,-313.5],[440.1,-302.7]])
# --- Sophienstr. 47: Sandsteinpalazzo, sieben Achsen Rundbogen, Fluegel rechts
C="#c6b08a"; S_="#d3c09c"; B_="#b59e78"; w=18.2; A=[1.45+2.55*k for k in range(7)]
def rb(xs,y,b,hh,d=.24): return [[["F",x,y,b,hh,"bogen","flach"],bogen(x,y+hh-b/2+.02,b,b/2,S_,.16,d),["X",x,y-.22,b+.6,.2,.24,S_,"stein"]] for x in xs]
el=[["C",0,.7,w,4.6,B_,"quader"],["X",11.8,-.6,23.6,1.5,.22,"#a58f6c","stein"],rb([A[k] for k in(0,1,2,4,5,6)],1.7,1.15,2.5),bogen(A[3],2.5,1.8,.9,S_,.4,.45),["D",A[3],1.75,3.2,None,"#2c2320"],[["X",A[3]+s*1.2,0,.5,2.6,.35,S_,"stein"] for s in(-1,1)],[["X",A[3],-.4+.18*k,4.4-.4*k,.18,2.2-.5*k,"#b9a582","stein"] for k in range(4)],gurt(0,w,5.3,S_,.36,.26),rb(A,6.4,1.15,2.3),gurt(0,w,5.95,S_,.14,.14)]
def o2(x,y,b,hh): return [["X",x,y,b+.36,hh,.1,S_,"stein"],["X",x,y,b,hh,.06,"#29323a","metall",.08],["Y",x,y+hh,[[ (b/2+.18)*math.cos(math.pi*k/8),(b/2+.18)*math.sin(math.pi*k/8)] for k in range(9)],.1,S_,"stein"],["Y",x,y+hh,[[b/2*math.cos(math.pi*k/8),b/2*math.sin(math.pi*k/8)] for k in range(9)],.06,"#29323a","metall",.08],["X",x,y,.07,hh+b/2,.05,"#e4ddcc","holz",.12],["X",x,y+hh,b,.07,.05,"#e4ddcc","holz",.12],["X",x,y-.22,b+.7,.2,.24,S_,"stein"]]
el=[["X",w/2,8.95,w,8.6,1.93,C,"putz",-1.9]]+el
el+=[gurt(0,w,10.4,S_,.3,.2),[o2(x,11.6,1.1,1.7) for x in A],gurt(0,w,15.3,S_,.18,.12),[["Y",A[0]+1.27*k,16.0,[[.24*math.cos(math.pi*j/6),.24*math.sin(math.pi*j/6)] for j in range(12)],.08,"#3a342c","metall",.03] for k in range(13)],["X",w/2,16.6,w,.25,.5,S_,"stein"],[["X",.45+.85*k,16.85,.24,.5,.8,B_,"stein"] for k in range(21)],["X",w/2,17.35,w,.3,1.15,S_,"stein"],["X",w/2,17.65,w,.14,1.25,"#6b665c","metall"],
 ["X",20.9,.9,5.4,4.9,.08,C,"quader"],["X",20.9,5.7,5.4,.22,.3,S_,"stein"],["X",20.9,5.92,5.4,3.0,.05,"#e6e0cc","putz"],rb([21.3],1.2,1.2,2.6),["X",19.2,2.0,.8,1.0,.06,"#ece6d6","stein",.08]]
h(126351579,C,"#6b665c",None,1,el,gw=S_,fr="#3b332c",so="#a58f6c",h0=5.6,oh=5.0,n=2,ax=7,w="bogen",ws=[1.15,2.5],kante=[[448.1,-377.4],[451.5,-354.0]])

# --- Schlossstr. 15: rosa, Segmentfenster mit Laeden, Schleppgauben (Traufe 6,2 m ueber dem Hof, Ostwand in zwei Kartenstuecken 9,5 + 15,0)
C="#c98f87"; S_="#ddd6ca"; L_="#c3bda8"; T=6.15
def ost(x0,w,xs,gs):
    e=[["X",x0+w/2,-.8,w,1.9,.1,"#a08a80","stein"],gurt(x0,w,2.65,"#b98078",.16,.08)]
    for x in xs: e+=[["F",x0+x,3.45,1.1,1.8,"sprossen","kein"],[["X",x0+x+s*.63,3.35,.16,1.95,.08,S_,"stein"] for s in(-1,1)],["Y",x0+x,5.2,[[-.75,0],[.75,0],[.75,.14],[.4,.3],[0,.36],[-.4,.3],[-.75,.14]],.1,S_,"stein"],["X",x0+x,3.25,1.5,.16,.16,S_,"stein"],lad(x0+x,3.4,1.3,1.8,L_)]
    e+=[["X",x0+w/2,T-.35,w,.24,.5,"#e3dccb","holz"],["X",x0+w/2,T-.12,w,.14,.66,"#5c5552","metall"]]
    for x in gs: x+=x0; e+=[["X",x,T+.8,1.5,1.35,2.2,"#b5736d","holz",-3.0],["X",x,T+.9,1.2,1.15,.05,W_,"holz",-.8],[["X",x+s*.28,T+.98,.46,.98,.04,"#2b3641","metall",-.74] for s in(-1,1)],["X",x,T+2.15,1.9,.12,2.7,"#3c3a3c","schiefer",-3.2]]
    return e
o=15.0
el=ost(0,15.0,[1.55+2.55*k for k in range(6)],[1.8,5.2,8.6])+[["X",o+5.55,-.8,11.1,1.7,.1,"#8f7f6e","stein"],gurt(o,11.1,2.65,"#b98078",.16,.08)]
for x in(o+1.7,o+4.4,o+7.1,o+9.6): el+=[["F",x,3.3,1.1,1.85,"sprossen","kein"],[["X",x+s*.68,3.25,.26,1.95,.08,W_,"stein"] for s in(-1,1)],["X",x,5.15,1.65,.24,.08,W_,"stein"],["X",x,3.12,1.7,.18,.14,W_,"stein"]]
el+=[balk(o+1.7,3.1,2.2,"#5a4a46","gitter",0),["X",o+5.55,T-.35,11.1,.24,.5,"#e3dccb","holz"],["X",o+5.55,T-.12,11.1,.14,.66,"#5c5552","metall"]]
h(264960024,C,"#3c3a3c","schiefer",6,el,eck=[0,0,6.2,26.1,0,6.2,0,26.1],gw=S_,fr=W_,la=L_,so="#a08a80",h0=2.8,oh=2.9,n=1,ax=9,w="sprossen",ws=[1.1,1.8],kante=[[81.2,-441.8],[73.4,-464.9],[64.7,-457.9]],nurfront=True,el2=[w2([.94,-.35],9.5,ost(0,9.4,[1.5,4.3,7.1],[2.9]))])
