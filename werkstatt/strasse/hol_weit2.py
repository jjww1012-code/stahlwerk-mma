import json,subprocess,concurrent.futures as cf,collections,os
# Kacheln rund um die Stadt, je Kachel bis 1000 Bilder; volle Kacheln werden geviertelt
def q(b,t=0):
    u="https://api.panoramax.xyz/api/search?limit=1000&bbox=%.5f,%.5f,%.5f,%.5f"%b
    r=subprocess.run(["curl","-sS","-m","45","-A","curl",u],capture_output=True).stdout
    try: f=json.loads(r)["features"]
    except Exception: 
        import time; time.sleep(4*(t+1))
        if t>=6: print('LUECKE',b,flush=True)
        return q(b,t+1) if t<6 else []
    if len(f)>=1000 and b[2]-b[0]>.0012:
        mx=(b[0]+b[2])/2; my=(b[1]+b[3])/2
        return sum((q(c) for c in [(b[0],b[1],mx,my),(mx,b[1],b[2],my),(b[0],my,mx,b[3]),(mx,my,b[2],b[3])]),[])
    return f
X0,Y0,X1,Y1=8.03,48.63,8.45,48.89; n=12
B=[(X0+(X1-X0)*i/n,Y0+(Y1-Y0)*j/n,X0+(X1-X0)*(i+1)/n,Y0+(Y1-Y0)*(j+1)/n) for i in range(n) for j in range(n)]
D={}
with cf.ThreadPoolExecutor(2) as ex:
    for f in ex.map(q,B):
        for x in f:
            p=x["properties"]; D[x["id"]]=dict(c=x["geometry"]["coordinates"],t=p.get("datetime","")[:10],l=p.get("license"),az=p.get("view:azimuth"),fov=(p.get("pers:interior_orientation") or {}).get("field_of_view"),a={k:v["href"] for k,v in x["assets"].items()},pr=[y.get("name") for y in x.get("providers",[])])
json.dump(D,open("weit_neu.json","w")); v=D.values()
print("Bilder",len(D)); print("Lizenz",collections.Counter(x["l"] for x in v)); print("Jahr",collections.Counter(x["t"][:4] for x in v).most_common()); print("Blickfeld",collections.Counter(x["fov"] for x in v).most_common(5))
print("belegte 100-m-Felder",len({(int(x["c"][0]*735),int(x["c"][1]*1112)) for x in v}))
