from lib import *
def laden2(x,y,b,h,c,c2,v=.05,w=.58):   # Klappladen aussen neben der Faschen, unten Lamellenfeld
    o=[]
    for d in(-1,1):
        q=x+d*(b/2+w/2+.02); o+=[["X",q,y-.03,w,h+.06,v,c,"holz"],["X",q,y+.22*h,w*.72,h*.24,v+.02,c2,"holz"],["X",q,y+.5*h,w*.72,h*.42,v+.015,c2,"holz"]]+[["X",q,y+h*(.24+.045*k),w*.66,.025,v+.04,c,"holz"] for k in range(5)]
    return o
def gauze(x,y,b,h,ab,rc="#eceae2",dach="#55504e",art="kreuz",vol=True):   # Mansardgaube auf Kartenwand
    o=[["X",x,y-.1,b+.36,h+.3,ab,rc,"holz"]]+fenO(x,y+.05,b,h,art,.12,.05,rc,ab=ab)+[["X",x,y+h+.2,b+.7,.14,ab+.16,dach,"schiefer"],["X",x,y-.18,b+.6,.1,ab+.1,"#8b9092","metall"]]
    if vol: o+=[q for d in(-1,1) for q in oval(x+d*(b/2+.24),y+.14,.15,.24,ab+.02,rc,"holz")]
    return o
def stab(x,y,b,v=.13): return [["X",x,y+d,b,.035,v,"#3a3a3a","metall",v-.04] for d in(.28,.5)]
def quad(x,y0,y1,b,v,c,fu,n): return [["X",x,y0,b,y1-y0,v,c,"stein"]]+[["X",x,y0+(y1-y0)*k/n,b+.01,.035,v+.004,fu,"stein"] for k in range(1,n)]
# ---------------- Luisenstrasse 1 (Vodafone / Kind)
C_="#e4dfd4"; FA="#b9b2a5"; LA="#b7bbbb"; LA2="#9ea3a4"; PF="#aaa294"; BZ="#4c4742"; SL="#57504e"; D=8.7
def dach(L,xs,ab=.42,top=11.05): 
    o=[["N",0,D+.12,L,top-D-.1,SL,"schiefer",.4],["X",L/2,D+.02,L,.14,.55,"#8b9092","metall"],["X",L/2,top-.05,L,.12,.22,"#6f7476","metall"]]
    for x in xs: o+=gauze(x,9.35,.9,1.2,ab)
    return o
def gs(L):
    return ges(0,L,8.25,[(.1,.08)],"#d8d2c5")+zinnen(.05,L-.05,8.37,round(L/.36),.17,.15,.34,"#ddd8cc")+ges(0,L,8.52,[(.1,.38),(.1,.46)],"#cfc9bc")+ges(0,L,5.5,[(.07,.08)],"#cfc9bc")+zinnen(.05,L-.05,5.57,round(L/.2),.09,.07,.15,"#c4beb1")+ges(0,L,5.64,[(.1,.2),(.05,.26)],"#cfc9bc")
def og(xs):
    o=[]
    for x in xs: o+=fen(x,6.05,1.05,1.85,"kreuz",.15,.1,FA)+[["X",x,7.98,1.4,.07,.14,FA,"stein"]]+laden2(x,6.05,1.37,1.9,LA,LA2)+stab(x,6.05,1.0)
    return o
