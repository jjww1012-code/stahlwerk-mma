import sys,time
from fotos import api
for c in sys.argv[1:]:
    try: r=api(list="categorymembers",cmtitle="Category:"+c,cmlimit=60).get("query",{}).get("categorymembers",[])
    except Exception as e: print("##",c,"FEHLER",e); time.sleep(5); continue
    print("##",c,len(r)); print("  "+" | ".join(x["title"].replace("File:","").replace("Category:","K:")[:60] for x in r)[:1500]); time.sleep(1.5)
