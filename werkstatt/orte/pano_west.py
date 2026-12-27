import json,subprocess,time,sys
from pyproj import Transformer
T=Transformer.from_crs(25832,4326,always_xy=True); U=Transformer.from_crs(4326,25832,always_xy=True)
A={'term':(-10970,-2170,170),'bhf':(-3400,-3430,130),'bern':(-945,-1615,80),'dion':(-3106,-3355,80),'ooshs':(-3200,-3300,250),'rhein1':(-1300,-1900,300),'rhein2':(-2300,-2700,350),'rhein3':(-750,-1450,200),'schwarz':(-2300,-2300,500),'lange':(-330,-620,220)}
for k in sys.argv[1:]:
    x,z,r=A[k]; a=T.transform(x+444000-r,5401000-z-r); b=T.transform(x+444000+r,5401000-z+r)
    u="https://api.panoramax.xyz/api/search?limit=500&bbox=%.5f,%.5f,%.5f,%.5f"%(*a,*b)
    R=subprocess.run(["curl","-sS","-m","60","-A","curl",u],capture_output=True).stdout
    try: F=json.loads(R)["features"]
    except Exception as e: print(k,"FEHLER",R[:150]); time.sleep(3); continue
    O=[]
    for f in F:
        p=f["properties"]; e,n=U.transform(*f["geometry"]["coordinates"]); O.append(dict(id=f["id"],x=round(e-444000,1),z=round(5401000-n,1),az=p.get("view:azimuth"),t=p.get("datetime","")[:10],fov=(p.get("pers:interior_orientation")or{}).get("field_of_view"),sd=f["assets"]["sd"]["href"],th=f["assets"]["thumb"]["href"],hd=f["assets"]["hd"]["href"],au=[q.get("name") for q in f.get("providers",[])],l=p.get("license")))
    json.dump(O,open(f"orte/pano_{k}_west.json","w")); import collections
    print(k,len(O),collections.Counter((o['t'],o['fov']) for o in O).most_common(5)); time.sleep(1.5)