def pier(x,b=1.05,y=3.55): return [["X",x,0,b,y,.13,PF,"stein"],["X",x,0,b+.06,.45,.17,"#989082","stein"],["X",x,y-.22,b+.08,.08,.17,"#b9b1a3","stein"],["X",x,y-.1,b+.16,.12,.22,"#b9b1a3","stein"]]
V=8.3
e=og([2.25,5.7])+gs(V)+dach(V,[2.35,5.55])+[["X",V/2,0,V,.5,.06,"#a39b8d","stein"]]
e+=scha(1.1,3.75,.5,3.5,BZ,t=[2.65],k=2.75)+scha(4.9,7.35,.5,3.5,BZ,t=[6.1],k=2.75)+pier(.52)+pier(4.32)+pier(7.8,1.0)+[["X",V/2,3.42,V,.12,.1,"#6f695f","metall"]]
e+=[["X",3.2,.75,.75,1.3,.04,"#6d2a26","metall",.01],["X",6.7,.75,.9,.8,.04,"#b23a36","metall",.01]]
e+=oval(5.0,4.62,.3,.3,.16,"#f0efec","metall")+oval(5.0,4.62,.21,.21,.19,"#c8202c","metall")+[["T",6.45,4.6,2.3,.42,"vodafone",None,"#d22630"]]
e+=[["X",8.2,4.5,.06,.06,1.5,"#2d2f31","metall"]]+oval(8.15,4.9,.42,.42,1.75,"#2d2f31","metall",1.45)+oval(8.15,4.9,.34,.34,1.78,"#e8e8e4","metall",1.74)+[["X",8.15,4.9,.03,.27,1.8,"#1c1d1f","metall",1.77],["X",8.24,4.88,.2,.03,1.8,"#1c1d1f","metall",1.77]]
N=22.9; px=[.5,4.6,8.4,12.1,15.7,19.4,22.45]; wx=[2.5,6.5,10.2,13.9,17.5,20.9]
n=og(wx)+gs(N)+dach(N,wx)+[["X",N/2,0,N,.45,.06,"#a39b8d","stein"],["X",N/2,3.42,N,.12,.1,"#6f695f","metall"]]
for x in px: n+=pier(x,.95)
for k,(a,b) in enumerate(zip(px,px[1:])):
    a+=.55; b-=.55
    if k in(1,4): n+=scha(a,b,.06,3.45,BZ,t=[a+(b-a)*.27,a+(b-a)*.5,a+(b-a)*.73],k=2.72)+[["X",a+(b-a)*.62,1.0,.05,.6,.12,"#c9ccc9","metall",.08]]
    else: n+=scha(a,b,.5,3.45,BZ,t=[(a+b)/2],k=2.72)
n+=[["T",17.0,4.45,2.35,.62,"KIND",None,"#28285e"]]+[["X",22.75,4.0,.08,.5,1.15,"#1d2036","metall",.15],["X",16.4,1.2,.35,.6,.04,"#e9e9e6","metall",.01],["X",21.3,.9,.6,1.7,.04,"#39548a","metall",.01],["X",21.3,1.9,.35,.35,.05,"#c04a3c","metall",.01],["X",22.82,0,.1,8.3,.16,"#8b9092","metall"]]
n+=oval(1.2,4.62,.28,.28,.16,"#f0efec","metall")+oval(1.2,4.62,.2,.2,.19,"#c8202c","metall")+[["T",2.65,4.6,2.1,.4,"vodafone",None,"#d22630"]]
def sued(L): return gs(L)+dach(L,[])+[["X",L/2,0,L,.55,.05,"#a39b8d","stein"]]
s4=sued(10.4)+[["X",3.5,.6,5.6,3.2,.04,"#efece5","putz"]]+tuer(1.6,1.05,2.4,"#33302d",False)+[["N",0,3.1,3.4,.5,"#a9bcc4","schiefer",1.5]]+[["X",.25+.75*k,3.05,.07,.6,1.45,"#3a3b3d","metall"] for k in range(5)]
for x,y,t in((4.6,2.2,"HEUFFER & GNAMM"),(6.0,2.2,"Sebastian"),(4.6,1.25,"GRAEBER DONASCH IBACH"),(6.0,1.25,"ASIL HAIR DESIGN")): s4+=[["X",x,y-.42,1.3,.84,.06,"#c9cac8","metall"],["T",x,y,1.05,min(.16,1.1/len(t)/.68),t,None,"#2b2c2e"]]
s4+=oval(2.6,2.75,.17,.17,.1,"#e8e6e0")+[["X",9.9,0,.1,8.3,.13,"#8b9092","metall"]]
s5=gs(3.2)+dach(3.2,[])+[["X",1.6,4.15,3.2,.18,.2,"#cfc9bc","stein"],["X",1.6,0,3.2,.35,.08,"#a39b8d","stein"]]+scha(.25,2.75,.35,3.65,BZ,k=2.6)+[["X",1.5,.42,2.4,2.15,.045,"#6d2a26","metall",.01],["X",1.5,2.72,2.4,.85,.045,"#6d2a26","metall",.01],["T",1.3,1.9,1.5,.15,"GigaKombi",None,"#e7d9d6"],["T",1.3,1.6,1.5,.13,"Vodafone Kabel",None,"#e7d9d6"]]+oval(2.35,3.15,.17,.17,.075,"#f0efec","metall",.01)
s6=sued(1.4)+[["X",1.25,0,.1,8.3,.14,"#8b9092","metall"],["X",.7,3.4,1.4,.14,.2,"#b9b1a3","stein"]]
haus(264219408,"Luisenstraße 1",C_,SL,"schiefer",1,0,{1:sued(3.2),3:sued(3.2),2:sued(4.3)+tuer(1.4,1.1,2.4,"#33302d",False),4:s4,5:s5,6:s6,7:e,8:n},st=FA,fr="#f2f1ec",li=LA,h0=5.6,h=3.0,n=2,ax=6,so=None)
# ---------------- Luisenstrasse 1a (Highscore / Juwelier Grace / Pfandleihhaus)
C_="#ecd9b4"; FA="#b7a380"; LA="#ab9a78"; LA2="#96865f"; FG="#e9d3a0"; FU="#b89f6c"; SL="#474244"; L=26.0; D=9.1
def lam(x,y,b,h):
    o=[]
    for d in(-1,1):
        q=x+d*(b/2+.3); o+=[["X",q,y,.58,h,.05,LA2,"holz"],["X",q-.26,y,.06,h,.08,LA,"holz"],["X",q+.26,y,.06,h,.08,LA,"holz"]]+[["X",q,y+j,.56,.08,.08,LA,"holz"] for j in(0,h*.6,h-.08)]+[["X",q,y+.14+(h-.3)*k/11,.46,.045,.075,LA,"holz"] for k in range(11)]
    return o
