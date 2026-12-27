# Sonnenplatz 2: cremefarbenes Eckhaus mit Kunstgalerie, Quaderecke, Rankenfries (Front ab x=5.3)
s="#b3a48c"; k="#e9e3cf"; A=reihe(5.75,12.35,4)
el=Cm(5.3,0,7.1,3.5,"#d9d0b8","putz")
el+=laden(5.95,12.4,3,3.2,c="#33261c",mat="holz",rahmen="#f0eee8",so="#8b867c",pf=.26,pv=.2,ybr=.5)
el+=X([5.95+2.15*i for i in range(4)],2.45,.34,.7,.27,"#c49a3c","metall")+X(5.55,0,.5,3.25,.12,"#d9d0b8","stein")
el+=schrift(7.0,2.6,1.6,.26,"KUNSTGALERIE","#f3efe2")
el+=gurt(5.3,12.4,3.3,k,.3,.3)+X(8.85,3.6,7.1,.12,.16,s)+X(8.85,3.95,7.1,.1,.22,k)+X(8.85,4.05,7.1,.1,.3,s)
el+=fr(A,4.75,.98,1.95,"kreuz","flach",s)+B(A,4.78,.98,"gitter")+verd(A,6.95,1.35,s,.2)
el+=fr(A,7.95,.95,1.5,"kreuz","flach",s)
el+=[["X",5.55,4.25+.5*i,.5 if i%2 else .34,.46,.06,"#cfc6ae","quader"] for i in range(11)]
el+=X(8.85,9.85,7.1,.12,.1,s)+Cm(5.3,9.97,7.1,.5,"#ded5bb","putz")+gs(5.3,12.4,10.62,"#8a4b36",.55,.45)
el+=[["Y",round(5.75+.88*i,2),10.0,[[-.3,.05],[-.12,.3],[0,.12],[.12,.3],[.3,.05],[0,-.02]],.06,"#a9804a","putz"] for i in range(8)]
el+=U([7.2,10.4],10.85,1.2,1.4)
haus2(264645371,"Sonnenplatz 2",12.4,10.6,k,"#5a4a44","ziegel",6,"b_025 links, Foto 3951/c739",el,st=s,fr="#4a3428",so="#8b867c",h0=3.9,h=3.2,n=2,ax=4,w="kreuz",ws=[.98,1.8],shop="Kunstgalerie")

# Gernsbacher Strasse 11: Modehaus Christine, Glaspavillon
r="#7d1f2b"; g="#9db8b8"; al="#c9cdd0"; br="#5b4a42"
el=Cm(0,0,20.8,3.3,"#8f9698","metall")+Cm(0,3.3,20.8,4.2,"#7f746c","putz")
for a,b,n in ((.1,3.1,2),(3.1,6.25,2),(6.3,17.7,6),(17.7,20.7,2)):
    el+=laden(a,b,n,2.75,c=al,mat="metall",rahmen="#c9cdd0",so="#6d6a66",pf=.12,pv=.1,ybr=.28,tuer=[3] if n==6 else [])
el+=X(6.9,2.8,13.6,.62,.16,r,"metall")+T(9.6,3.1,2.8,.5,"Christine",None,"#f3e9e6")+T(4.4,3.1,2.0,.42,"Christine",None,"#f3e9e6")
el+=X(15.4,.3,1.1,2.4,.1,r,"metall")+T(15.4,1.9,.95,.4,"30 JAHRE",None,"#f6eeec")+X(17.2,2.8,7.0,.62,.12,"#8fa9aa","metall")
el+=X(10.4,3.42,20.8,.1,.9,"#d5dadb","metall")+X(10.4,3.52,20.8,.75,.32,g,"metall")+X(10.4,4.27,20.8,.08,.4,"#6f7d7e","metall")
el+=N(0,4.45,13.9,3.05,"#8a6a58","ziegel",1.0)
el+=X(17.35,4.3,6.9,.95,.75,br,"metall")+X(17.35,5.25,6.9,.1,.85,"#3e322c","metall")
for x0,x1,n in ((13.95,17.6,2),(17.8,20.7,2)):
    w=(x1-x0)/n; el+=S([round(x0+w*(i+.5),2) for i in range(n)],5.4,w-.12,1.5); el+=X([round(x0+w*i,2) for i in range(n+1)],5.35,.14,1.65,.3,"#4a3c35","metall")
el+=X(17.35,6.95,6.9,.4,.9,br,"metall")+X(17.35,7.35,6.9,.15,1.05,"#3e322c","metall")
haus2(264220161,"Gernsbacher Straße 11",20.8,7.5,"#a59c92","#6d5a4e","ziegel",2,"b_003 links, Foto 3951",el,st="#c9cdd0",fr="#5b4a42",h0=3.4,h=3.6,n=1,ax=6,w="eins",ws=[1.5,1.5],shop="Modehaus Christine")

