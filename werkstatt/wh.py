import json,os
FN="/PROJEKT/werkstatt/orte/fass_aus_w.json"
D=json.load(open(FN)) if os.path.exists(FN) else {"h":[]}
D=D if isinstance(D,list) else []
IX={e["id"]:n for n,e in enumerate(D)}
AUS="/PROJEKT/werkstatt/wh_aus.json"
A=json.load(open(AUS)) if os.path.exists(AUS) else {}
BLATT=[""]
def H(i,a,col,roof,st,n,ax,w,ws,fr="#f2f0ea",rt="ziegel",shop=None,sv=0,h0=3.0,h=2.8,**f):
    F=dict(st=f.pop("gw",None),fr=fr,h0=h0,h=h,n=n,ax=ax,w=w,ws=ws)
    if F["st"] is None: del F["st"]
    F.update(f)
    e=dict(id=i,a=a,col=col,roof=roof,rt=rt,st=st,sv=sv,shop=shop,why=BLATT[0],f=F)
    if i in IX: D[IX[i]]=e
    else: IX[i]=len(D); D.append(e)
def aus(*ids): A.setdefault(BLATT[0],[]); A[BLATT[0]]=list(ids)
def F(y,w,h,xs,art="zwei",um="kein",*r): return [["F",round(x,2),y,w,h,art,um,*r] for x in xs]
def S():
    json.dump(D,open(FN+".tmp","w"),ensure_ascii=False,separators=(",",":")); os.replace(FN+".tmp",FN); json.dump(A,open(AUS,"w"))
    print(BLATT[0],"gespeichert:",len(D),"Haeuser,",sum(map(len,A.values())),"ausgelassen")
