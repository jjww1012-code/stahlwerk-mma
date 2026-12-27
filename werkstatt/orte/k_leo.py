import sys,time,json; sys.path.insert(0,'/PROJEKT/werkstatt')
import fotos
def api(**p):
    for t in range(6):
        try: return fotos.api(**p)
        except Exception as e: print('  ..',e,flush=True); time.sleep(12)
    return {}
if __name__=='__main__':
    for c in sys.argv[1:]:
        r=api(list="categorymembers",cmtitle="Category:"+c,cmlimit=200).get("query",{}).get("categorymembers",[])
        print("##",c,len(r),flush=True)
        for x in r: print("  ",x["title"].replace("File:","").replace("Category:","K:"))
        time.sleep(2)
