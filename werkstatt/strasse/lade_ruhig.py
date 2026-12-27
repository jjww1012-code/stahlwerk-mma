import json,os,subprocess,time,sys,concurrent.futures as cf
A=json.load(open("alle.json")); Z=json.load(open("zuord.json")); I=list(dict.fromkeys([u[0][1] for u in Z.values()]+[q[1] for u in Z.values() for q in u])); fe=[]
def g(i):
    f=f"sd/{i}.jpg"
    if os.path.exists(f) and os.path.getsize(f)>5000: return 1
    for t in range(6):
        r=subprocess.run(["curl","-sSfL","-m","40","-A","curl","-o",f+".tmp",A[i]["a"].get("sd") or A[i]["a"]["hd"]],capture_output=True,text=True)
        if r.returncode==0: os.rename(f+".tmp",f); time.sleep(.3); return 1
        fe.append(r.stderr.strip()[-60:]); time.sleep(4*(t+1))
    return 0
with cf.ThreadPoolExecutor(2) as ex: print(sum(ex.map(g,I)),"von",len(I),fe[-3:])
