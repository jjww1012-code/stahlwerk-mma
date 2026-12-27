import json,sys
from shapely.geometry import Polygon,Point
H=json.load(open('orte/haeuser_weit.json'))
json.dump
def near(x,z,r,mn=0):
    for h in H:
        if abs(h['c'][0]-x)<r and abs(h['c'][1]-z)<r and h['ar']>=mn: yield h
if __name__=='__main__':
    ids=[6615979,47426072]
    for h in H:
        if h['id'] in ids: print(h)
        n=(h.get('n') or '')
        if any(k in n for k in('Bahnhof','Bernhard','Dionys','Tower','Terminal','Kirche','kirche','Rathaus','Schule','schule','Museum','Halle','halle','Kapelle','Feuerwehr')) and h['c'][0]<-900 and h['c'][0]>-12500 and -6000<h['c'][1]<1000: print(h['id'],n,h.get('a'),[round(v) for v in h['c']],round(h['ar']),len(h['p']))
    print('--- Bahnhof')
    for h in near(-3435,-3461,170,150): print(h['id'],h.get('n'),h.get('a'),[round(v) for v in h['c']],round(h['ar']),len(h['p']))
