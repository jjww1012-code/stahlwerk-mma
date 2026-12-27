import json,os
SP="/PROJEKT/werkstatt"; F=SP+"/orte/fass_aus_o.json"
def h(i,a,col,roof="#5a4a44",rt="ziegel",n=1,ax=3,eg=None,st=0,w="zwei",ws=(1.1,1.4),fr="#eeeeea",so="#8f8a82",la=None,tu=None,gau=0,bal=None,h0=3.0,hh=2.8,shop=None,**k):
    f=dict(st=k.pop("trim","#d8d4cc"),fr=fr,so=so,la=la,tu=tu,h0=h0,h=hh,n=n,ax=ax,w=w,ws=list(ws),li=k.pop("li",[]))
    if eg: f["eg"]=eg
    if gau: f["gau"]=gau
    if bal: f["bal"]=bal
    f.update(k)
    return dict(id=i,a=a,col=col,roof=roof,rt=rt,st=st,sv=i%8,shop=shop,why="",f=f)
def save(sheet,L,aus=()):
    D=json.load(open(F)) if os.path.exists(F) else []
    M={d["id"]:d for d in D}
    for s in L: s["why"]="o_%03d"%sheet; M[s["id"]]=s
    json.dump(list(M.values()),open(F,"w"),ensure_ascii=False,indent=0)
    A=SP+"/orte/aus_o_ausgelassen.json"; X=json.load(open(A)) if os.path.exists(A) else []
    X=sorted((set(X)|set(aus))-set(M)); json.dump(X,open(A,"w"))
    print(len(M),"Haeuser,",len(X),"ausgelassen")
