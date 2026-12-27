from bau import *
WA="#eef0f2"; SC="#c3c9d2"; GE="#46525f"; GL="#a8c3c4"; WS="#f7f7f5"; RO="#dfe2e3"; DK="#2a3038"; ZI="#8a939c"
def haus(id,a,kante,S,H,F0,why,bogen=None):
    # S: Loggia, (gewoelbte) Wand, Eckloggia, Eckstueck, Loggia Seite, Ruecksprung, Seitenwand; bogen=(Anker x, Beginn, Breite, Vorsprung)
    e=[]; A=e.append; X=lambda *q:A(["X",*q]); L=S[-1][1]; fh=2.85; F=[round(F0+k*fh,2) for k in range(4)]; T=F[3]
    def V(x,y,b,h,v,c,m,ab=0):   # Teil auf der gewoelbten Wand
        if bogen: g=x-bogen[0]; A(["Y",bogen[0],y,[[round(g-b/2,3),0],[round(g+b/2,3),0],[round(g+b/2,3),h],[round(g-b/2,3),h]],v,c,m,round(bogen[3]+ab,3)])
        else: X(x,y,b,h,v,c,m,ab)
    def rail(c,b,y,h,v,Z=X,hell=0,ax=None):
        Z(c,y,b,h,.02,GL,"metall",v); Z(c,y+h,b+.08,.06,.07,WS if hell else GE,"metall",v-.03); Z(c,y-.05,b+.06,.07,.05,GE,"metall",v)
        n=max(1,round(b/1.1)); d=b/n
        if Z is X: A(["X",c-b/2,y,.045,h,.05,GE,"metall",v,{"n":n+1,"dx":round(d,3)}])
        else: [Z(c+s*b/2,y,.045,h,.05,GE,"metall",v) for s in(-1,1)]
        for s in(-1,1):
            p=[[-d/2*s,.06],[-d/2*s,.0],[d/2*s,h-.06],[d/2*s,h]]; q=["Y",round(c-b/2+d/2,3),y,p,.03,GE,"metall",v+.02]
            if Z is not X and bogen: g=c-bogen[0]; q=["Y",bogen[0],y,[[round(g+u*b/d,3),w] for u,w in p],.03,GE,"metall",round(v+.02+bogen[3],3)]
            A(q+[{"n":n,"dx":round(d,3)}] if n>1 and Z is X else q)
    def loggia(u,v,n,hell=0):
        c=(u+v)/2; b=v-u; f=min(1.9,b*.55); fx=c+b*.1
        for k,y in enumerate(F):
            ab=0 if k<3 else -.9
            X(c,y,b-.1,fh-.3 if k<3 else 2.3,.02 if k<3 else .9,SC,"putz",ab)
            if k<3: A(["F",fx,y+.05,f,2.1,"zwei","kein"])
            else: X(fx,y+.05,f,2.1,.03,DK,"metall",.0); X(fx,y+.05,.08,2.1,.05,WS,"holz",.0)
            if k!=1: X(fx,y+1.75,f,.42,.06,RO,"metall")
            X(c,y-.28,b+.04,.28,.32,WA,"putz"); rail(c,b-.3,y+.08,.92,.2,X,hell)
        for i in range(n): X(u+.14+i*(b-.28)/max(1,n-1),F0-.3,.27,T+2.4-F0+.3,.38,WS,"putz")
        X(c,T+2.3,b+.3,.18,1.6,WS,"holz",-1.0); X(c,T+2.48,b+.4,.1,1.75,ZI,"metall",-1.05)
    a0,a1,a2,a3,a4,a5,a6=S
    loggia(*a0,2); loggia(*a2,2); loggia(*a4,3,1); w=a1[1]-a1[0]
    if a3[1]-a3[0]>.3: X((a3[0]+a3[1])/2,F0,a3[1]-a3[0],T-F0,.05,WA,"putz"); [rail((a3[0]+a3[1])/2,a3[1]-a3[0]-.1,y+.08,.92,.1) for y in F]
    # gewoelbte Wand: Erdgeschoss schlichte Fenster, 1. OG franzoesische Fenster, 2. OG geschlossene Rolllaeden
    for f,b in((.2,.75),(.6,1.35)):
        x=a1[0]+w*f
        for k,y in enumerate(F[:3]):
            if k==2:
                for d in((0,) if b<1 else(-.42,.42)): V(x+d,y+.8,.62,1.35,.04,RO,"metall"); V(x+d,y+.74,.72,.07,.1,WS,"stein"); V(x+d,y+2.15,.68,.06,.06,ZI,"metall")
            else:
                h=2.15 if k else 1.45; y0=y+.05 if k else y+.75
                V(x,y0,b+.14,h+.05,.03,WS,"holz")
                for d in((0,) if b<1 else(-b/4,b/4)): V(x+d,y0+.07,(b if b<1 else b/2)-.1,h-.12,.02,DK,"metall",.03)
                V(x,y0+h,b+.14,.17,.06,RO,"metall"); V(x,y0-.08,b+.28,.08,.12,WS,"stein")
                if k: rail(x,b+.16,y0+.02,.95,.1,V)
    V((a1[0]+a1[1])/2,T-.2,w,.14,.3,WS,"holz"); V((a1[0]+a1[1])/2,T-.06,w+.1,.13,.42,ZI,"metall")
    # Seitenwand: Rolllaeden, Fallrohr, Dachterrasse mit Glasbruestung
    c=(a6[0]+a6[1])/2; w=a6[1]-a6[0]; x=a6[0]+w*.3
    for k,y in enumerate(F[:3]): X(x,y+.75,1.5,1.45,.03,RO if k else DK,"metall"); X(x,y+2.2,1.6,.06,.06,ZI,"metall"); X(x,y+.67,1.65,.08,.14,WS,"stein")
    X(x,F0+.75,.08,1.45,.06,WS,"holz"); X(a6[0]+w*.66,.6,.11,T-.8,.14,ZI,"metall"); X(c,T-.14,w,.1,.12,ZI,"metall"); X(c,T-.04,w,.92,.03,GL,"metall",.02); X(c,T+.88,w,.05,.08,ZI,"metall"); X(c,T,w-.4,2.4,.05,WA,"putz",-1.7)
    X(a6[0]+w*.35,T+.1,1.8,2.1,.04,DK,"metall",-1.65); X(a6[0]+w*.35,T+.1,.08,2.1,.06,WS,"holz",-1.65); X(c,T+2.4,w,.14,.7,ZI,"metall",-1.9)
    for u,v in S:
        if v-u>.3 and((u,v)!=a1 or not bogen): X((u+v)/2,0,v-u,F0-.3,.06,"#c9cbc9","putz")
    # verglastes Vordach des Eingangs auf Rundstuetzen
    x=a1[0]+.85; V(x,0,1.3,2.3,.05,WS,"holz"); [V(x+d,.12,.52,2.05,.02,DK,"metall",.05) for d in(-.31,.31)]; V(x,2.45,1.7,.07,2.6,WS,"metall"); [V(x+d,2.52,.06,.5,2.5,WS,"metall") for d in(-.8,.8)]; V(x,3.0,1.7,.05,2.5,GL,"metall"); [V(x+d,0,.18,2.45,.18,WS,"metall",2.3) for d in(-.7,.7)]
    speichern({"id":id,"a":a,"col":WA,"roof":"#7c8087","rt":None,"st":0,"sv":0,"shop":None,"why":why,"f":{"kante":kante,"glatt":False,"eck":[0,0,H,L,0,H],"st":WS,"fr":WS,"so":None,"la":None,"tu":WS,"h0":F0+2.85,"h":2.85,"n":3,"ax":5,"w":"zwei","ws":[1.4,2.1],"li":[],"el":e}})
if __name__=="__main__":
    haus(264018741,"Vincentistraße 13",[[615.7,-318.7],[612.1,-315.9],[611.7,-315.9],[608.2,-313.1],[608.1,-312.5],[606.0,-310.7],[606.7,-309.9],[606.3,-309.6],[608.2,-307.2],[606.7,-306.0],[610.7,-301.1]],
      ((0,4.0),(4.35,8.75),(4.0,5.6),(5.6,6.6),(6.6,9.6),(9.6,11.6),(11.6,17.9)),10.8,2.25,"0d8ab6dd",(3.5,4.35,4.4,.5))
    haus(264018742,"Vincentistraße 15",[[591.7,-296.8],[583.9,-289.1],[586.6,-286.3],[585.2,-284.9],[589.1,-280.9]],
      ((0,4.0),(4.0,8.3),(8.3,11.0),(11.0,11.0),(11.0,14.7),(14.7,16.7),(16.7,22.2)),11.9,3.35,"0a807982")
