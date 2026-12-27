from add_o import *
def blk(i,a,col,n,ax,**k):
    k.setdefault("ws",(1.1,1.3)); return h(i,a,col,k.pop("roof","#55555a"),k.pop("rt",None),n=n,ax=ax,h0=k.pop("h0",3.0),hh=k.pop("hh",2.85),**k)
W="#e8e7e2"
def bals(n,l,r,t="eisen"): return [[f,l,r,t] for f in range(1,n+1)]
save(33,[
 blk(230341414,"Sinzheimer Straße 125","#e2e0da",1,8,fr="#4a3a30",bal=[[1,3,7,"eisen"]],so="#6a5a50",h0=2.5,hh=2.3),
 h(108414550,"Weiherstraße 2","#dccd8c","#3c4048",n=1,ax=3,ws=(1.2,1.2),fr="#e8e6e0",tu="#6a4030",bal=[[1,1,3,"stein"]],so="#8a8478",h0=2.7,hh=2.6,gi=0),
 blk(108414073,"Weiherstraße 6","#e6e4de",2,7,ws=(1.6,1.6),bal=bals(2,1,2,"eisen")),
],[283592897,291143231,282878301,291143234,108414122])
def mod(i,a,ax):
    return blk(i,a,"#e9e9e6",2,ax,w="eins",ws=(1.1,2.2),fr="#2e3034",bal=bals(2,1,ax,"gitter"),so="#3a3c40",tu="#2e3034",eg="DW" if ax<3 else "GDW",roof="#3a3c40")
save(34,[
 mod(314100194,"Weiherstraße 1",2), mod(108414401,"Weiherstraße 3",3),
 h(108414353,"Weiherstraße 11","#e4e2dc","#4a3a36",n=1,ax=4,ws=(1.3,1.1),so="#8a8884",h0=2.7,gau=1),
 h(656511121,"Weiherstraße 13","#e6e2da","#8a4434",n=0,ax=3,eg="GGD",h0=2.8,gi=1,trim="#8a2a28"),
 h(108414113,"Weiherstraße 9","#dcdcda","#55585c",None,n=1,ax=3,h0=2.9),
 h(108410113,"Weiherstraße 15","#e2e0dc","#3e3c3e",n=1,ax=4,ws=(1.0,1.1),gi=2),
 h(656511116,"Weiherstraße 14","#ece8de","#6e6258",n=1,ax=2,eg="WD",ws=(1.1,1.2),fr="#5a4a40",so="#8c8884",h0=3.2),
],[108413996])
save(35,[
 h(656511112,"Weiherstraße 17","#e2e0da","#4a4446",n=1,ax=3,ws=(1.0,1.1),gi=2),
 h(108414309,"Weiherstraße 7a","#dfddd8","#44363a",n=1,ax=3,eg="WWD",ws=(1.4,1.0),gau=1,tu="#4a201c",so="#8a8a88",h0=2.6,hh=2.1),
 h(658594681,"Wörthstraße 1a","#e4e2dc","#5a4a46",n=2,ax=2,st=1,w="kreuz",ws=(1.0,1.4),bal=[[1,1,1,"stein"],[2,1,1,"stein"]],so="#9a7468",h0=3.0),
 h(658594668,"Wörthstraße 1","#e6e5e0","#4c4648",n=1,ax=2,ws=(1.0,1.3),gi=1),
],[171497560,169478721,658594688,658594728])
def mw(i,a,el,**k): return h(i,a,k.pop("col","#d4d0c8"),k.pop("roof","#4a4446"),n=2,ax=3,el=el,h0=2.7,hh=2.5,**k)
e9=[["C",0,0,10.3,2.4,"#c2a478","putz"],["L",0,2.4,10.3,.15],["X",5.15,8.9,10.3,.3,.3,"#e4dccc","stein"],["N",0,9.2,10.3,1.9,"#7a3c34","ziegel",.45],["U",3.0,9.5,1.6,1.3],["U",7.4,9.5,1.6,1.3]]+[["F",x,y,1.1,1.5,"kreuz","flach"] for x in(2.8,7.8) for y in(3.6,6.5)]+[["F",x,.9,.8,.6,"eins","flach"] for x in(2.8,7.8)]
def e9a(W_,door):
    L=W_; return [["C",0,0,L,1.0,"#8c8880","putz"],["C",L*.62,1.0,L*.38,L and 6.3,"#a88a6c","putz"]]+[["F",x,y,1.1,1.2,"zwei","flach"] for x in(L*.14,L*.42) for y in(3.6,6.0)]+[["F",x,y,1.9,1.2,"zwei","kein"] for x in(L*.8,) for y in(3.6,6.0)]+[["D",L*.74,1.2,2.3],["G",L*.9,1.4,2.0],["X",L*.8,2.55,L*.36,.14,.9,"#4a4642","metall"],["F",L*.2,1.2,1.1,1.0,"zwei","flach"]]
