import sys,time,re,os,subprocess; sys.path.insert(0,"/PROJEKT/werkstatt")
from fotos import api
import urllib.request
D="/PROJEKT/werkstatt/orte/"
F=[l.strip() for l in open(D+"l_bahn.txt") if l.strip()]
def tr(f,*a,**k):
    for t in range(8):
        try: return f(*a,**k)
        except Exception as e: print("  ..",str(e)[:80],flush=True); time.sleep(12)
r=tr(api,titles="|".join("File:"+f for f in F),prop="imageinfo",iiprop="url|extmetadata",iiurlwidth=960)
P={p["title"][5:]:p for p in r["query"]["pages"].values()}
q=open(D+"quellen_bahn.txt","a")
for i,f in enumerate(F):
    p=P.get(f)
    if not p or "imageinfo" not in p: print("fehlt",f); continue
    ii=p["imageinfo"][0]; m=ii["extmetadata"]; g=lambda k: re.sub("<[^>]+>","",m.get(k,{}).get("value","")).strip().replace("\n"," ")
    o=D+"foto_bahn/"+re.sub(r"[^A-Za-z0-9]+","_",f.rsplit(".",1)[0])[-50:]+".jpg"
    if not os.path.exists(o):
        d=tr(lambda: urllib.request.urlopen(urllib.request.Request(ii.get("thumburl",ii["url"]),headers={"User-Agent":"photo-reference-lookup/1.0"}),timeout=40).read())
        if not d: continue
        open(o,"wb").write(d); time.sleep(1.6)
    q.write(f"{f} | {g('Artist')} | {g('LicenseShortName')}\n"); print(i,o.split("/")[-1],g('LicenseShortName'),g('DateTimeOriginal')[:20],flush=True)
