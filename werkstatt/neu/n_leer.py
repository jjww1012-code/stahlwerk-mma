# n_leer.py RING : leere el2 fuer kurze Waende (<3.3 m) ohne eigene Beschreibung ergaenzen, Rest melden
import json,subprocess,re,sys,os
R=sys.argv[1]; F=f"../orte/fass_st_{R}.json"; D=json.load(open(F)); L={x["id"]:x for x in D}
o=subprocess.run(["../venv/bin/python","g_wand.py"]+[str(i) for i in L],capture_output=True,text=True,env={**os.environ,"RING":R}).stdout; i=0
for z in o.splitlines():
    if z.startswith("=="): i=int(z[2:]); continue
    m=re.search(r"b=\[(\S+),(\S+)\] L=(\S+)",z)
    if m:
        a,b,l=map(float,m.groups()); f=L[i]["f"]; E=f.setdefault("el2",[])
        if not any(w["b"][0]*a+w["b"][1]*b>.96 and abs(w["L"]-l)<.6 for w in E):
            if "FRONT" in z: print("FRONT",i,z[40:75]); continue
            if l<4.2: E.append({"b":[a,b],"L":l,"el":[]})
            else: print("fehlt",i,L[i]["a"],z[30:80])
json.dump(D,open(F,"w"),ensure_ascii=False)
