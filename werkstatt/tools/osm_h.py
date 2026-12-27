import sys,time,json,urllib.request,urllib.parse,os
from concurrent.futures import ThreadPoolExecutor
out=sys.argv[1]
B=(48.624,8.033,48.897,8.447)
b="%f,%f,%f,%f"%B
def q(s): return "[out:json][timeout:180][maxsize:900000000];"+s
Q={
 "roads":q(f'way["highway"]({b});out body geom qt;'),
 "land":q(f'(way["landuse"]({b});way["natural"]({b});way["leisure"]({b});way["amenity"="parking"]({b});relation["landuse"]({b});relation["natural"]({b});relation["leisure"]({b}););out body geom qt;'),
 "water":q(f'(way["waterway"]({b});way["natural"="water"]({b});relation["natural"="water"]({b}););out body geom qt;'),
 "rail":q(f'(way["railway"]({b});way["aeroway"]({b});way["barrier"]({b});way["man_made"]({b}););out body geom qt;'),
 "poi":q(f'(node["amenity"]({b});node["shop"]({b});node["highway"~"bus_stop|street_lamp|traffic_signals|crossing"]({b});node["public_transport"]({b});node["natural"]({b});node["tourism"]({b});node["historic"]({b});node["leisure"]({b});node["addr:housenumber"]({b});node["place"]({b});node["sport"]({b}););out body qt;'),
 "bus":q(f'relation["route"="bus"]({b});out body geom({b}) qt;'),
}
m=(B[0]+B[2])/2; n=(B[1]+B[3])/2
for i,(s,w,N,e) in enumerate([(B[0],B[1],m,n),(B[0],n,m,B[3]),(m,B[1],B[2],n),(m,n,B[2],B[3])]):
    Q[f"bld{i}"]=q(f'(way["building"]({s},{w},{N},{e});relation["building"]({s},{w},{N},{e}););out body geom qt;')
P="48.8545,2.3180,48.8720,2.3480"
Q["paris"]=q(f'(way["building"]({P});relation["building"]({P});way["building:part"]({P});way["highway"]({P});way["landuse"]({P});way["leisure"]({P});way["natural"]({P});relation["natural"="water"]({P});way["waterway"]({P});node["natural"="tree"]({P});node["amenity"]({P}););out body geom qt;')
def go(k):
    f=f"{out}/{k}.json"
    if os.path.exists(f): return
    for a in range(5):
        try:
            r=urllib.request.Request("https://overpass-api.de/api/interpreter",data=urllib.parse.urlencode({"data":Q[k]}).encode(),headers={"User-Agent":"osm-game-map-builder/1.0"})
            d=urllib.request.urlopen(r,timeout=240).read(); j=json.loads(d)
            open(f,"wb").write(d); print(k,len(d)>>10,"KB",len(j["elements"]),j.get("remark"),flush=True); return
        except Exception as e: print(k,"retry",repr(e)[:150],flush=True); time.sleep(15*(a+1))
with ThreadPoolExecutor(2) as ex: list(ex.map(go,["bld0","bld1","bld2","bld3","poi","roads"]))
