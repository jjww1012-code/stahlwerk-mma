from basis import *; import math
def bogen(x,y,b,hh,c,v=.14,d=.2):  # Bogenrahmen: Kaempferhoehe y, lichte Breite b, Stich hh, Staerke d
    import math; n=10; a=[[math.cos(math.pi*k/n)*(b/2+d),math.sin(math.pi*k/n)*(hh+d)] for k in range(n+1)]; i=[[math.cos(math.pi*k/n)*b/2,math.sin(math.pi*k/n)*hh] for k in range(n,-1,-1)]
    return ["Y",x,y,[[round(p,2),round(q,2)] for p,q in a+i],v,c,"stein"]
def bf(xs,y,b,h,c,art="bogen"):  # Rundbogenfenster mit Rahmen und Bank
    r=[]
    for x in xs: r+=[["F",x,y,b,h,"bogen","kein"],bogen(x,y+h-b/2,b,b/2,c),["X",x-b/2-.1,y,.2,h-b/2,.12,c,"stein"],["X",x+b/2+.1,y,.2,h-b/2,.12,c,"stein"],["X",x,y-.18,b+.5,.16,.18,c,"stein"]]
    return r
if __name__=="__main__":
    # --- Lange 33 orange
    C="#e8b45c"; S_="#e9d2a0"; A=[1.7+3.22*j for j in range(7)]; K_="#2b2c2e"
    h(264956754,C,"#7b4a38","ziegel",6,[
     ["X",11.4,3.95,22.8,.5,.1,"#d9a750","putz"],
     laden(.3,9.3,3.5,[(3,"S"),(2,"D"),(3,"S")],"#dba54e",so="#9c7a45",pw=.6,rahm="#3a332a"),["M",4.8,3.7,8.8,"#c9c6be"],
     ["D",10.3,1.2,2.7],["X",10.3,2.75,1.6,.16,.18,S_,"stein"],
     ["X",16.9,3.05,11.2,.85,.22,K_,"metall"],laden(11.4,22.5,3.1,[(3,"S"),(1.6,"D"),(3,"S"),(3,"S")],"#dba54e",so="#6f6250",pw=.55,rahm=K_),
     gurt(0,22.8,4.5,S_,.28,.2),fr(A,5.15,1.25,2.35,"kreuz","flach",S_,brust=.4),
     gurt(0,22.8,8.35,S_,.24,.16),fr(A[:3]+A[4:],9.0,1.2,2.0,"kreuz","flach",S_,dach="konsole",brust=.38),["F",A[3],8.7,1.2,2.35,"kreuz","flach"],["X",A[3],11.4,1.9,.12,.26,S_,"stein"],balk(A[3],8.6,5.2,S_,"eisen",3,.85),
     gurt(0,22.8,12.05,S_,.24,.16),fr(A[:3]+A[4:],12.75,1.15,1.7,"zwei","flach",S_),["F",A[3],12.4,1.15,2.1,"zwei","flach"],balk(A[3],12.3,2.7,S_,"eisen",2,.8),
     kranz(0,22.8,16.0,"#dfb469",1.1,.5),[["U",x,16.35,2.6,1.7] for x in (2.6,6.3,12.0,15.7)],["X",22.6,0,.14,15.4,.12,"#5b4b3a","metall"],
     ["C",29.9,3.6,1.6,12.4,"#e3cfa6","stein"],[["F",30.7,y,.8,b,"zwei","flach"] for y,b in((5.0,2.3),(8.9,2.1),(12.6,1.9))],[["X",30.7,y,1.6,.25,.2,"#d9c394","stein"] for y in(4.3,8.2,11.9,15.6)]],
     gw=S_,fr="#f3efe6",so="#a88a55",h0=4.5,oh=3.8,n=3,ax=7,w="kreuz",ws=[1.15,1.9],shop="Tchibo")
    # --- Lange 34 rosa + gelb (Bad-Hotel)
    P="#eec9b6"; S_="#e8dcc8"; Y="#efc77c"; o=12.4; A=[1.6,4.1,6.6,9.1,11.3]; B=[o+1.35+2.43*j for j in range(7)]
    h(264960013,P,"#5a5e64","schiefer",6,[
     laden(.15,9.9,3.75,[(2.7,"S"),(2.6,"S"),(2.4,"S"),(1.8,"D")],"#e2dccb",so="#a79e8e",pw=.42,rahm="#6e7168"),["X",5.0,3.75,9.8,.55,.2,"#e2dccb","stein"],["X",5.0,4.3,9.9,.12,.34,"#e2dccb","stein"],["T",3.2,4.02,3.0,.36,"MORE & MORE",None,"#6a6458"],["T",7.6,4.02,2.9,.32,"Ernsting's family",None,"#c0392f"],
     ["X",11.2,.1,1.5,3.1,.1,"#e2dccb","stein"],["D",11.2,1.2,2.95,"glas","#a9aeb2"],["X",12.15,1.0,.1,1.5,.1,"#c4356a","metall"],
     gurt(0,12.4,4.75,S_,.24,.18),fr([A[0],A[3],A[4]],5.35,1.15,2.15,"kreuz","flach",S_,dach="gerade",brust=.35),R("F",A[1:3],5.05,1.15,2.5,"kreuz","flach"),R("X",A[1:3],7.7,1.6,.14,.2,S_,"stein"),balk(5.35,5.0,5.0,S_,"eisen",4,.85),
     gurt(0,12.4,8.35,S_,.2,.14),fr([A[1],A[2],A[4]],9.05,1.1,1.95,"kreuz","flach",S_,dach="gerade"),R("F",[A[0],A[3]],8.75,1.1,2.3,"kreuz","flach"),[balk(x,8.7,2.3,S_,"eisen",2,.8) for x in(A[0],A[3])],R("X",[A[0],A[3]],11.2,1.6,.12,.2,S_,"stein"),
     gurt(0,12.4,11.8,S_,.2,.14),fr([A[0],A[1],A[2],A[4]],12.5,1.1,1.8,"kreuz","flach",S_,dach="giebel"),["F",A[3],12.2,1.1,2.15,"kreuz","flach"],["Y",A[3],14.6,[[-.8,0],[.8,0],[.55,.3],[0,.55],[-.55,.3]],.2,S_,"stein"],balk(A[3],12.15,2.3,S_,"eisen",2,.8),
     kranz(0,12.4,16.5,S_,1.15,.45),[["U",x,16.8,1.2,1.7] for x in (2.4,5.4,8.4,11)],["X",12.3,0,.14,15.6,.13,"#8d8577","metall"],
     ["C",o,-.5,17.3,17.2,Y,"putz"],["C",o,-.8,17.3,2.3,"#cfc6b4","quader"],[["X",o+8.65,1.6+.5*k,17.3,.05,.035,D(Y,.86),"putz"] for k in range(6)],
     bf([b for j,b in enumerate(B) if j!=3],1.75,1.25,2.35,"#efe6d2"),
     ["X",B[3]-.95,.0,.4,3.7,.3,"#e6e0d2","stein"],["X",B[3]+.95,.0,.4,3.7,.3,"#e6e0d2","stein"],["D",B[3],1.4,3.1,"glas","#33302c"],["X",B[3],3.7,2.9,.35,1.3,"#d6d2c8","metall"],
     ["T",o+3.9,4.72,4.6,.42,"BAD-HOTEL ZUM HIRSCH",None,"#6b5636"],gurt(o,17.3,5.15,"#efe2c0",.22,.16),
     fr(B,5.65,1.1,1.85,"kreuz","flach","#f0e8d4",brust=None),gurt(o,17.3,8.35,"#efe2c0",.2,.14),
     fr([B[0],B[1],B[4],B[5],B[6]],8.95,1.1,1.95,"kreuz","flach","#f0e8d4",dach="gerade"),R("F",B[2:4],8.65,1.1,2.3,"kreuz","flach"),balk((B[2]+B[3])/2,8.6,4.7,"#efe2c0","eisen",3,.85),
     gurt(o,17.3,11.75,"#efe2c0",.2,.14),fr([B[0],B[2],B[4],B[6]],12.3,1.1,1.85,"kreuz","flach","#f0e8d4",dach="gerade"),R("F",[B[1],B[3],B[5]],12.05,1.1,2.15,"kreuz","flach"),[balk(b,12.0,2.2,"#efe2c0","eisen",2,.8) for b in(B[1],B[3],B[5])],
     kranz(o,17.3,16.0,"#f0e6cc",1.3,.5),[["X",b,14.75,.5,.5,.06,"#efe2c0","stein"] for b in B],[["U",b,16.75,1.1,1.3] for b in B]],
     gw=S_,fr="#f4f2ec",so="#b5aa98",h0=4.7,oh=3.8,n=3,ax=6,w="kreuz",ws=[1.1,1.9],shop="More & More")
    # --- Lange 43 Nordseite (x 5.3 .. 29.6)
    C="#e6e8ea"; S_="#c3c1ba"; o=5.3; A=[o+1.9,o+5.6,o+13.8,o+18.5,o+22.4]; g=o+9.7
    el=[["C",o,-1.5,24.3,2.6,"#8e979f","putz"],["X",o+12.1,1.05,24.3,.12,.1,"#8e979f","putz"],
     fr([A[0]],3.15,.95,1.25,"zwei","flach",S_),fr([A[1]],2.45,1.05,1.75,"zwei","flach",S_),fr([A[2]],1.75,1.8,2.45,"zwei","flach",S_,gitter=True),fr([A[3]],1.75,1.2,2.2,"zwei","flach",S_,gitter=True),fr([A[4]],1.75,1.05,2.0,"zwei","flach",S_,gitter=True),
     ["P",g,3.1,3.75,"bogen"],bogen(g,3.0,3.1,1.5,S_,.2,.42),["X",g-1.77,.6,.44,2.4,.18,S_,"stein"],["X",g+1.77,.6,.44,2.4,.18,S_,"stein"],["X",g-1.8,2.85,.62,.2,.26,S_,"stein"],["X",g+1.8,2.85,.62,.2,.26,S_,"stein"],["X",g,2.95,3.1,.18,.1,"#6b737b","holz"],
     [["Y",g,3.13,[[math.cos(a)*.35,math.sin(a)*.35],[math.cos(a+.12)*1.4,math.sin(a+.12)*1.35],[math.cos(a-.12)*1.4,math.sin(a-.12)*1.35]],.06,"#dfe1e0","holz"] for a in [.3+.51*k for k in range(6)]],["X",g-1.0,.9,.95,1.95,.08,"#6b737b","holz"],["X",g+2.45,1.3,.7,1.6,.07,"#a9adb0","metall"],["X",g-1.75,1.7,.3,.6,.22,"#e0c22e","metall"],
     gurt(o,24.3,5.4,"#d5d7d8",.12,.05),
     fr([A[0],A[1],A[3],A[4]],6.15,1.1,2.0,"kreuz","flach",S_,gitter=True),fr([g],6.15,1.2,2.1,"kreuz","flach",S_,gitter=True),fr([A[2]],6.15,1.8,2.1,"zwei","flach",S_,gitter=True),
     fr([A[0],A[3],A[4]],9.7,1.1,1.95,"kreuz","flach",S_,gitter=True),fr([A[2]],9.7,1.8,1.95,"zwei","flach",S_,gitter=True),["F",A[1],9.4,1.1,2.3,"kreuz","flach"],["F",g,9.4,1.1,2.3,"kreuz","flach"],balk((A[1]+g)/2,9.3,6.0,S_,"eisen",3,.9),
     fr(A+[g],13.0,1.1,1.8,"kreuz","flach",S_,gitter=True),kranz(o,24.3,16.5,"#d9dadb",1.1,0),[["B",o+3.1+6.05*k,16.6,6.0,"eisen"] for k in range(4)]]
    h(264958354,C,"#5b5f64","schiefer",1,el,gw=S_,fr="#f4f4f2",so="#8e979f",tu="#6b737b",h0=5.4,oh=3.5,n=3,ax=6,w="kreuz",ws=[1.1,1.9])
    # --- Lange 45 gruenes Eckhaus: Suedseite x 18.1 .. 29, Schraegseite x 0 .. 7.2
    C="#d3dcc4"; S_="#ece9df"; o=18.1; a=[o+1.35,o+5.2,o+9.4]; b=[o+3.3,o+7.1]; RT_="#8e2430"
    ost=[
     ["C",o,1.0,10.9,4.6,"#dfe3d3","putz"],["X",o+1.5,1.5,2.3,3.1,.08,S_,"stein"],["F",o+1.5,1.75,2.0,2.7,"sprossen","kein"],["X",o+3.2,2.1,.7,1.5,.1,"#2a2a2a","holz"],["D",o+4.7,1.7,3.0,"glas","#2c2a28"],["X",o+6.0,2.0,.5,1.4,.08,"#e6e3da","holz"],["F",o+7.6,1.75,2.3,2.7,"sprossen","kein"],["X",o+7.6,1.5,2.6,.2,.12,S_,"stein"],["X",o+9.95,1.35,1.5,3.5,.1,S_,"stein"],["F",o+9.95,1.75,.8,2.6,"bogen","kein"],
     ["M",o+4.9,5.3,8.6,RT_],["T",o+4.3,4.75,1.8,.3,"POMODORO","#f0ead8","#7a2a26"],gurt(o,10.9,5.75,S_,.34,.26),
     [fr([x-.6,x+.6],6.55,.85,2.1,"kreuz","flach",S_) for x in(a[0],a[2])],[["X",x,8.9,2.6,.14,.22,S_,"stein"] for x in(a[0],a[2])],[["X",x,6.0,2.3,.35,.07,S_,"stein"] for x in a],fr([a[1]],6.55,1.15,2.1,"kreuz","flach",S_,dach="gerade"),
     R("F",b,6.15,1.1,2.5,"kreuz","flach"),R("X",b,8.75,1.6,.12,.2,S_,"stein"),[balk(x,6.1,2.1,S_,"eisen",2,.8) for x in b],[["X",x,7.05,1.3,.2,1.0,"#3a3a3a","metall"] for x in b],
     gurt(o,10.9,10.1,S_,.22,.16),[fr([x-.6,x+.6],10.85,.85,1.95,"kreuz","flach",S_) for x in(a[0],a[2])],fr([a[1]],10.85,1.15,1.95,"kreuz","flach",S_),R("F",b,10.5,1.1,2.4,"kreuz","flach"),[balk(x,10.45,2.1,S_,"eisen",2,.8) for x in b],
     kranz(o,10.9,14.6,S_,1.25,.4),mans(o,10.9,14.65,1.9,[],"#565b63"),[["U",x,14.75,1.1,1.7] for x in(o+2,o+5.4,o+8.8)],["X",o+10.75,0,.14,14,.12,"#8f978a","metall"],
    ]
    h(264958920,C,"#4c5058","schiefer",6,[ost,
     ["C",0,-.5,7.2,2.6,"#b9a08c","quader"],fr([1.9,5.2],3.0,1.05,1.7,"kreuz","flach","#dcd8ca"),fr([1.9,5.2],6.55,1.05,1.9,"kreuz","flach","#dcd8ca",dach="gerade"),fr([1.9,5.2],10.4,1.05,1.9,"kreuz","flach","#dcd8ca"),["T",3.6,5.35,3.4,.45,"BISTRO POMO D'ORO","#eceae2","#7a3a30"],gurt(0,7.2,5.9,S_,.2,.14),kranz(0,7.2,14.6,S_,1.2,.4),mans(0,7.2,14.65,1.7,[(2.0,1.0,1.5),(5.2,1.0,1.5)],"#565b63")],el2=[w2([.77,-.64],3.5,[fr([1.75],y,1.05,1.8,"kreuz","flach","#ece9df") for y in(2.6,6.55,10.4,14.4)]+[gurt(0,3.5,5.9,"#ece9df"),kranz(0,3.5,20.5,"#ece9df",1.1,.4)])],
     gw=S_,fr="#f5f4ef",h0=5.6,oh=4.2,n=2,ax=3,w="kreuz",ws=[1.05,1.9],shop="Bistro Pomo D'oro")
    # --- Lange 48 oranges Eckhaus
    O="#d9743f"; G="#a5a39c"; DK="#2c2f33"; el=[["C",0,-1,20.5,5.3,DK,"metall"]]
    el+=[["S",x,.25,2.4,3.1] for x in(1.7,4.5,7.3,10.1,12.9)]+[["X",x,0,.3,3.7,.18,"#1f2124","metall"] for x in(.3,3.1,5.9,8.7,11.5,14.3)]+[["C",14.6,-1,5.9,4.9,"#4a4c50","stein"],["D",16.6,1.4,2.7,"glas",DK],["X",10.25,3.75,20.5,.6,1.1,"#8b9097","metall"],["T",4.5,2.9,2.6,.4,"","#c23a3a"]]
    el+=[["E",.1,4.5,5.4,13.3,.9]]
    for k in range(4):
        y=4.55+3.35*k; el+=[["X",2.8,y-.12,5.6,.5,1.05,G,"stein"],["X",13.1,y-.12,14.9,.42,.1,G,"stein"],["F",1.05,y+.55,1.4,2.25,"zwei","kein"],["F",2.8,y+.55,1.6,2.25,"zwei","kein"],["F",4.55,y+.55,1.4,2.25,"zwei","kein"]]
        el+=[["F",x,y+.45,.85,2.6,"zwei","kein"] for x in(7.6,11.2,14.8,18.4)]+[["X",x+.62,y+.45,.3,2.6,.05,DK,"metall"] for x in(7.6,11.2,14.8,18.4)]
    el+=[["X",6.35,4.95,1.0,2.6,.06,"#3f4a58","metall"],["X",10.25,17.7,20.5,.4,.3,G,"stein"],["B",2.8,17.9,5.4,"glas"]]+[["U",x,18.2,1.7,1.9] for x in(7.6,11.2,14.8,18.4)]
    h(279407917,O,"#8a5a3a","ziegel",2,el,gw="#8b8a84",fr="#26282b",h0=4.4,oh=3.4,n=4,ax=5,w="zwei",ws=[1.0,2.3],shop="Zahnarzt")
