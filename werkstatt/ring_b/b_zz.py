from hilf import *
def splitter(id,b,L,x0=0,Lm=None):
    """Karte hat vor der Frontwand einen flachen Streifen am Trauf: Elemente zusaetzlich auf die volle Wand legen"""
    if id not in ALLE: return
    ALLE[id]["f"]["el2"]=[e for e in ALLE[id]["f"].get("el2",[]) if abs(e["L"]-L)>.6 or e["b"]!=list(b)]
    r=[]
    for q in ALLE[id]["f"]["el"]:
        q=list(q); z=q.pop() if isinstance(q[-1],dict) else {}
        for j in range(int(z.get("n",1))):
            e=[q[0],round(float(q[1])+j*float(z.get("dx",0))-x0,3)]+q[2:]
            if e[0] in "CLN" and (e[1]+e[3]<0 or e[1]>L): continue
            if e[0]=="X" and e[3]>1.5:
                a,c=max(-.35,e[1]-e[3]/2),min(L+.35,e[1]+e[3]/2)
                if c-a<.05: continue
                e[1],e[3]=round((a+c)/2,3),round(c-a,3)
            elif e[0] not in "CLN" and not -.3<e[1]<L+.3: continue
            r.append(e)
    seite2(id,b,Lm or L,r)
splitter(264675132,(-.51,-.86),6.7)
splitter(264674726,(.51,.86),13.0,0,13.55)
splitter(263987936,(-.88,.47),11.1)
