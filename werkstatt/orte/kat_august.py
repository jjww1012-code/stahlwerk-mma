import sys,time; sys.path.insert(0,'/PROJEKT/werkstatt')
from fotos import api
def A(**p):
    for t in range(5):
        try: return api(**p)
        except Exception as e: print("  ..",e); time.sleep(12)
    return {}
if __name__=="__main__":
    for c in sys.argv[1:]:
        r=A(list="categorymembers",cmtitle="Category:"+c,cmlimit=200).get("query",{}).get("categorymembers",[])
        print("##",c,len(r)); print("\n".join(x["title"].replace("File:","").replace("Category:","K:")[:115] for x in r)); time.sleep(6)
