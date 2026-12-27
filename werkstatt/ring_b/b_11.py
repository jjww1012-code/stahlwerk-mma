from hilf import *
W_="#f0eee8"
# ---- Lichtentaler Strasse 27 (Deutsche Bank, La Bottega): beige, weisse Klapplaeden, Eckbalkone
k="#ddcdbb"; s="#e9ddcf"; g="#e4e2dc"; g2="#c4c1b9"; st="#978d83"
E1=[2.6,6.3,10.0,13.7,17.4,21.1,24.8,28.5,32.2,36.0]; L1=[45.4,48.6,51.8,55.0,58.2,60.6]; EC=[41.65]
el=Cm(0,-1,62,18,k,"putz")
for a,b in ((0,40.0),(40.0,43.3),(43.3,62.0)):
    m=(a+b)/2; q=b-a; el+=X(m,-.9,q,1.35,.08,st,"stein")+X(m,4.75,q,.12,.1,s)+X(m,4.87,q,.1,.2,s)+gesims(a,b,12.75,s)+N(a,13.35,q,3.1,"#5a5250","schiefer",.6)
for x in E1+L1+EC:
    b=1.7 if x not in EC else 1.35; el+=S(x,.35 if x not in EC else .05,b,3.35 if x not in EC else 3.6,"bogen")+X(x,2.75,b,.08,.07,"#d9d7d0","metall")+X([x-b/2+.05,x+b/2-.05],.35,.07,2.6,.07,"#d9d7d0","metall")
for y,h in ((5.35,1.9),(8.75,1.9),(11.0,1.35)):
    A=E1+L1
    if y==11.0: el+=fr(A,y,1.0,h,"kreuz","kein",s,ohne=True)+laeden_l(A,y,1.0,h,g,g2,4)
    else: el+=fr(A,y,1.05,h,"kreuz","kein",s,ohne=True)+laeden_l(A,y,1.05,h,g,g2,5)+B(A[:8]+A[-5:],y,1.1,"gitter")
    el+=F(EC,y-.1 if y!=11.0 else y,1.15,h+.1,"kreuz","kein","ohne")+lad(41.65,y,1.2,h,.45,g,g2)
el+=balk(41.65,5.2,2.9)+K([40.6,42.7],5.05,.24,.75,1.0,s)+balk(41.65,8.45,3.2)+balk(38.2,8.45,3.4)+balk(45.6,8.45,4.4)+balk(57.6,5.2,6.5)+X(41.65,8.3,3.4,.16,1.15,s)
el+=T(41.55,4.15,2.0,.32,"Deutsche Bank",None,"#1c2a6b")+X(42.95,4.0,.4,.4,.08,"#1c2a6b","metall")+X(43.9,3.6,.5,.5,.12,"#6f86ad","metall")+Y(43.9,3.7,[(-.16,0),(-.06,0),(.16,.3),(.06,.3)],.15,W_,"metall")
el+=M(54.6,3.95,9.6,"#7c2230")+T(54.6,3.2,2.2,.24,"LA BOTTEGA",None,"#e9d9b8")+U([3,8.5,14,19.5,25,30.5,36.5,46,50.5,55,59.5],13.9,1.1,1.4)+X([.1,20,39.9,43.45,61.9],-.6,.11,13.2,.13,"#b6a898","metall")+X([47,50.2,53.4,56.6],0,.6,.75,.6,"#3a3f3a","metall")+X([47,50.2,53.4,56.6],.7,.7,.6,.7,"#4f6f3a")
haus3(263987928,"Lichtentaler Straße 27",None,k,"#5a5250","schiefer",6,"e14, Fotos 233e/e4c4",el,st=s,fr=W_,la=g,so=st,h0=5.0,h=3.2,n=3,ax=17,w="kreuz",ws=[1.05,1.8],shop="Deutsche Bank")

