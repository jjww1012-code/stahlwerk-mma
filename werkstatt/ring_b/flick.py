# erzeugt haus_b.py (nur Vorschau-Zusaetze) aus haus.py; ist haus.py unvollstaendig, aus haus_ganz.py
SP="/PROJEKT/werkstatt"; s=open(SP+"/haus.py").read()
if "def orte(s)" not in s: s=open(SP+"/ring_b/haus_ganz.py").read()
def r(a,b,n=1):
    global s
    assert s.count(a)>=1,a; s=s.replace(a,b)
# --- nur Vorschau: el2-Waende mitzeichnen, groesste Kachel nehmen
r("        wand(o,nn,d,L,ev,Q,v,x0 if v else 0,False,zu*2<=m_,ub)","        wand(o,nn,d,L,ev,Q,v,x0 if v else 0,False,zu*2<=m_,ub)\n        if any(e2['b'][0]*nn[0]+e2['b'][1]*nn[2]>.96 and abs(e2['L']-L)<.6 for e2 in f.get('el2') or []): s.setdefault('_E',[]).append((L,o[1]+ev-Y0,ANS[na:]))")
i0=s.index("            for o in orte(s):\n                k=kachel(*o)\n                if k and k.ok:\n                    r=bau(s,k)"); i1=s.index("            im=Image.new(\"RGB\",(920,480)",i0)
s=s[:i0]+"""            BM=None; s.pop("_E",None); EE=[]
            for o in orte(s):
                k=kachel(*o)
                if k and k.ok:
                    s.pop("_m",None); r=bau(s,k); EE+=s.pop("_E",[])
                    if "_m" in s and (BM is None or s["_m"]["LF"]*s["_m"]["H"]>BM["LF"]*BM["H"]): BM=dict(s["_m"]); best=r
            if BM: s["_m"]=BM
"""+s[i1:]
i0=s.index("            im=Image.new(\"RGB\",(920,480)"); i1=s.index("            else: dr.text((480,200)",i0); blk=s[i0:i1]
blk2=blk.replace("if best and \"_m\" in s:","if 1:").replace("m=s[\"_m\"];","m=dict(s[\"_m\"]); m[\"LF\"],m[\"H\"]=round(L_,1),round(H_,1);").replace("in best[4]:","in A_:").replace("f\"{i} {s['a']} LF","f\"{i} el2 LF")
blk2="".join("    "+l+"\n" for l in blk2.rstrip("\n").split("\n"))
s=s.replace("            os.chdir(cwd); B.append(im)\n","            os.chdir(cwd); B.append(im)\n            for L_,H_,A_ in EE:\n"+blk2+"                B.append(im)\n",1)
s=s.replace("""else "verdeckt (Nachbarhaus)"}')""","""else "verdeckt (Nachbarhaus)"} Boden={boden(*(o+nn*1.2)[[0,2]])-Y0:.1f}..{boden(*(o+d*L+nn*1.2)[[0,2]])-Y0:.1f} oben={o[1]+Q.bounds[3]-Y0:.1f}')""")

r("import gerade; im.paste(gerade.bild(i,460),(0,10))","sys.path.insert(0,SP+'/ring_b'); import ein; im.paste(ein.vorschau(i),(0,10))")
s=s.replace('ANS.insert(0,(x0+(xa+xb)/2,q[2]+q[4]/2,xb-xa,q[4],q[5],"C"))','ANS.insert(sum(v[5]=="C" for v in ANS),(x0+(xa+xb)/2,q[2]+q[4]/2,xb-xa,q[4],q[5],"C"))')
open(SP+"/ring_b/haus_b.py","w").write(s)

# LUPE=x0,x1 : gross zeichnen, ohne Foto
if "LUPE_" not in s:
    s=s.replace('im=Image.new("RGB",(920,480),(150,175,205))','LUPE_=[float(v) for v in os.environ.get("LUPE","").split(",") if v]; im=Image.new("RGB",(1840,900) if LUPE_ else (920,480),(150,175,205))')
    s=s.replace('Y=lambda y:455-y*z;','Y=lambda y:455-y*z;\n                if LUPE_: z=1800/(LUPE_[1]-LUPE_[0]); X=lambda x:20+(x-LUPE_[0])*z; Y=lambda y:900-(y+(LUPE_[2] if len(LUPE_)>2 else 1))*z\n                hx=lambda h:tuple(int(h[1+2*q:3+2*q],16) for q in range(3)); f=s["f"]\n               ',1)
    s=s.replace("import ein; im.paste","import ein; LUPE_ or im.paste").replace('n//2*490)) for n,b in enumerate(B)]','n//2*490)) for n,b in enumerate(B)]; o=B[0] if LUPE_ else o')
    open(SP+"/ring_b/haus_b.py","w").write(s)
