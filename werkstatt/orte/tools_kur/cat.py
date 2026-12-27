import sys,time,json,os,urllib.request,urllib.parse,urllib.error
UA={"User-Agent":"photo-reference-lookup/1.0"}
F="/PROJEKT/werkstatt/orte/tools_kur/cats.json"
C=json.load(open(F)) if os.path.exists(F) else {}
def api(**p):
    p.update(format="json",action="query")
    for t in range(6):
        try: return json.load(urllib.request.urlopen(urllib.request.Request("https://commons.wikimedia.org/w/api.php?"+urllib.parse.urlencode(p),headers=UA),timeout=30))
        except urllib.error.HTTPError as e:
            if e.code==429: time.sleep(11); continue
            raise
    raise SystemExit("429 dauerhaft")
def cat(c):
    if c in C: return C[c]
    r=api(list="categorymembers",cmtitle="Category:"+c,cmlimit=500).get("query",{}).get("categorymembers",[])
    C[c]=[x["title"] for x in r]; json.dump(C,open(F,"w"),ensure_ascii=False); time.sleep(1.6); return C[c]
if __name__=="__main__":
    for c in sys.argv[1:]:
        r=cat(c); print("##",c,len(r)); print("  "+" | ".join(x.replace("File:","").replace("Category:","K:") for x in r)[:5000])