# Stadtvilla am Hindenburgplatz (ohne Adresse): Sandstein-Lisenen, Portikus mit Balkon
s="#b89f7e"; w="#ece9e2"
el=Cm(0,-2,19.8,3.1,"#a58c6d","quader")+Cm(6.9,1.1,6.0,4.3,s,"quader")
el+=X([.55,5.9,13.9,19.25],1.1,1.05,7.4,.18,s,"quader")+X([.55,5.9,13.9,19.25],7.9,1.25,.4,.26,s,"stein")+X([.55,5.9,13.9,19.25],1.0,1.25,.45,.26,s,"stein")
el+=fr([3.2,16.9],1.7,1.45,2.9,"kreuz","gesims",s,kon=True)+fr([3.2,16.9],5.75,1.35,2.05,"kreuz","flach",s)+B([3.2,16.9],1.75,1.4,"gitter")
el+=X([3.2,16.9],5.0,1.7,.5,.08,s)
el+=D(9.95,1.7,3.9,"holz" if 0 else "glas","#5a3e2a")+X([8.45,11.45],0,.55,4.6,.75,s,"stein")+X([8.45,11.45],4.35,.72,.25,.85,s,"stein")+X(9.95,4.6,4.0,.5,.95,s,"stein")+X(9.95,5.1,4.3,.16,1.1,s,"stein")
el+=X(9.95,-.9,4.6,.3,1.9,"#a58c6d","stein")+X(9.95,-.6,4.2,.3,1.55,"#a58c6d","stein")+X(9.95,-.3,3.8,.3,1.2,"#a58c6d","stein")
el+=B(9.95,5.25,3.6,"stein")+fr(9.95,5.75,1.5,2.2,"kreuz","gesims",s)
el+=X(9.9,8.35,19.8,.3,.3,s,"stein")+X(9.9,8.65,19.8,.16,.6,s,"stein")+X(9.9,8.81,19.8,.12,.75,s,"stein")
el+=[["X",.35,8.93,.14,.62,.55,s,"stein",.3,{"n":48,"dx":.405}]]+X(9.9,9.55,19.8,.14,.75,s,"stein",.2)
el+=X(9.9,8.9,19.0,4.1,3.1,w,"putz",-3.0)+fx([3.4,9.95,16.5],9.95,1.2,1.7,s,ab=.06)+gs(.3,19.5,13.3,s,.6,.8)+Y(6.8,10.7,[(.42*__import__("math").cos(t*.785),.42*__import__("math").sin(t*.785)) for t in range(8)],.22,s)+Y(13.2,10.7,[(.42*__import__("math").cos(t*.785),.42*__import__("math").sin(t*.785)) for t in range(8)],.22,s)
el+=Z([8.0,11.9],3.3)
haus2(835089809,"",19.8,7.4,w,"#5c6670","schiefer",1,"b_033 links, Foto c6dd",el,st=s,fr="#e9e7e1",so="#a58c6d",h0=5.0,h=4.0,n=1,ax=3,w="kreuz",ws=[1.3,2.0])

# Antiquariat Thelen
s="#e9e2d6"; ro="#e8896c"; la="#a9b1b1"
el=Cm(0,-.2,23.8,1.0,"#c9b8a6","putz")
# schmale Stirnseite
el+=X(2.15,2.35,3.4,.34,.4,s,"holz")+X([.75,3.55],0,.3,2.35,.22,s,"holz")+S(1.75,.75,1.6,1.5)+D(3.0,.85,2.2,"glas","#e9e2d6")+[["X",2.55+.22*i,.1,.04,2.1,.26,"#3a3a3a","metall"] for i in range(5)]
el+=fr(2.15,3.05,1.55,1.75,"zwei","flach",s)+schild(2.15,5.35,3.3,.62,"Antiquariat Thelen","#5f7f78","#e6d9a8","#c9b26a")
el+=fr([1.6,2.7],6.2,.8,1.25,"kreuz","flach",s)+U(2.15,8.75,1.5,1.9)+gs(0,4.3,8.7,s,.4,.6)
# lange Seite
el+=laden(7.4,13.2,3,3.35,c=s,mat="holz",rahmen="#4a4a48",so="#b9a797",pf=.3,pv=.14,ybr=.75)+X(10.3,3.4,6.1,.3,.3,s,"holz")+X(10.3,3.7,6.3,.1,.42,"#8d9696","metall")
el+=D(14.9,1.1,2.5,"glas","#dfd8cc")+X([14.2,15.6],0,.26,2.7,.16,s)+X(14.9,2.7,1.75,.3,.3,s)+X(14.9,0,1.6,.3,.5,"#a89c90","stein")
el+=fr([5.9,8.7,11.6,14.5],5.15,1.15,1.6,"kreuz","flach",s)+X([5.9,8.7,11.6,14.5],6.85,1.5,.12,.2,s)
el+=schild(14.4,7.65,2.9,.5,"Antiquariat Thelen","#5f7f78","#e6d9a8","#c9b26a")+gs(4.3,16.2,8.7,s,.4,.6)+U([6.9,10.2,13.5],8.95,1.3,1.6)
# vorspringender rechter Laden
el+=laden(19.35,23.75,3,3.6,c=s,mat="holz",rahmen="#efece4",so="#b9a797",pf=.26,pv=.14,ybr=.7,tuer=[2],tb=.95)+X(21.55,3.65,4.4,.45,.3,s,"holz")+X(21.55,4.1,4.5,.12,.42,s,"holz")
el+=fr([20.6,22.6],5.2,1.0,1.6,"kreuz","flach",s)+gs(19.3,23.8,8.7,s,.4,.6)
haus2(502275153,"",23.8,8.7,ro,"#5b5f64","schiefer",6,"b_033 Mitte, Foto 7dd0/94b9",el,st=s,fr="#efece4",la=la,so="#b9a797",h0=4.3,h=3.6,n=1,ax=4,w="kreuz",ws=[1.1,1.6],shop="Antiquariat Thelen",sv=2)

