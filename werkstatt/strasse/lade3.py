import json,os,subprocess,time,math,concurrent.futures as cf
A=json.load(open("weit.json")); Z=json.load(open("zuord_weit.json")); H={h["id"]:h for h in json.load(open("../orte/haeuser_weit.json"))}
def ring(h):   # Lichtental, Weststadt/Oos, Weg zum Flughafen
    x,z=h["c"]
    if math.hypot(x-131,z+122)<1200: return 0
    if 600<x<3000 and 600<z<4200: return 1
    if -5200<x<-200 and -5000<z<-400: return 2
    if -12500<x<-5200 and -5000<z<-1000: return 3
    return 9
o=sorted((k for k in Z if ring(H[int(k)])<9),key=lambda k:(ring(H[int(k)]),math.hypot(H[int(k)]["c"][0]-131,H[int(k)]["c"][1]+122))); import collections; print(collections.Counter(ring(H[int(k)]) for k in o),flush=True); I=list(dict.fromkeys(Z[k][0][1] for k in o)); print(len(I),"Fotos",flush=True)
def g(i):
    f=f"sd/{i}.jpg"
    if os.path.exists(f): return 1
    for t in range(4):
        r=subprocess.run(["curl","-sSfL","-m","40","-A","curl","-o",f+".tmp",A[i]["a"].get("sd") or A[i]["a"]["hd"]],capture_output=True,text=True)
        if r.returncode==0: os.rename(f+".tmp",f); time.sleep(.2); return 1
        time.sleep(3*(t+1))
    return 0
with cf.ThreadPoolExecutor(2) as ex: print(sum(ex.map(g,I)),"von",len(I))
