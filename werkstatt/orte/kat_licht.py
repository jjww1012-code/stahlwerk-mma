import sys,time; sys.path.insert(0,'/PROJEKT/werkstatt')
from fotos import api
for c in sys.argv[1:]:
    for t in range(4):
        try: r=api(list="categorymembers",cmtitle="Category:"+c,cmlimit=200).get("query",{}).get("categorymembers",[]); break
        except Exception as e: time.sleep(11); r=[]
    print("##",c,len(r))
    for x in r: print("  "+x["title"].replace("File:","").replace("Category:","K:").replace("Baden-Baden","BB"))
    time.sleep(1.6)
