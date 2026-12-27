import sys,json,urllib.request,urllib.parse,re,os,time
UA={"User-Agent":"game-reference-viewer/1.0"}
def api(**p):
    p["format"]="json"; return json.load(urllib.request.urlopen(urllib.request.Request("https://commons.wikimedia.org/w/api.php?"+urllib.parse.urlencode(p),headers=UA),timeout=30))
S={"fest":"Festspielhaus Baden-Baden exterior","august":"Augustaplatz Baden-Baden Brunnen","leo":"Leopoldsplatz Baden-Baden","merkur":"Merkur Baden-Baden Turm","kurhaus":"Kurhaus Baden-Baden","trink":"Trinkhalle Baden-Baden","stift":"Stiftskirche Baden-Baden","tunnel":"Michaelstunnel Baden-Baden","bahn":"Merkurbergbahn","kong":"Kongresshaus Baden-Baden Augustaplatz"}
for k,s in S.items():
    r=api(action="query",generator="search",gsrsearch=s+" filetype:bitmap",gsrnamespace=6,gsrlimit=12,prop="imageinfo",iiprop="url",iiurlwidth=640)
    P=sorted(r.get("query",{}).get("pages",{}).values(),key=lambda p:p["index"])
    for i,p in enumerate(P):
        print(k,i,p["title"])
        try: open(f"raw/ref/{k}_{i}.jpg","wb").write(urllib.request.urlopen(urllib.request.Request(p["imageinfo"][0]["thumburl"],headers=UA),timeout=30).read())
        except Exception as e: print("  ",e)
        time.sleep(.15)
from PIL import Image,ImageDraw
for k in S:
    W=Image.new("RGB",(1600,1200))
    for i in range(12):
        f=f"raw/ref/{k}_{i}.jpg"
        if os.path.exists(f):
            try: im=Image.open(f).convert("RGB")
            except Exception: continue
            im.thumbnail((396,396)); W.paste(im,((i%4)*400,(i//4)*400)); ImageDraw.Draw(W).text(((i%4)*400+5,(i//4)*400+5),str(i),fill="red")
    W.save(f"raw/ref/sheet_{k}.jpg",quality=80)
