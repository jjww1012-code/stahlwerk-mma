# Lichtentaler Strasse 25: Backstein-Eckhaus mit Baeckerei
st="#dccdb2"; bk="#c98a5f"; A=reihe(2.7,15.1,4)
el=Cm(0,0,15.1,4.4,"#d6c2a4","stein")+Cm(0,4.4,15.1,.95,"#cfa87f","backstein")+Cm(2.75,5.35,12.35,11.6,bk,"backstein")+Cm(0,4.4,2.75,13.3,st,"quader")
el+=laden(2.6,15.1,4,3.65,c="#cf9f76",so="#b7a68c",ybr=.6,rahmen="#33302e",tuer=[0])+D(1.35,1.5,3.3,"glas","#33302e")
el+=X(7.55,3.95,15.1,.34,1.25,"#4a4c4e","metall")+X(7.55,4.29,15.1,.12,1.35,"#6b6d6e","metall")+X(7.55,3.72,15.1,.23,.2,"#3a3532","metall")
el+=gurt(0,15.1,5.2,st,.2,.4)
# 1. OG
el+=fr(A,6.0,1.25,2.3,"kreuz","gesims",st,kon=True)+X(A,8.42,.32,.42,.2,st)+X([x-.72 for x in A],8.3,.3,.34,.16,st)+X([x+.72 for x in A],8.3,.3,.34,.16,st)+gurt(2.75,15.1,9.05,st)
# 2. OG mit Dreiecksgiebeln
el+=fr(A,9.9,1.2,2.2,"kreuz","flach",st,kon=True)+gieb(A,12.25,1.75,st,.22,.5)+gurt(2.75,15.1,13.05,st)
# 3. OG
el+=fr(A,13.75,1.15,2.15,"kreuz","gesims",st)
el+=Q([2.95,14.9],5.4,.45,11.6)
for y in (10.6,14.6): el+=X((A[0]+2.75)/2,y,.5,.18,.04,"#e6b68c","backstein")+[["X",round((A[k]+A[k+1])/2,2),y,.8,.9,.05,"#dba579","backstein"] for k in range(3)]
# Eckerker mit Balkonen
el+=F(1.35,6.05,1.25,2.45,"zwei","gesims")+F(1.35,9.75,1.25,2.45,"zwei","gesims")+F(1.35,13.55,1.25,2.4,"zwei","flach")
el+=balk(1.35,5.95,2.3,"stein",st)+balk(1.35,9.65,2.2,"eisen",st)+balk(1.35,13.45,2.2,"eisen",st)+M(1.35,16.25,2.2,"#1f8a6c")
el+=gs(0,15.1,17.7,st,.6,1.1,zahn=True)
el+=U(A,18.0,1.25,1.7)+Y(1.35,17.75,[(-1.1,0),(1.1,0),(1.1,.7),(.75,1.0),(.6,1.6),(.3,1.95),(-.3,1.95),(-.6,1.6),(-.75,1.0),(-1.1,.7)],.35,st,"stein")+X(1.35,18.35,.8,.8,.42,"#efe9da","stein")
haus2(264013087,"Lichtentaler Straße 25",15.1,17.7,bk,"#5d6268","schiefer",6,"b_014 rechts, Foto 233e9b",el,st=st,fr="#efede6",so="#a89a84",h0=5.3,h=4.0,n=3,ax=4,w="kreuz",ws=[1.2,2.2],li=[])