def rahL(x,y,b,h): return [["X",x+d*(b/2+.09),y,.18,h,.11,FA,"stein"] for d in(-1,1)]+[["X",x,y+h,b+.36,.2,.11,FA,"stein"],["X",x,y+h+.2,b*.6,.1,.13,FA,"stein"]]
wx=[2.9,7.65,11.35,15.05,18.75,23.3]; q=[]
for x in wx: q+=fe(x,5.95,1.05,2.0,"sprossen","kein",True)+rahL(x,5.95,1.05,2.0)+lam(x,5.95,1.41,2.0)
q+=ges(0,L,5.68,[(.1,.1),(.12,.2),(.05,.26)],"#c9b48c")
for a,b in((0,8.55),(17.45,L)):
    m=(a+b)/2; w=b-a
    q+=ges(a,b,8.55,[(.16,.1),(.14,.2),(.12,.34)],"#d9c293")+[["X",m,8.97,w,.13,.5,"#4d4f52","metall"],["N",a,9.1,w,2.7,SL,"schiefer",.45],["X",m,11.72,w,.12,.2,"#5b5e61","metall"]]
for x in(2.75,6.1,20.3,23.3): q+=gauze(x,9.4,.85,1.2,.5,"#efe6d0",SL,"sprossen" if 0 else "kreuz")
# Mittelgiebel
q+=[["X",13.0,9.05,8.9,3.1,.12,C_,"putz"],["X",13.0,9.05,8.9,.05,.13,C_,"putz"]]+block(8.55,17.45,11.7,12.15,3.0,C_)
for x in(11.35,15.05): q+=fenO(x,9.25,1.0,1.7,"kreuz",.17,.1,FA,ab=.12)+[["X",x,11.12,.7,.1,.13,FA,"stein",.12]]+[r[:-0 or None]+([.12] if len(r)==8 else []) for r in lam(x,9.25,1.34,1.7)]
for x in(8.85,17.15): q+=[["X",x,9.2,.6,2.8,.17,"#dcc79c","stein"]]+[["X",x,9.2+.48*k,.61,.04,.175,FU,"stein"] for k in range(1,6)]
q+=[["X",13.0,12.0,9.1,.12,.3,"#d9c293","stein",-.3],["X",13.0,12.12,9.3,.1,.42,"#c9b48c","stein",-.3],["Y",13.0,12.2,[[-4.6,0],[4.6,0],[0,1.75]],.14,C_,"putz",-3.0],["Y",13.0,12.2,[[-4.85,0],[-4.45,0],[0,1.62],[4.45,0],[4.85,0],[0,1.9]],.45,"#8a8c8e","metall",-3.0]]
q+=[["Y",13.0,12.45,[[-.45,0],[.45,0],[.42,.2],[.3,.38],[.12,.47],[-.12,.47],[-.3,.38],[-.42,.2]],.19,FA,"stein",.14],["Y",13.0,12.5,[[-.33,0],[.33,0],[.3,.16],[.2,.28],[.08,.34],[-.08,.34],[-.2,.28],[-.3,.16]],.21,"#6d655c","metall",.14],["X",13.0,12.4,1.05,.07,.24,FA,"stein",.14]]
# Erdgeschoss: gelbe Bossenpfeiler, Band, Laeden
q+=[["X",L/2,3.55,L,.72,.08,"#cbb188","putz"],["X",L/2,4.27,L,.06,.12,"#bda478","stein"],["X",L/2,0,L,3.55,.0,FG,"stein"]]
pf=[(.65,1.2),(4.0,1.0),(7.8,1.35),(11.35,1.4),(16.1,3.0),(20.3,1.6),(22.1,1.1) ,(25.5,1.0)]
pf=[(.65,1.25),(3.95,1.0),(7.75,1.35),(11.4,1.4),(15.3,1.5),(18.5,1.35),(22.1,1.15),(25.45,1.05)]
for x,b in pf: q+=quad(x,0,3.35,b,.16,FG,FU,8)+[["X",x,3.35,b+.08,.1,.2,FG,"stein"],["X",x,3.45,b+.18,.1,.26,"#dcc48f","stein"]]
G="#2b2826"
for (a,ba),(b,bb) in zip(pf,pf[1:]):
    u,w=a+ba/2,b-bb/2
    if u<9.5: q+=scha(u+.05,w-.05,.15,3.45,G,k=2.8)+[["X",(u+w)/2,.2,w-u-.25,2.55,.045,"#e8ebee","metall",.01],["T",(u+w)/2,1.75,min(w-u-.4,1.9),.28,"HIGHSCORE",None,"#2a5fae"],["T",(u+w)/2,1.35,min(w-u-.5,1.7),.11,"NEW STORE COMING SOON",None,"#6f7276"],["X",(u+w)/2,2.05,.6,.35,.05,"#b9bfc6","metall",.01]]
    elif u<13: q+=[["X",(u+w)/2,0,w-u,3.45,.02,"#c9b587","stein"],["X",(u+w)/2,0,w-u-.5,3.1,.03,"#4c463c","metall"],["X",(u+w)/2,0,w-u-.7,2.9,.035,"#80735a","stein"],["X",(u+w)/2-.4,1.7,.7,.45,.05,"#e4e2da","metall"]]
    else: q+=scha(u+.05,w-.05,.12,3.45,G,t=[(u+w)/2],k=2.75)+[["X",u+(w-u)*r,.3+.4*k,(w-u)*.3,.03,.045,"#8f7a4a","metall",.01] for r in(.27,.73) for k in range(5)]
