import sys,time,json,os,re,urllib.request; sys.path.insert(0,'/PROJEKT/werkstatt/orte')
sys.path.insert(0,'/PROJEKT/werkstatt'); from fotos import api
import fotos
D='/PROJEKT/werkstatt/orte/foto_licht/'; Q=D+'../quellen_licht.txt'
T=["File:"+l.strip() for l in open(sys.argv[1]) if l.strip()]
for k in range(0,len(T),25):
    r=api(prop="imageinfo",iiprop="url|extmetadata",iiurlwidth=960,titles="|".join(T[k:k+25])).get("query",{}).get("pages",{})
    for p in r.values():
        if "imageinfo" not in p: print("fehlt",p.get("title")); continue
        i=p["imageinfo"][0]; m=i.get("extmetadata",{}); f=re.sub(r'[^\w.-]','_',p["title"][5:])
        if not os.path.exists(D+f):
            for t in range(6):
                try:
                    b=urllib.request.urlopen(urllib.request.Request(i.get("thumburl") or i["url"],headers=fotos.UA),timeout=30).read(); open(D+f,"wb").write(b); break
                except Exception as e: print("  ..",e,flush=True); time.sleep(12)
            else: continue
            open(Q,"a").write(p["title"][5:]+" | "+re.sub("<[^>]+>","",m.get("Artist",{}).get("value","?")).strip()+" | "+m.get("LicenseShortName",{}).get("value","?")+"\n")
            time.sleep(1.5)
        print(f,flush=True)