# Backstein-Mietshaus Kueferstrasse mit Sandstein-Erdgeschoss
s="#cdb28a"; bk="#d9a565"; A=[2.4,6.3,10.1]; g="#6f9a8a"
el=Cm(0,-.9,21.2,5.1,"#c9ad84","quader")+Cm(0,4.2,21.2,8.8,bk,"backstein")
def dop(x,y,h,um="flach",b=.92): return fr([x-.52,x+.52],y,b,h,"kreuz",um,s,ueber=.12)+X(x,y-.05,.14,h+.1,.12,s)
el+=F([2.4,6.3,10.1],1.35,1.55,2.05,"bogen","flach")+X([2.4,6.3,10.1],1.17,1.95,.18,.18,s,"stein")+X([2.4,6.3,10.1],3.55,.3,.45,.16,s,"stein")
el+=D(13.3,1.25,2.9,"holz","#5a3420") if 0 else [["D",13.3,1.25,2.9]]; el+=X([12.45,14.15],0,.3,3.2,.16,s,"stein")+X(13.3,3.2,2.1,.3,.24,s,"stein")
el+=F(16.2,1.35,1.5,2.05,"bogen","flach")+X(16.2,1.17,1.9,.18,.18,s,"stein")+[["D",19.5,1.5,3.0]]+X([18.5,20.5],0,.35,3.4,.2,s,"stein")+X(19.5,3.4,2.5,.32,.3,s,"stein")
el+=X(4.3,1.5,.9,.45,.05,"#efeee9","metall")
el+=gurt(0,21.2,4.15,s,.24,.42)
for x in A: el+=dop(x,5.35,2.2,"gesims")+dop(x,9.35,2.0,"flach")+Y(x,11.4,[(-1.15,0),(1.15,0),(.85,.32),(0,.5),(-.85,.32)],.14,s)
for x in (14.9,): el+=dop(x,5.35,2.2,"gesims")+dop(x,9.35,2.0,"flach")+Y(x,11.4,[(-1.15,0),(1.15,0),(.85,.32),(0,.5),(-.85,.32)],.14,s)
el+=fr(19.5,5.35,1.2,2.2,"kreuz","gesims",s)+fr(19.5,9.35,1.2,2.0,"kreuz","gesims",s)+fr(19.5,13.1,1.1,1.8,"kreuz","flach",s)
el+=balk([6.3,14.9],5.2,2.7,"eisen",s,.9)+balk([6.3,14.9],9.2,2.5,"eisen",s,.9)
el+=gurt(0,21.2,8.35,s,.18,.3)
el+=[["K",.45,12.35,.22,.45,.32,s,{"n":25,"dx":.705}]]+X(8.95,12.35,17.9,.2,.36,s,"stein")+gs(0,17.9,13.0,s,.62,.45)
el+=U([2.6,6.5,10.4,14.5],13.15,1.35,1.8)+X([2.6,6.5,10.4,14.5],14.95,1.7,.16,.5,g,"metall")
el+=Y(.7,0,[(-.7,0),(.95,0),(1.0,3),(.75,5),(1.3,6.4),(.9,8.2),(1.35,9.6),(.8,11.2),(.5,12.4),(-.7,12.6)],.16,"#4e6b34","putz")
haus2(502275152,"",21.2,13.0,bk,"#5a5550","ziegel",1,"b_033 rechts, Foto da4b/8f4f",el,st=s,fr="#7a4a30",so="#a88f6c",h0=4.2,h=4.1,n=2,ax=5,w="kreuz",ws=[1.1,2.1])
