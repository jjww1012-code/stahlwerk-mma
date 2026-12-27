# Zeilen: id|addr|col|roof|rt|st|n|ax|w|k=v;k=v   (rt: z/s/-) ; "X id id" = ausgelassen
import sys,json,os
SP="/PROJEKT/werkstatt"; F=SP+"/orte/fass_aus_f.json"
D=json.load(open(F)) if os.path.exists(F) else []
aus=[]; E={}
for d in D:
    if "ausgelassen" in d: aus=d["ausgelassen"]
    else: E[d["id"]]=d
blatt=sys.argv[1]
for line in sys.stdin.read().split("\n"):
    line=line.strip()
    if not line: continue
    if line.startswith("X "):
        for i in line[2:].split():
            if int(i) not in aus: aus.append(int(i))
        continue
    p=line.split("|"); i=int(p[0])
    f={"n":int(p[6]),"ax":json.loads(p[7]),"w":p[8],"fr":"#f2f0ea","st":"#e4e0d6","h0":3.0,"h":2.8}
    s={"id":i,"a":p[1],"col":p[2],"roof":p[3],"rt":{"z":"ziegel","s":"schiefer","-":None}[p[4]],"st":int(p[5]),"sv":i%8,"shop":None,"why":blatt,"f":f}
    for kv in (p[9].split(";") if len(p)>9 and p[9] else []):
        k,v=kv.split("=",1)
        try: v=json.loads(v)
        except Exception: pass
        if k=="shop": s["shop"]=v
        else: f[k]=v
    E[i]=s
    if i in aus: aus.remove(i)
json.dump(list(E.values())+[{"ausgelassen":aus}],open(F,"w"),ensure_ascii=False,indent=0)
print(len(E),"Haeuser,",len(aus),"ausgelassen")
