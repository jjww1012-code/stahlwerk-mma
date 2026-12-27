from add_o import *
def win(xs,y,b,h,um="flach",art="zwei"): return [["F",x,y,b,h,art,um] for x in xs]
def balk(x,y,b): return [["B",x,y,b,"eisen"],["X",x,y-.22,b,.22,.9,"#c8c4ba","stein"],["K",x-b/2+.3,y-.2,.3,.6,.6,"#c8c4ba"],["K",x+b/2-.3,y-.2,.3,.6,.6,"#c8c4ba"]]
def dorm(xs,y=8.6): return [["U",x,y,1.4,1.4] for x in xs]
W1="#ecebe6"
e185=[["C",0,0,10.3,.8,"#9a907c","stein"]]+[["X",x,y,1.7,2.55,.06,W1,"stein"] for x in(2.0,5.8) for y in(1.0,4.75)]+[["F",x,y,1.3,2.25,"zwei","giebel"] for x in(2.0,5.8) for y in(1.15,4.9)]+[["D",8.8,1.2,2.9],["F",8.8,4.9,1.0,2.0,"zwei","flach"],["T",4.0,3.9,4.6,.7,"PIZZA-DÖNER","#d8b84a","#8a2418"],["L",0,4.3,10.3,.15],["L",0,7.9,10.3,.4],["Q",.2,.8,.4,7.1],["Q",7.6,.8,.3,7.1]]+dorm([2.6,7.2],8.55)
e187=[["C",0,0,9.1,.9,"#8a7a54","stein"],["D",1.2,1.0,2.6,"glas","#e8e6e0"]]+win([4.0,6.9],1.2,1.3,1.9)+win([2.2,7.3],4.5,1.2,1.8)+[["F",4.7,4.2,1.2,2.2,"zwei","flach"]]+balk(4.7,4.15,3.3)+win([2.2,4.8,7.3],7.6,1.1,.9)+[["L",0,8.9,9.1,.35]]
e189=[["C",0,0,7.8,1.0,"#9c9a94","stein"],["S",1.3,1.0,1.5,2.7],["D",3.6,1.5,3.0,"glas","#6a6864"],["S",5.7,1.0,1.9,2.6],["D",7.2,.7,2.6,"glas","#e8e6e0"],["L",0,4.0,7.8,.2]]+win([1.3,6.5],4.9,1.2,1.9,"gesims")+[["F",3.8,4.6,1.2,2.3,"zwei","gesims"]]+balk(3.8,4.55,3.4)+win([1.4,3.8,6.4],7.8,1.1,.8)+[["L",0,8.8,7.8,.35]]
e191=[["C",0,0,11.5,1.1,"#9c9a94","stein"],["D",5.75,1.5,3.6,"glas","#2e3034"],["S",2.6,1.1,2.4,2.6],["S",8.9,1.1,2.4,2.6],["F",10.8,1.3,.8,2.1,"zwei","flach"],["T",5.75,4.15,4.4,.5,"GALERIE KLEINER PRINZ","#e4e2dc","#222222"],["Z",4.3,3.2],["Z",7.2,3.2],["L",0,4.5,11.5,.22]]+win([2.2,9.3],5.3,1.3,2.0,"gesims")+[["F",5.75,5.1,1.3,2.3,"zwei","gesims"]]+balk(5.75,5.05,4.0)+[["L",0,8.4,11.5,.2],["L",0,9.0,11.5,.4]]+dorm([3.0,8.5],9.55)
def alt(i,a,col,el,**k): return h(i,a,col,k.pop("roof","#4a3c38"),k.pop("rt","ziegel"),n=1,ax=3,st=1,el=el,h0=4.2,hh=4.0,trim=k.pop("trim",W1),**k)
glas=[["C",30,0,5,17,"#3a4250","metall"]]+[["F",x,y,1.6,1.7,"eins","kein"] for y in(1.2,4.5,7.8,11.1,14.4) for x in [3+3.6*i for i in range(8)]+[37+3.6*i for i in range(9)]]+[["F",x,y,1.3,2.6,"zwei","kein"] for y in(3.6,6.9,10.2,13.5) for x in(31.3,33.7)]+[["D",32.5,3.0,3.2,"glas","#2a3038"],["T",8,16.4,8,1.4,"Volksbank pur","#ffffff","#1a4a9a"],["L",0,17.4,70.9,.3]]
auto=[["S",2.5+3.4*i,.15,3.2,1.9] for i in range(10)]+[["X",17.9,2.15,35.8,.9,.4,"#2a2c30","metall"],["T",29,2.6,9,.6,"AUTOHAUS SCHMITT","#2a2c30","#ffffff",]]
e205=[["S",2.6+4.2*i,.3,3.6,2.7] for i in range(8)]+[["X",17,3.2,34,.6,.3,"#6a4a32","metall"],["T",8,3.5,6,.6,"Sparkasse","#c81a1a","#ffffff"]]+[["F",1.6+2.6*i,y,2.2,2.5,"zwei","kein"] for y in(4.4,7.8) for i in range(13)]+[["X",.3+2.6*i,3.8,.22,7.2,.25,"#8a6a48","metall"] for i in range(14)]+[["L",0,7.2,34,.35],["L",0,10.8,34,.4]]
save(27,[
 alt(314746510,"Rheinstraße 185","#dcc98a",e185,so="#9a907c"),
 alt(314746511,"Rheinstraße 187","#bcb076",e187,so="#8a7a54",trim="#dcd8cc"),
 alt(314746512,"Rheinstraße 189","#c9c6bf",e189,so="#9c9a94",trim="#e2e0da"),
 alt(563814850,"Rheinstraße 191","#d4d2cd",e191,so="#9c9a94",shop="Galerie Kleiner Prinz"),
 h(95366753,"Rheinstraße 132","#bdb8aa","#70706e",None,n=4,ax=20,el=glas,fr="#2c3440",h0=4.0,hh=3.4,shop="Volksbank pur"),
 h(283938784,"Rheinstraße 199","#d8dadc","#55585c",None,n=0,ax=10,el=auto,fr="#2a2c30",h0=2.4,shop="Autohaus Schmitt"),
 h(215068138,"Rheinstraße 205","#7c5c40","#4a3a2e",None,st=2,n=2,ax=13,el=e205,fr="#5a4634",h0=3.8,hh=3.6,shop="Sparkasse"),
],[291527017])
def blk(i,a,col,n,ax,**k):
    k.setdefault("ws",(1.2,1.4)); return h(i,a,col,k.pop("roof","#55555a"),k.pop("rt",None),n=n,ax=ax,h0=k.pop("h0",3.0),hh=k.pop("hh",2.85),**k)
