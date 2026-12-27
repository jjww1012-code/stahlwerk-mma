import sys; sys.path.insert(0,'/PROJEKT/werkstatt/tools')
from common import *
seen=set()
for k in ('land','roads','rail','water','bld0','bld1','bld2','bld3','poi'):
    for e in load(k):
        g=[]
        if e['type']=='relation':
            try: g=[list(map(tuple,r)) for r in rings(e)]
            except Exception: continue
        elif e.get('geometry'): g=[geom(e)]
        for r in g:
            q=[(round(float(a),1),round(float(b),1)) for a,b in r]
            if any(112<a<182 and -204<b<-148 for a,b in q) and (e['id'],len(q)) not in seen:
                seen.add((e['id'],len(q)))
                t={a:b for a,b in e.get('tags',{}).items() if a in('highway','area','building','barrier','natural','water','amenity','leisure','surface','name','height','building:levels','roof:shape','landuse','building:colour','roof:material','roof:colour','man_made')}
                if len(q)>40: q=q[:40]
                print(k,e['type'],e['id'],t,q)
