from t_h import *
S_=lambda x,y,b,hh: [["S",x,y,b,hh]]
def gel(x,y,b,h,c,d=1.0,k=None,v=.05,q=(0.1,)):   # Stabgelaender vor Balkon
    n=k or int(b/.32); return [X(x,y+h,b,.06,.07,c,"metall",d),X(x,y+.08,b,.05,.05,c,"metall",d),X([round(x-b/2+.04+(b-.08)*j/n,2) for j in range(n+1)],y+.08,.03,h-.06,.03,c,"metall",d+.01)]
def rillen(x,y,b,h,n,c,v=.08): return [X(x,round(y+h*k/n,2),b,.03,v,c,"metall") for k in range(1,n)]
def kgl(x,y,b,hh,z=.6,um="#c9c4ba"): return [glas(x,y,b,hh,.05,um,1,False)]
def hoch(el,dy): return [[*e[:2],round(e[2]+dy,3),*e[3:]] for e in flach(el)]   # alles um dy verschieben
def mitte(el,g=1.3,a=4.2):   # Teile nahe x=0 an Bezugspunkt a haengen, damit ein schmaler Wandrest in der Nachbarkachel sie nicht uebernimmt
    r=[]
    for e in flach(el):
        if e[0]=="Y" and e[1]<g: r.append(["Y",a,e[2],[[round(p+e[1]-a,3),q] for p,q in e[3]],*e[4:]])
        elif e[0]=="X" and isinstance(e[1],(int,float)) and e[1]<g and not isinstance(e[-1],dict): x,y,w,h=e[1:5]; r.append(["Y",a,y,[[round(x-w/2-a,3),0],[round(x+w/2-a,3),0],[round(x+w/2-a,3),h],[round(x-w/2-a,3),h]],e[5],e[6],e[7],*e[8:]])
        else: r.append(e)
    return r
