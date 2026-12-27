from n_h import *
S_=lambda x,y,b,hh: [["S",x,y,b,hh]]
# 108410127 Dr.-Wolman-Str. 6: heller Putz auf blaugrauem Sockel, Schleppgaube, Glasvordach ueber der Treppe
W="#c6cbd6"; SO="#74808f"; WS="#eceef0"; DZ="#5f4a42"; DK="#3a3634"; RL="#dcdcd8"; L=9.53
def g6(x,y,b,hh,z): return fe(x,y,b,hh,WS,z,RL,WS,"eins",t=.16,v=.05)
el=[sok(L,1.4,SO),g6(1.45,2.45,.95,1.15,.55),g6(5.5,2.45,.95,1.15,.8),g6(7.85,2.45,.95,1.2,.35),X(3.5,3.6,3.1,.12,.05,WS,"putz"),
 X(3.65,1.45,.85,2.05,.07,"#f2f2f0","metall"),[X(3.65+dx,2.55+dy,.2,.24,.09,"#5f6a74","metall") for dx in(-.13,.13) for dy in(0,.3,.6)],X(3.33,2.2,.04,.22,.13,"#8d9094","metall"),X(3.05,2.7,.18,.28,.12,"#e9e6d8","licht"),
 X(3.7,1.25,3.2,.16,1.5,"#9a9c9f","putz"),[X(5.45+.28*k,1.2-.2*k,.28,.12,1.1,"#8d8f92","stein",.3) for k in range(6)],[X(x,1.4,.07,2.35,.07,WS,"metall",1.42) for x in(2.15,3.7,5.2)],
 [X(3.7,round(4.05-.06*k,2),3.8,.05,.26,"#c9d3da","metall",.24*k) for k in range(7)],X([1.85+.62*k for k in range(7)],3.66,.05,.06,1.6,WS,"metall"),X(3.7,3.6,3.8,.08,.07,WS,"metall",1.55),
 X(2.9,2.3,1.5,.05,.05,WS,"metall",1.44),X(2.9,1.75,1.5,.05,.05,WS,"metall",1.44),band((5.25,2.35),(6.95,1.0),.06,1.45,WS,"metall"),X(6.95,0,.06,1.05,.06,WS,"metall",1.4),X(2.9,1.42,1.45,.28,.22,"#6a5548","holz",1.42),
 X(7.9,.45,1.2,.45,.07,"#3a4048","metall"),[X(7.5+.2*k,.55,.1,.22,.085,"#c9ced6","metall") for k in range(5)],X(3.6,.35,.7,.3,.07,"#3a4048","metall"),
 # Dachflaeche und Schleppgaube
 ["C",5.75,4.85,L-5.75,1.6,DZ,"ziegel"],[X(7.64,round(4.95+.21*k,2),L-5.75,.03,.05,D(DZ,.75),"ziegel") for k in range(7)],[X(L/2,round(4.6+.1*k,2),L+.1,.12,round(.4-.1*k,2),DZ,"ziegel") for k in range(3)],X(L/2,4.48,L,.12,.44,DK,"metall"),
 ["C",0,4.85,5.75,1.6,"#d5d8de","putz"],g6(1.5,5.15,1.0,.95,1),g6(4.2,5.15,1.75,.95,1),X([.88,2.12,3.2,5.2],5.0,.12,1.25,.09,DK,"holz"),X(5.65,4.9,.16,1.5,.3,"#d5d8de","putz"),X(2.85,6.28,5.9,.17,.42,DK,"holz"),rohr(9.3,4.5,"#6f7c8e"),rohr(.1,4.5,"#6f7c8e")]
