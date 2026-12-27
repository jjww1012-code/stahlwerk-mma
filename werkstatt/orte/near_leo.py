import sys,json; sys.path.insert(0,'/PROJEKT/werkstatt/tools')
from common import *
import glob,os
for f in sorted(glob.glob(SP+'/raw/osm/*.json')):
    try: d=json.load(open(f))
    except Exception as e: continue
    es=d.get('elements') if isinstance(d,dict) else None
    if not es: continue
    n=0
    for e in es:
        t=e.get('tags',{})
        if 'lat' in e: q=ll([e['lon']],[e['lat']])[0]
        elif 'geometry' in e and e['geometry']: q=ll([e['geometry'][0]['lon']],[e['geometry'][0]['lat']])[0]
        else: continue
        if 100<q[0]<190 and -205<q[1]<-140 and t and 'building' not in t:
            print(os.path.basename(f),e['type'],e['id'],[round(float(v),1) for v in q],{k:v for k,v in t.items() if not k.startswith(('contact','opening','addr','phone','website','payment'))})
