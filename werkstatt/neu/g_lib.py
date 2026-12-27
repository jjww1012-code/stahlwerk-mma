import sys,os,math; os.environ["RING"]="g"; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__))); from basis import *
def einzeln(el):   # Wiederholungen aufloesen
    r=[]
    for e in flach(el):
        q=list(e); z=q.pop() if isinstance(q[-1],dict) else {}
        r+=[[q[0],q[1]+j*z.get("dx",0)]+q[2:] for j in range(int(z.get("n",1)))]
    return r
def teil(el,a,b,dy=0):   # Ausschnitt a..b der Front als eigene Wand (x ab a); breite Teile werden geschnitten, der Rest nach Mitte verteilt
    r=[]
    for e in einzeln(el):
        e=list(e); t=e[0]; w={"F":3,"S":3,"X":3,"K":3,"Q":3,"U":3,"D":2,"G":2,"P":2,"B":3,"M":3,"T":3,"C":3,"E":3,"N":3,"L":3}.get(t)
        li=t in "CENL"; B=e[w] if w else .2; x0=e[1] if li else e[1]-B/2; x1=x0+B
        if t in "XCNL" and B>1.9:
            u,v=max(x0,a),min(x1,b)
            if v-u<.05: continue
            e[w]=round(v-u,3); e[1]=round((u if li else (u+v)/2)-a,3)
        else:
            m=(x0+x1)/2
            if not a<=m<b: continue
            e[1]=round(e[1]-a,3)
        if t not in "DGP": e[2]=round(e[2]+dy,3)
        r.append(e)
    return r
