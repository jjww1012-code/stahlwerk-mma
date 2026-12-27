import json,re
from shapely.geometry import Polygon,Point
W="/PROJEKT/werkstatt/sandkasten/scripts/ort_leo.gd"
s=open(W).read(); HS=[(h['id'],h['a'],Polygon(h['p']).buffer(0)) for h in json.load(open('haeuser.json')) if abs(h['c'][0]-140)<120 and abs(h['c'][1]+170)<120]
for n in ('PLATZ','CAFE'):
    m=re.search(r'const %s[^=]*=(.*)'%n,s); t=m[1]; P=Polygon([(float(a),float(b)) for a,b in re.findall(r'Vector2\(([-\d.]+), ([-\d.]+)\)',t)]); print(n,'gueltig',P.is_valid,'Flaeche',round(P.area))
    for i,a,h in HS:
        x=P.intersection(h).area
        if x>.5: print('  ueberdeckt',i,a,round(x,1))
exec(open('sim_leo.py').read().split('import time;cnt')[0])
def pts(fn):
    k=len(ADD); env[fn](Node()); o=[]
    for x in ADD[k:]:
        if isinstance(x,MMI): o+=[(t.origin.x,t.origin.z) for t in x.multimesh.x]
        else:
            m=x.__dict__.get('mesh')
            if isinstance(m,MB): o+=[tuple(np.mean([p for p in q[0]],0)[[0,2]]) for v in m.s.values() for q in v]
    return o
for fn in ('_brunnen','_cafe','_moebel'):
    b={}
    for x,z in pts(fn):
        for i,a,h in HS:
            if h.contains(Point(x,z)): b.setdefault((i,a),[]).append((round(x,1),round(z,1)))
    print(fn,'in Haeusern:',{k:(len(v),v[0]) for k,v in b.items()})