s6=[sok(8.6,1.4,SO),[g6(x,2.45,1.0,1.15,z) for x,z in((2.2,.4),(6.2,0))],g6(4.2,5.4,1.1,1.1,.3)]
hs(108410127,L,6.45,None,W,DZ,"ziegel",0,el,gw=WS,fr=WS,so=SO,h0=3.7,oh=2.7,n=2,ax=3,w="eins",ws=[.95,1.15],nurfront=True,el2=[w2([-.96,-.26],8.6,s6)])
# 108321963 Litzlunger Str. 51: breiter weisser Giebel, langer Balkon mit Glasbruestung, Garage
W="#e4e2dc"; WS="#f1f1ee"; RL="#c3c6c9"; GR="#7d868c"; DK="#33363a"; L=13.77
el=[["C",0,0,9.1,3.65,"#bdb8ae","putz"],
 # Garage und Fenster unten
 X(6.7,.05,3.05,2.55,.06,"#c4c9cd","metall"),[X(6.7,round(.05+.2*k,2),3.05,.03,.08,"#9aa0a5","metall") for k in range(1,13)],X([5.1,8.3],0,.14,2.7,.1,"#a39e94","putz"),X(6.7,2.6,3.35,.14,.1,"#a39e94","putz"),fe(2.9,1.3,1.6,1.05,WS,0,t=.08),X(4.6,2.1,.14,.2,.1,"#e9e6d8","licht"),
 fe(10.4,1.25,1.3,1.4,WS,1,RL,t=.05,v=.03,n=7),fe(10.4,4.2,1.3,1.4,WS,1,RL,t=.05,v=.03,n=7),X([9.7,11.1],0,.03,6.0,.02,"#c2bfb8","putz"),X(10.4,3.0,1.36,.03,.02,"#c2bfb8","putz"),X(10.4,3.95,1.36,.03,.02,"#c2bfb8","putz"),
 # Balkontueren
 F(3.8,3.9,1.1,2.1,"eins"),X(3.5,3.95,.45,2.0,.05,"#8a5a3a","holz"),X([3.2,4.4],3.9,.1,2.2,.05,WS,"metall"),F(5.8,3.9,.8,2.1,"eins"),X([5.36,6.24],3.9,.08,2.2,.05,WS,"metall"),F(7.8,3.9,1.8,2.1,"drei"),X(7.8,5.0,1.75,1.0,.04,RL,"metall"),X([6.86,8.74],3.9,.08,2.2,.05,WS,"metall"),X([3.8,5.8,7.8],6.0,1.3,.1,.06,WS,"metall"),
 # Balkon
 X(4.55,3.6,9.1,.22,1.4,"#c9c5bc","putz"),X(4.55,3.86,9.1,.95,.04,GR,"glas",1.33),X(.03,3.86,.04,.95,1.35,GR,"glas"),X(9.07,3.86,.04,.95,1.35,GR,"glas"),[X(round(.05+1.29*k,2),3.8,.05,1.2,.06,"#c9ccd0","metall",1.35) for k in range(8)],X(4.55,4.98,9.1,.06,.07,DK,"metall",1.34),X(4.55,4.85,9.1,.03,.04,DK,"metall",1.36),
 [X(5.95,round(6.55-.07*k,2),5.6,.07,.32,"#d9d7d0" if k<4 else "#8d8a84","holz",.3*k) for k in range(5)],X(5.95,6.62,5.7,.1,.16,WS,"metall"),
 glas(7.0,7.05,.8,.6,.06,"#8d9094",1,False),
 band((0,4.69),(6.9,8.7),.36,.24,WS,"holz"),band((6.9,8.7),(L,4.69),.36,.24,WS,"holz"),band((0,4.82),(6.9,8.83),.14,.32,DK,"metall"),band((6.9,8.83),(L,4.82),.14,.32,DK,"metall"),X([.3,L-.3],3.7,.6,1.1,.42,WS,"holz")]
