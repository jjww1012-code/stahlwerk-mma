from add_o import *
V=[["C",0,0,11.6,1.1,"#a89a88","stein"],["L",0,3.5,11.6,.18],["L",0,6.5,11.6,.12],["L",0,9.3,11.6,.35],
 ["D",1.6,1.3,2.5],["F",4.0,1.3,1.0,1.7,"zwei","flach"],["F",6.6,1.3,1.0,1.7,"zwei","flach"],["F",8.6,1.3,1.0,1.7,"zwei","flach"],["F",10.3,1.3,.9,1.7,"zwei","flach"],
 ["F",1.6,3.9,1.4,2.2,"zwei","kein"],["F",4.1,4.3,1.1,1.8,"kreuz","flach"],["B",1.9,3.85,3.2,"eisen"],["F",1.6,6.75,1.4,2.1,"zwei","kein"],["F",4.1,7.1,1.1,1.7,"kreuz","flach"],["B",1.9,6.7,3.2,"eisen"],
 ["E",6.3,3.4,4.4,2.9,0.9],["K",7.0,3.4,.4,.7,.7,"#e2d6b4"],["K",10.0,3.4,.4,.7,.7,"#e2d6b4"],["F",7.0,4.2,.8,1.6,"kreuz","flach"],["F",8.0,4.2,.8,1.6,"kreuz","flach"],["F",9.05,4.2,.8,1.6,"kreuz","flach"],["F",10.05,4.2,.8,1.6,"kreuz","flach"],
 ["B",8.5,6.45,4.4,"eisen"],["F",7.4,7.0,1.1,1.8,"kreuz","flach"],["F",9.6,7.0,1.1,1.8,"kreuz","flach"],
 ["U",5.8,9.8,2.2,2.0]]
def mod(i,a):
    return h(i,a,"#e6e3dc","#55585e","schiefer",n=3,ax=4,w="eins",ws=(1.5,1.9),fr="#3b3d40",so="#77756f",h0=3.2,hh=2.7,eg="SSDS",trim="#cfccc4")
save(20,[h(283471852,"Ooser Gartenstraße 2","#d9c690","#5a3430",n=2,ax=4,st=1,w="kreuz",trim="#e2d6b4",so="#a89a88",h0=3.5,hh=3.0,gi=1,el=V),
 mod(602380171,"Ooser Hauptstraße 2"),mod(294836549,"Ooser Hauptstraße 4")],
 [291656329,581545344,307020231,321796148,284588886])
save(21,[
 h(291730439,"Ooser Hauptstraße 17","#b8a98e","#3a3230",n=3,ax=7,w="zwei",ws=(1.3,.9),trim="#c8bca4",hh=2.7),
 h(295476500,"Ooser Hauptstraße 35","#b98f82","#44464a",None,n=4,ax=2,ws=(1.4,1.4),fr="#e4e2dc",so="#8a4f42"),
 h(284588881,"Ooser Hauptstraße 45","#d9dad6","#4a4a4e",n=3,ax=3,ws=(1.1,1.2),eg="WWD",h0=3.0),
 h(291656348,"Ooser Hauptstraße 28","#d8c8c4","#4a3834",n=2,ax=4,st=6,w="kreuz",ws=(1.0,1.5),la="#8b948c",eg="WDWW"),
 h(291656317,"Ooser Hauptstraße 49","#d4d2ca","#6a6866",None,n=0,ax=1,eg="W",h0=2.2,ws=(.1,.1)),
],[291656351,291656238,291656267])
save(22,[
 h(304057791,"Ooser Hauptstraße 38","#e0ddd4","#3b3c42",n=1,ax=4,ws=(1.0,1.3),eg="WWDW",so="#8a5a4c"),
 h(447952438,"Ooser Hauptstraße 53","#96928f","#34343a",n=1,ax=5,ws=(1.0,1.4),eg="WWDWW",tu="#6a2a26",gau=2,ce="#96928f"),
 h(304057794,"Ooser Hauptstraße 55","#d6bd98","#4a3834",n=2,ax=4,st=6,w="kreuz",ws=(1.1,1.6),la="#8fa0a2",so="#a8867a",ce="#d6bd98"),
 h(278554889,"Ooser Luisenstraße 12","#c2b09a","#764a38",n=1,ax=3,ws=(1.2,1.2),h0=2.9),
 h(284570574,"Ooser Sophienstraße 1","#e2ded6","#8e4a36",n=2,ax=3,st=1,ws=(.9,1.4),fr="#7a3a32",so="#8a584a"),
 h(321796180,"Ooser Sophienstraße 3","#bcb2a2","#55504c",n=3,ax=7,ws=(1.1,1.45),so="#8a8680",h0=3.0,hh=2.9),
],[321796162,295375804])
