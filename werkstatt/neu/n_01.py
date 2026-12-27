from n_h import *
# 108317394 Tiefenauer Str. 13: lachsrot, dunkelbraune Klapplaeden, Klinkersockel
W="#d08a6c"; BR="#4a3835"; SO="#7a4438"; L=9.24; UM="#5a4640"; ST="#c9bfae"
def g13(x,y,b,hh,z,w=.52): return [fe(x,y,b,hh,UM,z,ST,"#7d5a4c",t=.07),laeden(x,y,b,hh,BR,w,.07)]
el=[X(L/2,0,L,.85,.06,SO,"backstein"),X(L/2,.85,L,.05,.08,D(SO,.8),"backstein"),g13(2.0,2.45,1.15,1.2,.8),g13(6.95,2.45,1.6,1.2,1),g13(2.05,5.0,1.1,1.15,.4),g13(6.95,5.0,1.6,1.1,.75),g13(4.7,7.65,.9,1.0,0,.5),
 [X(4.5,y,.16,.16,.05,"#a86a50","metall") for y in(1.75,3.7,4.6,6.8)],X(8.7,1.6,.14,.14,.05,"#a86a50","metall"),[X(x,.3,.8,.35,.08,"#2c2320","metall") for x in(5.2,7.6)],nr(.55,4.1,"13","#5a3a30",.3),
 giebl(0,6.93,4.7,10.2,L,7.0,"#453a36","#6a4f40"),pf([(.12,6.35),(L-.12,6.4)],"#5a4438")]
s13=lambda L:[seite(L,6.93,SO,.85,[2.45,5.0],[1.5,4.2,6.9,9.6],.95,1.15,UM,"#5a4438","#4a3a34","#6a4f40",.0,la=BR)]
hs(108317394,L,6.93,None,W,"#4d4440","ziegel",0,el,gw=UM,fr="#4a3d38",so=SO,h0=3.7,oh=2.6,n=2,ax=2,w="zwei",ws=[1.2,1.2],nurfront=True,el2=[w2([.69,.72],11.08,s13(11.08)),w2([-.69,-.73],11.07,s13(11.07))])
# 108317455 Tiefenauer Str. 19: hellgelb, weisse Fensterbaender, weisser Dachueberstand
W="#e3de8c"; WS="#f1f1ee"; SO="#7f858d"; RL="#dcdcdc"; L=9.84; B=8.43
def ks(x,y,b,hh): return [glas(x,y,b,hh,.04,WS,2,False),X(x,y+hh*.42,b-.05,.1,.08,WS,"holz"),X(x,y-.12,b+.2,.12,.16,"#e9e8e2")]
el=[sok(B-.02,.45,SO),X(9.13,0,1.38,.45,.05,SO,"putz"),X(B/2,3.72,B-.02,.05,.03,D(W,.82),"putz"),ks(2.75,4.0,2.1,2.35),ks(6.9,4.0,2.0,2.35),fe(2.85,1.75,2.2,1.4,"#efede0",.78,RL,WS),fe(6.95,1.75,1.3,1.4,"#efede0",.88,RL,WS,"eins"),fe(4.9,7.9,2.1,1.45,"#efede0",.68,RL,WS),
 [X(x,.08,.7,.32,.07,"#2f3338","metall") for x in(2.9,7.2)],nr(8.15,2.75,"19","#6f6c50",.42),
 band((0,7.0),(4.9,11.1),.16,.22,"#7a4438","ziegel"),band((4.9,11.1),(B,8.14),.16,.22,"#7a4438","ziegel"),band((0,6.84),(4.9,10.94),.34,.18,WS,"holz"),band((4.9,10.94),(B,7.98),.34,.18,WS,"holz"),X(4.9,10.1,.16,.7,.22,WS,"holz"),pf([(.35,6.75),(8.2,7.6)],WS,.2)]