# ---- Lichtentaler Strasse 29 (rosa Haus neben CITO)
k="#e8bfb0"; s="#efe8df"; r="#b9786a"; A=[1.5,4.2,6.9,9.6]
el=Cm(0,-.3,11.1,13,k,"putz")
el+=laden(.15,9.0,3,3.55,c=r,rahmen="#dad8d2",so="#8f5f55",pf=.5,ybr=.5,tuer=[1])+X([1.6,7.5],.55,2.3,.06,.12,"#e8e4dc","holz")+tuer(10.1,0,1.15,2.75,"#7a4a3c","#3a434b")+X([9.4,10.8],0,.25,3.3,.16,r,"stein")+X(10.1,2.95,1.6,.35,.18,r,"stein")
el+=X(5.55,3.65,11.1,.5,.1,"#ece6da")+T(2.8,3.92,3.0,.3,"Peter Büeck",None,"#54705e")+T(7.0,3.92,2.8,.28,"coccodrillo",None,"#54705e")+M(4.6,3.75,8.6,"#c9cdc4")+gesims(0,11.1,4.25,s,((.12,.1),(.12,.24)),None)
for y,h in ((5.0,1.95),(8.4,1.8)): el+=fr(A,y,1.1,h,"kreuz","kein",s,ohne=True)+sg(A,y,1.1,h,s,.18,.08)+X([v for x in A for v in (x-.3,x+.3)] if 0 else A[1:3],y,1.0,round(h*.45,2),.02,"#c98a86","metall")
el+=B(A,5.02,1.1,"gitter")+X(5.55,7.75,11.1,.12,.08,s)+gesims(0,11.1,11.3,s)+U([2.1,5.5,9.0],12.2,1.15,1.4)+X([.08,11.0],0,.1,11.3,.13,"#a79a90","metall")
haus3(263987936,"Lichtentaler Straße 29",None,k,"#6b4a40","ziegel",1,"e25, Fotos 3d6d9/f18ad",el,st=s,fr=W_,so="#8f5f55",h0=4.4,h=3.4,n=2,ax=4,w="kreuz",ws=[1.1,1.85],shop="Coccodrillo")

# ---- Lichtentaler Strasse 31 (CITO): gelb, rotes Ziegeldach, dunkle Ladenfront
k="#ecbf5c"; s="#f0ebdf"; d="#4a4947"; A=[1.6,4.35,7.1]; A2=[10.4,12.7,15.2,17.7,20.4,23.2]
el=Cm(0,-.5,24.8,13,k,"putz")+Cm(8.7,-.5,16.1,1.3,"#9b9a95","stein")+Cm(0,-.5,8.7,4.9,d,"metall")
el+=S([.95,2.55],.15,1.35,2.95)+P(4.4,1.5,2.95)+S([6.1,7.75],.15,1.35,2.95)+X([.2,1.75,3.45,5.25,6.9,8.55],0,.2,3.2,.16,"#3a3937","metall")+X(4.35,3.1,8.7,.35,.9,"#e3dfd8","metall")+X(4.35,3.45,8.7,.4,1.2,d,"metall")+X([1.6,7.1],3.2,2.7,.3,1.24,"#8c2f33","metall")+T(4.35,3.75,2.6,.5,"CITO",None,"#e4f0e6")+X(4.35,3.02,2.2,.22,.95,"#1f1f1e","metall")+T(4.35,3.13,2.0,.16,"Burger - Grill - Bar",None,"#e4f0e6")+X([.95,2.55],.7,1.1,1.1,.03,"#a4553a","metall")+X(4.35,3.85,8.7,.1,1.3,"#5f5d59","metall")
el+=fr(A,4.75,1.15,1.95,"kreuz","kein",s,ohne=True)+sg(A,4.75,1.15,1.95,s,.2,.09)+B(A,4.78,1.15,"gitter")+fr(A,8.25,1.15,1.75,"kreuz","kein",s,ohne=True)+sg(A,8.25,1.15,1.75,s,.2,.09)+B(A,8.28,1.15,"gitter")
el+=fr(A2,4.75,1.05,1.9,"kreuz","kein",s,ohne=True)+sg(A2,4.75,1.05,1.9,s,.16,.08)+rollo([A2[0],A2[3]],4.75,1.05,1.9,.5)+fr(A2,8.25,1.05,1.7,"kreuz","kein",s,ohne=True)+sg(A2,8.25,1.05,1.7,s,.16,.08)+rollo(A2[1:3],8.25,1.05,1.7,.6)
el+=S([10.4,12.4],.4,1.6,2.6)+X(11.4,3.1,4.6,.3,1.0,"#e8e6e0","metall")+X([9.4,11.4,13.4],0,.2,3.1,.14,W_,"holz")+tuer(15.6,-.05,1.1,2.4,"#6e6a62","#48525a")+fr([18.2,20.6,23.1],1.3,.95,1.5,"zwei","kein",s,ohne=True)+sg([18.2,20.6,23.1],1.3,.95,1.5,s,.13,.07)
for a,b in ((0,8.7),(8.7,24.8)): el+=X((a+b)/2,7.55,b-a,.12,.08,s)+X((a+b)/2,7.67,b-a,.1,.16,s)+gesims(a,b,10.85,s,rinne="#7a5a4a")
el+=X(16.75,4.1,16.1,.12,.08,s)+U([2.4,6.2,11.5,15.0,19.0,22.5],11.7,1.1,1.4)+X([8.6,24.7],0,.1,10.8,.13,"#8d7a55","metall")
haus3(263987927,"Lichtentaler Straße 31",None,k,"#b4553c","ziegel",1,"e38/e25, Fotos 3d6d9/bc246/94c38",el,st=s,fr=W_,so="#9b9a95",h0=4.3,h=3.4,n=2,ax=8,w="kreuz",ws=[1.1,1.85],shop="CITO")