s51=lambda L:[[fe(x,y,1.3,1.25,WS,z,RL,t=.05,v=.03) for x in(2.3,5.9) for y,z in((1.25,.6),)],trauf(L,4.69,WS,"#8d9094"),rohr(L-.2,4.4,"#c9ccd0")]
hs(108321963,L,4.69,None,W,"#5a4a44","ziegel",0,el,gw=WS,fr=WS,so="#bdb8ae",h0=3.7,oh=2.9,n=1,ax=4,w="zwei",ws=[1.3,1.4],nurfront=True,el2=[w2([.61,-.8],8.25,s51(8.25)),w2([-.6,.8],13.88,s51(13.88))])
# 108569066 Tiefenauer Str. 6: lachsfarbener Giebel, links zurueckgesetzt drei Balkone aus rotbraunem Holz
W="#e8b496"; HO="#b5604a"; HD="#8a4638"; BR="#6a4038"; UM="#f0d9c8"; SO="#b08a80"; DK="#4a3834"; o=3.38; L=8.43
def g9(x,y,b,hh,z,rc,art="drei"): return [fe(x,y,b,hh,UM,z,rc,BR,art,t=.12,v=.04,n=8)]
def b9(y,h=1.05,l=0): return [X(1.65,y-.18,3.3,.18,1.25,"#d9b7a0","putz"),X((l+3.3)/2,y,3.3-l,h,.07,HO,"holz",1.18),X(l+.04,y,.07,h,1.2,HO,"holz"),[X(round(.2+.33*k,2),y+.04,.03,h-.08,.02,HD,"holz",1.25) for k in range(10) if .2+.33*k>l],X((l+3.3)/2,y+h+.06,3.3-l,.05,.06,"#8d8a88","metall",1.18),X((l+3.3)/2,y+h,3.3-l,.04,.1,HD,"holz",1.17)]
el=[X(1.65,0,3.28,.55,.05,SO,"putz"),X(5.9,0,5.0,.55,.05,SO,"putz"),F(1.7,1.25,2.2,2.0),F(1.7,4.2,2.2,2.1),X(1.15,4.25,1.05,2.0,.05,"#7a4a3e","metall"),F(2.5,7.05,1.1,1.0),b9(1.15),b9(4.15),X(1.65,3.05,3.3,.1,.8,"#3fa8c0","holz",.35),X(.5,5.2,.1,1.9,.1,HD,"holz",1.1),band((.5,6.4),(1.3,7.05),.1,1.2,HD,"holz"),b9(6.75,.85,1.1),
 g9(5.8,2.35,2.75,1.5,.45,"#b5604a"),g9(5.8,5.25,2.75,1.35,1,"#7a4a3e"),glas(5.15,7.2,1.05,1.0,.06,BR,1,False),X(5.15,7.1,1.25,.1,.14,BR),
 X(7.85,3.6,.12,.12,.06,"#a89a90","metall"),band((3.75,3.95),(4.3,3.3),.06,.1,"#5a4038","metall"),
 band((0,7.0),(4.2,9.6),.3,.24,"#c98a6c","holz"),band((4.2,9.6),(L,6.9),.3,.24,"#c98a6c","holz"),band((0,7.14),(4.2,9.74),.14,.32,DK,"ziegel"),band((4.2,9.74),(L,7.04),.14,.32,DK,"ziegel"),pf([(4.2,8.95),(L-.35,6.5)],HD)]