def bals(n,l,r,t="eisen"): return [[f,l,r,t] for f in range(1,n+1)]
save(28,[
 blk(335532565,"Rheinstraße 138","#dcdcd4",4,3),
 blk(283938801,"Rheinstraße 160","#e6dcae",3,4,bal=bals(3,2,3),so="#b0aca0",gau=1),
 blk(295891139,"Rheinstraße 164","#c8c8ca",4,13,bal=bals(4,3,4)+bals(4,9,10),ce="#b4808a"),
 blk(295891141,"Rheinstraße 170","#d0d0d2",4,8,bal=bals(4,3,4)+bals(4,6,7),ce="#b4808a"),
 h(680936081,"Rheinstraße 172","#d4ceb6","#5a5450",n=1,ax=3,ws=(.9,1.2),gi=2,h0=2.9),
 h(295891134,"Rheinstraße 176","#8c9a80","#6a4a40",n=0,ax=5,st=1,w="bogen",ws=(1.1,1.7),h0=3.2,trim="#c8c8b8"),
],[283938803,278554941])
# Rheinstrasse 287 (RingFoto Springmann)
e287=[["S",1.8+3.1*i,.3,2.8,2.4] for i in range(5)]+[["D",17.6,1.4,2.7,"glas","#e8e6e0"],["M",8.0,3.25,15.8,"#b0242c"],["X",9.6,3.25,19.3,.95,.2,"#eeece6","putz"],["T",8.5,3.72,9,.65,"RINGFOTO Springmann",None,"#a0121c"]]+[["F",x,y,2.0,1.5,"zwei","flach"] for y in(4.7,7.4) for x in(3.0,7.0)]+[["F",x,y,1.3,1.55,"zwei","flach"] for y in(4.7,7.4,10.0) for x in(14.6,)]+[["F",3.0,10.0,2.0,1.4,"zwei","flach"],["F",7.0,10.0,2.0,1.4,"zwei","flach"]]+[["B",14.6,y,3.0,"eisen"] for y in(4.45,7.15)]+[["X",14.6,y,3.0,.75,.55,"#8a5a44","metall"] for y in(4.45,7.15)]
save(29,[
 h(447952434,"Rheinstraße 287","#d69a80","#50444a",n=3,ax=5,el=e287,h0=4.1,hh=2.65,shop="RingFoto Springmann",trim="#e8e2da"),
 blk(336688340,"Schwarzwaldstraße 125","#e6e6e2",2,4,gau=2,rt="schiefer"),
 blk(314746513,"Schweigrother Straße 2","#d6d6d0",3,4,ws=(1.0,1.3)),
 h(447952439,"Siedlungstraße 6","#c4b076","#8a4e3c",n=1,ax=3,st=6,w="kreuz",ws=(1.0,1.45),la="#5f7880",trim="#b4a48a",h0=2.9),
],[291355297,283592858,283592838,283592887])
save(30,[
 h(308608620,"Siedlungstraße 4","#c4b076","#8a4e3c",n=1,ax=3,st=6,w="kreuz",ws=(1.0,1.45),la="#5f7880",trim="#b4a48a",gau=1,h0=2.9),
 h(381004224,"Siedlungstraße 3","#bcae80","#7e4a3a",n=1,ax=2,st=6,w="kreuz",ws=(1.0,1.5),la="#7a8488",trim="#b4a48a",h0=2.9),
 h(447952433,"Siedlungstraße 2","#d6cca8","#6e463a",n=1,ax=5,ws=(1.0,1.3),gau=1,h0=2.9),
 h(447952429,"Siedlungstraße 1","#c8b67e","#8a4e3c",n=1,ax=3,st=6,w="kreuz",ws=(1.0,1.45),la="#5f7880",trim="#b4a48a",gau=1,h0=2.9),
 blk(1144152511,"Sinzheimer Straße 5","#dedcd6",3,6,ws=(1.0,1.9),fr="#3e4044",w="eins",ce="#dedcd6",hh=3.1,h0=3.4),
 h(284570575,"Sinzheimer Straße 1","#4666a6","#3a3c42",n=2,ax=4,ws=(1.1,1.4),eg="SSDS",h0=3.4,gau=2),
],[283592883,283592878])
save(31,[
 h(1144152512,"Sinzheimer Straße 9","#deded8","#8a4c38",n=2,ax=2,ws=(.8,1.1),so="#9a7060",h0=3.6),
 blk(1144152513,"Sinzheimer Straße 9a","#e0deda",3,5,ws=(1.0,2.0),fr="#3e4044",w="eins",hh=3.3,h0=3.5),
 h(283592879,"Sinzheimer Straße 19","#bfaea2","#8a4a3a",n=2,ax=4,st=1,w="kreuz",ws=(1.0,1.7),trim="#e6e2dc",so="#5a585c",h0=3.4,hh=3.0),
 blk(316065610,"Sinzheimer Straße 79","#d8d0bc",3,8,bal=bals(3,3,6,"stein"),roof="#4a4446"),
 h(283592888,"Sinzheimer Straße 27","#d6c890","#6a4a3c",n=2,ax=3,ws=(1.0,1.3),h0=2.7,hh=2.4),
],[283592875,283471849,284570565])
save(32,[
 h(316065597,"Sinzheimer Straße 79a","#dcdee0","#55585c",None,n=0,ax=8,eg="SSSSDSSS",h0=3.3,fr="#3a5a48"),
 h(283592891,"Sinzheimer Straße 31","#e0ded6","#6a4438",n=1,ax=3,ws=(1.1,1.3),gau=2,h0=2.9),
 h(283592893,"Sinzheimer Straße 33","#dcd4be","#4e4446",n=1,ax=3,ws=(1.1,1.3),gau=2,h0=2.9),
],[295476496,291143195,283592889,283592895,283592896])