# ---- Lichtentaler Strasse 33: Hochhauszeile der 60er, weiss mit roten Baendern, Pfeiler im Erdgeschoss
k="#dcdde2"; r="#a5463c"; bt="#a9aaad"; A=[13.0,16.6,20.2,23.8,27.4,31.0,34.6,37.6]
el=Cm(0,-.3,39.2,20.5,k,"putz")+Cm(10.2,3.9,29.0,2.1,"#7d3029","metall")+Cm(0,-.3,39.2,4.0,"#4b4d50","metall")
el+=S(A,.2,2.7,3.1)+S([2.4,6.8],.2,3.6,3.1)+X([10.45,14.8,18.4,22.0,25.6,29.2,32.8,36.4,39.0],-.2,.55,4.1,.45,bt,"stein")+X([.3,4.6,9.6],-.2,.5,4.1,.4,bt,"stein")+X(24.7,3.75,29.0,.22,.8,"#d9dadb","stein")+X(5.1,3.75,10.2,.22,.5,"#d9dadb","stein")
for i,y in enumerate((6.35,9.0,11.65,14.3,16.95)):
    el+=F(A,y+.95,2.3,1.35,"zwei","kein","ohne")+X(24.7,y-.12,29.0,.14,.22,"#eeeeec")+X([A[j] for j in range(8) if (j+i)%2==0],y+.05,3.3,.82,.08,r,"putz")+X([A[j] for j in range(8) if (j+i)%2],y+.05,3.3,.82,.06,"#e9e9ea","putz")+X([round(x+1.75,2) for x in A[:-1]],y,.14,2.5,.16,"#eeeeec")+rollo([A[(i*3+1)%8],A[(i*5+4)%8]],y+.95,2.3,1.35,.75,"#eceae4")
    el+=F([2.0],y+1.05,.8,.9,"eins","kein","ohne")
el+=X(24.7,19.3,29.0,.35,.5,"#eeeeec")+X(5.1,19.3,10.2,.35,.35,"#eeeeec")+X(24.7,19.62,29.0,.08,.6,"#6b6c6e","metall")+X(15.2,4.6,1.3,.6,.2,"#e0a92e","metall")+T(15.2,4.9,1.1,.3,"MARKT",None,"#4a2a1a")
haus3(3770476,"Lichtentaler Straße 33","13,14",k,"#8b8d90",None,0,"e57/e38, Fotos bc246/174ca/7367/94c38",el,st="#eeeeec",fr=W_,so="#4b4d50",h0=6.2,h=2.65,n=5,ax=8,w="zwei",ws=[2.3,1.35])

