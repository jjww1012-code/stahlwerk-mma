import sys,time,json,os,re,subprocess
sys.path.insert(0,'.')
from fotos import api
L=[l.strip() for l in open(sys.argv[1]) if l.strip()]
Q=json.load(open('orte/foto_west/q.json')) if os.path.exists('orte/foto_west/q.json') else {}
todo=[l for l in L if l.split('=')[1] not in Q or not os.path.exists('orte/foto_west/'+l.split('=')[0]+'.jpg')]
for t in range(6):
    try: r=api(prop="imageinfo",iiprop="url|extmetadata",iiurlwidth=960,titles="|".join("File:"+l.split('=')[1] for l in todo)); break
    except Exception as e: print(e); time.sleep(12)
P={p["title"][5:]:p for p in r["query"]["pages"].values()}
nm={n["to"][5:]:n["from"][5:] for n in r["query"].get("normalized",[])}
for l in todo:
    k,f=l.split('=',1); p=next((v for a,v in P.items() if a==f or nm.get(a)==f),None)
    if not p or "imageinfo" not in p: print("FEHLT",f); continue
    i=p["imageinfo"][0]; m=i["extmetadata"]; o='orte/foto_west/%s.jpg'%k
    for t in range(5):
        subprocess.run(["curl","-sSL","-A","photo-reference-lookup/1.0","-o",o,i.get("thumburl",i["url"])]); 
        if open(o,'rb').read(2)==b'\xff\xd8': break
        time.sleep(12)
    else: print("KEIN BILD",k); os.remove(o); continue
    Q[f]=dict(k=k,au=re.sub('<.*?>','',m.get("Artist",{}).get("value","?")).strip()[:70],li=m.get("LicenseShortName",{}).get("value","?"),d=m.get("DateTimeOriginal",{}).get("value","")[:20])
    print("ok",k); json.dump(Q,open('orte/foto_west/q.json','w'),ensure_ascii=False); time.sleep(2)