s19=lambda L,xs:[seite(L,7.0,SO,.45,[1.75,4.6],xs,1.1,1.35,"#efede0",WS,"#7a4438",WS,.3,RL)]
hs(108317455,L,7.0,None,W,"#7a4a40","ziegel",0,el,gw="#efede0",fr=WS,so=SO,h0=3.7,oh=3.3,n=2,ax=2,w="zwei",ws=[1.5,1.4],nurfront=True,el2=[w2([1.,.05],11.02,s19(11.02,(2.2,5.5,8.8))),w2([-1.,-.05],6.84,s19(6.84,(1.9,4.9))),w2([-1.,-.05],4.16,[sok(4.16,.45,SO),fe(2.1,4.6,1.1,1.35,"#efede0"),trauf(4.16,8.2,WS,"#7a4438")])])
# 108317507 Tiefenauer Str. 1: beiger Giebel, dunkle Klapplaeden, Bretterwindfang
W="#cdb996"; BR="#4a3e3a"; UM="#a8967c"; SO="#6f5a4c"; L=8.55
def g1(x,y,b,hh,w=.58,z=0): return [fe(x,y,b,hh,UM,z,"#cfc6b4",D(UM,.9),t=.08),[X(x+s*b/6,y,.06,hh,.03,"#efece4","holz") for s in(-1,1)],laeden(x,y,b,hh,BR,w,.08)]
el=[sok(L,1.15,SO),g1(2.55,1.95,1.5,1.25),g1(6.3,1.95,1.45,1.25),g1(2.4,4.65,1.55,1.25),g1(6.3,4.65,1.45,1.2),g1(4.35,7.45,.85,.8,.45),X(4.35,7.85,.8,.04,.03,"#efece4","holz"),
 [X(x,0,.14,2.3,1.3,"#6a4c38","holz") for x in(4.05,5.6)],X(4.8,0,1.4,2.05,.1,"#5a4030","holz",1.2),[X(4.25+.27*j,.05,.03,1.95,.02,"#3f2c22","holz",1.3) for j in range(5)],X(4.82,2.2,1.95,.1,1.55,"#4a3a32","holz"),X(4.82,2.3,2.05,.05,1.6,"#6a5a50","metall"),X(4.4,1.55,.24,.3,.02,"#e9ecef","metall",1.31),X(5.35,1.0,.05,.12,.04,"#c9c9c4","metall",1.31),X(4.82,0,1.7,.12,1.5,"#9a948a"),X(.55,3.4,.12,.12,.06,"#4a4038","metall"),
 giebl(0,6.54,4.4,9.6,L,6.7,"#4a4442","#6a5648"),pf([(.12,6.0),(L-.12,6.1)],"#5a4a3e")]
s1=lambda L:[seite(L,6.54,SO,1.15,[1.95,4.65],[1.4,3.5,6.4],.95,1.2,UM,"#5a4a3e","#8d857a","#6a5648",0,la=BR)]
hs(108317507,L,6.54,None,W,"#4f4744","ziegel",0,el,gw=UM,fr="#efece4",so=SO,h0=3.5,oh=2.7,n=2,ax=2,w="zwei",ws=[1.5,1.25],nurfront=True,el2=[w2([.75,.66],9.06,s1(9.06)),w2([-.75,-.66],9.04,s1(9.04))])
# 108317383 Tiefenauer Str. 3: mintgruen, weisse Eckquader, lila Sockel
W="#b3cfa9"; WS="#ece8e6"; SO="#c3b7c0"; L=8.57
def g3(x,y,b,hh,z=0): return [fe(x,y,b,hh,"#d9d2ce",z,"#d6cdd2","#ece8e6",t=.09),[] if z==1 else X(x,y+hh*.72,b-.06,.05,.03,WS,"holz")]
def eck(x,H,w=.34,n=13): return [X(x+(.04 if j%2 else 0)*(1 if x<4 else -1),H/n*j+.01,w+(.12 if j%2 else 0),H/n-.02,.07,WS,"stein") for j in range(n)]
el=[sok(L,.75,SO),eck(.2,4.9),eck(L-.2,4.9),g3(2.35,1.95,1.6,1.35),g3(6.95,1.95,1.8,1.35),g3(2.85,4.85,1.45,1.25),g3(6.0,4.9,1.6,1.35,1),glas(4.3,7.5,.75,.95,.05,"#d9d2ce",1,False),X(4.3,7.4,.9,.1,.14,WS),[[X(x,.12,.45,.4,.07,"#3a3a3c","metall"),X(x,.52,.55,.06,.09,WS)] for x in(2.0,6.6)],
 band((0,5.29),(4.3,9.5),.2,.22,"#45403f","ziegel"),band((4.3,9.5),(L,5.4),.2,.22,"#45403f","ziegel"),band((0,5.09),(4.3,9.3),.2,.16,WS,"holz"),band((4.3,9.3),(L,5.2),.2,.16,WS,"holz"),pf([(.6,5.3),(2.1,6.75),(6.6,6.7),(8.0,5.35)],WS,.16)]