q+=[["T",17.0,3.92,4.0,.42,"JUWELIER GRACE",None,"#33302c"],["T",23.4,3.92,3.9,.42,"PFANDLEIHHAUS",None,"#33302c"]]+[["T",23.75,2.95+d,1.7,.17,t,None,"#cfc6b2"] for d,t in((.1,"SCHEIDEANSTALT"),(-.35,"GOLDSCHMIEDE"))]
q+=[["X",x,2.55,.04,.95,.75,"#2b2826","metall",.1] for x in(16.3,22.9)]+[["X",25.9,5.0,.1,3.6,.16,"#6f7476","metall"]]
def rueck(L,xs):
    o=ges(0,L,5.68,[(.1,.1),(.12,.2)],"#c9b48c")+ges(0,L,8.55,[(.16,.1),(.14,.2),(.12,.34)],"#d9c293")+[["X",L/2,8.97,L,.13,.5,"#4d4f52","metall"],["N",0,9.1,L,2.7,SL,"schiefer",.45],["X",L/2,0,L,.8,.06,"#c2ab7a","stein"]]
    for x in xs: o+=fe(x,5.95,1.0,1.95,"sprossen","kein",True)+rahL(x,5.95,1.0,1.95)+lam(x,5.95,1.36,1.95)+fe(x,1.5,1.0,1.7,"sprossen","kein",True)+rahL(x,1.5,1.0,1.7)+[["X",x,1.4,1.4,.1,.16,FA,"stein"],["B",x,1.5,.98,"gitter"]]
    return o
haus(264219411,"Luisenstraße 1a",C_,SL,"schiefer",1,1,{0:q,2:rueck(11.0,[2.2,5.5,8.8]),3:rueck(2.1,[]),4:rueck(2.2,[1.1]),5:rueck(11.5,[2.3,5.75,9.2])},st=FA,fr="#f3efe2",li=LA,h0=5.7,h=3.4,n=2,ax=6,so=None)
if __name__=="__main__": schreib()
