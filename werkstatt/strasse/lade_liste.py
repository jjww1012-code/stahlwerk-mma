# laedt die Fotos fuer Listen: lade_liste.py h i  (2 gleichzeitig, mit Pausen)
import json,os,subprocess,time,sys,concurrent.futures as cf
os.chdir(os.path.dirname(os.path.abspath(__file__))); A=json.load(open("weit.json")); Z=json.load(open("zuord_weit.json")); I=[]
for n in sys.argv[1:]:
    for i in json.load(open(f"liste_{n}.json")): I+=[q[1] for q in Z[str(i)]]
I=list(dict.fromkeys(I)); fe=[]
def g(i):
    f=f"sd/{i}.jpg"
    if os.path.exists(f) and os.path.getsize(f)>5000: return 1
    for t in range(6):
        r=subprocess.run(["curl","-sSfL","-m","40","-A","curl","-o",f+".tmp",A[i]["a"].get("sd") or A[i]["a"]["hd"]],capture_output=True,text=True)
        if r.returncode==0: os.rename(f+".tmp",f); time.sleep(.3); return 1
        fe.append(r.stderr.strip()[-60:]); time.sleep(4*(t+1))
    return 0
with cf.ThreadPoolExecutor(2) as ex: print(sum(ex.map(g,I)),"von",len(I),fe[-3:])