sw=[sok(11.47,.75,SO),eck(.2,4.9),[fe(x,1.95,.75,1.2,"#d9d2ce",1,"#d6cdd2",WS,"eins") for x in(6.6,8.2)],rohr(.65,5.0,"#d9d6cf"),rohr(4.3,5.0,"#b9bdb4"),trauf(11.47,5.29,WS,"#d9d6cf",WS),X(9.8,.75,.05,2.3,.08,"#6a6a66","metall"),X(10.4,.75,.05,2.3,.08,"#6a6a66","metall"),[X(10.1,1.0+.4*k,.6,.04,.08,"#6a6a66","metall") for k in range(5)]]
hs(108317383,L,5.29,None,W,"#4a4341","ziegel",0,el,gw="#d9d2ce",fr=WS,so=SO,h0=3.5,oh=2.8,n=1,ax=2,w="zwei",ws=[1.6,1.35],nurfront=True,el2=[w2([-.88,-.48],11.47,sw),w2([.88,.48],11.77,[seite(11.77,5.29,SO,.75,[1.95],[2.2,5.9,9.6],1.2,1.3,"#d9d2ce",WS,"#d9d6cf",WS),eck(11.57,4.9)])])
# 108317561 Tiefenauer Str. 5: aprikosenfarben, graue Fensterrahmen, hoher heller Sockel
W="#e0c8a8"; UM="#a9a5a4"; SO="#c9c4c6"; RL="#a8a09c"; L=8.52
el=[sok(L,1.35,SO),X(L/2,1.39,L,.05,.06,"#8d8682","putz"),fe(2.3,2.35,1.1,1.35,UM,.75,RL,D(UM,1.1),"eins"),fe(6.3,2.4,1.12,1.4,UM,1,RL,D(UM,1.1),"eins"),fe(2.6,5.15,1.0,1.3,UM,.12,"#e9e6e2",D(UM,1.1),"eins"),fe(5.75,5.2,1.0,1.3,UM,1,RL,D(UM,1.1),"eins"),
 glas(3.95,7.75,.5,.75,.05,UM,1,False),X([3.7,4.2],7.7,.1,.8,.07,UM,"putz"),X(3.95,7.6,.7,.12,.1,UM,"putz"),["Y",3.95,8.47,[[-.32,0],[.32,0],[.12,.3],[-.12,.3]],.07,UM,"putz"],[[X(x,.65,.62,.3,.07,"#7a706c","metall"),[X(x,.7+.08*k,.56,.03,.08,"#4a4442","metall") for k in range(3)]] for x in(2.3,6.5)],
 giebl(0,5.34,3.9,9.6,L,7.0,"#4a4240","#d9d0c4",.22,.14)]
s5=lambda L,H:[seite(L,H,SO,1.35,[2.35]+([5.0] if H>6 else []),[2.2,6.6],1.0,1.3,UM,"#6a5648","#8a7466","#8a7466",.4,RL,art="eins")]
hs(108317561,L,5.34,None,W,"#4a4240","ziegel",0,el,gw=UM,fr="#e9e6e2",so=SO,h0=3.9,oh=2.8,n=1,ax=2,w="eins",ws=[1.1,1.35],nurfront=True,el2=[w2([.88,.47],9.07,s5(9.07,5.34)),w2([-.88,-.47],9.13,s5(9.13,7.0))])
