import sys,json,urllib.request,urllib.parse,os
from concurrent.futures import ThreadPoolExecutor
from PIL import Image,ImageDraw
UA={"User-Agent":"game-reference-viewer/1.0"}
def api(**p):
    p["format"]="json"; return json.load(urllib.request.urlopen(urllib.request.Request("https://commons.wikimedia.org/w/api.php?"+urllib.parse.urlencode(p),headers=UA),timeout=30))
S={"fest":"Festspielhaus Baden-Baden","august":"Augustaplatz","kurhaus":"Kurhaus Baden-Baden","trink":"Trinkhalle Baden-Baden","tunnel":"Michaelstunnel","turm":"Merkurturm","bahn":"Merkurbergbahn","kong":"Kongresshaus Baden-Baden","air":"Baden Airpark","stiftb":"Stiftskirche Baden-Baden"}
def go(kv):
    k,s=kv
    try:
        r=api(action="query",generator="search",gsrsearch=s+" filetype:bitmap",gsrnamespace=6,gsrlimit=16,prop="imageinfo",iiprop="url",iiurlwidth=500)
        P=sorted(r.get("query",{}).get("pages",{}).values(),key=lambda p:p["index"]); W=Image.new("RGB",(1600,1600)); L=[]
        for i,p in enumerate(P):
            L.append(f"{k} {i} {p['title'][5:]}")
            try:
                f=f"raw/ref/{k}_{i}.jpg"; open(f,"wb").write(urllib.request.urlopen(urllib.request.Request(p["imageinfo"][0]["thumburl"],headers=UA),timeout=20).read())
                im=Image.open(f).convert("RGB"); im.thumbnail((396,396)); W.paste(im,((i%4)*400,(i//4)*400)); ImageDraw.Draw(W).text(((i%4)*400+5,(i//4)*400+5),str(i),fill="red")
            except Exception as e: L.append("  "+str(e)[:80])
        W.save(f"raw/ref/sheet_{k}.jpg",quality=80); return "\n".join(L)
    except Exception as e: return k+" "+repr(e)
with ThreadPoolExecutor(3) as ex:
    for x in ex.map(go,S.items()): print(x)
