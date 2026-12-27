import sys,time; sys.path.insert(0,"/PROJEKT/werkstatt")
from fotos import api
def cat(c):
    for t in range(6):
        try: return api(list="categorymembers",cmtitle="Category:"+c,cmlimit=200).get("query",{}).get("categorymembers",[])
        except Exception as e: print("  ..",c,e); time.sleep(12)
    return []
for c in sys.argv[1:]:
    r=cat(c); print("##",c,len(r))
    for x in r: print("  ",x["title"])
    time.sleep(2)
