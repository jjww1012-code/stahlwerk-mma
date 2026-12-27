import json,os,subprocess,time,math,concurrent.futures as cf
A=json.load(open("alle.json")); Z=json.load(open("zuord.json")); H={h["id"]:h for h in json.load(open("../orte/haeuser.json"))}
o=sorted(Z,key=lambda k:math.hypot(H[int(k)]["c"][0]-131,H[int(k)]["c"][1]+122)); I=[]
for k in o:
    for q in Z[k]:
        if q[1] not in I: I.append(q[1])
def g(i):
    f=f"sd/{i}.jpg"
    if os.path.exists(f): return 1
    for t in range(4):
        r=subprocess.run(["curl","-sSfL","-m","40","-A","curl","-o",f+".tmp",A[i]["a"]["sd"]],capture_output=True,text=True)
        if r.returncode==0: os.rename(f+".tmp",f); time.sleep(.25); return 1
        time.sleep(3*(t+1))
    print("fehlt",i,r.stderr.strip()[:90],flush=True); return 0
with cf.ThreadPoolExecutor(2) as ex: print(sum(ex.map(g,I)),"von",len(I))
