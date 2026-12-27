# i_fehlt.py: Waende ohne eigene el2 je Haus der Liste i
import json,subprocess,re
L={x["id"]:x for x in json.load(open("../orte/fass_st_q.json"))}
o=subprocess.run(["../venv/bin/python","g_wand.py"]+[str(i) for i in L],capture_output=True,text=True,env={**__import__("os").environ,"RING":"q"}).stdout; i=0
for z in o.splitlines():
    if z.startswith("=="): i=int(z[2:]); continue
    m=re.search(r"b=\[(\S+),(\S+)\] L=(\S+)",z)
    if m:
        a,b,l=map(float,m.groups())
        if not any(w["b"][0]*a+w["b"][1]*b>.96 and abs(w["L"]-l)<.6 for w in L[i]["f"]["el2"]): print(i,L[i]["a"],z[:110],z[-30:])