# ---- Luisenstrasse 22 (Mode Wagener): beige Bogenschaufenster, gelbe Obergeschosse
k="#e8d9a4"; s="#ebe8e0"; b0="#cbbfa9"; g="#b9bcc0"; A=[1.95,5.1,8.0,10.95]
el=Cm(0,-.2,12.9,20,k,"putz")+Cm(0,-.2,12.9,5.7,b0,"putz")+Cm(0,-.2,12.9,.6,"#7d7a76","stein")
for x,b in ((1.95,2.3),(5.1,2.0),(8.0,2.0),(10.95,2.1)):
    el+=S(x,.4,b,3.3)+X(x,3.62,b+.1,.16,.2,"#7f8285","metall")+X([round(x-b/2-.16,2),round(x+b/2+.16,2)],.4,.32,3.9,.12,s,"stein")+X(x,3.78,b+.1,.12,.12,s)+bogen(x,4.2,b+.1,s,.13,.3,.5)+X([x-b/6,x+b/6] if x!=1.95 else [x],.4,.05,3.3,.06,"#3a3c3f","metall")
el+=lis([.25,12.65],0,5.4,.46,g,.14)+Y(.25,4.5,kreis(.16),.2,s)+Y(12.65,4.5,kreis(.16),.2,s)+gesims(0,12.9,5.2,s,((.12,.12),(.14,.28),(.14,.46)),None)
for y,h in ((6.1,2.1),(9.7,2.05),(13.0,1.9),(16.0,1.55)):
    el+=fr(A,y,1.15,h,"kreuz","kein",s,ohne=True)+sg(A,y,1.15,h,s,.2,.1)
    if y<13: el+=verd(A,y+h+.2,1.6,s,.28)+K([v for x in A for v in (x-.62,x+.62)],y+h+.22,.14,.36,.2,s)
el+=B(A,6.12,1.15,"gitter")+Y(1.95,8.45,[(-.45,0),(.45,0),(.25,.28),(0,.4),(-.25,.28)],.16,s)+rollo(A[1:2],6.1,1.15,2.1,.95,"#e6dfcf")+rollo([A[2]],9.7,1.15,2.05,.5)+balk(8.0,9.55,4.6)+balk(8.0,12.85,4.6)
el+=X(6.45,9.0,12.9,.12,.12,s)+X(6.45,9.12,12.9,.1,.22,s)+X(6.45,15.35,12.9,.12,.1,s)+lis([.25,12.65],5.75,18.0,.4,s,.09)+gs(0,12.9,19.1,s,.8,1.1,True,16)+X([.62],0,.12,18,.18,"#d5d6d8","metall")
el+=X(7.0,5.6,.12,3.6,1.1,"#d5d0c6","metall")+T(9.4,5.5,3.4,.4,"MODE WAGENER",None,"#77756f")+T(1.95,1.1,1.0,.2,"BLUSH",None,"#e6e4de")
haus3(264956745,"Luisenstraße 22",None,k,"#5b5654","schiefer",1,"e18, Foto c6dd3/3e979",el,st=s,fr=W_,so="#7d7a76",h0=5.6,h=3.3,n=4,ax=4,w="kreuz",ws=[1.15,2.0],shop="Mode Wagener")

