import json,os,subprocess,concurrent.futures as cf
A=json.load(open("alle.json")); Z=json.load(open("zuord.json")); I=sorted({q[1] for u in Z.values() for q in u})
def g(i):
    f=f"sd/{i}.jpg"
    if os.path.exists(f) and os.path.getsize(f)>5000: return 1
    subprocess.run(["curl","-sSfL","-m","40","-A","curl","-o",f,A[i]["a"].get("sd") or A[i]["a"]["hd"]],capture_output=True); return int(os.path.exists(f))
with cf.ThreadPoolExecutor(6) as ex: print(sum(ex.map(g,I)),"von",len(I))
