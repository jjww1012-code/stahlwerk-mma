from g_lib import *
# --- Sophienstrasse 37: weiss/graue Baender, runde Ecke, kantige Blechbalkone, David Nails
W_="#eceeee"; G="#8d9296"; GB="#b3b7b8"; DK="#3a3f44"; ST="#a3a4a1"
Y=[3.15+2.62*k for k in range(3)]
def bk(x,y,b):   # kantiger Balkon mit geschlossener Bruestung und Rohrhandlauf
    return [["X",x,y+.12,b,.88,.72,GB,"metall"],["X",x,y+.12,b*.62,.88,1.0,D(GB,1.05),"metall"],["X",x,y,b*.9,.13,.85,D(GB,.85),"putz"],["X",x,y+1.14,b,.05,.78,"#d5d8d9","metall",.72],["X",x,y+1.14,b*.62,.05,1.03,"#d5d8d9","metall",.95],[["X",x+s*b*.46,y+1.0,.04,.16,.75,"#c9cccd","metall",.7] for s in(-1,1)],[["X",x+s*b*.3,y+.14,.03,.84,1.02,D(GB,.8),"metall",.98] for s in(-1,1)]]
def fe(x,y,b,h=1.3,zu=.35):   # Fenster mit Rollladenkasten
    return [["F",x,y,b,h,"zwei","flach"],["X",x,y+h-zu,b-.06,zu,.07,"#a9adaf","metall"],["X",x,y+h,b+.1,.14,.1,"#cfd2d3","metall"],["X",x,y-.07,b+.12,.07,.14,"#e4e6e6","metall"]]
el=[["C",0,0,4.9,3.05,ST,"stein"],["X",.5,0,.95,3.05,.1,ST,"stein"],[["X",.5,k*.61,.97,.03,.115,"#7f807e","stein"] for k in range(1,5)],["T",.62,1.95,.42,.36,"37",None,"#f0f0ee"],
 ["D",1.8,1.5,2.35,"glas","#24272a"],["X",1.8,0,1.7,.14,.5,"#8b8c8a","stein"],["X",1.8,2.35,1.7,.28,.14,"#d9dad8","metall"],["X",1.8,2.45,1.5,.03,.16,"#8a8c8c","metall"],["X",1.0,0,.1,2.7,.16,DK,"metall"],["X",2.68,0,.16,2.75,.18,DK,"metall"],["T",1.85,2.86,1.75,.34,"David * Nails",None,"#c3202c"],
 ["S",3.5,.42,1.45,2.25],["X",3.5,.36,1.55,.08,.16,DK,"metall"],["X",3.5,2.67,1.55,.1,.16,DK,"metall"],["X",3.5,.5,1.3,.95,.05,"#86b04a","holz"],["X",3.35,.75,.5,.4,.06,"#e8efe0","holz"],["T",3.5,1.72,1.4,.26,"David * Nails","#c9ccca","#ffffff"],["X",3.5,0,1.5,.36,.1,D(ST,.8),"stein"],["X",4.55,0,.55,3.05,.12,"#4c5054","metall"],["X",4.28,0,.09,3.05,.16,DK,"metall"],
 ["X",2.45,3.0,4.9,.08,.12,"#5b6065","metall"],[["C",0,y,4.9,.8,G,"putz"] for y in Y],[["X",x,y+.02,.02,.76,.02,D(G,.8),"putz"] for y in Y for x in(.5,3.0,4.3)],[["C",2.75,y+.8,1.55,1.45,G,"putz"] for y in Y],
 [["X",2.75,y+.8,.09,1.6,.05,W_,"putz"] for y in Y],[["D",1,1,1]] if 0 else [],[["F",1.85,y+.15,1.5,2.0,"zwei","flach"] for y in Y],[["X",1.85,y+1.85,1.46,.32,.07,"#a9adaf","metall"] for y in Y],[bk(1.85,y-.05,1.75) for y in Y],[fe(3.52,y+.9,1.3,1.22,z) for y,z in zip(Y,(.4,1.16,1.1))],
 [["Y",1.05,y+1.55,[[math.cos(math.pi*k/6)*.3,math.sin(math.pi*k/6)*.3] for k in range(12)],.12,"#8a8d8e","metall",.5] for y in Y[1:2]],
 ["X",2.45,12.2,4.9,.3,.14,"#3b4146","metall"],["X",2.45,12.05,4.9,.15,.08,W_,"putz"]]
E_=[]
for y in Y: E_+=[["C",0,y,16.4,.8,G,"putz"],[["C",x,y+.8,2.7,1.42,G,"putz"] for x in(1.35,7.3,13.2)],[["X",x,y+.02,.02,.76,.02,D(G,.8),"putz"] for x in(.8,2.7,4.4,6.9,8.6,10.3,12.9,14.6)]]
for y,z in zip(Y,((.4,.95),(.12,1.2),(1.12,1.12))):
    E_+=[fe(2.7,y+.9,2.5,1.22,z[0]),fe(8.65,y+.9,2.5,1.22,z[1]),fe(14.55,y+.9,2.4,1.22,z[0])]
    for x in(5.7,11.6): E_+=[["C",x-.85,y+.1,1.7,2.25,"#c7cac9","putz"],["F",x-.1,y+.15,1.2,2.0,"zwei","flach"],["X",x+.7,y+.8,.12,1.5,.1,W_,"putz"],bk(x,y-.05,1.65)]
E_+=[["C",0,0,16.4,3.05,"#565b60","metall"],["X",8.2,0,16.4,.4,.1,"#6f6a66","stein"],[["S",x,.45,2.5,1.95] for x in(2.75,5.6,8.45,11.3,14.1)],[["X",x,0,.14,2.6,.18,DK,"metall"] for x in(1.4,4.2,7.05,9.9,12.7,15.45)],[["X",x,.5,2.3,.5,.05,c,"holz"] for x,c in((2.75,"#cfd8d4"),(5.6,"#a9c9a0"),(8.45,"#b5504a"))],
 ["M",3.9,2.78,5.3,"#5c646b"],["M",9.3,2.78,5.2,"#5c646b"],["T",2.5,3.38,2.7,.42,"David * Nails",None,"#c3202c"],["X",.45,0,.9,3.05,.1,"#4c5054","metall"],["X",8.2,3.0,16.4,.08,.12,"#5b6065","metall"],
 ["X",8.2,10.82,16.4,.28,.14,"#3b4146","metall"],["X",8.2,11.75,16.4,.04,.1,"#c9cccd","metall",.06],["X",.2,11.1,.04,.66,.1,"#c9cccd","metall",.06,{"n":9,"dx":2.0}]]
h(126351578,W_,"#4b4543","ziegel",0,el,gw="#d6d9da",fr="#f3f4f4",h0=3.1,oh=2.7,n=3,ax=2,w="zwei",ws=[1.5,1.3],shop="David Nails",tu="#2b2e31",el2=[w2([.99,-.17],16.4,E_)])
