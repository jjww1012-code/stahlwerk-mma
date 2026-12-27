import json,os,sys
SP="/PROJEKT/werkstatt/"; Z=SP+"orte/fass_st_d.json"
def speichern(*hs):
    d=json.load(open(Z)) if os.path.exists(Z) else []
    for h in hs: d=[x for x in d if x["id"]!=h["id"]]+[h]
    json.dump(d,open(Z,"w"),ensure_ascii=False,indent=0); print("gespeichert",len(d),[(h["id"],h["a"],len(h["f"]["el"])) for h in hs])
def bossen(x,y0,y1,b,vor,col,h=.42,mat="stein",fu=.05):   # Pfeiler aus einzelnen Quadern
    n=max(1,round((y1-y0)/h)); s=(y1-y0)/n; return [["X",x,round(y0+k*s+fu/2,2),b,round(s-fu,2),vor,col,mat] for k in range(n)]
def fugen(segs,y0,y1,st,col,vor=.012,h=.035):   # waagrechte Putzfugen in den Wandstuecken zwischen den Fenstern
    r=[]; y=y0
    while y<=y1+1e-6: r+=[["X",round((a+b)/2,2),round(y,2),round(b-a,2),h,vor,col,"putz"] for a,b in segs]; y+=st
    return r
def bank(x,y,b,col,kon=True,vor=.16):   # Fensterbank mit zwei kleinen Konsolen
    r=[["X",x,round(y-.16,2),round(b+.4,2),.16,vor,col,"stein"]]
    if kon: r+=[["K",round(x-b/2+.05,2),round(y-.16,2),.14,.26,vor*.8,col],["K",round(x+b/2-.05,2),round(y-.16,2),.14,.26,vor*.8,col]]
    return r
import math
def bogenplatte(x,y,hb,H,r,hs,vor,col,mat="putz",ab=0,n=14):   # Wandplatte mit Bogenoeffnung unten (Umriss ∩), x Mitte, y unten
    p=[[-hb,0],[-hb,H],[hb,H],[hb,0],[r,0],[r,hs]]+[[round(r*math.cos(math.pi*k/n),3),round(hs+r*math.sin(math.pi*k/n),3)] for k in range(1,n)]+[[-r,hs],[-r,0]]
    return ["Y",x,y,p[::-1],vor,col,mat,ab]
def bogenband(x,y,r0,r1,vor,col,ab=0,mat="stein",n=14,a0=0,a1=180):   # Archivolte
    g=lambda k:math.radians(a0+(a1-a0)*k/n)
    return ["Y",x,y,[[round(r1*math.cos(g(k)),3),round(r1*math.sin(g(k)),3)] for k in range(n+1)]+[[round(r0*math.cos(g(k)),3),round(r0*math.sin(g(k)),3)] for k in range(n,-1,-1)],vor,col,mat,ab]
def rund(x,y,r,vor,col,ab=0,mat="stein",n=12): return ["Y",x,y,[[round(r*math.cos(2*math.pi*k/n),3),round(r*math.sin(2*math.pi*k/n),3)] for k in range(n)],vor,col,mat,ab]
def dicht(el):   # gleiche Teile mit gleichem Abstand zu {"n","dx"} zusammenfassen (verlustfrei, Reihenfolge je Art bleibt)
    fest=[q for q in el if isinstance(q[-1],dict)]; G={}; ord_=[]
    for q in el:
        if isinstance(q[-1],dict): ord_.append(q); continue
        k=json.dumps([q[0]]+q[2:]); 
        if k not in G: G[k]=[]; ord_.append(k)
        G[k].append(round(q[1],3))
    out=[]
    for o in ord_:
        if isinstance(o,list): out.append(o); continue
        xs=sorted(set(G[o])); t=json.loads(o)
        while xs:
            best=[xs[0]]
            for b in xs[1:]:
                d=b-xs[0]; r=[xs[0]]
                while any(abs(z-(r[-1]+d))<.012 for z in xs): r.append(min(xs,key=lambda z:abs(z-(r[-1]+d))))
                if len(r)>len(best): best=r
            xs=[z for z in xs if z not in best]; q=[t[0],best[0]]+t[1:]
            if len(best)>1: q.append({"n":len(best),"dx":round((best[-1]-best[0])/(len(best)-1),4)})
            out.append(q)
    return out
_sp=speichern
def speichern(*hs):
    for h in hs:
        h["f"]["el"]=dicht(h["f"]["el"])
        for w in h["f"].get("el2") or []: w["el"]=dicht(w["el"])
    _sp(*hs)