# ---- Luisenstrasse 24: hellgelb, graue Lisenen, eiserne Balkone auf Konsolen, Laeden
k="#ede0b2"; s="#e9e7e1"; g="#c5c8cd"; A=[1.75,4.6,7.5,10.35]
el=Cm(0,-.2,12.1,17,k,"putz")+Cm(0,-.2,12.1,4.1,"#d8d5cd","putz")+Cm(0,-.2,12.1,.45,"#77736d","stein")
el+=S([1.85,4.75],.35,2.0,2.75)+S([8.3,10.75],.35,1.75,2.75)+tuer(6.5,0,1.0,2.75,"#4a4f55","#2e353b")+X([.75,2.95,3.65,5.85,7.2,9.4,9.8,11.7],0,.18,3.2,.16,"#3f4347","metall")+[["X",u,round(.1+i*.42,2),.5,.36,.14,"#dedbd3","quader"] for u in (.35,3.3,6.0,7.05,9.6,11.85) for i in range(7)]
el+=X(6.05,3.2,12.1,.4,.18,"#e4e1d9")+X(6.05,3.6,12.1,.14,.4,"#e4e1d9")+X(6.05,3.74,12.1,.1,.52,"#8e9194","metall")+T(10.75,1.9,1.4,.55,"KUNST",None,"#e0592f")+T(10.75,1.45,1.4,.2,"Ankauf und Verkauf",None,"#e0592f")+X([4.75],.9,1.1,1.5,.03,"#6b2f63","metall")
for y,h in ((4.2,1.75),(7.05,2.05),(10.35,1.95),(13.5,1.6)): el+=fr(A,y,1.1,h,"zwei","kein",s,ohne=True)+sg(A,y,1.1,h,s,.17,.09)
el+=B(A,4.22,1.15,"gitter")
for y in (6.95,10.25): el+=balk(A[1:3] if y>7 else [A[1],A[2]],y,2.3,kt=.95)+verd(A,y+2.35,1.5,s,.24)
el+=balk(6.05,13.4,5.4,kt=.95)+B([A[0],A[3]],7.07,1.15,"gitter")+B([A[0],A[3]],10.37,1.15,"gitter")
el+=X(6.05,6.45,12.1,.1,.08,s)+X(6.05,9.75,12.1,.1,.08,s)+X(6.05,12.9,12.1,.1,.08,s)+lis([.3,11.8],3.9,15.3,.46,g,.1)+gs(0,12.1,16.5,s,.75,1.1,True,16)+U([2.2,6.05,9.9],16.9,1.15,1.4)+X([.06],0,.12,15.6,.16,"#55595e","metall")
haus3(264956740,"Luisenstraße 24",None,k,"#5b5654","schiefer",1,"e29, Fotos 93080/6db58/c6dd3",el,st=s,fr=W_,so="#77736d",h0=3.9,h=3.1,n=4,ax=4,w="zwei",ws=[1.1,1.9],shop="Kunst")

def bk(L_):   # Laengsseite Lichtentaler Str. 33: LoD-Wand ist dort nur halb vorhanden -> Wand und Fenster als Kaesten
    n=11; w=L_/n; A=[round(w*(j+.5),2) for j in range(n)]; T_=[round(w*j,2) for j in range(1,n)]; m=L_/2
    e=X(m,-.3,L_,4.1,.05,"#4b4d50","metall")+X(m,3.75,L_,2.2,.1,"#7d3029","metall")+X(m,5.95,L_,13.7,.05,k33)
    e+=X(A,.2,2.8,3.1,.1,"#2b3644","metall")+X(A,2.6,2.8,.06,.14,"#a9aaad","metall")+X(T_+[.3,round(L_-.3,2)],-.2,.55,4.1,.45,"#a9aaad","stein")+X(m,3.75,L_,.22,.8,"#d9dadb","stein")
    for i,y in enumerate((6.35,9.0,11.65,14.3,16.95)):
        e+=fx(A,y+.95,2.3,1.35,"#eeeeec",W_,.1)+X(m,y-.12,L_,.14,.26,"#eeeeec")+X([A[j] for j in range(n) if (j+i)%2==0],y+.05,3.3,.78,.14,"#a5463c","putz")+X([A[j] for j in range(n) if (j+i)%2],y+.05,3.3,.78,.12,"#e9e9ea","putz")+X(T_,y,.14,2.5,.2,"#eeeeec")+X([A[(i*3+1)%n],A[(i*5+4)%n],A[(i*7+8)%n]],y+1.25,2.22,1.02,.17,"#eceae4","metall")
    return e+X(m,19.3,L_,.35,.5,"#eeeeec")+X(m,19.62,L_,.08,.6,"#6b6c6e","metall")
k33="#dcdde2"
seite2(3770476,(-.87,.49),40.4,bk(40.4)); seite2(3770476,(-.87,.49),29.9,[])
