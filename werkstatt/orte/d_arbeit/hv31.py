from bau import *
e=[]; A=e.append; X=lambda *q:A(["X",*q]); WA="#eef0f1"; WS="#fbfbfa"; DK="#2f3742"; GL="#5d7690"; ZI="#3c4148"; H=9.3; O=5.8; L=5.8+6.3+9.2
def fen(x,y,b,h,t=1):
    X(x,y,b+.16,h+.08,.03,WS,"holz"); d=b/t
    for k in range(t): X(x-b/2+d*(k+.5),y+.08,d-.12,h-.14,.02,GL,"metall",.03); X(x-b/2+d*(k+.5),y+h*.55,d-.12,h*.4,.02,"#8fa9c4","metall",.035)
    X(x,y-.1,b+.36,.09,.16,"#e2e2df","stein"); X(x,y+h+.08,b+.2,.06,.05,"#d9d7d0","putz")
for y in(6.85,3.95,1.05):
    fen(1.6,y,1.3,1.3,2); fen(4.1,y,.9,1.3) if y<6 else None
    fen(O+4.45,y-.05,.72,1.2); fen(O+1.9,y,1.1,1.3,2) if y<6 else None
for x in(O+7.6,O+10.6,O+13.4): fen(x,6.65,2.0,1.45,2)
# weisses Fallrohr und Wandvorlage zwischen den Fensterachsen, dunkles Fallrohr an der Ecke
X(O+6.15,4.4,.1,4.75,.1,WS,"metall"); X(O+.14,0,.12,8.6,.14,ZI,"metall"); A(["Y",O+.14,8.6,[[-.06,0],[.06,0],[.3,.45],[.18,.45]],.3,ZI,"metall"]); X(O+5.85,8.72,.14,.16,.04,ZI,"metall")
X(5.4,0,.8,9.2,.04,WS,"putz")
# Traufe: dunkles Holzgesims mit Kastenrinne
for u,v in((0,O),(O,O+6.3),(O+6.3,L)): X((u+v)/2,H-.28,v-u+(.6 if u==0 else 0),.22,.55,ZI,"holz"); X((u+v)/2,H-.08,v-u+.3,.13,.68,"#2b3036","metall")
# Balkon an der Nordwestecke, weisses Stabgelaender auf betongrauer Platte
B=-.3; X(B,5.35,2.6,.2,2.2,"#b9bdc0","putz",-.9); X(B,6.45,2.6,.06,.06,WS,"metall",1.2); X(B,5.6,2.6,.05,.05,WS,"metall",1.2); A(["X",B-.0,5.55,.04,.95,.04,WS,"metall",1.2]); [X(B+k*.16,5.6,.03,.88,.03,WS,"metall",1.2) for k in range(-7,8) if k]
X(B+1.28,5.55,.05,.95,1.2,WS,"metall")
# Dachgaube mit weisser Markise ueber der Suedseite
x=O+7.4; X(x,H+.35,3.3,1.15,1.5,WS,"putz",-2.6); X(x-.75,H+.45,1.2,.85,.03,GL,"metall",-1.1); X(x+.6,H+.45,1.2,.85,.03,GL,"metall",-1.1); X(x,H+1.3,3.3,.12,.6,WS,"metall",-1.1); X(x,H+1.5,3.6,.12,2.1,"#7a4a3a","ziegel",-2.7)
speichern({"id":279407846,"a":"Vincentistraße 31","col":WA,"roof":"#a35f4c","rt":"ziegel","st":0,"sv":0,"shop":None,"why":"3248e932","f":{"kante":[[622.2,.3],[622.2,6.2],[638.5,6.2]],"glatt":False,"eck":[0,0,H,L,0,H],"st":WS,"fr":WS,"so":None,"la":None,"tu":DK,"h0":3.5,"h":2.9,"n":2,"ax":5,"w":"zwei","ws":[1.1,1.3],"li":[],"el":e}})