def kurve(i,a,L,n,**k):
    hh=2.75; ax=int(L/3.4); el=[["C",L*.18,0,L*.24,3.0+n*hh,"#5e5c60","putz"]]
    for f in range(n+1):
        y=1.0+f*hh
        for j in range(1,ax-1):
            x=(j+.5)*L/ax
            if f==0 and j==2: el.append(["D",x,1.4,2.4,"glas","#3a3c40"]); continue
            el+=[["F",x,y,1.1,1.5,"eins","kein"],["X",x+.9,y,.6,1.5,.08,"#d8a030","holz"]]
        if f: el+=[["X",1.5,y-1.0,3.0,1.1,1.1,"#b8b4ac","putz"],["X",L-1.5,y-1.0,3.0,1.1,1.1,"#b8b4ac","putz"],["F",1.5,y,1.4,1.9,"zwei","kein"],["F",L-1.5,y,1.4,1.9,"zwei","kein"]]
    return h(i,a,"#e2e0da","#6a6a6e",None,n=n,ax=ax,el=el,fr="#48484c",so="#6a6a6c",h0=3.0,hh=hh,**k)
save(36,[
 mw(596632535,"Wörthstraße 9",e9,col="#d8d0bc",trim="#c9b090",so="#a88c64",roof="#7a3c34"),
 mw(596632536,"Wörthstraße 9a",e9a(9.0,1),so="#8c8880"),
 mw(658594637,"Wörthstraße 9b",e9a(8.9,1),so="#8c8880"),
 kurve(550461233,"Wörthstraße 97",19.3,2),
],[658594731,658594647,658594660,596632537])
e10=[["C",0,0,12,1.7,"#a87a70","quader"],["L",0,1.7,12,.2],["E",2.8,1.9,3.2,3.0,.8],["F",1.9,2.6,.9,1.7,"zwei","flach"],["F",3.6,2.6,.9,1.7,"zwei","flach"],["B",4.4,4.95,3.6,"eisen"],["F",4.4,5.0,1.3,1.9,"zwei","gesims"],["F",8.0,2.5,1.0,1.7,"zwei","flach"],["F",10.3,2.5,1.0,1.7,"zwei","flach"],["F",8.0,5.0,1.0,1.6,"zwei","flach"],["F",10.3,5.0,1.0,1.6,"zwei","flach"],["D",6.3,1.2,2.6],["T",9.2,1.3,1.6,1.3,"Handarbeiten","#e8e6de","#444444"],["L",0,6.45,12,.25],["Y",4.4,6.7,[[-2.8,0],[2.8,0],[2.2,1.4],[1.0,2.3],[-1.0,2.3],[-2.2,1.4]],.1,"#e4dcd0","putz"],["F",4.4,7.2,1.0,1.1,"zwei","flach"]]
save(37,[
 kurve(550461230,"Wörthstraße 99",20.9,4),
 kurve(550461232,"Wörthstraße 93",20.5,3),
 kurve(550461231,"Wörthstraße 95",20.9,4),
 h(596632532,"Wörthstraße 12","#dedad2","#6a4038",n=1,ax=2,ws=(1.2,1.6),fr="#a85a4a",trim="#b47c6c",so="#8a4438",h0=3.4),
 h(658594641,"Wörthstraße 10a","#e0d8cc","#7a4438",n=1,ax=4,st=1,el=e10,trim="#b08678",fr="#8a4a40",so="#a87a70",h0=3.6,hh=3.0),
 blk(1041930029,"Wörthstraße 24","#e8e6e0",5,5,bal=bals(5,1,2,"gitter")+bals(5,1,1,"stein"),hh=2.95),
],[596632534,596632533])
auto=[["S",2.2+3.5*i,.2,3.3,2.8] for i in range(10)]+[["X",17.85,3.1,35.7,1.0,.4,"#1e2024","metall"],["T",30,3.6,5,.7,"PEUGEOT","#1e2024","#e8e8e8"]]
save(38,[
 blk(1041930027,"Wörthstraße 20","#e6e5e0",3,4,bal=bals(3,1,2,"gitter"),hh=3.1),
 blk(1041930028,"Wörthstraße 22","#e2e1dc",3,4,fr="#4a4c50",ws=(1.0,1.6),hh=3.2),
 h(280783833,"Zollernweg 2","#e4e2da","#4a302a",n=1,ax=4,ws=(1.0,1.1),gau=2,h0=2.6,hh=2.0,fr="#5a4030"),
 h(1251331131,"ohne Adresse","#3a3c42","#2e3036",None,n=0,ax=10,el=auto,fr="#2a2c30",h0=4.0),
 blk(283938786,"ohne Adresse","#dddbd2",2,22,w="zwei",ws=(2.2,1.6),fr="#55585a",h0=3.4,hh=3.2,so="#8a8880"),
],[401184441,283938792,208373573])