s9=[X(8.6,0,17.23,.55,.05,SO,"putz"),[fe(x,y,1.1,1.2,UM,z,"#7a4a3e",BR,t=.1,v=.04) for x in(5.2,9.6,14.2) for y,z in((2.4,.4),(5.25,1))],X(12.0,.1,1.05,2.2,.08,BR,"holz"),X(12.0,2.4,1.7,.1,.9,DK,"holz"),trauf(17.23,6.92,"#8a5a48","#6a4a40",HD),band((.1,6.3),(1.0,5.5),.09,.16,"#7a5a50","metall"),rohr(.15,5.6,"#7a5a50")]
hs(108569066,L,6.92,None,W,DK,"ziegel",0,el,gw=UM,fr=BR,so=SO,h0=3.9,oh=2.9,n=2,ax=2,w="drei",ws=[2.75,1.4],nurfront=True,el2=[w2([.79,.62],17.23,s9)])
# 108414550 Weiherstr. 2: beige Scheune mit braunem Bretter-Tor und alter Eggenzier
W="#ecc997"; TO="#8f4a2e"; DZ="#7a4f40"; RO="#6a4a38"; L=6.51
el=[X(1.95,0,3.15,2.75,.07,TO,"holz"),[X(round(.42+.17*k,2),.04,.025,2.68,.085,D(TO,.72),"holz") for k in range(1,18)],X(1.95,0,.05,2.75,.09,"#4a241a","holz"),X([.32,3.58],0,.1,2.85,.1,"#5a3a2c","holz"),X(1.95,2.75,3.36,.12,.12,"#5a3a2c","holz"),X([.45,3.4],[.5,2.1][0],.35,.07,.11,"#3a3432","metall"),X([.45,3.4],2.1,.35,.07,.11,"#3a3432","metall"),X(2.05,1.1,.07,.3,.13,"#d9d6cc","metall"),X(2.05,.75,.1,.1,.11,"#c9c5bc","metall"),
 X(4.95,3.62,1.35,.06,.14,RO,"holz"),X(4.9,3.3,1.9,.06,.14,RO,"holz"),X([4.35,4.95,5.55],3.3,.06,.38,.12,RO,"holz"),[X(round(4.0+.3*k,2),3.12,.04,.2,.1,"#8a7a6a","metall") for k in range(7)],X(4.95,3.66,.06,.42,.12,RO,"holz"),
 X(5.9,.75,.4,.12,.05,"#efe9da","metall"),X(L/2,0,L,.12,.04,"#b99a72","putz"),
 [X(round(.35+.65*k,2),5.0,.1,.12,.22,"#5a4032","holz") for k in range(10)],X(L/2,5.14,L,.14,.2,"#5a4032","holz"),X(L/2,5.28,L+.1,.14,.32,"#8a5a4a","metall"),rohr(6.35,5.1,"#e6dcc8"),band((5.9,5.15),(6.35,4.75),.09,.14,"#e6dcc8","metall")]
s2=lambda a_,g_,b_:[X(3.33,0,6.66,.12,.04,"#b99a72","putz"),giebl(0,a_,g_,7.6,6.66,b_,DZ,"#d9c3a0",.18,.07)]
hs(108414550,L,5.45,None,W,DZ,"ziegel",0,el,gw="#5a3a2c",fr="#5a3a2c",so="#b99a72",h0=3.5,oh=2.0,n=1,ax=1,w="eins",ws=[1,1],nurfront=True,el2=[w2([.58,.81],6.66,s2(5.5,3.9,6.0)),w2([-.58,-.82],6.66,s2(6.0,2.8,5.5))])
# 656511122 Doppelgarage: weisser Rahmen, braune Tore, braune Bretterwand unter dunklem Ziegeldach
W="#6a4434"; WS="#e4e4e8"; TO="#7a5234"; DZ="#4a4644"; L=7.13
def tor(x,b,hh): return [X(x,0,b,hh,.05,TO,"holz",.03),[X(round(x-b/2+b*k/9,2),.03,.025,hh-.06,.02,D(TO,.75),"holz",.08) for k in range(1,9)],X(x,hh*.45,.16,.05,.05,"#c9c5bc","metall",.08)]
el=[X(L/2,0,L,3.0,.03,WS,"putz"),tor(2.2,2.5,2.7),tor(5.2,2.35,2.35),X([.85,3.55,3.9,6.5],0,.09,2.7,.09,"#cfcfd4","putz"),X(2.2,2.7,2.8,.09,.09,"#cfcfd4","putz"),X(5.2,2.35,2.6,.09,.09,"#cfcfd4","putz"),
 [X(L/2,round(3.02+.19*k,2),L,.03,.03,"#4a2e24","holz") for k in range(8)],X(4.3,3.5,.4,.07,.06,"#b9a58a","metall"),X(L/2,4.36,L,.12,.22,"#4a3a32","holz"),X(L/2,4.48,L+.1,.13,.34,"#3a3634","metall"),pf([(.4+1.05*k,4.24) for k in range(7)],"#4a3a32"),X([.1,L-.1],0,.2,3.0,.06,WS,"putz"),rohr(6.98,4.3,"#4a4a4c")]
