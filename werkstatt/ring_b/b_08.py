from hilf import *
# ---- Rathaus: heller Rauputz, Sandsteingewaende, Barockportal an der Steinstrasse
k="#e9dfcf"; s="#b5847a"; w="#f1ece0"; g="#a39a92"; o=24.9
S1=[4.2,9.0,13.6,18.0,22.3]; S2=[round(o+1.5+3.0*i,2) for i in range(11)]; S3=[round(60.0+3.55*i,2) for i in range(15)]
def rf(xs,y,b,h,kopf=True):
    r=fr(xs,y,b,h,"kreuz","kein",s,bank=.2,ueber=.62,ohne=True)+X([round(v,2) for x in xs for v in (x-b/2-.13,x+b/2+.13)],y,.26,h,.1,s,"stein")+X(xs,y+h,b+.52,.24,.12,s,"stein")
    return r+(X(xs,y+h+.24,b+.72,.1,.24,s,"stein") if kopf else [])
el=Cm(0,-7,110.9,25,k,"putz")
el+=rf(S1,4.1,1.35,2.6)+rf(S1,8.2,1.35,2.2)+rf(S1,12.0,1.25,1.75,False)
el+=rf(S2[:6]+S2[8:],4.2,1.35,2.35)+rf(S2,8.2,1.35,2.2)+rf(S2,12.0,1.25,1.75,False)
el+=rf(S3,4.2,1.35,2.35)+rf(S3,8.2,1.35,2.2)+rf(S3,12.0,1.25,1.75,False)+rf(S3[7:],.2,1.25,1.9,False)
# Portal: Saeulenpaare, Korbbogen, Kartusche, Gebaelk
px=S2[6]+1.5; gy=1.0
el+=[["P",px,3.6,5.0,"bogen"]]+X([px-2.35,px+2.35],gy,1.1,1.1,.55,g,"stein")+X([px-2.35,px+2.35],gy+1.1,.95,2.7,.3,g,"quader")+X([px-2.62,px-2.08,px+2.08,px+2.62],gy+1.1,.36,2.5,.5,g,"stein")+X([px-2.62,px-2.08,px+2.08,px+2.62],gy+3.6,.46,.22,.6,g,"stein")
el+=X(px,gy+4.0,5.9,.35,.5,g,"stein")+X(px,gy+4.35,5.7,.5,.34,g,"stein")+X(px,gy+4.85,6.3,.18,.7,g,"stein")+X(px,gy+5.03,6.6,.14,.85,g,"stein")+bogen(px,gy+2.2,3.6,g,.28,.34)+Y(px,gy+4.3,[(-.6,-.3),(-.35,-.55),(0,-.7),(.35,-.55),(.6,-.3),(.75,.1),(.55,.55),(.2,.7),(0,.85),(-.2,.7),(-.55,.55),(-.75,.1)],.62,g,"stein")+Y(px,gy+4.35,kreis(.36,14),.72,"#bdb3aa","stein")
el+=X(S2[7]+1.6,3.2,.35,.35,.06,"#b98a3a","metall")+X([S2[1],S2[3],S2[9]],2.05,.9,.4,.05,"#6b6762","metall")
el+=X(55.45,14.45,110.9,.2,.55,"#8b6a50","holz")+X(55.45,14.65,110.9,.16,.8,"#8b6a50","holz")+X(55.45,14.81,110.9,.1,.92,"#5a4a40","metall")
el+=N(45.6,15.1,12.2,2.4,"#6b4a40","ziegel",.7)+N(57.8,15.1,53.1,2.4,"#6b4a40","ziegel",.7)
# Suedostseite: Rundbogentor, vergittertes Kellerfenster, Bruestungsband
el+=tuer(14.0,-3.6,1.7,3.0,"#5a3a2c",None,True)+bogen(14.0,-1.45,1.7,s,.14,.24)+X([13.02,14.98],-3.6,.26,2.2,.14,s,"stein")+fr([11.4,17.4],-1.0,.6,1.3,"eins","kein",s,ohne=True)+X(12.45,1.0,24.9,.06,.05,"#d3c8b6")
el+=X(o+2.2,.9,1.1,1.5,.06,"#39393a","metall")+[["X",o+1.75,.9,.04,1.5,.1,"#6d6d6c","metall",0,{"n":6,"dx":.18}]]+X([.15,o-.2,o+.25,57.6,58.1,84.0,110.7],1,.12,13.6,.14,"#8a857c","metall")
el+=X(62.0,3.0,.08,.08,1.0,"#262524","metall")+Z([61.9,96.0],3.4)+Y(98,-6,[(-40,8.2),(12.8,2.2),(12.8,2.35),(-40,8.35)],.05,"#cfc4b2","putz")
el+=U(S2[7::2]+S3[1::3],15.35,1.5,1.3)
haus3(95366754,"Marktplatz 2",(0,6),k,"#6b4a40","ziegel",1,"z1/z2, Fotos 3b34e/620b6/c0968/018b6 (Rathaus)",el,st=s,fr=w,so=k,h0=7.6,h=4.4,n=2,ax=14,w="kreuz",ws=[1.35,2.2],nurfront=True)
