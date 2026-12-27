import json,sys,time,os,urllib.request,urllib.parse
UA={"User-Agent":"photo-reference-lookup/1.0"}
def api(**p):
    p.update(format="json",action="query")
    for t in range(4):
        r=json.load(urllib.request.urlopen(urllib.request.Request("https://commons.wikimedia.org/w/api.php?"+urllib.parse.urlencode(p),headers=UA),timeout=30))
        if "error" not in r: return r
        print("  api:",str(r["error"])[:160]); time.sleep(4)
    return {}
if __name__=="__main__":
    for c in sys.argv[1:]:
        r=api(list="search",srsearch=c+" filetype:bitmap",srnamespace=6,srlimit=14).get("query",{})
        print("##",c,r.get("searchinfo",{}).get("totalhits")); print("   "+" | ".join(x["title"][5:75] for x in r.get("search",[]))); time.sleep(.6)
