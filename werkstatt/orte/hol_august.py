import sys,time,re,os,urllib.request; sys.path.insert(0,'/PROJEKT/werkstatt/orte')
from kat_august import A
from fotos import UA
D='/PROJEKT/werkstatt/orte/foto_august/'; Q='/PROJEKT/werkstatt/orte/quellen_august.txt'
T=[l.strip() for l in open(sys.argv[1]) if l.strip()]
have=open(Q).read() if os.path.exists(Q) else ""
T=[t for t in T if t not in have]
r=A(titles="|".join("File:"+t for t in T),prop="imageinfo",iiprop="url|extmetadata",iiurlwidth=960)
P={p['title'][5:]:p for p in r['query']['pages'].values()}
for t in T:
    p=P.get(t)
    if not p or 'imageinfo' not in p: print("FEHLT",t); continue
    i=p['imageinfo'][0]; m=i['extmetadata']; au=re.sub('<[^>]+>','',m.get('Artist',{}).get('value','?')).strip(); li=m.get('LicenseShortName',{}).get('value','?')
    n=len([f for f in os.listdir(D) if f.endswith('.jpg')]); 
    if n>=30: print("30 erreicht"); break
    fn=f"{n+1:02d}.jpg"
    for k in range(5):
        try: b=urllib.request.urlopen(urllib.request.Request(i.get('thumburl') or i['url'],headers=UA),timeout=60).read(); break
        except Exception as e: print(e); time.sleep(12)
    else: print("nix",t); continue
    open(D+fn,'wb').write(b); open(Q,'a').write(f"{fn} | {t} | {au} | {li}\n"); print(fn,t,li,len(b)); time.sleep(1.6)
