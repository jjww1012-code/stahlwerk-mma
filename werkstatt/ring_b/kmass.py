# Masse der Front mit kante: kmass.py -> kmass.json ; auch als Modul
import sys,os,json
SP="/PROJEKT/werkstatt"
os.chdir("/PROJEKT/werkstatt/sandkasten")
_s=open(SP+"/haus.py").read().split('if __name__=="__main__":'); _s[0]=_s[0].replace("    x0=0; fr_=[id(w) for w in front]","    s['_front']=[(w[0].copy(),w[1].copy(),w[2].copy(),w[3],w[4],w[6]) for w in front]; s['_Y0']=Y0\n    x0=0; fr_=[id(w) for w in front]")
assert "_front" in _s[0]
exec(_s[0]); exec("if 1:"+_s[1].split('    if sys.argv[1]=="--mass":')[0])
def mass(i,kante=None,**fx):
    s=dict(id=i,a="",col="#ffffff",f=dict(fx,**({"kante":kante} if kante else {}))); best=None
    for o in orte(s):
        k=kachel(*o)
        if k and k.ok:
            s.pop("_m",None); s.pop("_front",None)
            try: bau(s,k)
            except Exception as e: print(i,repr(e)[:100]); continue
            if "_m" in s and (best is None or s["_m"]["LF"]*s["_m"]["H"]>best[0]):
                m=dict(s["_m"]); Y0=s["_Y0"]; pr=[]; x=0
                for w in s["_front"]:
                    o_,nn,d,L,ev,Q=w; g=[round(float(boden(*(o_+d*L*t+nn*1.2)[[0,2]])-Y0),1) for t in (.02,.5,.98)]; pr.append([round(x,1),round(float(x+L),1),[round(float(nn[0]),2),round(float(nn[2]),2)],round(float(o_[1]+ev-Y0),1),round(float(o_[1]+Q.bounds[3]-Y0),1),round(float(o_[1]+Q.bounds[1]-Y0),1),g]); x+=L
                best=(m["LF"]*m["H"],m,pr)
    return best and dict(m=best[1],pr=best[2])
if __name__=="__main__":
    K=json.load(open(SP+"/ring_b/kauto.json")); R={}
    M2=json.load(open(SP+"/strasse/mass2.json"))
    for i,v in K.items():
        r=mass(int(i),v["k"]); R[i]=r
        if r: print(i,H[int(i)]["a"],"alt",M2[i]["LF"],M2[i]["H"],"neu",r["m"]["LF"],r["m"]["H"],"|",round(sum(e[0] for e in v["e"]),1),[p[:4]+p[6:] for p in r["pr"]])
        else: print(i,"nichts")
    json.dump(R,open(SP+"/ring_b/kmass.json","w"))
