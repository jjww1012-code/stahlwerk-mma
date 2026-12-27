from bau import *
WA="#e0cd97"; ST="#8b7468"; SH="#6f5c53"; WS="#f1efe9"; DK="#2b3037"; PI="#4e3f3b"; TI="#c0503c"; GR="#8d8a86"
e=[]; A=e.append; X=lambda *a:A(["X",*a]); t0,t1=.1,2.75; b=7.4; L=10.9
def fen(x,y,w,h,v=0,roll=0):
    if v:
        X(x,y,w,h,.04,DK,"metall",v); [X(x+s*w/2*.96,y,.09,h,.07,WS,"holz",v) for s in(-1,0,1)]; X(x,y+h*.66,w,.08,.07,WS,"holz",v); X(x,y+h-.05,w,.08,.07,WS,"holz",v)
    else: A(["F",x,y,w,h,"kreuz","kein"])
    [X(x+s*(w/2+.12),y-.02,.2,h+.04,.07,ST,"stein",v) for s in(-1,1)]; X(x,y+h,w+.44,.22,.08,ST,"stein",v); X(x,y-.17,w+.5,.17,.16,ST,"stein",v)
    if roll: X(x,y+h-roll,w-.02,roll,.06,"#d9d3c4","metall",v)
def blind(x,y,w,h):
    X(x,y,w,h,.02,"#d6c38d","putz"); [X(x+s*w/2,y-.06,.09,h+.12,.05,ST,"stein") for s in(-1,1)]; X(x,y+h,w+.09,.09,.05,ST,"stein"); X(x,y-.1,w+.14,.1,.07,ST,"stein")
R=((12.0,1.15,.5),(9.9,1.65,0),(7.05,1.75,0),(4.2,1.75,0),(1.4,1.75,0))
# Treppenturm: hoeher, Doppelfenster, Gurtband, flaches Pyramidendach
m=(t0+t1)/2; w=t1-t0; V=2.0
X(m,0,w,16.7,V,WA,"putz"); X(m,16.7,w+.7,.2,V+.45,"#4f4541","holz"); X(m,16.9,w+.5,.22,V+.3,"#8d4a3d","ziegel"); X(m,17.12,w-.6,.28,V-.4,"#96503f","ziegel")
for y,h in((14.45,1.65),(11.3,1.75),(8.2,1.85),(5.0,1.85),(1.9,1.8)): fen(m-.56,y,.7,h,V); fen(m+.56,y,.7,h,V)
X(m,7.62,w+.06,.13,V+.05,SH,"stein"); X(m,.0,w+.08,.55,V+.05,GR,"stein")
# rechter Fluegel mit rotem Ziegeldach
for n,(y,h,r) in enumerate(R): fen(3.75,y,1.05,h,0,.5 if n==1 else 0)
X((t1+b)/2,13.55,b-t1,.13,.3,"#cbb98a","holz"); X((t1+b)/2,13.68,b-t1,.16,.5,"#5b4a46","metall"); A(["N",t1,13.84,b-t1,1.5,TI,"ziegel",.4])
# Stirnseite: Fallrohr zwischen zwei Achsen
for n,(y,h,r) in enumerate(R):
    fen(10.05,y,.78,h)
    if n in(1,): blind(8.35,y,.7,h)
    else: fen(8.35,y,.72,h)
X(9.2,.2,.12,13.4,.14,PI,"metall"); X((b+L)/2,13.55,L-b,.13,.3,"#cbb98a","holz"); X((b+L)/2,13.68,L-b,.16,.5,"#5b4a46","metall"); A(["N",b,13.84,L-b,1.5,TI,"ziegel",.4])
for u,v in((t1,b),(b,L)): X((u+v)/2,0,v-u,.55,.05,GR,"stein")
# Strassenseiten im Rhythmus des sichtbaren Hoffluegels: Fenster, schmale Achse, Fenster
def wand(l,H):
    global e,A
    alt=e,A; e=[]; A=e.append; n=round(l/7.1) or 1; d=l/n
    for r,(y,h) in enumerate(((1.4,1.75),(4.4,1.75),(7.4,1.75),(10.4,1.65),(13.2,1.25))):
        for i in range(n):
            c=(i+.5)*d; fen(c-2.3,y,.95,h); fen(c+2.3,y,.95,h); blind(c,y,.5,h)
    X(l/2,H-.45,l,.13,.3,"#cbb98a","holz"); X(l/2,H-.32,l,.16,.5,"#5b4a46","metall"); X(l/2,0,l,.55,.05,GR,"stein"); [X(x,.2,.12,H-.7,.14,PI,"metall") for x in(.15,l-.15)]
    q=e; e,A=alt; return q
speichern({"id":279407943,"a":"Lange Straße 52","col":WA,"roof":TI,"rt":"ziegel","st":1,"sv":0,"shop":None,"why":"88b85a49","f":{"kante":[[-27.4,-581.9],[-22.0,-587.2],[-22.9,-590.6]],"eck":[0,0,14.0,L,0,14.0],"st":ST,"fr":WS,"so":None,"la":None,"tu":PI,"h0":3.6,"h":2.8,"n":5,"ax":4,"w":"kreuz","ws":[.95,1.7],"li":[],"el":e,"el2":[{"b":[-.98,.21],"L":21.4,"el":wand(21.4,16.6)},{"b":[.26,.96],"L":12.5,"el":wand(12.5,16.5)}]}})
