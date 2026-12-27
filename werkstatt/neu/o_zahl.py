import json,os,sys; sys.path.insert(0,os.environ["SP"]+"/neu"); os.environ["RING"]="o"
from basis import *
for x in lies(): print(x["id"],x["a"],zahl(x["f"]["el"]),[zahl(q["el"]) for q in x["f"].get("el2") or []])