sg=lambda L:[["C",0,0,L,3.0,WS,"putz"],[X(L/2,round(3.02+.19*k,2),L,.03,.03,"#4a2e24","holz") for k in range(8)]]
hs(656511122,L,4.61,None,W,DZ,"ziegel",0,el,gw=WS,fr=WS,so=WS,h0=3.4,oh=1.2,n=1,ax=1,w="eins",ws=[1,1],nurfront=True,el2=[w2([-.63,-.78],9.69,sg(9.69)),w2([.63,.77],9.64,sg(9.64))])
# 230341414 Sinzheimer Str. 125: weisser Anbau mit langem Balkon, dahinter beiges Haupthaus mit rotem Dach
W="#e9e9ea"; BE="#cdbfa8"; DK="#3d3a39"; RL="#b9bdc4"; UM="#f4f4f4"; o=12.32; L=25.18
def g5(x,y,b,hh,z,art="zwei"): return fe(o+x,y,b,hh,UM,z,RL,UM,art,t=.05,v=.03,n=6)
el=[["C",0,0,o,7.1,"#ddd3c4","putz"],[X(o/2,y,o,.05,.04,"#b9ae9f","putz") for y in(1.95,3.75)],[fe(x,4.6,1.2,1.35,UM,.5,RL,t=.06,v=.04) for x in(2.2,5.8,9.4)],X(9.6,.05,3.0,2.5,.06,"#d9dbde","metall"),[X(9.6,round(.4+.4*k,2),3.0,.03,.075,"#b0b4b8","metall") for k in range(5)],fe(5.2,1.0,1.2,1.3,UM,.3,RL,t=.06),
 X(o+6.4,-.2,12.8,.75,.06,DK,"stein"),g5(1.25,2.6,.85,1.6,1,"eins"),g5(2.8,2.2,.85,2.0,.55,"eins"),g5(4.05,2.2,.75,2.0,.5,"eins"),g5(6.3,2.2,1.65,2.0,.3),g5(8.75,2.2,.75,2.0,.2,"eins"),g5(10.5,2.2,2.2,2.0,.35,"drei"),X([o+5.1,o+7.75],3.5,.12,.28,.14,"#4a4a4c","licht"),
 X(o+7.0,1.95,10.4,.2,1.4,"#c9c4bc","putz"),X(o+7.0,1.35,10.4,1.15,.07,"#b5a08a","metall",1.36),X([o+1.84,o+12.16],1.35,.07,1.15,1.38,"#b5a08a","metall"),[X(round(o+2.0+.42*k,2),1.38,.05,1.08,.02,"#94806c","metall",1.43) for k in range(25)],X(o+7.0,2.5,10.5,.08,.16,"#5a4238","holz",1.32),
 X(o+7.0,-.2,9.6,1.55,.07,"#45403d","holz",.95),X([o+2.4,o+5.4,o+8.4,o+11.6],-.2,.12,1.55,.12,"#7a6a5c","holz",1.2),
 [X(o+7.1,round(4.62-.08*k,2),10.0,.1,.32,"#4a4240","ziegel",.3*k) for k in range(4)],X(o+6.43,4.72,12.86,.16,.35,DK,"metall"),X(o+6.6,4.93,11.6,.85,.1,W,"putz"),X(o+6.6,5.78,11.7,.1,.2,DK,"metall"),X(o+.7,4.2,.2,.2,.16,DK,"metall")]
s25=[X(5.2,-.2,10.49,.75,.05,DK,"stein"),[fe(x,2.2,1.2,1.3,UM,.4,RL,t=.05,v=.03) for x in(2.4,7.6)],X(5.2,4.72,10.49,.16,.3,DK,"metall")]
hs(230341414,L,4.93,None,W,"#a9573f","ziegel",0,el,gw=UM,fr=UM,so=DK,h0=3.4,oh=2.8,n=1,ax=6,w="zwei",ws=[1.2,1.5],nurfront=True,el2=[w2([.63,.77],10.49,s25)])
