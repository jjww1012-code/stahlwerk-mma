import sys,json,time,urllib.request,urllib.error,re,os
sys.path.insert(0,os.path.dirname(__file__))
from cat import api,UA
D="/PROJEKT/werkstatt/orte/foto_kur/"; Q="/PROJEKT/werkstatt/orte/quellen_kur.txt"
def get(u):
    for t in range(6):
        try: return urllib.request.urlopen(urllib.request.Request(u,headers=UA),timeout=60).read()
        except urllib.error.HTTPError as e:
            if e.code==429: time.sleep(11); continue
            raise
T=[l.strip() for l in open(sys.argv[1]) if l.strip()]; T=[t for t in T if not os.path.exists(D+t.replace("/","_"))]
r=api(prop="imageinfo",titles="|".join("File:"+t for t in T),iiprop="url|extmetadata",iiurlwidth=960,iiextmetadatafilter="Artist|LicenseShortName")
for p in r["query"]["pages"].values():
    n=p["title"][5:]
    if "imageinfo" not in p: print("FEHLT",n); continue
    i=p["imageinfo"][0]; m=i.get("extmetadata",{}); a=re.sub("<[^>]+>","",m.get("Artist",{}).get("value","?")).strip(); l=m.get("LicenseShortName",{}).get("value","?")
    if len(os.listdir(D))>=30: print("VOLL",n); continue
    time.sleep(1.3); b=get(i.get("thumburl",i["url"])); open(D+n,"wb").write(b); open(Q,"a").write(f"{n} | {a} | {l}\n"); print("ok",len(b),n)
