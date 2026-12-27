import sys,time
sys.path.insert(0,'.')
from fotos import api
for c in sys.argv[1:]:
    for t in range(5):
        try: r=api(list="categorymembers",cmtitle="Category:"+c,cmlimit=300).get("query",{}).get("categorymembers",[]); break
        except Exception as e: time.sleep(12); r=None
    if r is None: print("##",c,"FEHLER"); continue
    print("##",c,len(r)); print("  "+" | ".join(x["title"].replace("File:","").replace("Category:","K:")[:75] for x in r)[:6000]); time.sleep(3)
